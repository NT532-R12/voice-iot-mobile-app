import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/api_service.dart';
import '../widgets/voice_result_card.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});
  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final input = TextEditingController();
  final player = AudioPlayer();
  String language = 'Vietnamese', translation = '', translatedOriginal = '';
  String? playingPath;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => playingPath = null);
    });
  }

  @override
  void dispose() {
    input.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio(String path) async {
    if (playingPath == path) {
      await player.stop();
      if (mounted) setState(() => playingPath = null);
      return;
    }
    await player.stop();
    await player.play(DeviceFileSource(path));
    if (mounted) setState(() => playingPath = path);
  }

  Future<void> run(Future<void> Function() task) async {
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppPalette.borderDark : AppPalette.borderLight;
    final surface = isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight;

    return RefreshIndicator(
      onRefresh: state.refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.voiceResults, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (state.voice != null) ...[
            VoiceResultCard(result: state.voice!, vietnamese: state.vi),
            if (state.voice!.data['local_audio_path'] is String && File(state.voice!.data['local_audio_path'] as String).existsSync())
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  onPressed: () => _toggleAudio(state.voice!.data['local_audio_path'] as String),
                  icon: Icon(playingPath == state.voice!.data['local_audio_path'] ? Icons.stop_rounded : Icons.play_arrow_rounded),
                  label: Text(
                    playingPath == state.voice!.data['local_audio_path']
                        ? s.t('Dừng phát lại', 'Stop playback')
                        : s.t('Nghe lại bản ghi', 'Play recording'),
                  ),
                ),
              ),
            if (state.lastFirebaseError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${s.t('Lưu ý Firebase', 'Firebase notice')}: ${state.lastFirebaseError}',
                  style: const TextStyle(fontSize: 12, color: AppPalette.warning),
                ),
              ),
          ] else
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(backgroundColor: AppPalette.primarySoft, child: Icon(Icons.graphic_eq, color: AppPalette.primary)),
                title: Text(s.noVoiceResult, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(s.noVoiceSubtitle),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: language,
                      isExpanded: true,
                      items: ['Vietnamese', 'English', 'Japanese'].map((e) => DropdownMenuItem(value: e, child: Text(s.languageName(e)))).toList(),
                      onChanged: (v) => setState(() { language = v!; translation = ''; }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: busy || state.voice == null
                      ? null
                      : () => run(() async {
                            if (state.geminiApiKey.isEmpty) throw Exception(s.missingGeminiKey);
                            final original = state.voice!.transcript;
                            final target = language;
                            final text = await ApiService.translate(state.geminiApiKey, original, target);
                            if (mounted && target == language) setState(() { translation = text; translatedOriginal = original; });
                          }),
                  child: Text(s.translate),
                ),
              ],
            ),
          ),
          if (translation.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)), child: Text('${s.originalText}\n$translatedOriginal'))),
                const SizedBox(width: 8),
                Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: isDark ? AppPalette.primaryDeep.withOpacity(0.35) : AppPalette.primaryLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppPalette.primarySoft)), child: Text('${s.languageName(language)}\n$translation'))),
              ],
            ),
          ],
          if (!state.edgeMode) ...[
            const SizedBox(height: 14),
            TextField(
              controller: input,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: s.quickTextCommand,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: AppPalette.primary),
                  onPressed: busy
                      ? null
                      : () => run(() async {
                            if (input.text.trim().isEmpty) return;
                            final result = await state.api.send('/api/voice/text', {'text': input.text.trim(), 'device_id': state.deviceId, 'execute': true, 'source': 'mobile_text'});
                            state.setVoice(VoiceCommandResponse.fromJson(result));
                            input.clear();
                          }),
                ),
              ),
            ),
          ],
          if (state.edgeMode)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: isDark ? AppPalette.primaryDeep.withOpacity(0.3) : AppPalette.primaryLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
                child: Text(s.t('Chế độ Raspberry Pi Edge: âm thanh được phân loại ngôn ngữ bằng CNN và nhận diện trực tiếp trên Pi; lịch sử cục bộ giữ trong phiên ứng dụng.', 'Raspberry Pi Edge mode: audio is classified by CNN and transcribed locally on Pi; local session history stays in this app.'), style: const TextStyle(fontSize: 12)),
              ),
            ),
          if (busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Text(s.history, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
              IconButton(
                tooltip: s.clearHistoryTooltip,
                color: AppPalette.danger,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text(s.clearHistoryTitle),
                      content: Text(s.clearHistoryBody),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.cancel)),
                        TextButton(onPressed: () => Navigator.pop(c, true), child: Text(s.clear)),
                      ],
                    ),
                  );
                  if (yes == true) state.clearVisibleHistory();
                },
              ),
            ],
          ),
          if (state.voiceLogs.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(s.noHistory)),
          ...state.voiceLogs.map(
            (j) {
              final audioPath = j['local_audio_path'] as String?;
              final hasFile = audioPath != null && File(audioPath).existsSync();
              final isPlaying = hasFile && playingPath == audioPath;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
                child: ListTile(
                  title: Text('${j['transcript'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${(j['language'] ?? '').toString().toUpperCase()} • ${j['intent'] ?? ''}\n${j['timestamp'] ?? ''}'),
                  isThreeLine: true,
                  trailing: hasFile
                      ? IconButton(
                          tooltip: isPlaying ? s.t('Dừng', 'Stop') : s.t('Nghe lại', 'Replay'),
                          icon: Icon(isPlaying ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded, color: AppPalette.primary, size: 30),
                          onPressed: () => _toggleAudio(audioPath),
                        )
                      : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
