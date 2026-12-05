import 'package:flutter/material.dart';
import 'config/love_config.dart';
import 'screens/fun_screen.dart';
import 'screens/home_screen.dart';
import 'screens/letter_screen.dart';
import 'screens/memories_screen.dart';
import 'screens/settings_sheet.dart';
import 'screens/welcome_screen.dart';
import 'services/love_storage.dart';
import 'theme/love_theme.dart';
import 'widgets/floating_hearts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoveAnniversaryApp());
}

class LoveAnniversaryApp extends StatefulWidget {
  final bool enableOnlineSync;

  const LoveAnniversaryApp({
    super.key,
    this.enableOnlineSync = true,
  });

  @override
  State<LoveAnniversaryApp> createState() => _LoveAnniversaryAppState();
}

class _LoveAnniversaryAppState extends State<LoveAnniversaryApp> {
  final LoveState _state = LoveState();
  bool _ready = false;
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _state.init(enableOnlineSync: widget.enableOnlineSync).then((_) {
      if (mounted) {
        setState(() => _ready = true);
      }
    });
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: LoveConfig.appTitle,
          debugShowCheckedModeBanner: false,
          theme: LoveTheme.buildTheme(_state.palette),
          home: !_ready
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : !_unlocked
                  ? WelcomeScreen(
                      state: _state,
                      onUnlock: () => setState(() => _unlocked = true),
                    )
                  : MainShell(state: _state),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final LoveState state;

  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SettingsSheet(state: widget.state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final pages = [
      HomeScreen(state: widget.state, onOpenSettings: _openSettings),
      LetterScreen(state: widget.state),
      MemoriesScreen(state: widget.state),
      FunScreen(state: widget.state),
    ];

    return FloatingHeartsBackground(
      heartColor: palette.primary,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: IndexedStack(index: _tabIndex, children: pages),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: 0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.favorite_rounded, 'တို့နှစ်ယောက်', palette),
                  _navItem(1, Icons.mail_rounded, 'စာလွှာ', palette),
                  _navItem(2, Icons.photo_library_rounded, 'အမှတ်တရ', palette),
                  _navItem(3, Icons.celebration_rounded, 'ကူပွန်', palette),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, LovePalette palette) {
    final selected = _tabIndex == index;
    return InkWell(
      onTap: () => setState(() => _tabIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? palette.softSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected
                  ? palette.primary
                  : palette.deepText.withValues(alpha: 0.45),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: palette.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
