import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/firebase_audio_service.dart';

class AppState extends ChangeNotifier {
  late SharedPreferences prefs;
  String backendUrl = Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://localhost:8000';
  String edgeUrl = 'http://172.16.1.248:5000';
  bool edgeMode = false;
  String deviceId = 'room-01', geminiApiKey = '';
  ThemeMode theme = ThemeMode.light;
  bool localSession = false, connected = false, vi = true;
  bool authenticated = false;
  String? _token;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  S get s => S(vi);
  TelemetryPayload? telemetry;
  DeviceStatusPayload? status;
  AutomationRules? rules;
  VoiceCommandResponse? voice;
  List<Json> voiceLogs = [], commands = [], benchmarks = [];
  WebSocketChannel? _socket;
  StreamSubscription<dynamic>? _socketSub;
  Timer? _retry;
  int _generation = 0;
  bool _disposed = false;
  ApiService get api => ApiService(backendUrl, deviceId);
  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    backendUrl = prefs.getString('backendUrl') ?? backendUrl;
    edgeUrl = prefs.getString('edgeUrl') ?? edgeUrl;
    edgeMode = prefs.getBool('edgeMode') ?? false;
    deviceId = prefs.getString('deviceId') ?? deviceId;
    geminiApiKey = prefs.getString('geminiApiKey') ?? '';
    theme = prefs.getBool('dark') == true ? ThemeMode.dark : ThemeMode.light;
    localSession = prefs.getBool('localSession') ?? false;
    vi = prefs.getBool('vi') ?? true;
    _loadCachedLocalLogs();
    try {
      _token = await _secureStorage.read(key: 'backend_session');
      final tokenUrl = await _secureStorage.read(key: 'backend_session_url');
      if (_token != null && tokenUrl == backendUrl) { await api.authMe(_token!); authenticated = true; }
    } catch (_) { authenticated = false; }
    connect();
  }
  Future<void> saveSettings(String url, String id, String key) async {
    final parsed = Uri.tryParse(url.trim());
    if (parsed == null || !['http', 'https'].contains(parsed.scheme) || parsed.host.isEmpty || parsed.hasQuery || parsed.hasFragment) throw Exception(s.t('Vui lòng nhập URL HTTP(S) hợp lệ (không kèm query hoặc fragment).', 'Enter a valid HTTP(S) backend URL without a query or fragment.'));
    if (id.trim().isEmpty || id.contains('/')) throw Exception(s.t('Vui lòng nhập Device ID hợp lệ.', 'Enter a valid device ID.'));
    final newUrl = url.trim().replaceFirst(RegExp(r'/+$'), '');
    if (newUrl != backendUrl) { _token = null; authenticated = false; await _secureStorage.delete(key: 'backend_session'); await _secureStorage.delete(key: 'backend_session_url'); }
    backendUrl = newUrl; deviceId = id.trim(); geminiApiKey = key.trim();
    await prefs.setString('backendUrl', backendUrl); await prefs.setString('deviceId', deviceId); await prefs.setString('geminiApiKey', geminiApiKey);
    telemetry = null; status = null; rules = null; voice = null; voiceLogs = []; commands = []; benchmarks = [];
    connect(); notifyListeners();
  }
  Future<void> setTheme(bool dark) async { theme = dark ? ThemeMode.dark : ThemeMode.light; await prefs.setBool('dark', dark); notifyListeners(); }
  Future<void> saveEdgeSettings(String url, bool enabled) async {
    final parsed = Uri.tryParse(url.trim());
    if (parsed == null || !['http', 'https'].contains(parsed.scheme) || parsed.host.isEmpty || parsed.hasQuery || parsed.hasFragment) {
      throw Exception(s.t('Vui lòng nhập URL Pi HTTP(S) hợp lệ.', 'Enter a valid Pi HTTP(S) URL.'));
    }
    final newUrl = url.trim().replaceFirst(RegExp(r'/+$'), '');
    final changed = edgeMode != enabled || edgeUrl != newUrl;
    edgeUrl = newUrl;
    edgeMode = enabled;
    await prefs.setString('edgeUrl', edgeUrl);
    await prefs.setBool('edgeMode', edgeMode);
    if (changed) {
      voice = null;
      voiceLogs = [];
      connect();
    }
    notifyListeners();
  }
  String? lastFirebaseError;

  Future<String> _persistAudioFile(String sourcePath) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final recDir = Directory('${docsDir.path}${Platform.pathSeparator}recordings');
    if (!await recDir.exists()) await recDir.create(recursive: true);
    final dest = '${recDir.path}${Platform.pathSeparator}voice_${DateTime.now().millisecondsSinceEpoch}.wav';
    await File(sourcePath).copy(dest);
    return dest;
  }

  void _loadCachedLocalLogs() {
    final raw = prefs.getString('local_voice_logs_$deviceId');
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List;
      voiceLogs = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      if (voice == null && voiceLogs.isNotEmpty) {
        final first = voiceLogs.first;
        voice = VoiceCommandResponse({
          'transcript': first['transcript'],
          'detected_language': first['language'],
          'language_source': first['source'] ?? 'edge',
          if (first['confidence'] is num) 'language_confidence': first['confidence'],
          'parsed_intent': {'intent': first['intent']},
          'response_text': first['response'] ?? '',
          'local_audio_path': first['local_audio_path'],
        });
      }
    } catch (_) {}
  }

  Future<void> _saveCachedLocalLogs() async {
    await prefs.setString('local_voice_logs_$deviceId', jsonEncode(voiceLogs.take(50).toList()));
  }

  Future<VoiceCommandResponse> uploadVoice(String path, String? hint) async {
    final savedPath = await _persistAudioFile(path);
    final res = edgeMode
        ? await ApiService(edgeUrl, deviceId).uploadEdge(savedPath, hint)
        : await api.upload(savedPath, hint);
    res.data['local_audio_path'] = savedPath;
    lastFirebaseError = await FirebaseAudioService.uploadRecording(
      deviceId: deviceId,
      wavPath: savedPath,
      response: res,
      inferenceMode: edgeMode ? 'edge' : 'server',
    );
    return res;
  }
  Future<void> setLanguage(bool vietnamese) async { vi = vietnamese; await prefs.setBool('vi', vietnamese); notifyListeners(); }
  Future<void> setLocal(bool value) async { localSession = value; await prefs.setBool('localSession', value); notifyListeners(); }
  Future<void> signIn(String email, String password, {String? username}) async {
    final response = await api.auth(username == null ? 'login' : 'register', {'email': email.trim(), 'password': password, if (username != null) 'username': username.trim()});
    final token = response['access_token'] as String;
    await _secureStorage.write(key: 'backend_session', value: token);
    await _secureStorage.write(key: 'backend_session_url', value: backendUrl);
    _token = token; authenticated = true; localSession = false;
    await prefs.setBool('localSession', false); notifyListeners();
  }
  Future<void> signOut() async {
    final token = _token;
    if (token != null) { try { await api.authLogout(token); } catch (_) { /* Local sign-out still succeeds offline. */ } }
    _token = null; authenticated = false; localSession = false;
    await _secureStorage.delete(key: 'backend_session'); await _secureStorage.delete(key: 'backend_session_url');
    await prefs.setBool('localSession', false); notifyListeners();
  }
  void connect() {
    final generation = ++_generation;
    _retry?.cancel(); _socketSub?.cancel(); _socket?.sink.close(); connected = false;
    if (edgeMode) {
      _checkEdge(generation);
      return;
    }
    try {
      final base = api.uri('/ws/updates');
      final channel = WebSocketChannel.connect(base.replace(scheme: base.scheme == 'https' ? 'wss' : 'ws'));
      _socket = channel;
      channel.ready.then((_) { if (!_disposed && generation == _generation) { connected = true; notifyListeners(); refresh(); } }).catchError((Object _) { _disconnected(generation); });
      _socketSub = channel.stream.listen((message) {
        try {
          if (_disposed || generation != _generation || edgeMode) return;
          final envelope = jsonDecode(message as String) as Map;
          final data = Map<String, dynamic>.from(envelope['data'] as Map);
          if (data['device_id'] != deviceId) return;
          switch (envelope['event']) {
            case 'telemetry': telemetry = TelemetryPayload.fromJson(data); break;
            case 'status': status = DeviceStatusPayload.fromJson(data); break;
            case 'voice': voice = VoiceCommandResponse.fromJson(data); loadVoiceLogs(); break;
            case 'rules': rules = AutomationRules.fromJson(data); break;
            case 'command_ack': loadCommands(); break;
          }
          notifyListeners();
        } catch (_) { /* Ignore malformed events. */ }
      }, onError: (Object _) => _disconnected(generation), onDone: () => _disconnected(generation));
    } catch (_) { _disconnected(generation); }
    refresh();
  }
  Future<void> _checkEdge(int generation) async {
    try {
      final caps = await ApiService(edgeUrl, deviceId).get('/api/edge/voice/capabilities', device: false);
      if (_disposed || generation != _generation) return;
      connected = caps['recognition_only'] == true && caps['execute_field'] == 'execute' && caps['api_version'] == 1;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      connected = false;
    }
    notifyListeners();
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 10), () => _checkEdge(generation));
  }
  void _disconnected(int generation) {
    if (_disposed || generation != _generation) return;
    connected = false; notifyListeners();
    _retry?.cancel(); _retry = Timer(const Duration(seconds: 5), connect);
  }
  Future<void> refresh() async {
    if (edgeMode) { await _checkEdge(_generation); return; }
    final current = api;
    Future<void> load(String path, void Function(Json) assign) async { try { final value = await current.get(path); if (!_disposed && !edgeMode && current.deviceId == deviceId && current.baseUrl == backendUrl) { assign(value); notifyListeners(); } } catch (_) {} }
    await Future.wait([
      load('/api/telemetry/latest', (j) => telemetry = TelemetryPayload.fromJson(j)),
      load('/api/devices/status', (j) => status = DeviceStatusPayload.fromJson(j)),
      load('/api/rules', (j) => rules = AutomationRules.fromJson(j)),
      loadVoiceLogs(),
      load('/api/commands/history', (j) => commands = (j['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()),
      load('/api/benchmarks', (j) => benchmarks = (j['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()),
    ]);
  }
  Future<void> loadVoiceLogs() async {
    if (edgeMode) return;
    final current = api;
    try {
      final j = await current.get('/api/voice/logs');
      if (_disposed || edgeMode || current.deviceId != deviceId || current.baseUrl != backendUrl) return;
      voiceLogs = (j['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      if (voice == null && voiceLogs.isNotEmpty && voiceLogs.first['result'] is Map) {
        voice = VoiceCommandResponse.fromJson(Map<String, dynamic>.from(voiceLogs.first['result'] as Map));
      }
      notifyListeners();
    } catch (_) { /* History remains available when the backend reconnects. */ }
  }
  Future<void> loadCommands() async { try { final j = await api.get('/api/commands/history'); commands = (j['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList(); if (!_disposed) notifyListeners(); } catch (_) {} }
  void setVoice(VoiceCommandResponse v) {
    voice = v;
    if (edgeMode) {
      voiceLogs.insert(0, {
        'transcript': v.transcript,
        'language': v.language,
        'intent': v.intent,
        'source': v.source,
        'response': v.response,
        if (v.hasLanguageConfidence) 'confidence': v.confidence,
        if (v.data['local_audio_path'] != null) 'local_audio_path': v.data['local_audio_path'],
        'timestamp': DateTime.now().toLocal().toString(),
      });
      _saveCachedLocalLogs();
    } else {
      loadVoiceLogs();
    }
    notifyListeners();
  }
  void clearVisibleHistory() {
    voiceLogs = [];
    if (edgeMode) prefs.remove('local_voice_logs_$deviceId');
    notifyListeners();
  }
  @override void dispose() { _disposed = true; _generation++; _retry?.cancel(); _socketSub?.cancel(); _socket?.sink.close(); super.dispose(); }
}
