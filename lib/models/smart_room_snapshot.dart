enum DeviceState { on, off }

class SmartRoomSnapshot {
  const SmartRoomSnapshot({
    required this.temperatureCelsius,
    required this.humidityPercent,
    required this.lightLevelLux,
    required this.fanState,
    required this.lightState,
    required this.acState,
    required this.pi,
    required this.updatedAt,
  });

  final double temperatureCelsius;
  final int humidityPercent;
  final int lightLevelLux;
  final DeviceState fanState;
  final DeviceState lightState;
  final DeviceState acState;
  final PiHealth pi;
  final DateTime updatedAt;

  SmartRoomSnapshot copyWith({
    DeviceState? fanState,
    DeviceState? lightState,
    DeviceState? acState,
    DateTime? updatedAt,
  }) {
    return SmartRoomSnapshot(
      temperatureCelsius: temperatureCelsius,
      humidityPercent: humidityPercent,
      lightLevelLux: lightLevelLux,
      fanState: fanState ?? this.fanState,
      lightState: lightState ?? this.lightState,
      acState: acState ?? this.acState,
      pi: pi,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PiHealth {
  const PiHealth({
    required this.isOnline,
    required this.hostname,
    required this.ipAddress,
    required this.cpuPercent,
    required this.ramUsedGb,
    required this.ramTotalGb,
    required this.cpuTemperatureCelsius,
    required this.diskUsedGb,
    required this.diskTotalGb,
    required this.uptime,
  });

  final bool isOnline;
  final String hostname;
  final String ipAddress;
  final int cpuPercent;
  final double ramUsedGb;
  final double ramTotalGb;
  final double cpuTemperatureCelsius;
  final double diskUsedGb;
  final double diskTotalGb;
  final String uptime;

  int get ramPercent => (ramUsedGb / ramTotalGb * 100).round();
  int get diskPercent => (diskUsedGb / diskTotalGb * 100).round();
}

enum PiConnectionStatus { online, offline, pairing }

class PiDevice {
  const PiDevice({
    required this.id,
    required this.name,
    required this.roomName,
    required this.status,
    this.health,
  });

  final String id;
  final String name;
  final String roomName;
  final PiConnectionStatus status;
  final PiHealth? health;

  PiDevice copyWith({PiConnectionStatus? status, PiHealth? health}) {
    return PiDevice(
      id: id,
      name: name,
      roomName: roomName,
      status: status ?? this.status,
      health: health ?? this.health,
    );
  }
}
