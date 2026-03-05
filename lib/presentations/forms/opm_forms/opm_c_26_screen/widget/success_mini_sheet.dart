




import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

class SuccessMiniSheet extends StatelessWidget {
  const SuccessMiniSheet({required this.headerId, required this.detailId});
  final int headerId;
  final int? detailId;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: appTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 44),
            const SizedBox(height: 10),
            Text("Submitted Successfully",
                style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              detailId == null
                  ? "Header ID: $headerId"
                  : "Header ID: $headerId  •  Detail ID: $detailId",
              style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.6)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "OK",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}