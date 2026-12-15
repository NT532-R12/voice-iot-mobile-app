import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:voice_iot_mobile_app/models/models.dart';
import 'package:voice_iot_mobile_app/services/api_service.dart';

void main() {
  test('maps Pi response without confusing intent and language confidence', () {
    final result = VoiceCommandResponse.fromEdgeJson({
      'mode': 'edge', 'transcript': 'xin chào', 'language': 'vi',
      'language_source': 'whisper', 'intent': 'unknown', 'valid': false,
      'confidence': 0.8, 'reply': '', 'executed': false,
    });
    expect(result.language, 'vi');
    expect(result.transcript, 'xin chào');
    expect(result.intent, 'unknown');
    expect(result.hasLanguageConfidence, false);
  });

  test('uploads WAV to Pi gateway in server offload mode', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final directory = await Directory.systemTemp.createTemp('voice_edge_test');
    final file = File('${directory.path}/sample.wav');
    await file.writeAsBytes([82, 73, 70, 70, 0, 1]);
    String? multipart;
    server.listen((request) async {
      if (request.uri.path == '/api/edge/voice/capabilities') {
        request.response.write(jsonEncode({'recognition_only': true, 'execute_field': 'execute', 'api_version': 1}));
      } else if (request.uri.path == '/api/edge/voice/upload') {
        multipart = await utf8.decodeStream(request);
        request.response.write(jsonEncode({'mode': 'server', 'transcript': 'xin chào', 'language': 'vi', 'language_source': 'whisper', 'intent': 'unknown', 'executed': false, 'confidence': 0.1, 'reply': ''}));
      } else {
        request.response.statusCode = 404;
      }
      await request.response.close();
    });
    addTearDown(() async { await server.close(force: true); await directory.delete(recursive: true); });
    final api = ApiService('http://127.0.0.1:${server.port}', 'room-01');
    final result = await api.uploadEdge(file.path, 'vi');
    expect(result.transcript, 'xin chào');
    expect(multipart, contains('name="mode"\r\n\r\nserver'));
    expect(multipart, contains('name="execute"\r\n\r\nfalse'));
    expect(multipart, contains('name="language_hint"'));
  });
}
