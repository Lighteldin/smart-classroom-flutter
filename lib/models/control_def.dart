// Describes each control on the Controls screen.
// Owner: M3 (Flutter modules)

class ControlDef {
  final String module; // /devices/{module}
  final String command; // /devices/{module}/commands/{command}
  final String label;
  final List<String> options; // values the ESP32 understands
  final String? actionCommand; // optional one-shot button (set to true)
  final String? actionLabel;

  const ControlDef({
    required this.module,
    required this.command,
    required this.label,
    required this.options,
    this.actionCommand,
    this.actionLabel,
  });
}

const List<ControlDef> kControls = [
  ControlDef(
    module: 'smart_lighting',
    command: 'leds',
    label: 'Lights',
    options: ['ON', 'OFF'],
  ),
  ControlDef(
    module: 'climate_control',
    command: 'dcMotorFan',
    label: 'Fan motor',
    options: ['ON', 'OFF'],
  ),
];
