// Settings tab: change the thresholds the ESP32 modules read from Firebase.
// Owner: M3 (Flutter modules)

import 'package:flutter/material.dart';

import '../models/module_data.dart';
import '../models/module_info.dart';
import '../models/setting_def.dart';
import '../services/device_service.dart';
import '../utils/feedback.dart';
import '../utils/helpers.dart';
import '../widgets/number_edit_dialog.dart';

class SettingsScreen extends StatelessWidget {
  final Map<String, ModuleData> modules;
  final VoidCallback onOpenRfid;
  final VoidCallback onOpenRfidHistory;
  final VoidCallback onOpenLightSchedule;

  const SettingsScreen({
    super.key,
    required this.modules,
    required this.onOpenRfid,
    required this.onOpenRfidHistory,
    required this.onOpenLightSchedule,
  });

  Future<void> _editNumber(BuildContext context, SettingDef def, Object? current) async {
    final result = await showDialog<num>(
      context: context,
      builder: (_) => NumberEditDialog(
        title: def.label,
        unit: def.unit,
        initial: current is num ? fmtNum(current) : '',
      ),
    );
    if (result == null || !context.mounted) return;
    await runWithFeedback(
      context,
      () => DeviceService.instance.updateSetting(def.module, def.key, result),
      success: 'Setting saved',
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    for (final info in kModules) {
      final defs = kSettings.where((s) => s.module == info.key).toList();
      if (defs.isEmpty) continue;

      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(info.title, style: Theme.of(context).textTheme.titleSmall),
      ));

      final settings = modules[info.key]?.settings ?? const <String, dynamic>{};
      for (final def in defs) {
        final current = settings[def.key];
        if (def.type == SettingType.toggle) {
          children.add(SwitchListTile(
            title: Text(def.label),
            value: current == true,
            onChanged: (v) => runWithFeedback(
              context,
              () => DeviceService.instance.updateSetting(def.module, def.key, v),
              success: 'Setting saved',
            ),
          ));
        } else {
          final unit = def.unit.isEmpty ? '' : ' ${def.unit}';
          children.add(ListTile(
            title: Text(def.label),
            trailing: Text('${fmtNum(current)}$unit',
                style: Theme.of(context).textTheme.titleMedium),
            onTap: () => _editNumber(context, def, current),
          ));
        }
      }
    }

    children.add(const Divider());
    children.add(ListTile(
      leading: const Icon(Icons.credit_card),
      title: const Text('Allowed RFID cards'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onOpenRfid,
    ));
    children.add(ListTile(
      leading: const Icon(Icons.history),
      title: const Text('RFID history'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onOpenRfidHistory,
    ));
    children.add(ListTile(
      leading: const Icon(Icons.schedule),
      title: const Text('Light schedule'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onOpenLightSchedule,
    ));

    return ListView(children: children);
  }
}
