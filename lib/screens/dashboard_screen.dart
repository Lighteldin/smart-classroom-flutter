// Dashboard tab: one live card per module.
// Owner: M2 (Flutter core)

import 'package:flutter/material.dart';

import '../models/module_data.dart';
import '../models/module_info.dart';
import '../widgets/module_card.dart';

class DashboardScreen extends StatelessWidget {
  final Map<String, ModuleData> modules;
  final void Function(ModuleInfo info) onOpen;

  const DashboardScreen({super.key, required this.modules, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: kModules.length,
      itemBuilder: (context, i) {
        final info = kModules[i];
        return ModuleCard(
          info: info,
          data: modules[info.key],
          onTap: () => onOpen(info),
        );
      },
    );
  }
}
