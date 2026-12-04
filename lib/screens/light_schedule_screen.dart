// Local on/off times for the lights. Stored only in app memory (not Firebase),
// and triggers normal ON/OFF commands while the app is open.

import 'package:flutter/material.dart';

import '../models/light_schedule.dart';
import '../services/device_service.dart';

class LightScheduleScreen extends StatelessWidget {
  const LightScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Light schedule')),
      body: ValueListenableBuilder<LightSchedule>(
        valueListenable: DeviceService.instance.lightSchedule,
        builder: (context, schedule, _) {
          return ListView(
            children: [
              SwitchListTile(
                title: const Text('Use schedule'),
                subtitle: const Text(
                  'Runs locally while the app is open (not saved to Firebase)',
                ),
                value: schedule.enabled,
                onChanged: (v) => DeviceService.instance
                    .updateLightSchedule(schedule.copyWith(enabled: v)),
              ),
              ListTile(
                title: const Text('Lights on'),
                trailing: Text(schedule.onLabel,
                    style: Theme.of(context).textTheme.titleMedium),
                onTap: () => _pickTime(context, schedule, on: true),
              ),
              ListTile(
                title: const Text('Lights off'),
                trailing: Text(schedule.offLabel,
                    style: Theme.of(context).textTheme.titleMedium),
                onTap: () => _pickTime(context, schedule, on: false),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    LightSchedule schedule, {
    required bool on,
  }) async {
    final initial = on
        ? TimeOfDay(hour: schedule.onHour, minute: schedule.onMinute)
        : TimeOfDay(hour: schedule.offHour, minute: schedule.offMinute);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !context.mounted) return;
    DeviceService.instance.updateLightSchedule(
      on
          ? schedule.copyWith(onHour: picked.hour, onMinute: picked.minute)
          : schedule.copyWith(offHour: picked.hour, offMinute: picked.minute),
    );
  }
}
