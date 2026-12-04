// Data of one hardware module (lighting, climate, ...) read from Firebase.
// Owner: M2 (Flutter core)

import '../utils/helpers.dart';

/// Seconds without a new lastSeen before a module counts as offline.
const int kOfflineAfterSeconds = 30;

class ModuleData {
  final String key;
  final Map<String, dynamic> sensors;
  final Map<String, dynamic> commands;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> status;

  const ModuleData({
    required this.key,
    required this.sensors,
    required this.commands,
    required this.settings,
    required this.status,
  });

  /// Builds a module from the raw value of /devices/{key}.
  factory ModuleData.fromValue(String key, Object? value) {
    final map = asStringMap(value);
    return ModuleData(
      key: key,
      sensors: asStringMap(map['sensors']),
      commands: asStringMap(map['commands']),
      settings: asStringMap(map['settings']),
      status: asStringMap(map['status']),
    );
  }

  /// Unix seconds from status/lastSeen. The database stores epoch milliseconds.
  int? get lastSeen => toUnixSeconds(status['lastSeen']);

  /// Online if lastSeen is recent. The ESP32 writes it, the app only reads it.
  bool get isOnline {
    final ts = lastSeen;
    if (ts == null) return false;
    return nowSeconds() - ts <= kOfflineAfterSeconds;
  }

  bool get hasData => sensors.isNotEmpty;
}
