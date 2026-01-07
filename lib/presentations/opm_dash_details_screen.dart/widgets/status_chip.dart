

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase().trim();
    final Color border;
    final Color bg;
    final Color text;

    if (s == "over due") {
      border = Colors.redAccent;
      bg = Colors.redAccent.withOpacity(0.12);
      text = Colors.redAccent;
    } else if (s == "pending") {
      border = Colors.orange;
      bg = Colors.orange.withOpacity(0.12);
      text = Colors.orange.shade800;
    } else {
      border = appTheme.primary;
      bg = appTheme.primary.withOpacity(0.10);
      text = appTheme.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
        color: bg,
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }
}