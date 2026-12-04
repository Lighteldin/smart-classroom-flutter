// Details of one module: status, last seen and all live sensor readings.
// Owner: M3 (Flutter modules)

import 'package:flutter/material.dart';

import '../models/module_data.dart';
import '../models/module_info.dart';
import '../services/device_service.dart';
import '../utils/helpers.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';

class ModuleDetailScreen extends StatefulWidget {
  final ModuleInfo info;
  const ModuleDetailScreen({super.key, required this.info});

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen> {
  late final Stream<ModuleData> _stream =
      DeviceService.instance.watchModule(widget.info.key);

  String _display(Object? v) {
    if (v is bool) return v ? 'Yes' : 'No';
    if (v is num) return fmtNum(v);
    return v?.toString() ?? '--';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.info.title)),
      body: StreamBuilder<ModuleData>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorView(message: 'Couldn\'t load this module.');
          }
          if (!snap.hasData) return const LoadingView();
          final m = snap.data!;
          if (!m.hasData) {
            return const EmptyView(
              message: 'No readings yet. Check that the module is powered and on WiFi.',
              icon: Icons.sensors_off_outlined,
            );
          }
          return ListView(
            children: [
              ListTile(
                title: const Text('Status'),
                trailing: StatusBadge(online: m.isOnline),
              ),
              ListTile(
                title: const Text('Last seen'),
                trailing: Text(timeAgo(m.lastSeen)),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('Live readings',
                    style: Theme.of(context).textTheme.titleSmall),
              ),
              for (final e in m.sensors.entries)
                ListTile(
                  title: Text(e.key),
                  trailing: Text(_display(e.value),
                      style: Theme.of(context).textTheme.titleMedium),
                ),
            ],
          );
        },
      ),
    );
  }
}
