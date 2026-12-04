// All Realtime Database logic for /devices. No Firebase code in the UI widgets.
// Owner: M2 (Flutter core)
//
// M3: call these methods from your screens. If you need a new one, ask M2.

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/access_log_entry.dart';
import '../models/light_schedule.dart';
import '../models/module_data.dart';
import '../utils/helpers.dart';

class DeviceService {
  DeviceService._();
  static final DeviceService instance = DeviceService._();

  final FirebaseDatabase _db = FirebaseDatabase.instance;

  /// Live data of all modules: {moduleKey: ModuleData}.
  Stream<Map<String, ModuleData>> watchModules() {
    return _db.ref('devices').onValue.map((event) {
      final root = asStringMap(event.snapshot.value);
      return {
        for (final e in root.entries) e.key: ModuleData.fromValue(e.key, e.value),
      };
    });
  }

  /// Live data of a single module.
  Stream<ModuleData> watchModule(String key) {
    return _db
        .ref('devices/$key')
        .onValue
        .map((event) => ModuleData.fromValue(key, event.snapshot.value));
  }

  /// True while the phone is connected to Firebase.
  Stream<bool> watchConnection() {
    return _db.ref('.info/connected').onValue.map((e) => e.snapshot.value == true);
  }

  /// Writes /devices/{module}/commands/{command}. The ESP32 reacts to it.
  Future<void> sendCommand(String module, String command, Object value) async {
    await _db.ref('devices/$module/commands/$command').set(value);
  }

  /// Writes /devices/{module}/settings/{key}. The ESP32 reads thresholds from here.
  Future<void> updateSetting(String module, String key, Object value) async {
    await _db.ref('devices/$module/settings/$key').set(value);
  }

  /// authorizedCards is a map {UID: displayName}, for example "A1B2C3D4": "Instructor".
  Future<void> addAuthorizedCard(String uid, String name) async {
    await _db
        .ref('devices/entry_access_control/settings/authorizedCards/$uid')
        .set(name);
  }

  Future<void> removeAuthorizedCard(String uid) async {
    await _db
        .ref('devices/entry_access_control/settings/authorizedCards/$uid')
        .remove();
  }

  final ValueNotifier<List<AccessLogEntry>> _accessLog =
      ValueNotifier<List<AccessLogEntry>>(const <AccessLogEntry>[]);

  final ValueNotifier<LightSchedule> _lightSchedule =
      ValueNotifier<LightSchedule>(const LightSchedule());
  String? _lastOnTriggerMinute;
  String? _lastOffTriggerMinute;

  /// In-memory RFID scans since the app started, newest first.
  ValueListenable<List<AccessLogEntry>> get accessLog => _accessLog;

  /// In-memory light schedule for the current app session.
  ValueListenable<LightSchedule> get lightSchedule => _lightSchedule;

  void updateLightSchedule(LightSchedule schedule) {
    _lightSchedule.value = schedule;
    _lastOnTriggerMinute = null;
    _lastOffTriggerMinute = null;
    checkLightSchedule();
  }

  /// Checks the local schedule and sends ON/OFF to smart_lighting when matched.
  void checkLightSchedule([DateTime? now]) {
    final s = _lightSchedule.value;
    if (!s.enabled) return;
    final t = now ?? DateTime.now();
    final key = '${t.year}-${t.month}-${t.day} ${t.hour}:${t.minute}';

    if (t.hour == s.onHour && t.minute == s.onMinute && _lastOnTriggerMinute != key) {
      _lastOnTriggerMinute = key;
      sendCommand('smart_lighting', 'leds', 'ON').catchError((_) {});
    }
    if (t.hour == s.offHour && t.minute == s.offMinute && _lastOffTriggerMinute != key) {
      _lastOffTriggerMinute = key;
      sendCommand('smart_lighting', 'leds', 'OFF').catchError((_) {});
    }
  }

  void appendAccessLog({
    required String uid,
    required String userName,
    required bool accessGranted,
  }) {
    final entry = AccessLogEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      uid: uid,
      userName: userName,
      accessGranted: accessGranted,
      timestamp: nowSeconds(),
    );
    _accessLog.value = [entry, ..._accessLog.value].take(50).toList();
  }
}
