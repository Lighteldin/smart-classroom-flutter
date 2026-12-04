// One row on the dashboard.
// Owner: M2 (Flutter core) - M3 may extend the summary text per module.

import 'package:flutter/material.dart';

import '../models/module_data.dart';
import '../models/module_info.dart';
import '../utils/helpers.dart';
import 'status_badge.dart';

class ModuleCard extends StatelessWidget {
  final ModuleInfo info;
  final ModuleData? data; // null if the module has no node in Firebase yet
  final VoidCallback onTap;

  const ModuleCard({
    super.key,
    required this.info,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final d = data;
    final online = d?.isOnline ?? false;
    final alarm = d != null && info.isAlarm(d);
    final subtitle = (d == null || !d.hasData)
        ? 'No data yet'
        : '${info.summary(d)}\nLast seen ${timeAgo(d.lastSeen)}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: alarm ? Theme.of(context).colorScheme.errorContainer : null,
      child: ListTile(
        leading: Icon(info.icon),
        title: Text(info.title),
        subtitle: Text(subtitle),
        isThreeLine: d != null && d.hasData,
        trailing: StatusBadge(online: online),
        onTap: onTap,
      ),
    );
  }
}
