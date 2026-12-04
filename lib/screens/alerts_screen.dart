// Alert history. Tap the check icon to dismiss an active alert.
// Owner: M2 (Flutter core)

import 'package:flutter/material.dart';

import '../models/alert_item.dart';
import '../services/alert_service.dart';
import '../utils/feedback.dart';
import '../utils/helpers.dart';
import '../widgets/state_views.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late final Stream<List<AlertItem>> _stream = AlertService.instance.watchAlerts();

  IconData _iconFor(String type) {
    switch (type) {
      case 'gas':
        return Icons.air;
      case 'fire':
        return Icons.local_fire_department;
      case 'temperature':
        return Icons.thermostat;
      case 'rfid':
        return Icons.lock_outline;
      default:
        return Icons.warning_amber_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: StreamBuilder<List<AlertItem>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorView(message: 'Couldn\'t load alerts. Try again later.');
          }
          if (!snap.hasData) return const LoadingView();
          final alerts = snap.data!;
          if (alerts.isEmpty) {
            return const EmptyView(
              message: 'No alerts. Everything looks fine.',
              icon: Icons.check_circle_outline,
            );
          }
          final scheme = Theme.of(context).colorScheme;
          return ListView.separated(
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final a = alerts[i];
              return ListTile(
                leading: Icon(_iconFor(a.type),
                    color: a.active ? scheme.error : scheme.outline),
                title: Text(a.message),
                subtitle: Text('${a.module} · ${timeAgo(a.timestamp)}'),
                trailing: a.active
                    ? IconButton(
                        tooltip: 'Dismiss',
                        icon: const Icon(Icons.check),
                        onPressed: () => runWithFeedback(
                          context,
                          () => AlertService.instance.dismiss(a.id),
                          success: 'Alert dismissed',
                        ),
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
