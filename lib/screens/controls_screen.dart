// Controls tab: send commands to the actuators.
// Owner: M3 (Flutter modules)

import 'package:flutter/material.dart';

import '../models/control_def.dart';
import '../models/module_data.dart';
import '../services/device_service.dart';
import '../utils/feedback.dart';
import '../widgets/control_tile.dart';

class ControlsScreen extends StatelessWidget {
  final Map<String, ModuleData> modules;

  const ControlsScreen({super.key, required this.modules});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: kControls.length,
      itemBuilder: (context, i) {
        final control = kControls[i];
        return ControlTile(
          control: control,
          module: modules[control.module],
          onSend: (command, value) => runWithFeedback(
            context,
            () => DeviceService.instance.sendCommand(control.module, command, value),
            success: 'Command sent',
          ),
        );
      },
    );
  }
}
