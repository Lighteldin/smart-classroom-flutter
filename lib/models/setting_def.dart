
enum SettingType { number, toggle }

class SettingDef {
  final String module;
  final String key;
  final String label;
  final String unit;
  final SettingType type;

  const SettingDef({
    required this.module,
    required this.key,
    required this.label,
    this.unit = '',
    this.type = SettingType.number,
  });
}

const List<SettingDef> kSettings = [
  // Smart Lighting
  SettingDef(
    module: 'smart_lighting',
    key: 'lightThreshold',
    label: 'Light threshold',
  ),
  SettingDef(
    module: 'smart_lighting',
    key: 'autoMode',
    label: 'Automatic lighting',
    type: SettingType.toggle,
  ),

  // Climate Control
  SettingDef(
    module: 'climate_control',
    key: 'tempThreshold',
    label: 'Fan on above',
    unit: '°C',
  ),
  SettingDef(
    module: 'climate_control',
    key: 'autoMode',
    label: 'Automatic climate control',
    type: SettingType.toggle,
  ),

  // Gas Leak Detection
  SettingDef(
    module: 'gas_leak_detection',
    key: 'gasThreshold',
    label: 'Gas alarm threshold',
  ),

  // Entry Access Control
  SettingDef(
    module: 'entry_access_control',
    key: 'autoRelockSeconds',
    label: 'Door relocks after',
    unit: 's',
  ),

  // Fire Detection
  SettingDef(
    module: 'fire_detection',
    key: 'flameThreshold',
    label: 'Flame threshold',
  ),
];
