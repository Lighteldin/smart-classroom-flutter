// All Realtime Database logic for /alerts.
// Owner: M2 (Flutter core)

import 'package:firebase_database/firebase_database.dart';

import '../models/alert_item.dart';
import '../utils/helpers.dart';

class AlertService {
  AlertService._();
  static final AlertService instance = AlertService._();

  final FirebaseDatabase _db = FirebaseDatabase.instance;

  /// The 50 newest alerts, newest first.
  Stream<List<AlertItem>> watchAlerts() {
    return _db.ref('alerts').onValue.map((event) {
      final root = asStringMap(event.snapshot.value);
      final list = <AlertItem>[];
      for (final e in root.entries) {
        final map = asStringMap(e.value);
        if (map.isNotEmpty) list.add(AlertItem.fromMap(e.key, map));
      }
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return list.take(50).toList();
    });
  }

  /// Marks an alert as handled (active = false).
  Future<void> dismiss(String id) async {
    await _db.ref('alerts/$id/active').set(false);
  }
}
