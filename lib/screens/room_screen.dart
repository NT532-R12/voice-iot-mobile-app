import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';

class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key});
  Future<void> control(BuildContext context, String target, bool value) async {
    final state = context.read<AppState>();
    final s = state.s;
    try { final result = await state.api.send('/api/devices/control', {'device_id': state.deviceId, 'action': target == 'auto_mode' ? 'set_auto_mode' : 'set_device', if (target != 'auto_mode') 'target': target, 'value': value, 'source': 'mobile'}); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['published_via_mqtt'] == true ? s.commandSentMqtt : s.commandQueuedOffline))); }
    catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
  }
  @override Widget build(BuildContext context) {
    final state = context.watch<AppState>(); final s = state.s; final t = state.telemetry; final d = state.status;
    String avg(String mode) { final values = state.benchmarks.where((e) => e['inference_mode'] == mode).map((e) => number(e['inference_latency_ms'])).toList(); return values.isEmpty ? s.noSamples : '${(values.reduce((a, b) => a + b) / values.length).toStringAsFixed(1)} ms (${values.length})'; }
    return RefreshIndicator(onRefresh: state.refresh, child: ListView(padding: const EdgeInsets.all(16), children: [
      Text('${s.smartRoom} • ${state.deviceId}', style: Theme.of(context).textTheme.headlineSmall),
      Wrap(spacing: 8, runSpacing: 8, children: [Chip(avatar: const Icon(Icons.thermostat), label: Text(t == null ? s.temperatureUnknown : '${t.temperature} °C')), Chip(avatar: const Icon(Icons.water_drop), label: Text(t == null ? s.humidityUnknown : '${t.humidity} %')), Chip(avatar: const Icon(Icons.light_mode), label: Text(t?.lightLux == null ? s.lightUnknown : '${t!.lightLux} lux')), Chip(avatar: Icon(d?.online == true ? Icons.circle : Icons.circle_outlined, color: d?.online == true ? Colors.green : Colors.grey), label: Text(d?.online == true ? s.online : s.offline))]),
      Card(child: Column(children: [SwitchListTile(title: Text(s.fan), value: d?.fan ?? false, onChanged: d == null ? null : (v) => control(context, 'fan', v)), SwitchListTile(title: Text(s.led), value: d?.led ?? false, onChanged: d == null ? null : (v) => control(context, 'led', v)), SwitchListTile(title: Text(s.autoMode), value: d?.autoMode ?? false, onChanged: d == null ? null : (v) => control(context, 'auto_mode', v))])),
      ListTile(title: Text(s.automationRules), subtitle: Text(state.rules == null ? s.unavailable : s.vi ? 'Nhiệt độ ${state.rules!.tempLow}–${state.rules!.tempHigh} °C • Ánh sáng ${state.rules!.lightLow}–${state.rules!.lightHigh} lux' : 'Temperature ${state.rules!.tempLow}–${state.rules!.tempHigh} °C • Light ${state.rules!.lightLow}–${state.rules!.lightHigh} lux'), trailing: IconButton(icon: const Icon(Icons.edit), onPressed: state.rules == null ? null : () => showDialog<void>(context: context, builder: (_) => RulesDialog(rules: state.rules!)))),
      Text(s.recentCommands, style: Theme.of(context).textTheme.titleLarge), if (state.commands.isEmpty) Text(s.noCommands), ...state.commands.take(10).map((j) => ListTile(dense: true, title: Text('${j['action']} ${j['target'] ?? ''}'), subtitle: Text('${j['status']} • ${j['created_at'] ?? ''}'))),
      Text(s.benchmarkTitle, style: Theme.of(context).textTheme.titleLarge), ListTile(title: Text(s.edge), trailing: Text(avg('edge'))), ListTile(title: Text(s.server), trailing: Text(avg('server'))),
    ]));
  }
}
class RulesDialog extends StatefulWidget {
  const RulesDialog({super.key, required this.rules}); final AutomationRules rules;
  @override State<RulesDialog> createState() => _RulesDialogState();
}
class _RulesDialogState extends State<RulesDialog> {
  late final List<TextEditingController> fields; late bool enabled; bool busy = false; String? error;
  @override void initState() { super.initState(); final r = widget.rules; fields = [r.tempLow, r.tempHigh, r.lightLow, r.lightHigh].map((v) => TextEditingController(text: '$v')).toList(); enabled = r.enabled; }
  @override void dispose() { for (final f in fields) { f.dispose(); } super.dispose(); }
  Future<void> save() async {
    final s = context.read<AppState>().s;
    final values = fields.map((f) => double.tryParse(f.text)).toList();
    if (values.any((v) => v == null || !v.isFinite) || values[0]! < 5 || values[0]! > 55 || values[1]! < 10 || values[1]! > 60 || values[2]! < 0 || values[2]! > 50000 || values[3]! < 0 || values[3]! > 50000 || values[0]! >= values[1]! || values[2]! >= values[3]!) { setState(() => error = s.rulesRangeError); return; }
    setState(() => busy = true);
    try { final state = context.read<AppState>(); await state.api.send('/api/rules', {'device_id': state.deviceId, 'enabled': enabled, 'temp_low_c': values[0], 'temp_high_c': values[1], 'light_low_lux': values[2], 'light_high_lux': values[3], 'updated_at': DateTime.now().toUtc().toIso8601String()}, put: true); await state.refresh(); if (mounted) Navigator.pop(context); }
    catch (e) { if (mounted) setState(() { error = '$e'; busy = false; }); }
  }
  @override Widget build(BuildContext context) { final s = context.watch<AppState>().s; return AlertDialog(title: Text(s.automationRules), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [SwitchListTile(title: Text(s.enabled), value: enabled, onChanged: (v) => setState(() => enabled = v)), for (var i = 0; i < fields.length; i++) TextField(controller: fields[i], keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: s.ruleLabels[i])), if (error != null) Text(error!, style: const TextStyle(color: Colors.red))])), actions: [TextButton(onPressed: busy ? null : () => Navigator.pop(context), child: Text(s.cancel)), FilledButton(onPressed: busy ? null : save, child: Text(s.save))]); }
}
