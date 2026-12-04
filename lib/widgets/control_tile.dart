// One control card on the Controls screen (segmented buttons + optional action).
// Owner: M3 (Flutter modules)

import 'package:flutter/material.dart';

import '../models/control_def.dart';
import '../models/module_data.dart';
import '../models/module_info.dart';
import 'status_badge.dart';

class ControlTile extends StatelessWidget {
  final ControlDef control;
  final ModuleData? module;
  final Future<void> Function(String command, Object value) onSend;

  const ControlTile({
    super.key,
    required this.control,
    required this.module,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final info = infoFor(control.module);
    final current = module?.commands[control.command]?.toString().toUpperCase();
    final Set<String> selected =
        (current != null && control.options.contains(current)) ? {current} : <String>{};
    final actionCommand = control.actionCommand;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(info.icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(control.label,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                StatusBadge(online: module?.isOnline ?? false),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                emptySelectionAllowed: true,
                segments: [
                  for (final o in control.options)
                    ButtonSegment<String>(value: o, label: Text(o)),
                ],
                selected: selected,
                onSelectionChanged: (s) {
                  if (s.isNotEmpty) onSend(control.command, s.first);
                },
              ),
            ),
            if (actionCommand != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => onSend(actionCommand, true),
                child: Text(control.actionLabel ?? actionCommand),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
