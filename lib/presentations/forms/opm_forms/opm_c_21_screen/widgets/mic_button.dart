import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.enabled,
    required this.listening,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  final bool enabled;
  final bool listening;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) {
        if (enabled && !listening) onLongPressStart();
      },
      onLongPressEnd: (_) => onLongPressEnd(),
      child: Container(
        width: 42,
        height: 42,
        margin: const EdgeInsets.only(left: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: listening ? appTheme.primary : appTheme.white,
          border: Border.all(color: appTheme.primary, width: 1.5),
        ),
        child: Icon(
          listening ? Icons.mic : Icons.mic_none,
          color: listening ? appTheme.white : appTheme.primary,
        ),
      ),
    );
  }
}
