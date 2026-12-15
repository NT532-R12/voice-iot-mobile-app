import 'package:flutter_test/flutter_test.dart';
import 'package:voice_iot_mobile_app/models/models.dart';

void main() {
  test('telemetry preserves nullable light and numeric values', () {
    final json = {'device_id': 'room-01', 'temperature': 28.5, 'humidity': 70.0, 'light_lux': null, 'timestamp': '2026-01-01T00:00:00Z'};
    final result = TelemetryPayload.fromJson(json);
    expect(result.lightLux, isNull); expect(result.toJson(), json);
  });
  test('device status maps auto_mode and booleans', () {
    final json = {'device_id': 'room-01', 'fan': true, 'led': false, 'auto_mode': true, 'inference_mode': 'edge', 'online': true, 'source': 'edge', 'timestamp': 'now'};
    expect(DeviceStatusPayload.fromJson(json).toJson(), json);
  });
  test('rules preserve backend field names', () {
    final json = {'device_id': 'room-01', 'enabled': true, 'temp_high_c': 30.0, 'temp_low_c': 27.0, 'light_low_lux': 150.0, 'light_high_lux': 250.0, 'updated_at': 'now'};
    expect(AutomationRules.fromJson(json).toJson(), json);
  });
  test('voice response keeps parsed intent and metadata', () {
    final json = {'device_id': 'room-01', 'transcript': 'bật quạt', 'detected_language': 'vi', 'language_source': 'cnn+whisper', 'language_confidence': 0.9, 'parsed_intent': {'intent': 'turn_on_fan', 'valid': true}, 'executed': true, 'command_id': '123', 'response_text': 'OK', 'inference_latency_ms': 25.0, 'cpu_percent': 1.0, 'memory_mb': 2.0, 'timestamp': 'now'};
    final result = VoiceCommandResponse.fromJson(json);
    expect(result.intent, 'turn_on_fan'); expect(result.toJson(), json);
  });
  test('benchmark record preserves backend fields', () {
    final json = {'device_id': 'room-01', 'inference_mode': 'edge', 'language': 'en', 'transcript': 'fan on', 'intent': 'turn_on_fan', 'success': true, 'inference_latency_ms': 10.0, 'e2e_latency_ms': 20.0, 'cpu_percent': 3.0, 'memory_mb': 4.0, 'network_bytes': 42, 'notes': '', 'timestamp': 'now'};
    expect(BenchmarkRecord.fromJson(json).toJson(), json);
  });
}
