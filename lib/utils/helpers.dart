// Small helper functions shared across the app.

/// Safely turns a Firebase value into a Map (empty map if it is not one).
Map<String, dynamic> asStringMap(Object? value) {
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), v));
  }
  return <String, dynamic>{};
}

/// Formats a number for display. Returns "--" for null or invalid values.
String fmtNum(Object? value, {int decimals = 1}) {
  if (value is! num) return '--';
  if (value.isNaN || value.isInfinite) return '--';
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(decimals);
}

/// Current time in Unix seconds.
int nowSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

/// Firebase stores lastSeen and alert timestamps as epoch milliseconds.
/// Values already in seconds (10 digits) are left as-is.
int? toUnixSeconds(Object? value) {
  if (value is! num) return null;
  final n = value.toInt();
  if (n <= 0) return null;
  if (n >= 100000000000) return n ~/ 1000;
  return n;
}

/// "5 s ago", "3 min ago", ... from a Unix-seconds timestamp.
String timeAgo(int? timestamp) {
  if (timestamp == null || timestamp == 0) return 'never';
  var diff = nowSeconds() - timestamp;
  if (diff < 0) diff = 0;
  if (diff < 60) return '$diff s ago';
  if (diff < 3600) return '${diff ~/ 60} min ago';
  if (diff < 86400) return '${diff ~/ 3600} h ago';
  return '${diff ~/ 86400} d ago';
}

/// Cleans an RFID UID: uppercase hex, no spaces/colons/dashes.
/// Returns null if the result is not a valid 4 to 10 byte UID.
String? normalizeUid(String input) {
  final cleaned = input.toUpperCase().replaceAll(RegExp(r'[\s:\-]'), '');
  if (!RegExp(r'^[0-9A-F]{8,20}$').hasMatch(cleaned)) return null;
  return cleaned;
}
