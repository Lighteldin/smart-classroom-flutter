// Manage which RFID cards may open the door (authorizedCards).
// Stored as a map {UID: displayName}, for example "A1B2C3D4": "Instructor".
// Owner: M3 (Flutter modules)

import 'package:flutter/material.dart';

import '../models/module_data.dart';
import '../services/device_service.dart';
import '../utils/feedback.dart';
import '../utils/helpers.dart';
import '../widgets/state_views.dart';
import 'rfid_history_screen.dart';

class RfidScreen extends StatefulWidget {
  const RfidScreen({super.key});

  @override
  State<RfidScreen> createState() => _RfidScreenState();
}

class _CardEntry {
  final String uid;
  final String name;
  const _CardEntry(this.uid, this.name);
}

class _RfidScreenState extends State<RfidScreen> {
  late final Stream<ModuleData> _stream =
      DeviceService.instance.watchModule('entry_access_control');

  List<_CardEntry> _readCards(ModuleData m) {
    final raw = m.settings['authorizedCards'];
    final cards = <_CardEntry>[];
    if (raw is Map) {
      for (final e in raw.entries) {
        final uid = e.key.toString();
        final name = e.value?.toString() ?? '';
        if (uid.isEmpty || name.isEmpty) continue;
        cards.add(_CardEntry(uid, name));
      }
    }
    cards.sort((a, b) => a.uid.compareTo(b.uid));
    return cards;
  }

  String? _realSensor(Object? value) {
    final text = value?.toString() ?? '';
    if (text.isEmpty || text == 'NONE') return null;
    return text;
  }

  Future<void> _addCard(String uid, String name) {
    return runWithFeedback(
      context,
      () => DeviceService.instance.addAuthorizedCard(uid, name),
      success: 'Card added',
    );
  }

  Future<void> _askAndAdd({String? initialUid, String? initialName}) async {
    final uidController = TextEditingController(text: initialUid ?? '');
    final nameController = TextEditingController(text: initialName ?? '');
    String? error;
    final result = await showDialog<_CardEntry>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add card'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: uidController,
                autofocus: initialUid == null,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Card UID',
                  hintText: 'A1B2C3D4',
                  errorText: error,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Instructor',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final clean = normalizeUid(uidController.text);
                final name = nameController.text.trim();
                if (clean == null) {
                  setDialogState(() => error = 'Enter 8 to 20 hex characters');
                  return;
                }
                if (name.isEmpty) {
                  setDialogState(() => error = 'Enter a name for this card');
                  return;
                }
                Navigator.of(dialogContext).pop(_CardEntry(clean, name));
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    uidController.dispose();
    nameController.dispose();
    if (result != null && mounted) await _addCard(result.uid, result.name);
  }

  Future<void> _confirmRemove(String uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove card?'),
        content: Text('$uid will no longer open the door.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runWithFeedback(
        context,
        () => DeviceService.instance.removeAuthorizedCard(uid),
        success: 'Card removed',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Allowed RFID cards'),
        actions: [
          IconButton(
            tooltip: 'RFID history',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RfidHistoryScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _askAndAdd(),
        icon: const Icon(Icons.add),
        label: const Text('Add card'),
      ),
      body: StreamBuilder<ModuleData>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorView(message: 'Couldn\'t load the card list.');
          }
          if (!snap.hasData) return const LoadingView();
          final m = snap.data!;
          final cards = _readCards(m);
          final lastUid = _realSensor(m.sensors['lastCardUid']);
          final lastName = _realSensor(m.sensors['lastUserName']);
          final canAddLast =
              lastUid != null && !cards.any((c) => c.uid == lastUid);
          final lastLabel = lastUid == null
              ? 'None yet'
              : (lastName == null ? lastUid : '$lastName · $lastUid');

          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              ListTile(
                title: const Text('Last scanned card'),
                subtitle: Text(lastLabel),
                trailing: canAddLast
                    ? FilledButton.tonal(
                        onPressed: () => _askAndAdd(
                          initialUid: lastUid,
                          initialName: lastName,
                        ),
                        child: const Text('Add'),
                      )
                    : null,
              ),
              const Divider(),
              if (cards.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: EmptyView(
                    message: 'No cards yet. Scan a card, then tap Add.',
                    icon: Icons.credit_card_off_outlined,
                  ),
                )
              else
                for (final card in cards)
                  ListTile(
                    leading: const Icon(Icons.credit_card),
                    title: Text(card.name),
                    subtitle: Text(card.uid),
                    trailing: IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmRemove(card.uid),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
