import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import '../models/local_model_option.dart';

class ModelMenuButton extends StatelessWidget {
  const ModelMenuButton({
    super.key,
    required this.models,
    required this.selectedModel,
    required this.downloadedModelIds,
    required this.modelLoaded,
    required this.busy,
    required this.onSelected,
  });

  final List<LocalModelOption> models;
  final LocalModelOption selectedModel;
  final Set<String> downloadedModelIds;
  final bool modelLoaded;
  final bool busy;
  final ValueChanged<LocalModelOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Choose Bangla AI model',
      enabled: !busy,
      icon: Icon(Icons.more_vert, color: appTheme.white),
      onSelected: (modelId) {
        final model = models.firstWhere((item) => item.id == modelId);
        onSelected(model);
      },
      itemBuilder: (context) {
        return models.map((model) {
          final isSelected = modelLoaded && selectedModel.id == model.id;
          final isDownloaded = downloadedModelIds.contains(model.id);

          return PopupMenuItem<String>(
            value: model.id,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : isDownloaded
                            ? Icons.download_done
                            : Icons.cloud_download_outlined,
                    size: 20,
                    color: isSelected ? appTheme.primary : null,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        model.displayName,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isSelected
                            ? 'Connected • ${model.sizeLabel}'
                            : isDownloaded
                                ? 'Downloaded • tap to connect'
                                : '${model.description} • ${model.sizeLabel}',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
