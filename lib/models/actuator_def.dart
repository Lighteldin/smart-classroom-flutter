// Actuators whose command the status page shows. activeValue means "on".

class ActuatorDef {
  final String module;
  final String command;
  final String label;
  final String activeValue;

  const ActuatorDef({
    required this.module,
    required this.command,
    required this.label,
    required this.activeValue,
  });
}

const List<ActuatorDef> kActuators = [
  ActuatorDef(
    module: 'smart_lighting',
    command: 'leds',
    label: 'Lights',
    activeValue: 'ON',
  ),
  ActuatorDef(
    module: 'climate_control',
    command: 'dcMotorFan',
    label: 'Fan',
    activeValue: 'ON',
  ),
  ActuatorDef(
    module: 'gas_leak_detection',
    command: 'buzzer',
    label: 'Buzzer',
    activeValue: 'ON',
  ),
  ActuatorDef(
    module: 'entry_access_control',
    command: 'doorServo',
    label: 'Door',
    activeValue: 'OPEN',
  ),
  ActuatorDef(
    module: 'fire_detection',
    command: 'emergencyServo',
    label: 'Fire servo',
    activeValue: 'OPEN',
  ),
];
