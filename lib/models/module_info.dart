
// Fixed info about each of the 5 modules: name, icon, dashboard summary text.
// Owner: M2 (Flutter core)

import 'package:flutter/material.dart';

import '../utils/helpers.dart';
import 'module_data.dart';

class ModuleInfo {
  final String key;
  final String title;
  final IconData icon;
  final String Function(ModuleData) summary;
  final bool Function(ModuleData) isAlarm;

  const ModuleInfo({
    required this.key,
    required this.title,
    required this.icon,
    required this.summary,
    required this.isAlarm,
  });
}

bool _never(ModuleData m) => false;

String _lightingSummary(ModuleData m) {
  final motion = m.sensors['motion'] == true
      ? 'Motion'
      : 'No motion';

  return '$motion · light ${fmtNum(m.sensors['lightLevel'])}';
}

String _climateSummary(ModuleData m) =>
    '${fmtNum(m.sensors['temperature'])} °C · ${fmtNum(m.sensors['humidity'])} %';

String _gasSummary(ModuleData m) {
  final level = 'Gas ${fmtNum(m.sensors['gasLevel'])}';

  return m.sensors['leakDetected'] == true
      ? '$level · LEAK'
      : level;
}

String _accessSummary(ModuleData m) {
  final granted = m.sensors['accessGranted'] == true;
  final name = m.sensors['lastUserName']?.toString();
  final who = (name == null || name.isEmpty || name == 'NONE') ? null : name;
  if (granted) {
    return who == null ? 'Access granted' : 'Access granted · $who';
  }
  return who == null ? 'Access denied' : 'Access denied · $who';
}

String _fireSummary(ModuleData m) =>
    m.sensors['flameDetected'] == true
        ? 'FLAME DETECTED'
        : 'No flame';

final List<ModuleInfo> kModules = [
  ModuleInfo(
    key: 'smart_lighting',
    title: 'Smart lighting',
    icon: Icons.lightbulb_outline,
    summary: _lightingSummary,
    isAlarm: _never,
  ),
  ModuleInfo(
    key: 'climate_control',
    title: 'Climate control',
    icon: Icons.thermostat,
    summary: _climateSummary,
    isAlarm: _never,
  ),
  ModuleInfo(
    key: 'gas_leak_detection',
    title: 'Gas leak',
    icon: Icons.air,
    summary: _gasSummary,
    isAlarm: (m) => m.sensors['leakDetected'] == true,
  ),
  ModuleInfo(
    key: 'entry_access_control',
    title: 'Entry access',
    icon: Icons.meeting_room_outlined,
    summary: _accessSummary,
    isAlarm: _never,
  ),
  ModuleInfo(
    key: 'fire_detection',
    title: 'Fire detection',
    icon: Icons.local_fire_department_outlined,
    summary: _fireSummary,
    isAlarm: (m) => m.sensors['flameDetected'] == true,
  ),
];

/// Finds a module's info by its Firebase key.
ModuleInfo infoFor(String key) =>
    kModules.firstWhere((m) => m.key == key);
