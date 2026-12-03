



import 'package:pran_rfl_erp/common_widgets/picked_image_preview.dart';

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../model/sample_entry.dart';
import '../opm_c_26_screen.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({
    required this.history,
    required this.onTap,
  });

  final List<SampleEntry> history;
  final void Function(SampleEntry entry) onTap;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: appTheme.primary.withOpacity(0.06),
          border: Border.all(color: appTheme.primary.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Icon(Icons.history, color: appTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Sample History empty",
                style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text("Sample History",
                style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text("${history.length} items",
                style: textTheme.bodySmall!.copyWith(color: appTheme.primary)),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final e = history[i];
            final statusText = e.status == SampleStatus.complete ? "Complete" : "Draft";
            final bg = e.status == SampleStatus.complete
                ? Colors.green.withOpacity(0.12)
                : Colors.orange.withOpacity(0.12);
            final fg = e.status == SampleStatus.complete ? Colors.green : Colors.orange;

            return InkWell(
              onTap: () => onTap(e),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: appTheme.white,
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 44,
                        height: 44,
                        color: Colors.black.withOpacity(0.06),
                        child: e.productImages.isEmpty
                            ? Icon(Icons.inventory_2_outlined, color: appTheme.primary)
                            : PickedImagePreview(path: e.productImages.first.path, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.retailer,
                                  style: textTheme.titleSmall!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: appTheme.primary,
                                  ),
                                ),
                              ),
                              Text(
                                e.receivedDate,
                                style: textTheme.bodySmall!.copyWith(
                                  color: Colors.black.withOpacity(0.55),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "SKU: ${e.sku}  •  Qty: ${e.qty}",
                            style: textTheme.bodySmall!.copyWith(
                              color: Colors.black.withOpacity(0.75),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                statusText,
                                style: textTheme.bodySmall!.copyWith(
                                  color: fg,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}