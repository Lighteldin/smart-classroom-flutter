// Small Online / Offline indicator.
// Owner: M2 (Flutter core)

import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final bool online;
  const StatusBadge({super.key, required this.online});

  @override
  Widget build(BuildContext context) {
    final color = online ? Colors.green.shade600 : Colors.red.shade400;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(online ? 'Online' : 'Offline',
            style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
