// Past RFID scans from the current app session, newest first.

import 'package:flutter/material.dart';

import '../models/access_log_entry.dart';
import '../services/device_service.dart';
import '../utils/helpers.dart';
import '../widgets/state_views.dart';

class RfidHistoryScreen extends StatelessWidget {
  const RfidHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RFID history')),
      body: ValueListenableBuilder<List<AccessLogEntry>>(
        valueListenable: DeviceService.instance.accessLog,
        builder: (context, entries, _) {
          if (entries.isEmpty) {
            return const EmptyView(
              message: 'No scans yet. Entries appear here when a card is read while the app is open.',
              icon: Icons.history,
            );
          }
          final scheme = Theme.of(context).colorScheme;
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final entry = entries[i];
              final result = entry.accessGranted ? 'Granted' : 'Denied';
              return ListTile(
                leading: Icon(
                  entry.accessGranted ? Icons.lock_open : Icons.lock_outline,
                  color: entry.accessGranted ? scheme.primary : scheme.error,
                ),
                title: Text(entry.userName),
                subtitle: Text('${entry.uid} · $result · ${timeAgo(entry.timestamp)}'),
              );
            },
          );
        },
      ),
    );
  }
}
