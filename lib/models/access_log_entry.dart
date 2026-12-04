// One RFID scan recorded in memory for the current app session.

class AccessLogEntry {
  final String id;
  final String uid;
  final String userName;
  final bool accessGranted;
  final int timestamp; // Unix seconds

  const AccessLogEntry({
    required this.id,
    required this.uid,
    required this.userName,
    required this.accessGranted,
    required this.timestamp,
  });
}
