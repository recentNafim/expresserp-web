import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class AiStatusPanel extends StatelessWidget {
  const AiStatusPanel({
    super.key,
    required this.modelName,
    required this.modelStatus,
    required this.modelLoaded,
    required this.loadingModel,
    required this.downloadingModel,
    required this.downloadProgress,
    required this.generating,
    required this.hasMessages,
    required this.onRetry,
    required this.onStop,
    required this.onClear,
  });

  final String? modelName;
  final String modelStatus;
  final bool modelLoaded;
  final bool loadingModel;
  final bool downloadingModel;
  final double downloadProgress;
  final bool generating;
  final bool hasMessages;
  final VoidCallback onRetry;
  final VoidCallback onStop;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appTheme.primary.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy_outlined, color: appTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  modelName == null
                      ? 'Express ERP Offline AI'
                      : 'Express ERP Offline AI • $modelName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (loadingModel || downloadingModel)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 4),
          SelectableText(
            modelStatus,
            style: textTheme.bodySmall?.copyWith(
              color: modelLoaded ? Colors.green.shade700 : Colors.grey.shade700,
            ),
          ),
          if (downloadingModel) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: downloadProgress > 0 ? downloadProgress : null,
            ),
            const SizedBox(height: 4),
            Text(
              downloadProgress > 0
                  ? '${(downloadProgress * 100).toStringAsFixed(1)}%'
                  : 'Starting download...',
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!modelLoaded && !loadingModel && !downloadingModel)
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry Model Setup'),
                ),
              if (generating)
                FilledButton.icon(
                  onPressed: onStop,
                  icon: const Icon(Icons.stop_circle_outlined, size: 18),
                  label: const Text('Stop'),
                ),
              OutlinedButton.icon(
                onPressed: hasMessages ? onClear : null,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Clear Chat'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
