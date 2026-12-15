import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class FirebaseAudioService {
  static const String projectId = 'nt532-voice-iot-23521147';
  static const int maxWavBytes = 600000;

  static Uri _collectionUri(String deviceId) => Uri.https(
        'firestore.googleapis.com',
        '/v1/projects/$projectId/databases/(default)/documents/voice_audio/$deviceId/recordings',
      );

  static Future<String?> uploadRecording({
    required String deviceId,
    required String wavPath,
    required VoiceCommandResponse response,
    required String inferenceMode,
  }) async {
    try {
      final file = File(wavPath);
      if (!await file.exists()) return 'Audio file missing';
      final bytes = await file.readAsBytes();
      final fields = <String, dynamic>{
        'device_id': {'stringValue': deviceId},
        'transcript': {'stringValue': response.transcript},
        'detected_language': {'stringValue': response.language},
        'language_source': {'stringValue': response.source},
        'intent': {'stringValue': response.intent},
        'response_text': {'stringValue': response.response},
        'inference_mode': {'stringValue': inferenceMode},
        'audio_format': {'stringValue': 'wav'},
        'audio_size_bytes': {'integerValue': '${bytes.length}'},
        'timestamp': {'stringValue': DateTime.now().toUtc().toIso8601String()},
      };
      if (response.hasLanguageConfidence) {
        fields['language_confidence'] = {'doubleValue': response.confidence};
      }
      if (bytes.isNotEmpty && bytes.length <= maxWavBytes) {
        fields['audio_base64'] = {'stringValue': base64Encode(bytes)};
      }

      final res = await http
          .post(
            _collectionUri(deviceId),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'fields': fields}),
          )
          .timeout(const Duration(seconds: 20));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return 'Firebase HTTP ${res.statusCode}';
      }
      return null;
    } catch (e) {
      return 'Firebase sync error: $e';
    }
  }
}
