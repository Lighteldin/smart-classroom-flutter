// One alert from /alerts/{id}.
// Owner: M2 (Flutter core)

import '../utils/helpers.dart';

/// Icon key when the alert node has no type field.
String typeForModule(String module) {
  switch (module) {
    case 'gas_leak_detection':
      return 'gas';
    case 'fire_detection':
      return 'fire';
    case 'climate_control':
      return 'temperature';
    case 'entry_access_control':
      return 'rfid';
    default:
      return module;
  }
}

class AlertItem {
  final String id;
  final String module;
  final String type; // gas, fire, temperature, rfid, or the module key
  final String message;
  final int timestamp; // Unix seconds
  final bool active;

  const AlertItem({
    required this.id,
    required this.module,
    required this.type,
    required this.message,
    required this.timestamp,
    required this.active,
  });

  factory AlertItem.fromMap(String id, Map<String, dynamic> map) {
    final module = map['module']?.toString() ?? '';
    final rawType = map['type']?.toString() ?? '';
    return AlertItem(
      id: id,
      module: module,
      type: rawType.isEmpty ? typeForModule(module) : rawType,
      message: map['message']?.toString() ?? 'Alert',
      timestamp: toUnixSeconds(map['timestamp']) ?? 0,
      active: map['active'] != false, // missing means active
    );
  }
}
