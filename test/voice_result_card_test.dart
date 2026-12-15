import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voice_iot_mobile_app/models/models.dart';
import 'package:voice_iot_mobile_app/widgets/voice_result_card.dart';

void main() {
  testWidgets('displays recognition language, intent and response', (tester) async {
    final result = VoiceCommandResponse.fromJson({'transcript': 'turn on the fan', 'detected_language': 'en', 'language_source': 'whisper', 'language_confidence': 0.85, 'parsed_intent': {'intent': 'turn_on_fan'}, 'response_text': 'Done'});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: VoiceResultCard(result: result))));
    expect(find.text('🇺🇸 EN'), findsOneWidget);
    expect(find.text('turn on the fan'), findsOneWidget);
    expect(find.text('Intent: turn_on_fan'), findsOneWidget);
    expect(find.text('Response: Done'), findsOneWidget);
  });

  testWidgets('displays Vietnamese labels when enabled', (tester) async {
    final result = VoiceCommandResponse.fromJson({'transcript': 'bật quạt', 'detected_language': 'vi', 'language_source': 'cnn+whisper', 'language_confidence': 0.92, 'parsed_intent': {'intent': 'turn_on_fan'}, 'response_text': 'Đã bật quạt'});
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: VoiceResultCard(result: result, vietnamese: true))));
    expect(find.text('🇻🇳 VI'), findsOneWidget);
    expect(find.text('Ý định: turn_on_fan'), findsOneWidget);
    expect(find.text('Phản hồi: Đã bật quạt'), findsOneWidget);
  });
}
