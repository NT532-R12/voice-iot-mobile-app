import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_state.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onLogout});
  final VoidCallback onLogout;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final url = TextEditingController();
  final edge = TextEditingController();
  final device = TextEditingController();
  final key = TextEditingController();
  bool initialized = false, busy = false, useEdge = false;
  String result = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      final state = context.read<AppState>();
      url.text = state.backendUrl;
      edge.text = state.edgeUrl;
      device.text = state.deviceId;
      key.text = state.geminiApiKey;
      useEdge = state.edgeMode;
      initialized = true;
    }
  }

  @override
  void dispose() {
    url.dispose();
    edge.dispose();
    device.dispose();
    key.dispose();
    super.dispose();
  }

  Future<void> save({bool test = false}) async {
    setState(() => busy = true);
    final state = context.read<AppState>();
    final s = state.s;
    try {
      await state.saveSettings(url.text, device.text, key.text);
      await state.saveEdgeSettings(edge.text, useEdge);
      if (test && useEdge) {
        final caps = await ApiService(state.edgeUrl, state.deviceId).get('/api/edge/voice/capabilities', device: false);
        if (caps['recognition_only'] != true || caps['execute_field'] != 'execute' || caps['api_version'] != 1) {
          throw Exception(s.t('Pi không hỗ trợ API chỉ nhận diện tương thích.', 'Pi does not support the compatible recognition-only API.'));
        }
        result = s.t(
          'Đã kết nối Raspberry Pi Edge. Sẵn sàng nhận diện tại biên.',
          'Raspberry Pi Edge connected. Ready for local inference.',
        );
      } else if (test) {
        final h = await state.api.get('/api/health', device: false);
        result = s.vi
            ? 'Trạng thái: ${h['status']}\nKết nối MQTT: ${h['mqtt_connected']}\nĐã nạp CNN: ${h['cnn_model_loaded']}\nBộ STT: ${h['stt_backend']}'
            : 'Status: ${h['status']}\nMQTT connected: ${h['mqtt_connected']}\nCNN model loaded: ${h['cnn_model_loaded']}\nSTT backend: ${h['stt_backend']}';
      } else {
        result = s.settingsSaved;
      }
    } catch (e) {
      result = '$e';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight;
    final border = isDark ? AppPalette.borderDark : AppPalette.borderLight;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.settings, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<bool>(
                value: useEdge,
                decoration: InputDecoration(labelText: s.t('Thiết bị xử lý giọng nói', 'Voice processing target')),
                items: [
                  DropdownMenuItem(value: false, child: Text(s.t('Server (ALB)', 'Server (ALB)'))),
                  DropdownMenuItem(value: true, child: Text(s.t('Raspberry Pi Edge (xử lý tại biên)', 'Raspberry Pi Edge (local AI)'))),
                ],
                onChanged: busy ? null : (value) => setState(() { useEdge = value ?? false; result = ''; }),
              ),
              const SizedBox(height: 12),
              TextField(controller: url, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: s.backendUrl, helperText: s.t('Dùng để đăng nhập và xử lý trên server.', 'Used for sign-in and server processing.'))),
              const SizedBox(height: 12),
              TextField(controller: edge, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: s.t('Địa chỉ Raspberry Pi', 'Raspberry Pi URL'), helperText: s.t('Ví dụ: http://172.16.1.248:5000', 'Example: http://172.16.1.248:5000'))),
              if (useEdge)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    s.t(
                      'App gửi âm thanh trực tiếp tới Raspberry Pi qua LAN để chạy CNN + Faster-Whisper tại biên (không cần Server); lịch sử phiên giữ trong app.',
                      'App sends audio directly to Raspberry Pi over LAN for local CNN + Faster-Whisper inference (no server required); session history stays in this app.',
                    ),
                    style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : AppPalette.textMuted),
                  ),
                ),
              const SizedBox(height: 12),
              TextField(controller: device, decoration: InputDecoration(labelText: s.deviceId)),
              const SizedBox(height: 12),
              TextField(controller: key, obscureText: true, decoration: InputDecoration(labelText: s.geminiApiKey)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(onPressed: busy ? null : () => save(), child: Text(s.save)),
                  OutlinedButton(onPressed: busy ? null : () => save(test: true), child: Text(s.testConnection)),
                ],
              ),
              if (busy) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
              if (result.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: isDark ? AppPalette.primaryDeep.withOpacity(0.35) : AppPalette.primaryLight, borderRadius: BorderRadius.circular(10)),
                    child: SelectableText(result),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
          child: Column(
            children: [
              SwitchListTile(title: Text(s.vietnameseUi), value: state.vi, onChanged: state.setLanguage),
              const Divider(height: 1),
              SwitchListTile(title: Text(s.darkTheme), value: state.theme == ThemeMode.dark, onChanged: state.setTheme),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: widget.onLogout, icon: const Icon(Icons.logout, color: AppPalette.danger), label: Text(s.logout)),
      ],
    );
  }
}
