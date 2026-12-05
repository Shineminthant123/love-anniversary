import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/love_config.dart';
import '../services/love_storage.dart';
import '../services/photo_helper.dart';
import '../theme/love_theme.dart';
import '../widgets/floating_hearts.dart';

class HomeScreen extends StatefulWidget {
  final LoveState state;
  final VoidCallback onOpenSettings;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenSettings,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  int _quoteIndex = 0;
  int _burstCount = 0;

  @override
  void initState() {
    super.initState();
    _quoteIndex = Random().nextInt(LoveConfig.dailyLoveNotes.length);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _nextQuote() {
    setState(() {
      _quoteIndex = (_quoteIndex + 1) % LoveConfig.dailyLoveNotes.length;
    });
  }

  Future<void> _onTapAvatar(
    int partnerNumber,
    String name,
    String? currentPath,
    String? currentUrl,
  ) async {
    final hasPhoto = (currentPath != null && File(currentPath).existsSync()) ||
        (currentUrl != null && currentUrl.isNotEmpty);
    if (!hasPhoto) {
      await _pickAvatarPhoto(partnerNumber);
      return;
    }

    if (!mounted) return;
    final palette = widget.state.palette;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$name ရဲ့ Profile ပုံ 📸',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: palette.deepText,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading:
                      Icon(Icons.photo_library_rounded, color: palette.primary),
                  title: const Text('Gallery ထဲက ပုံအသစ်ရွေးမယ်'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _pickAvatarPhoto(partnerNumber);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.face_retouching_natural,
                    color: Colors.orange,
                  ),
                  title: const Text('မူလ Emoji ပုံလေး ပြန်ထားမယ်'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await widget.state.updatePartnerPhoto(
                      partnerNumber: partnerNumber,
                      path: null,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAvatarPhoto(int partnerNumber) async {
    try {
      final path = await PhotoHelper.pickAndSaveImage(
        prefix: 'avatar_$partnerNumber',
        maxWidth: 700,
      );
      if (path != null) {
        await widget.state.updatePartnerPhoto(
          partnerNumber: partnerNumber,
          path: path,
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ပုံရွေးချယ်ရာတွင် အဆင်မပြေပါ')),
      );
    }
  }

  _DurationBreakdown _calculateBreakdown(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      return const _DurationBreakdown(
        years: 0,
        months: 0,
        days: 0,
        hours: 0,
        minutes: 0,
        seconds: 0,
        totalDays: 0,
      );
    }

    int years = end.year - start.year;
    int months = end.month - start.month;
    int days = end.day - start.day;

    if (days < 0) {
      months -= 1;
      final prevMonth = DateTime(end.year, end.month, 0);
      days += prevMonth.day;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    final diff = end.difference(start);
    return _DurationBreakdown(
      years: years,
      months: months,
      days: days,
      hours: diff.inHours % 24,
      minutes: diff.inMinutes % 60,
      seconds: diff.inSeconds % 60,
      totalDays: diff.inDays,
    );
  }

  int _daysUntilNextAnniversary(DateTime start, DateTime now) {
    var next = DateTime(now.year, start.month, start.day);
    final today = DateTime(now.year, now.month, now.day);
    if (next.isBefore(today)) {
      next = DateTime(now.year + 1, start.month, start.day);
    }
    return next.difference(today).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final breakdown = _calculateBreakdown(widget.state.anniversaryDate, _now);
    final nextAnnivDays =
        _daysUntilNextAnniversary(widget.state.anniversaryDate, _now);
    final formattedStart =
        DateFormat('dd MMM yyyy').format(widget.state.anniversaryDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('တို့နှစ်ယောက် 💕'),
        actions: [
          IconButton(
            tooltip: 'ပြင်ဆင်မယ်',
            onPressed: widget.onOpenSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
            children: [
              _buildSyncStatusPill(palette),
              const SizedBox(height: 10),
              _buildCoupleHeader(palette, formattedStart),
              const SizedBox(height: 16),
              _buildMoodCard(palette),
              const SizedBox(height: 16),
              _buildCounterCard(palette, breakdown, nextAnnivDays),
              const SizedBox(height: 16),
              _buildDailyLoveNoteCard(palette),
              const SizedBox(height: 16),
              _buildAffectionButtons(palette),
            ],
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 180),
                child: HeartBurstOverlay(
                  color: palette.primary,
                  triggerCount: _burstCount,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatusPill(LovePalette palette) {
    final online = widget.state.isOnlineConnected;
    final roleLabel = widget.state.myRole == 1
        ? widget.state.partnerOne
        : widget.state.partnerTwo;
    return GestureDetector(
      onTap: widget.onOpenSettings,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: online
                ? Colors.green.withValues(alpha: 0.35)
                : palette.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              online ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
              size: 16,
              color: online ? Colors.green : palette.primary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                online
                    ? 'Online Sync (${widget.state.roomCode}) • ငါ: $roleLabel'
                    : 'Offline Mode • Settings မှ Supabase Online ချိတ်ပါ',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: online ? Colors.green.shade700 : palette.deepText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoupleHeader(LovePalette palette, String formattedStart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.primary,
            palette.primary.withValues(alpha: 0.78),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAvatarBubble(
                partnerNumber: 1,
                name: widget.state.partnerOne,
                emoji: '🐻',
                photoPath: widget.state.partnerOnePhotoPath,
                photoUrl: widget.state.partnerOnePhotoUrl,
                palette: palette,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    const Icon(Icons.favorite, color: Colors.white, size: 30),
                    const SizedBox(height: 4),
                    Text(
                      'Together',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildAvatarBubble(
                partnerNumber: 2,
                name: widget.state.partnerTwo,
                emoji: '🐰',
                photoPath: widget.state.partnerTwoPhotoPath,
                photoUrl: widget.state.partnerTwoPhotoUrl,
                palette: palette,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Since $formattedStart ✨',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarBubble({
    required int partnerNumber,
    required String name,
    required String emoji,
    required String? photoPath,
    required String? photoUrl,
    required LovePalette palette,
  }) {
    final hasLocal = photoPath != null && File(photoPath).existsSync();
    final hasRemote = photoUrl != null && photoUrl.isNotEmpty;

    Widget content;
    if (hasLocal) {
      content = Image.file(
        File(photoPath),
        width: 74,
        height: 74,
        fit: BoxFit.cover,
      );
    } else if (hasRemote) {
      content = Image.network(
        photoUrl,
        width: 74,
        height: 74,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Text(emoji, style: const TextStyle(fontSize: 34)),
      );
    } else {
      content = Text(emoji, style: const TextStyle(fontSize: 34));
    }

    return GestureDetector(
      onTap: () => _onTapAvatar(partnerNumber, name, photoPath, photoUrl),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 74,
                height: 74,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 3,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: content,
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 13,
                    color: palette.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodCard(LovePalette palette) {
    final myMood = widget.state.myRole == 1
        ? widget.state.partnerOneMood
        : widget.state.partnerTwoMood;
    final myName = widget.state.myRole == 1
        ? widget.state.partnerOne
        : widget.state.partnerTwo;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _moodPill(
                    widget.state.partnerOne,
                    widget.state.partnerOneMood,
                    palette,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _moodPill(
                    widget.state.partnerTwo,
                    widget.state.partnerTwoMood,
                    palette,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'ဒီနေ့ $myName ဘယ်လိုခံစားနေရလဲ?',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: palette.deepText.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: LoveConfig.moodOptions.map((mood) {
                  final selected = mood == myMood;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(mood, style: const TextStyle(fontSize: 12.5)),
                      selected: selected,
                      selectedColor: palette.softSurface,
                      onSelected: (_) => widget.state.updateMyMood(mood),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moodPill(String name, String mood, LovePalette palette) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: palette.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            mood,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: palette.deepText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterCard(
    LovePalette palette,
    _DurationBreakdown b,
    int nextAnnivDays,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'ချစ်သူသက်တမ်း ${b.totalDays} ရက်တိုင်တိုင် ❤️',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: palette.deepText,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _timeBox('${b.years}', 'နှစ်', palette),
                const SizedBox(width: 10),
                _timeBox('${b.months}', 'လ', palette),
                const SizedBox(width: 10),
                _timeBox('${b.days}', 'ရက်', palette),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _timeBox(b.hours.toString().padLeft(2, '0'), 'နာရီ', palette),
                const SizedBox(width: 10),
                _timeBox(b.minutes.toString().padLeft(2, '0'), 'မိနစ်', palette),
                const SizedBox(width: 10),
                _timeBox(b.seconds.toString().padLeft(2, '0'), 'စက္ကန့်', palette),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: palette.softSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                nextAnnivDays == 0
                    ? '🎉 ဒီနေ့က တို့နှစ်ယောက်ရဲ့ Happy Anniversary နေ့လေး! 🥂'
                    : 'နောက်ထပ် Anniversary နေ့လေးရောက်ဖို့ $nextAnnivDays ရက်ပဲ လိုတော့တယ် 🎉',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: palette.deepText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeBox(String value, String label, LovePalette palette) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: palette.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: palette.deepText.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyLoveNoteCard(LovePalette palette) {
    final note = LoveConfig.dailyLoveNotes[_quoteIndex];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: palette.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${widget.state.partnerOne}ရဲ့ ဒီနေ့စကားလေး',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.deepText,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _nextQuote,
                  icon: Icon(
                    Icons.refresh_rounded,
                    size: 18,
                    color: palette.primary,
                  ),
                  label: Text(
                    'နောက်တစ်ခု',
                    style: TextStyle(color: palette.primary, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: Text(
                note,
                key: ValueKey(_quoteIndex),
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.6,
                  color: palette.deepText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAffectionButtons(LovePalette palette) {
    return Row(
      children: [
        Expanded(
          child: _actionTile(
            emoji: '🫂',
            title: 'ဖက်ထားမယ်',
            count: widget.state.hugCount,
            palette: palette,
            onTap: () {
              widget.state.addHug();
              setState(() => _burstCount++);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionTile(
            emoji: '😘',
            title: 'အာဘွားပေးမယ်',
            count: widget.state.kissCount,
            palette: palette,
            onTap: () {
              widget.state.addKiss();
              setState(() => _burstCount++);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionTile(
            emoji: '💗',
            title: 'လွမ်းနေတယ်',
            count: widget.state.missYouCount,
            palette: palette,
            onTap: () {
              widget.state.addMissYou();
              setState(() => _burstCount++);
            },
          ),
        ),
      ],
    );
  }

  Widget _actionTile({
    required String emoji,
    required String title,
    required int count,
    required LovePalette palette,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.primary.withValues(alpha: 0.16)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: palette.deepText,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: palette.softSurface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count ကြိမ်',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: palette.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationBreakdown {
  final int years;
  final int months;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;
  final int totalDays;

  const _DurationBreakdown({
    required this.years,
    required this.months,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.totalDays,
  });
}
