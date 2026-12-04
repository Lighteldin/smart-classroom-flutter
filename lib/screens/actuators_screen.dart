// Live on/off state of every actuator, read from each module's commands.

import 'package:flutter/material.dart';

import '../models/actuator_def.dart';
import '../models/module_data.dart';
import '../models/module_info.dart';

class ActuatorsScreen extends StatelessWidget {
  final Map<String, ModuleData> modules;

  const ActuatorsScreen({super.key, required this.modules});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: kActuators.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final def = kActuators[i];
        final raw = modules[def.module]?.commands[def.command]?.toString();
        final value = (raw == null || raw.isEmpty) ? null : raw.toUpperCase();
        final active = value == def.activeValue;
        final scheme = Theme.of(context).colorScheme;
        return ListTile(
          leading: Icon(infoFor(def.module).icon),
          title: Text(def.label),
          subtitle: Text(infoFor(def.module).title),
          trailing: Text(
            value ?? '--',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: active ? scheme.primary : scheme.outline,
                  fontWeight: FontWeight.w600,
                ),
          ),
        );
      },
    );
  }
}
