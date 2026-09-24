import 'package:flutter/material.dart';

import 'data/smart_room_repository.dart';
import 'models/smart_room_snapshot.dart';

void main() => runApp(const VoiceIotApp());

class VoiceIotApp extends StatefulWidget {
  const VoiceIotApp({super.key});

  @override
  State<VoiceIotApp> createState() => _VoiceIotAppState();
}

class _VoiceIotAppState extends State<VoiceIotApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    const darkColors = ColorScheme.dark(
      primary: Color(0xFF78E8B3),
      onPrimary: Color(0xFF003824),
      secondary: Color(0xFF9CCEFF),
      surface: Color(0xFF141D22),
      onSurface: Color(0xFFE8F1EC),
      onSurfaceVariant: Color(0xFFBFCBC4),
      error: Color(0xFFFFB4AB),
    );
    const lightColors = ColorScheme.light(
      primary: Color(0xFF087548),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF0067A6),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF15221B),
      onSurfaceVariant: Color(0xFF506159),
      error: Color(0xFFBA1A1A),
    );
    return MaterialApp(
      title: 'Smart Room',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(lightColors, const Color(0xFFF5F8F6)),
      darkTheme: _buildTheme(darkColors, const Color(0xFF0B1216)),
      themeMode: _themeMode,
      home: SmartRoomDashboard(
        themeMode: _themeMode,
        onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
      ),
    );
  }
}

ThemeData _buildTheme(ColorScheme colors, Color background) => ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      cardTheme: CardThemeData(
        color: colors.surface,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
      ),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: colors.surface),
    );

class SmartRoomDashboard extends StatefulWidget {
  const SmartRoomDashboard({super.key, required this.themeMode, required this.onThemeModeChanged});
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SmartRoomDashboard> createState() => _SmartRoomDashboardState();
}

class _SmartRoomDashboardState extends State<SmartRoomDashboard> {
  final SmartRoomRepository _repository = PreviewSmartRoomRepository();
  SmartRoomSnapshot? _snapshot;
  List<PiDevice> _pis = const [];
  bool _refreshing = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final snapshot = await _repository.fetchSnapshot();
    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _pis = _pis.isEmpty
          ? [
              PiDevice(
                id: 'pi-smart-room-01',
                name: 'Smart Room Pi',
                roomName: 'Living Room',
                status: snapshot.pi.isOnline ? PiConnectionStatus.online : PiConnectionStatus.offline,
                health: snapshot.pi,
              ),
            ]
          : _pis
              .map(
                (pi) => pi.id == 'pi-smart-room-01'
                    ? pi.copyWith(
                        status: snapshot.pi.isOnline ? PiConnectionStatus.online : PiConnectionStatus.offline,
                        health: snapshot.pi,
                      )
                    : pi,
              )
              .toList();
      _refreshing = false;
    });
  }

  Future<void> _changeDevice(String deviceId, DeviceState state) async {
    final current = _snapshot;
    if (current == null) return;
    final next = switch (deviceId) {
      'fan' => current.copyWith(fanState: state, updatedAt: DateTime.now()),
      'light' => current.copyWith(lightState: state, updatedAt: DateTime.now()),
      'ac' => current.copyWith(acState: state, updatedAt: DateTime.now()),
      _ => current,
    };
    setState(() => _snapshot = next);
    await _repository.setDeviceState(deviceId, state);
  }

  Future<void> _showAddPiDialog() async {
    final nameController = TextEditingController();
    final roomController = TextEditingController();
    final draft = await showDialog<_PiDraft>(
      context: context,
      builder: (context) => _AddPiDialog(nameController: nameController, roomController: roomController),
    );
    nameController.dispose();
    roomController.dispose();
    if (!mounted || draft == null) return;

    setState(
      () => _pis = [
        ..._pis,
        PiDevice(
          id: 'pi-${DateTime.now().millisecondsSinceEpoch}',
          name: draft.name,
          roomName: draft.roomName,
          status: PiConnectionStatus.pairing,
        ),
      ],
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${draft.name} was added. Waiting for its Pi agent to pair.')),
    );
  }

  void _showPiDetails(PiDevice pi) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _PiDetailSheet(pi: pi),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    const titles = ['Smart Room', 'Raspberry Pi', 'AI Model', 'Account'];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(titles[_selectedIndex], style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: _selectedIndex < 2
            ? [
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: _refreshing ? null : _refresh,
                  icon: _refreshing
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.refresh_rounded),
                ),
              ]
            : null,
      ),
      body: snapshot == null
          ? const Center(child: CircularProgressIndicator())
          : switch (_selectedIndex) {
              0 => _RoomTab(snapshot: snapshot, onRefresh: _refresh, onDeviceChanged: _changeDevice),
              1 => _PiTab(pis: _pis, onRefresh: _refresh, onPiSelected: _showPiDetails),
              2 => const _ReservedTab(
                  icon: Icons.auto_awesome_rounded,
                  title: 'AI Model',
                  message: 'Model selection, Edge/Server inference and voice analytics will be configured here.',
                ),
              _ => _AccountTab(themeMode: widget.themeMode, onThemeModeChanged: widget.onThemeModeChanged),
            },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Room'),
          NavigationDestination(icon: Icon(Icons.memory_outlined), selectedIcon: Icon(Icons.memory_rounded), label: 'Pi'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome_rounded), label: 'AI Model'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: _showAddPiDialog,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Pi'),
            )
          : null,
    );
  }
}

class _RoomTab extends StatelessWidget {
  const _RoomTab({required this.snapshot, required this.onRefresh, required this.onDeviceChanged});
  final SmartRoomSnapshot snapshot;
  final Future<void> Function() onRefresh;
  final Future<void> Function(String, DeviceState) onDeviceChanged;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _RoomHeader(updatedAt: snapshot.updatedAt),
            const SizedBox(height: 18),
            const _SectionTitle(title: 'SMART ROOM', icon: Icons.home_rounded),
            const SizedBox(height: 10),
            _EnvironmentCard(snapshot: snapshot),
            const SizedBox(height: 12),
            _DeviceControls(snapshot: snapshot, onChanged: onDeviceChanged),
          ],
        ),
      );
}

class _PiTab extends StatelessWidget {
  const _PiTab({required this.pis, required this.onRefresh, required this.onPiSelected});
  final List<PiDevice> pis;
  final Future<void> Function() onRefresh;
  final ValueChanged<PiDevice> onPiSelected;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const _SectionTitle(title: 'MY RASPBERRY PI', icon: Icons.memory_rounded),
            const SizedBox(height: 6),
            Text('${pis.length} managed device${pis.length == 1 ? '' : 's'}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            for (final pi in pis) ...[
              _PiListCard(pi: pi, onTap: () => onPiSelected(pi)),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
}

class _PiListCard extends StatelessWidget {
  const _PiListCard({required this.pi, required this.onTap});
  final PiDevice pi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _piStatusColor(context, pi.status);
    final health = pi.health;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: color.withOpacity(.14), shape: BoxShape.circle),
                    child: Icon(Icons.memory_rounded, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pi.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        Text(pi.roomName, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  _PiStateLabel(status: pi.status),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 16),
              if (health == null)
                _PairingHint(color: color)
              else
                Row(
                  children: [
                    Expanded(child: _QuickMetric(label: 'CPU', value: '${health.cpuPercent}%')),
                    Expanded(child: _QuickMetric(label: 'RAM', value: '${health.ramPercent}%')),
                    Expanded(child: _QuickMetric(label: 'TEMP', value: '${health.cpuTemperatureCelsius.toStringAsFixed(1)}°C')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickMetric extends StatelessWidget {
  const _QuickMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      );
}

class _PairingHint extends StatelessWidget {
  const _PairingHint({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(Icons.link_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Text('Waiting for Pi agent pairing', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      );
}

class _PiStateLabel extends StatelessWidget {
  const _PiStateLabel({required this.status});
  final PiConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _piStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(.14), borderRadius: BorderRadius.circular(99)),
      child: Text(_piStatusText(status), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w800)),
    );
  }
}

Color _piStatusColor(BuildContext context, PiConnectionStatus status) => switch (status) {
      PiConnectionStatus.online => const Color(0xFF38C985),
      PiConnectionStatus.offline => Theme.of(context).colorScheme.error,
      PiConnectionStatus.pairing => const Color(0xFFEAAE3A),
    };

String _piStatusText(PiConnectionStatus status) => switch (status) {
      PiConnectionStatus.online => 'Online',
      PiConnectionStatus.offline => 'Offline',
      PiConnectionStatus.pairing => 'Pairing',
    };

class _PiDraft {
  const _PiDraft({required this.name, required this.roomName});
  final String name;
  final String roomName;
}

class _AddPiDialog extends StatefulWidget {
  const _AddPiDialog({required this.nameController, required this.roomController});
  final TextEditingController nameController;
  final TextEditingController roomController;

  @override
  State<_AddPiDialog> createState() => _AddPiDialogState();
}

class _AddPiDialogState extends State<_AddPiDialog> {
  String? _error;

  void _submit() {
    final name = widget.nameController.text.trim();
    final roomName = widget.roomController.text.trim();
    if (name.isEmpty || roomName.isEmpty) {
      setState(() => _error = 'Enter a Pi name and the room it belongs to.');
      return;
    }
    Navigator.of(context).pop(_PiDraft(name: name, roomName: roomName));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add Raspberry Pi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Create the device first. Pairing with the Pi agent will be connected to the backend later.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            TextField(
              controller: widget.nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Pi name', hintText: 'Bedroom Pi'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.roomController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Room', hintText: 'Bedroom'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: _submit, child: const Text('Add Pi')),
        ],
      );
}

class _PiDetailSheet extends StatelessWidget {
  const _PiDetailSheet({required this.pi});
  final PiDevice pi;

  @override
  Widget build(BuildContext context) {
    final health = pi.health;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(pi.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(pi.roomName, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 18),
            if (health == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.link_rounded, size: 36),
                      const SizedBox(height: 12),
                      Text('Waiting for pairing', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text('The pairing code and QR setup will appear here after the backend integration.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              )
            else ...[
              _PiStatusCard(pi: health),
              const SizedBox(height: 12),
              _PiMetrics(pi: health),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReservedTab extends StatelessWidget {
  const _ReservedTab({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 44, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  const Chip(label: Text('Coming soon')),
                ],
              ),
            ),
          ),
        ),
      );
}

class _AccountTab extends StatelessWidget {
  const _AccountTab({required this.themeMode, required this.onThemeModeChanged});
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = themeMode == ThemeMode.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const _SectionTitle(title: 'ACCOUNT', icon: Icons.person_rounded),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(Icons.person_rounded, color: Theme.of(context).colorScheme.primary),
            ),
            title: const Text('Smart Room Owner', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Local development profile'),
          ),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(title: 'APPEARANCE', icon: Icons.palette_outlined),
        const SizedBox(height: 10),
        Card(
          child: SwitchListTile(
            secondary: Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: Theme.of(context).colorScheme.primary),
            title: const Text('Dark theme', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(isDark ? 'Dark interface is active' : 'Light interface is active'),
            value: isDark,
            onChanged: (value) => onThemeModeChanged(value ? ThemeMode.dark : ThemeMode.light),
          ),
        ),
      ],
    );
  }
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({required this.updatedAt});
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) => Text(
        'Live monitoring · updated at ${updatedAt.hour.toString().padLeft(2, '0')}:${updatedAt.minute.toString().padLeft(2, '0')}',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 19),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: .7)),
        ],
      );
}

class _EnvironmentCard extends StatelessWidget {
  const _EnvironmentCard({required this.snapshot});
  final SmartRoomSnapshot snapshot;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(child: _ValueTile(icon: Icons.thermostat_rounded, label: 'Temperature', value: '${snapshot.temperatureCelsius.toStringAsFixed(1)}°C', accent: const Color(0xFF78E8B3))),
              Expanded(child: _ValueTile(icon: Icons.water_drop_rounded, label: 'Humidity', value: '${snapshot.humidityPercent}%', accent: const Color(0xFF78BFFF))),
              Expanded(child: _ValueTile(icon: Icons.wb_sunny_rounded, label: 'Light level', value: '${snapshot.lightLevelLux} lx', accent: const Color(0xFFFFD078))),
            ],
          ),
        ),
      );
}

class _ValueTile extends StatelessWidget {
  const _ValueTile({required this.icon, required this.label, required this.value, required this.accent});
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent),
          const SizedBox(height: 14),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      );
}

class _DeviceControls extends StatelessWidget {
  const _DeviceControls({required this.snapshot, required this.onChanged});
  final SmartRoomSnapshot snapshot;
  final Future<void> Function(String, DeviceState) onChanged;

  @override
  Widget build(BuildContext context) => Card(
        child: Column(
          children: [
            _DeviceRow(id: 'fan', icon: Icons.air_rounded, name: 'Fan', state: snapshot.fanState, onChanged: onChanged),
            const Divider(height: 1),
            _DeviceRow(id: 'light', icon: Icons.lightbulb_rounded, name: 'Light', state: snapshot.lightState, onChanged: onChanged),
            const Divider(height: 1),
            _DeviceRow(id: 'ac', icon: Icons.ac_unit_rounded, name: 'Air conditioner', state: snapshot.acState, onChanged: onChanged),
          ],
        ),
      );
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.id, required this.icon, required this.name, required this.state, required this.onChanged});
  final String id;
  final IconData icon;
  final String name;
  final DeviceState state;
  final Future<void> Function(String, DeviceState) onChanged;

  @override
  Widget build(BuildContext context) {
    final on = state == DeviceState.on;
    return SwitchListTile(
      secondary: Icon(icon, color: on ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(on ? 'On' : 'Off'),
      value: on,
      onChanged: (value) => onChanged(id, value ? DeviceState.on : DeviceState.off),
    );
  }
}

class _PiStatusCard extends StatelessWidget {
  const _PiStatusCard({required this.pi});
  final PiHealth pi;

  @override
  Widget build(BuildContext context) {
    final color = pi.isOnline ? const Color(0xFF78E8B3) : Theme.of(context).colorScheme.error;
    return Card(
      color: color.withOpacity(.12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pi.isOnline ? 'Online' : 'Offline', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                Text('${pi.hostname} · ${pi.ipAddress}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
            const Icon(Icons.router_rounded),
          ],
        ),
      ),
    );
  }
}

class _PiMetrics extends StatelessWidget {
  const _PiMetrics({required this.pi});
  final PiHealth pi;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 600 ? 3 : 2;
          return GridView.count(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.42,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _PiMetric(icon: Icons.memory_rounded, label: 'CPU usage', value: '${pi.cpuPercent}%', progress: pi.cpuPercent / 100),
              _PiMetric(icon: Icons.storage_rounded, label: 'RAM usage', value: '${pi.ramUsedGb.toStringAsFixed(1)} / ${pi.ramTotalGb.toStringAsFixed(1)} GB', progress: pi.ramPercent / 100),
              _PiMetric(icon: Icons.thermostat_rounded, label: 'CPU temperature', value: '${pi.cpuTemperatureCelsius.toStringAsFixed(1)}°C', progress: pi.cpuTemperatureCelsius / 90, accent: const Color(0xFF78E8B3)),
              _PiMetric(icon: Icons.sd_storage_rounded, label: 'Disk usage', value: '${pi.diskUsedGb.toStringAsFixed(1)} / ${pi.diskTotalGb.toStringAsFixed(1)} GB', progress: pi.diskPercent / 100, accent: const Color(0xFFD6B5FF)),
              _PiMetric(icon: Icons.timer_outlined, label: 'Uptime', value: pi.uptime),
              _PiMetric(icon: Icons.lan_rounded, label: 'IP / hostname', value: pi.ipAddress),
            ],
          );
        },
      );
}

class _PiMetric extends StatelessWidget {
  const _PiMetric({required this.icon, required this.label, required this.value, this.progress, this.accent});
  final IconData icon;
  final String label;
  final String value;
  final double? progress;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? Theme.of(context).colorScheme.secondary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const Spacer(),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          if (progress != null) ...[
            const SizedBox(height: 9),
            LinearProgressIndicator(value: progress!.clamp(0.0, 1.0).toDouble(), minHeight: 5, color: color, borderRadius: BorderRadius.circular(99)),
          ],
        ]),
      ),
    );
  }
}
