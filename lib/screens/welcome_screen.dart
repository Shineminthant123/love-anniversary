import 'package:flutter/material.dart';
import '../config/love_config.dart';
import '../services/love_storage.dart';
import '../theme/love_theme.dart';
import '../widgets/floating_hearts.dart';

class WelcomeScreen extends StatefulWidget {
  final LoveState state;
  final VoidCallback onUnlock;

  const WelcomeScreen({
    super.key,
    required this.state,
    required this.onUnlock,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  String _enteredPin = '';
  bool _wrongPin = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onDigitTap(String digit) {
    if (_enteredPin.length >= 4) return;
    setState(() {
      _wrongPin = false;
      _enteredPin += digit;
    });
    if (_enteredPin.length == 4) {
      if (_enteredPin == widget.state.passcode) {
        widget.onUnlock();
      } else {
        Future.delayed(const Duration(milliseconds: 220), () {
          if (!mounted) return;
          setState(() {
            _wrongPin = true;
            _enteredPin = '';
          });
        });
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      _wrongPin = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;

    return Scaffold(
      body: FloatingHeartsBackground(
        heartColor: palette.primary,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: widget.state.passcodeEnabled
                  ? _buildPinGate(palette)
                  : _buildRomanticWelcome(palette),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRomanticWelcome(LovePalette palette) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.06).animate(
            CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
          ),
          child: Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  palette.primary,
                  palette.primary.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.32),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 64,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          '${widget.state.partnerOne} ❤️ ${widget.state.partnerTwo}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: palette.deepText,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: palette.softSurface,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '${widget.state.partnerTwo}အတွက် ${widget.state.partnerOne}ဆီက လက်ဆောင်လေး 💌',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: palette.deepText,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'တို့နှစ်ယောက်ရဲ့ အမှတ်တရလေးတွေနဲ့ အချစ်တွေကို\nဒီနေရာလေးမှာ သိမ်းထားတယ်နော် 🌸',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.6,
            color: palette.deepText.withValues(alpha: 0.78),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton.icon(
            onPressed: widget.onUnlock,
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.primary,
              foregroundColor: Colors.white,
              elevation: 6,
              shadowColor: palette.primary.withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: const Icon(Icons.mark_email_read_rounded),
            label: const Text(
              'ဖွင့်ကြည့်မယ် ❤️',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPinGate(LovePalette palette) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_person_rounded, size: 52, color: palette.primary),
        const SizedBox(height: 14),
        Text(
          '${widget.state.partnerOne} ❤️ ${widget.state.partnerTwo}',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: palette.deepText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          LoveConfig.passcodeHint,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: palette.deepText.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final filled = index < _enteredPin.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? palette.primary : Colors.white,
                border: Border.all(
                  color: _wrongPin ? Colors.red : palette.primary,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 22,
          child: _wrongPin
              ? const Text(
                  'Code လေး မှားနေတယ်နော် 🥺 ပြန်စမ်းကြည့်ပါ',
                  style: TextStyle(color: Colors.red, fontSize: 13),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 18),
        _buildKeypad(palette),
      ],
    );
  }

  Widget _buildKeypad(LovePalette palette) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'back'],
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((key) {
              if (key.isEmpty) {
                return const SizedBox(width: 84, height: 64);
              }
              if (key == 'back') {
                return SizedBox(
                  width: 84,
                  height: 64,
                  child: IconButton(
                    onPressed: _onBackspace,
                    icon: Icon(
                      Icons.backspace_outlined,
                      color: palette.deepText,
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: InkWell(
                  onTap: () => _onDigitTap(key),
                  borderRadius: BorderRadius.circular(32),
                  child: Container(
                    width: 68,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: palette.primary.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      key,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: palette.deepText,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
