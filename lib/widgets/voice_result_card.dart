import 'package:flutter/material.dart';
import '../main.dart';
import '../models/models.dart';

class VoiceResultCard extends StatelessWidget {
  const VoiceResultCard({super.key, required this.result, this.vietnamese = false});
  final VoiceCommandResponse result;
  final bool vietnamese;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppPalette.borderDark : AppPalette.borderLight;
    final surface = isDark ? AppPalette.surfaceDark : AppPalette.surfaceLight;
    final flag = switch (result.language) { 'vi' => '🇻🇳', 'en' => '🇺🇸', 'ja' => '🇯🇵', _ => '🌐' };

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _PillBadge(
                label: '$flag ${result.language.toUpperCase()}',
                bg: isDark ? AppPalette.primaryDeep : AppPalette.primarySoft,
                fg: isDark ? Colors.white : AppPalette.primaryDeep,
              ),
              _PillBadge(
                label: result.source,
                bg: AppPalette.accentCyan.withOpacity(0.14),
                fg: AppPalette.accentCyan,
              ),
              _PillBadge(
                label: result.hasLanguageConfidence
                    ? '${(result.confidence * 100).toStringAsFixed(1)}%'
                    : (vietnamese ? 'Không rõ độ tin cậy' : 'Confidence N/A'),
                bg: AppPalette.success.withOpacity(0.14),
                fg: AppPalette.success,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            result.transcript,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : AppPalette.canvasLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${vietnamese ? 'Ý định' : 'Intent'}: ${result.intent}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${vietnamese ? 'Phản hồi' : 'Response'}: ${result.response}', style: TextStyle(color: isDark ? const Color(0xFF94A3B8) : AppPalette.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({required this.label, required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
