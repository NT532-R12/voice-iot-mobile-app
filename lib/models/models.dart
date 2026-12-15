typedef Json = Map<String, dynamic>;

double number(dynamic value, [double fallback = 0]) => (value is num) ? value.toDouble() : fallback;

class TelemetryPayload {
  TelemetryPayload({required this.deviceId, required this.temperature, required this.humidity, this.lightLux, required this.timestamp});
  final String deviceId, timestamp;
  final double temperature, humidity;
  final double? lightLux;
  factory TelemetryPayload.fromJson(Json j) => TelemetryPayload(deviceId: j['device_id'] as String, temperature: number(j['temperature']), humidity: number(j['humidity']), lightLux: j['light_lux'] == null ? null : number(j['light_lux']), timestamp: j['timestamp'] as String);
  Json toJson() => {'device_id': deviceId, 'temperature': temperature, 'humidity': humidity, 'light_lux': lightLux, 'timestamp': timestamp};
}

class DeviceStatusPayload {
  DeviceStatusPayload({required this.deviceId, required this.fan, required this.led, required this.autoMode, required this.inferenceMode, required this.online, required this.source, required this.timestamp});
  final String deviceId, inferenceMode, source, timestamp;
  final bool fan, led, autoMode, online;
  factory DeviceStatusPayload.fromJson(Json j) => DeviceStatusPayload(deviceId: j['device_id'] as String, fan: j['fan'] == true, led: j['led'] == true, autoMode: j['auto_mode'] == true, inferenceMode: j['inference_mode'] as String? ?? 'edge', online: j['online'] == true, source: j['source'] as String? ?? 'system', timestamp: j['timestamp'] as String? ?? '');
  Json toJson() => {'device_id': deviceId, 'fan': fan, 'led': led, 'auto_mode': autoMode, 'inference_mode': inferenceMode, 'online': online, 'source': source, 'timestamp': timestamp};
}

class AutomationRules {
  AutomationRules({required this.deviceId, required this.enabled, required this.tempHigh, required this.tempLow, required this.lightLow, required this.lightHigh, required this.updatedAt});
  final String deviceId, updatedAt;
  final bool enabled;
  final double tempHigh, tempLow, lightLow, lightHigh;
  factory AutomationRules.fromJson(Json j) => AutomationRules(deviceId: j['device_id'] as String, enabled: j['enabled'] == true, tempHigh: number(j['temp_high_c']), tempLow: number(j['temp_low_c']), lightLow: number(j['light_low_lux']), lightHigh: number(j['light_high_lux']), updatedAt: j['updated_at'] as String? ?? '');
  Json toJson() => {'device_id': deviceId, 'enabled': enabled, 'temp_high_c': tempHigh, 'temp_low_c': tempLow, 'light_low_lux': lightLow, 'light_high_lux': lightHigh, 'updated_at': updatedAt};
}

class VoiceCommandResponse {
  VoiceCommandResponse(this.data);
  final Json data;
  factory VoiceCommandResponse.fromJson(Json j) => VoiceCommandResponse(Map<String, dynamic>.from(j));
  factory VoiceCommandResponse.fromEdgeJson(Json j) => VoiceCommandResponse({
    'transcript': j['transcript'],
    'detected_language': j['language'],
    'language_source': j['language_source'],
    if (j['language_confidence'] is num) 'language_confidence': j['language_confidence'],
    'parsed_intent': {'intent': j['intent'], 'valid': j['valid'], 'confidence': j['confidence']},
    'response_text': j['reply'],
    'executed': j['executed'],
    'inference_latency_ms': j['inference_latency_ms'],
    'e2e_latency_ms': j['e2e_latency_ms'],
    'mode': j['mode'],
  });
  Json toJson() => Map<String, dynamic>.from(data);
  String get transcript => data['transcript'] as String? ?? '';
  String get language => data['detected_language'] as String? ?? 'unknown';
  String get source => data['language_source'] as String? ?? '';
  double get confidence => number(data['language_confidence']);
  bool get hasLanguageConfidence => data['language_confidence'] is num;
  String get intent => (data['parsed_intent'] as Map?)?['intent']?.toString() ?? 'unknown';
  String get response => data['response_text'] as String? ?? '';
}

class BenchmarkRecord {
  BenchmarkRecord(this.data);
  final Json data;
  factory BenchmarkRecord.fromJson(Json j) => BenchmarkRecord(Map<String, dynamic>.from(j));
  Json toJson() => Map<String, dynamic>.from(data);
}
