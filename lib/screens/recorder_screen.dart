import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import '../main.dart';
import '../providers/app_state.dart';

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key, required this.onUploaded});
  final VoidCallback onUploaded;
  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  final recorder = AudioRecorder();
  final player = AudioPlayer();
  Timer? timer;
  DateTime? started;
  Duration duration = Duration.zero;
  String? path, hint;
  bool recording = false, busy = false;
  int bytes = 0;

  @override
  void dispose() {
    timer?.cancel();
    recorder.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() work) async {
    setState(() => busy = true);
    try {
      await work();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> start() async {
    final s = context.read<AppState>().s;
    final permission = await Permission.microphone.request();
    if (!permission.isGranted || !await recorder.hasPermission()) throw Exception(s.micPermissionError);
    final dir = await getTemporaryDirectory();
    final file = '${dir.path}${Platform.pathSeparator}voice_${DateTime.now().millisecondsSinceEpoch}.wav';
    await recorder.start(const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1), path: file);
    started = DateTime.now();
    path = null;
    bytes = 0;
    duration = Duration.zero;
    recording = true;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => duration = DateTime.now().difference(started!));
    });
    setState(() {});
  }

  Future<void> stop() async {
    final s = context.read<AppState>().s;
    final file = await recorder.stop();
    timer?.cancel();
    duration = DateTime.now().difference(started!);
    recording = false;
    path = file;
    if (file != null) bytes = await File(file).length();
    if (file == null || bytes <= 44) {
      path = null;
      throw Exception(s.emptyRecordingError);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight;
    final border = isDark ? AppPalette.borderDark : AppPalette.borderLight;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
          child: Column(
            children: [
              Text(s.voiceRecorder, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: isDark ? AppPalette.primaryDeep : AppPalette.primaryLight, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  state.edgeMode ? s.t('Đích: Raspberry Pi Edge', 'Target: Raspberry Pi Edge') : s.t('Đích: Server (ALB)', 'Target: Server (ALB)'),
                  style: TextStyle(color: isDark ? Colors.white : AppPalette.primaryDeep, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: recording ? AppPalette.danger : AppPalette.primary,
                    foregroundColor: Colors.white,
                    fixedSize: const Size(104, 104),
                  ),
                  onPressed: busy ? null : () => run(recording ? stop : start),
                  icon: Icon(recording ? Icons.stop_rounded : Icons.mic_rounded, size: 48),
                  tooltip: recording ? s.stop : s.record,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              if (path != null) ...[
                const SizedBox(height: 12),
                Text('WAV • 16 kHz mono • $bytes bytes', style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : AppPalette.textMuted)),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: busy || recording ? null : () => run(() => player.play(DeviceFileSource(path!))),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(s.playRecording),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: hint,
          decoration: InputDecoration(labelText: s.languageHint, prefixIcon: const Icon(Icons.translate)),
          items: [
            DropdownMenuItem(value: null, child: Text(s.automatic)),
            DropdownMenuItem(value: 'vi', child: Text(s.languageName('Vietnamese'))),
            DropdownMenuItem(value: 'en', child: Text(s.languageName('English'))),
            DropdownMenuItem(value: 'ja', child: Text(s.languageName('Japanese'))),
          ],
          onChanged: (v) => setState(() => hint = v),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: busy || recording || path == null
              ? null
              : () => run(() async {
                    final wasEdge = state.edgeMode;
                    final target = wasEdge ? state.edgeUrl : state.backendUrl;
                    final result = await state.uploadVoice(path!, hint);
                    if (state.edgeMode != wasEdge || (wasEdge ? state.edgeUrl : state.backendUrl) != target) {
                      throw Exception(s.t('Đích đã thay đổi, vui lòng gửi lại.', 'The target changed. Please send again.'));
                    }
                    state.setVoice(result);
                    widget.onUploaded();
                  }),
          icon: const Icon(Icons.cloud_upload_rounded),
          label: Text(s.uploadCommand),
        ),
        if (busy) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      ],
    );
  }
}
