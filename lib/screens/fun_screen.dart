import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../config/love_config.dart';
import '../services/love_storage.dart';
import '../theme/love_theme.dart';

class FunScreen extends StatefulWidget {
  final LoveState state;

  const FunScreen({super.key, required this.state});

  @override
  State<FunScreen> createState() => _FunScreenState();
}

class _FunScreenState extends State<FunScreen>
    with SingleTickerProviderStateMixin {
  int _sectionIndex = 0; // 0: Coupons, 1: Bucket List, 2: Wheel, 3: Quiz
  final TextEditingController _bucketCtrl = TextEditingController();

  // Wheel state
  late final AnimationController _wheelController;
  double _currentAngle = 0;
  double _targetAngle = 0;
  String? _wheelResult;

  // Quiz state
  int _quizIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _quizFinished = false;

  @override
  void initState() {
    super.initState();
    _wheelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          const options = LoveConfig.wheelOptions;
          const slice = (2 * pi) / options.length;
          final normalized = (_targetAngle % (2 * pi));
          final pointerAngle = (2 * pi - normalized) % (2 * pi);
          final idx = (pointerAngle ~/ slice) % options.length;
          setState(() {
            _currentAngle = _targetAngle;
            _wheelResult = options[idx];
          });
        }
      });
  }

  @override
  void dispose() {
    _wheelController.dispose();
    _bucketCtrl.dispose();
    super.dispose();
  }

  void _spinWheel() {
    if (_wheelController.isAnimating) return;
    final rng = Random();
    final extraTurns = (4 + rng.nextInt(3)) * 2 * pi;
    final randomOffset = rng.nextDouble() * 2 * pi;
    _targetAngle = _currentAngle + extraTurns + randomOffset;
    setState(() => _wheelResult = null);
    _wheelController.forward(from: 0);
  }

  void _answerQuiz(int index) {
    if (_selectedOption != null) return;
    final q = LoveConfig.quizQuestions[_quizIndex];
    setState(() {
      _selectedOption = index;
      if (index == q.correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_quizIndex + 1 >= LoveConfig.quizQuestions.length) {
      setState(() => _quizFinished = true);
    } else {
      setState(() {
        _quizIndex++;
        _selectedOption = null;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      _quizIndex = 0;
      _score = 0;
      _selectedOption = null;
      _quizFinished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('ကစားစရာနဲ့ ကူပွန် 🎟️')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<int>(
                selected: {_sectionIndex},
                onSelectionChanged: (v) =>
                    setState(() => _sectionIndex = v.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return palette.primary;
                    }
                    return Colors.white;
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.white;
                    }
                    return palette.deepText;
                  }),
                ),
                segments: const [
                  ButtonSegment(value: 0, label: Text('Coupons 🎟️')),
                  ButtonSegment(value: 1, label: Text('Bucket 📝')),
                  ButtonSegment(value: 2, label: Text('Wheel 🎡')),
                  ButtonSegment(value: 3, label: Text('Quiz 💘')),
                ],
              ),
            ),
          ),
          Expanded(
            child: switch (_sectionIndex) {
              0 => _buildCoupons(palette),
              1 => _buildBucketList(palette),
              2 => _buildWheel(palette),
              _ => _buildQuiz(palette),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBucketList(LovePalette palette) {
    final items = widget.state.bucketList;
    final doneCount = items.where((e) => e.done).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Text(
          'အတူတူ လုပ်ချင်တဲ့အရာများ ($doneCount / ${items.length}) 📝',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: palette.deepText,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _bucketCtrl,
                decoration: InputDecoration(
                  hintText: 'အသစ်ထည့်မယ် (ဥပမာ - ကမ်းခြေသွားမယ်)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: palette.primary.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  final text = _bucketCtrl.text.trim();
                  if (text.isEmpty) return;
                  widget.state.addBucketItem(text);
                  _bucketCtrl.clear();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('ထည့်မယ်'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: CheckboxListTile(
                value: item.done,
                activeColor: palette.primary,
                onChanged: (_) => widget.state.toggleBucketItem(item.id),
                title: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: palette.deepText,
                    decoration: item.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                secondary: IconButton(
                  onPressed: () => widget.state.deleteBucketItem(item.id),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: palette.deepText.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCoupons(LovePalette palette) {
    final redeemed = widget.state.redeemedCoupons;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${widget.state.partnerTwo}အတွက် VIP အချစ်ကူပွန်များ ✨',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: palette.deepText,
                ),
              ),
            ),
            if (redeemed.isNotEmpty)
              TextButton(
                onPressed: widget.state.resetCoupons,
                child: Text(
                  'ပြန်ပြည့်မယ်',
                  style: TextStyle(color: palette.primary),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...LoveConfig.defaultCoupons.map((cp) {
          final usedDate = redeemed[cp.id];
          final isUsed = usedDate != null;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              color: isUsed ? palette.background : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(cp.emoji, style: const TextStyle(fontSize: 26)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cp.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: palette.deepText,
                              decoration: isUsed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cp.subtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.deepText.withValues(alpha: 0.78),
                            ),
                          ),
                          if (isUsed) ...[
                            const SizedBox(height: 6),
                            Text(
                              'သုံးပြီး ($usedDate) ❤️',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: isUsed
                          ? null
                          : () {
                              final label = DateFormat('dd MMM')
                                  .format(DateTime.now());
                              widget.state.redeemCoupon(cp.id, label);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(isUsed ? 'Used' : 'သုံးမယ်'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWheel(LovePalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      child: Column(
        children: [
          Text(
            'ဒီနေ့ ဘာလုပ်ကြမလဲ? 🎡',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: palette.deepText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Spin ခလုတ်နှိပ်ပြီး Date Idea ရွေးကြမယ် 💕',
            style: TextStyle(
              fontSize: 14,
              color: palette.deepText.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 20),
          Icon(Icons.arrow_drop_down_rounded, size: 46, color: palette.primary),
          AnimatedBuilder(
            animation: _wheelController,
            builder: (context, _) {
              final curved = Curves.easeOutQuart.transform(_wheelController.value);
              final angle =
                  _currentAngle + (_targetAngle - _currentAngle) * curved;
              return Transform.rotate(
                angle: angle,
                child: SizedBox(
                  width: 268,
                  height: 268,
                  child: CustomPaint(
                    painter: _DateWheelPainter(
                      options: LoveConfig.wheelOptions,
                      primaryColor: palette.primary,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 220,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _spinWheel,
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.casino_rounded),
              label: const Text(
                'လှည့်မယ် ✨',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          if (_wheelResult != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Text(
                      'ဒီနေ့အတွက် ရွေးချယ်မှု 🎉',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: palette.deepText.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _wheelResult!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: palette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuiz(LovePalette palette) {
    if (_quizFinished) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🏆💖', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    'ရမှတ်: $_score / ${LoveConfig.quizQuestions.length}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ဘယ်နှမှတ်ပဲရရ ${widget.state.partnerTwo}က ${widget.state.partnerOne}ရဲ့ နံပါတ် ၁ အချစ်ဆုံးလေးပါပဲ 🥰',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: palette.deepText,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _restartQuiz,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('ပြန်ကစားမယ် 🔄'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final q = LoveConfig.quizQuestions[_quizIndex];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text(
          'မေးခွန်း ${_quizIndex + 1} / ${LoveConfig.quizQuestions.length}',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: palette.primary,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              q.question,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.5,
                color: palette.deepText,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(q.options.length, (i) {
          final isSelected = _selectedOption == i;
          final isCorrect = i == q.correctIndex;
          Color bg = Colors.white;
          if (_selectedOption != null) {
            if (isCorrect) {
              bg = Colors.green.shade50;
            } else if (isSelected) {
              bg = Colors.red.shade50;
            }
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => _answerQuiz(i),
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? palette.primary
                        : palette.primary.withValues(alpha: 0.16),
                  ),
                ),
                child: Text(
                  q.options[i],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: palette.deepText,
                  ),
                ),
              ),
            ),
          );
        }),
        if (_selectedOption != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.softSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              q.sweetNote,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: palette.deepText,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _nextQuestion,
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                _quizIndex + 1 >= LoveConfig.quizQuestions.length
                    ? 'ရလဒ်ကြည့်မယ် 🎉'
                    : 'နောက်မေးခွန်း ➡️',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DateWheelPainter extends CustomPainter {
  final List<String> options;
  final Color primaryColor;

  const _DateWheelPainter({
    required this.options,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final slice = (2 * pi) / options.length;

    for (int i = 0; i < options.length; i++) {
      final startAngle = -pi / 2 + i * slice;
      final paint = Paint()
        ..color = i.isEven
            ? primaryColor.withValues(alpha: 0.85)
            : primaryColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        slice,
        true,
        paint,
      );

      final textAngle = startAngle + slice / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(textAngle);

      final tp = TextPainter(
        text: TextSpan(
          text: options[i].split(' ').last,
          style: const TextStyle(fontSize: 22),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(radius * 0.56 - tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawCircle(center, radius, borderPaint);

    final hubPaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, 22, hubPaint);
  }

  @override
  bool shouldRepaint(covariant _DateWheelPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor;
  }
}
