// Local-only light schedule kept in memory while the app is open.

class LightSchedule {
  final bool enabled;
  final int onHour;
  final int onMinute;
  final int offHour;
  final int offMinute;

  const LightSchedule({
    this.enabled = false,
    this.onHour = 18,
    this.onMinute = 0,
    this.offHour = 7,
    this.offMinute = 0,
  });

  String get onLabel => _fmt(onHour, onMinute);
  String get offLabel => _fmt(offHour, offMinute);

  LightSchedule copyWith({
    bool? enabled,
    int? onHour,
    int? onMinute,
    int? offHour,
    int? offMinute,
  }) {
    return LightSchedule(
      enabled: enabled ?? this.enabled,
      onHour: onHour ?? this.onHour,
      onMinute: onMinute ?? this.onMinute,
      offHour: offHour ?? this.offHour,
      offMinute: offMinute ?? this.offMinute,
    );
  }

  static String _fmt(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
