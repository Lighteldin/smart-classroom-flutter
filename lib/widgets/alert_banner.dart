// Red banner shown on top of every tab while there are active alerts.
// Owner: M2 (Flutter core)

import 'package:flutter/material.dart';

import '../models/alert_item.dart';

class AlertBanner extends StatelessWidget {
  final List<AlertItem> alerts; // active alerts only, newest first
  final VoidCallback onTap;

  const AlertBanner({super.key, required this.alerts, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = alerts.length == 1 ? '1 active alert' : '${alerts.length} active alerts';
    return Material(
      color: scheme.errorContainer,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$count: ${alerts.first.message}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onErrorContainer),
            ],
          ),
        ),
      ),
    );
  }
}
