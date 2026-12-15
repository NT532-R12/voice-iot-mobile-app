import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  ApiService(this.baseUrl, this.deviceId);
  final String baseUrl, deviceId;
  Uri uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl);
    return base.replace(path: '${base.path}$path', queryParameters: query);
  }
  Future<dynamic> decode(Future<http.Response> request) async {
    final r = await request.timeout(const Duration(seconds: 30));
    if (r.statusCode < 200 || r.statusCode >= 300) throw Exception('HTTP ${r.statusCode}: ${r.body}');
    return jsonDecode(utf8.decode(r.bodyBytes));
  }
  Future<Json> get(String path, {bool device = true}) async => Map<String, dynamic>.from(await decode(http.get(uri(path, device ? {'device_id': deviceId} : null))) as Map);
  Future<Json> send(String path, Json body, {bool put = false}) async {
    final headers = {'Content-Type': 'application/json'};
    final result = put ? http.put(uri(path), headers: headers, body: jsonEncode(body)) : http.post(uri(path), headers: headers, body: jsonEncode(body));
    return Map<String, dynamic>.from(await decode(result) as Map);
  }
  Future<Json> auth(String path, Json body) => send('/api/auth/$path', body);
  Future<Json> authMe(String token) async => Map<String, dynamic>.from(await decode(http.get(uri('/api/auth/me'), headers: {'Authorization': 'Bearer $token'})) as Map);
  Future<void> authLogout(String token) async { await decode(http.post(uri('/api/auth/logout'), headers: {'Authorization': 'Bearer $token'})); }
  Future<VoiceCommandResponse> upload(String path, String? hint) async {
    final request = http.MultipartRequest('POST', uri('/api/voice/command'));
    request.fields.addAll({'device_id': deviceId, 'execute': 'true', 'source': 'mobile_voice', if (hint != null) 'language_hint': hint});
    request.files.add(await http.MultipartFile.fromPath('file', path));
    final response = await http.Response.fromStream(await request.send().timeout(const Duration(minutes: 2)));
    return VoiceCommandResponse.fromJson(Map<String, dynamic>.from(await decode(Future.value(response)) as Map));
  }
  Future<VoiceCommandResponse> uploadEdge(String path, String? hint) async {
    final capabilities = await get('/api/edge/voice/capabilities', device: false);
    if (capabilities['recognition_only'] != true || capabilities['execute_field'] != 'execute' || capabilities['api_version'] != 1) {
      throw Exception('Pi không hỗ trợ chế độ chỉ nhận diện an toàn. Hãy cập nhật Edge.');
    }
    final request = http.MultipartRequest('POST', uri('/api/edge/voice/upload'));
    // Run local Edge AI inference directly on Raspberry Pi (CNN + Faster-Whisper tiny).
    request.fields.addAll({'mode': 'edge', 'execute': 'false', if (hint != null) 'language_hint': hint});
    request.files.add(await http.MultipartFile.fromPath('file', path));
    final response = await http.Response.fromStream(await request.send().timeout(const Duration(minutes: 3)));
    final json = Map<String, dynamic>.from(await decode(Future.value(response)) as Map);
    if (json['mode'] != 'edge' || json['executed'] != false || json['transcript'] is! String) {
      throw Exception('Phản hồi Pi không hợp lệ.');
    }
    return VoiceCommandResponse.fromEdgeJson(json);
  }
  static Future<String> translate(String key, String text, String language) async {
    final uri = Uri.https('generativelanguage.googleapis.com', '/v1beta/models/gemini-2.5-flash:generateContent');
    final r = await http.post(uri, headers: {'Content-Type': 'application/json', 'x-goog-api-key': key}, body: jsonEncode({'contents': [{'parts': [{'text': 'Translate the following text into $language. Return only the translation.\n\n$text'}]}]})).timeout(const Duration(seconds: 45));
    if (r.statusCode != 200) throw Exception('Translation failed (HTTP ${r.statusCode}): ${r.body}');
    final json = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
    final candidates = json['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) throw Exception('No translation returned');
    final parts = (candidates.first as Map)['content']['parts'] as List;
    return parts.map((p) => (p as Map)['text'] ?? '').join();
  }
}
