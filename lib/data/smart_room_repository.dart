import '../models/smart_room_snapshot.dart';

/// Boundary for Firebase, MQTT or REST later. Widgets never call a service
/// directly, so replacing the preview source does not change the UI.
abstract class SmartRoomRepository {
  Future<SmartRoomSnapshot> fetchSnapshot();
  Future<void> setDeviceState(String deviceId, DeviceState state);
}

class PreviewSmartRoomRepository implements SmartRoomRepository {
  @override
  Future<SmartRoomSnapshot> fetchSnapshot() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return SmartRoomSnapshot(
      temperatureCelsius: 27.4,
      humidityPercent: 64,
      lightLevelLux: 328,
      fanState: DeviceState.on,
      lightState: DeviceState.off,
      acState: DeviceState.off,
      pi: const PiHealth(
        isOnline: true,
        hostname: 'pi-smart-room',
        ipAddress: '192.168.1.44',
        cpuPercent: 34,
        ramUsedGb: 2.1,
        ramTotalGb: 7.7,
        cpuTemperatureCelsius: 42.3,
        diskUsedGb: 14.2,
        diskTotalGb: 58.1,
        uptime: '3 days, 7 hours',
      ),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> setDeviceState(String deviceId, DeviceState state) async {
    // Replace with a Firebase callable function, REST request, or MQTT command.
    await Future<void>.delayed(const Duration(milliseconds: 180));
  }
}
