import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_state.dart';
import 'voice_screen.dart';
import 'recorder_screen.dart';
// [TEMP-COMMENTED-SCOPE-REDUCED] import 'room_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;

  Future<void> logout() async {
    final s = context.read<AppState>().s;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.logoutTitle),
        content: Text(s.logoutConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.logout)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final state = context.read<AppState>();
    await state.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppPalette.primaryDeep, AppPalette.primary],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.appTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
            Text(
              state.edgeMode ? s.t('Đích: Raspberry Pi Edge', 'Target: Raspberry Pi Edge') : s.t('Đích: Server ALB (k0s)', 'Target: Server ALB (k0s)'),
              style: const TextStyle(fontSize: 11, color: Color(0xFFBFDBFE)),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: state.connected ? AppPalette.success.withOpacity(0.22) : Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: state.connected ? const Color(0xFF6EE7B7) : Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(state.connected ? Icons.cloud_done : Icons.cloud_off, size: 14, color: Colors.white),
                const SizedBox(width: 5),
                Text(state.connected ? 'Live' : 'Off', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
              ],
            ),
          ),
          IconButton(tooltip: s.toggleTheme, onPressed: () => state.setTheme(state.theme != ThemeMode.dark), icon: Icon(state.theme == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode)),
          IconButton(tooltip: s.logout, onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          const VoiceScreen(),
          RecorderScreen(onUploaded: () => setState(() => tab = 0)),
          // [TEMP-COMMENTED-SCOPE-REDUCED] const RoomScreen(),
          SettingsScreen(onLogout: logout),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.record_voice_over), label: s.navVoice),
          NavigationDestination(icon: const Icon(Icons.mic), label: s.navRecorder),
          // [TEMP-COMMENTED-SCOPE-REDUCED] NavigationDestination(icon: const Icon(Icons.home), label: s.navRoom),
          NavigationDestination(icon: const Icon(Icons.settings), label: s.navSettings),
        ],
      ),
    );
  }
}
