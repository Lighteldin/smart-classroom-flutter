// Dialog to type a new number for a threshold. Pops with the number, or null.
// Owner: M3 (Flutter modules)

import 'package:flutter/material.dart';

class NumberEditDialog extends StatefulWidget {
  final String title;
  final String unit;
  final String initial;

  const NumberEditDialog({
    super.key,
    required this.title,
    required this.unit,
    required this.initial,
  });

  @override
  State<NumberEditDialog> createState() => _NumberEditDialogState();
}

class _NumberEditDialogState extends State<NumberEditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = num.tryParse(_controller.text.trim());
    if (value == null) {
      setState(() => _error = 'Enter a number');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          suffixText: widget.unit,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
