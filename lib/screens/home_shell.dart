// Main frame after login: app bar, 4 tabs, alert banner, offline banner.
// Holds the ONE live subscription to the modules and passes data to the tabs.
// Also records a new RFID history row when the last scanned card changes.
// Owner: M2 (Flutter core)

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/alert_item.dart';
import '../models/module_data.dart';
import '../models/module_info.dart';
import '../services/alert_service.dart';
import '../services/auth_service.dart';
import '../services/device_service.dart';
import '../theme_scope.dart';
import '../widgets/alert_banner.dart';
import '../widgets/state_views.dart';
import 'alerts_screen.dart';
import 'controls_screen.dart';
import 'dashboard_screen.dart';
import 'light_schedule_screen.dart';
import 'module_detail_screen.dart';
import 'rfid_history_screen.dart';
import 'rfid_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _titles = ['Dashboard', 'Controls', 'Settings'];

  late final Stream<Map<String, ModuleData>> _modules =
      DeviceService.instance.watchModules();
  late final Stream<List<AlertItem>> _alerts =
      AlertService.instance.watchAlerts();
  late final Stream<bool> _connection = DeviceService.instance.watchConnection();

  int _index = 0;
  Timer? _ticker;
  StreamSubscription<ModuleData>? _accessSub;
  bool _accessReady = false;
  String? _lastScan;

  @override
  void initState() {
    super.initState();
    // Re-check online/offline and local light schedule every 5 s.
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      DeviceService.instance.checkLightSchedule();
      if (mounted) setState(() {});
    });
    DeviceService.instance.checkLightSchedule();
    _accessSub = DeviceService.instance.watchModule('entry_access_control').listen(_onAccess);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _accessSub?.cancel();
    super.dispose();
  }

  String? _realSensor(Object? value) {
    final text = value?.toString() ?? '';
    if (text.isEmpty || text == 'NONE') return null;
    return text;
  }

  void _onAccess(ModuleData module) {
    final uid = _realSensor(module.sensors['lastCardUid']);
    final name = _realSensor(module.sensors['lastUserName']) ?? 'Unknown';
    final granted = module.sensors['accessGranted'] == true;
    final signature = uid == null ? null : '$uid|$name|$granted';
    if (!_accessReady) {
      _accessReady = true;
      _lastScan = signature;
      return;
    }
    if (signature == null) {
      _lastScan = null;
      return;
    }
    if (signature == _lastScan) return;
    _lastScan = signature;
    DeviceService.instance.appendAccessLog(
      uid: uid!,
      userName: name,
      accessGranted: granted,
    );
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AlertItem>>(
      stream: _alerts,
      builder: (context, alertSnap) {
        final active = (alertSnap.data ?? const <AlertItem>[])
            .where((a) => a.active)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index]),
            actions: [
              const ThemeModeButton(),
              IconButton(
                tooltip: 'Alerts',
                onPressed: () => _push(const AlertsScreen()),
                icon: Badge(
                  isLabelVisible: active.isNotEmpty,
                  label: Text('${active.length}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              IconButton(
                tooltip: 'Log out',
                onPressed: () => AuthService.instance.signOut(),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: Column(
            children: [
              StreamBuilder<bool>(
                stream: _connection,
                initialData: true,
                builder: (context, snap) {
                  if (snap.data == false) return const _OfflineBanner();
                  return const SizedBox.shrink();
                },
              ),
              if (active.isNotEmpty)
                AlertBanner(alerts: active, onTap: () => _push(const AlertsScreen())),
              Expanded(child: _buildBody()),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.toggle_on_outlined), label: 'Controls'),
              NavigationDestination(
                  icon: Icon(Icons.settings_outlined), label: 'Settings'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    return StreamBuilder<Map<String, ModuleData>>(
      stream: _modules,
      builder: (context, snap) {
        if (snap.hasError) {
          return const ErrorView(
            message: 'Couldn\'t load the devices. Check your connection and try again.',
          );
        }
        if (!snap.hasData) return const LoadingView();
        final modules = snap.data!;
        if (modules.isEmpty) {
          return const EmptyView(
            message: 'No devices found yet. Turn on a module and wait a few seconds.',
            icon: Icons.sensors_off_outlined,
          );
        }
        switch (_index) {
          case 0:
            return DashboardScreen(
              modules: modules,
              onOpen: (ModuleInfo info) => _push(ModuleDetailScreen(info: info)),
            );
          case 1:
            return ControlsScreen(modules: modules);
          default:
            return SettingsScreen(
              modules: modules,
              onOpenRfid: () => _push(const RfidScreen()),
              onOpenRfidHistory: () => _push(const RfidHistoryScreen()),
              onOpenLightSchedule: () => _push(const LightScheduleScreen()),
            );
        }
      },
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, size: 18),
          SizedBox(width: 8),
          Expanded(child: Text('No internet connection. Showing the last known data.')),
        ],
      ),
    );
  }
}
