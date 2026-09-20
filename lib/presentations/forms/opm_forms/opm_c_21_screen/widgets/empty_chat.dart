import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import '../models/local_model_option.dart';

class EmptyChat extends StatelessWidget {
  const EmptyChat({
    super.key,
    required this.modelLoaded,
    required this.downloadingModel,
    required this.selectedModel,
  });

  final bool modelLoaded;
  final bool downloadingModel;
  final LocalModelOption selectedModel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.smart_toy_outlined,
              size: 56,
              color: appTheme.primary.withOpacity(0.65),
            ),
            const SizedBox(height: 12),
            Text(
              'Express ERP Offline AI',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              modelLoaded
                  ? 'Ask anything. ${selectedModel.displayName} is connected locally and responses are generated offline.'
                  : downloadingModel
                      ? '${selectedModel.displayName} is downloading. Keep the app open until it finishes.'
                      : 'Choose a model from the 3-dot menu. Downloaded models connect instantly; missing models download first.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
