


import 'package:pran_rfl_erp/common_widgets/picked_image_preview.dart';

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../model/sample_entry.dart';

class SampleDetailsSheet extends StatelessWidget {
  const SampleDetailsSheet({required this.entry});
  final SampleEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Sample Details",
                    style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.06),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _kv("Date", entry.receivedDate),
            _kv("Retailer", entry.retailer),
            _kv("Location", entry.sampleLocation),
            _kv("SKU", entry.sku),
            if (entry.department.isNotEmpty) _kv("Dept", entry.department),
            _kv("Qty", entry.qty.toString()),
            _kv("Weight", "${entry.weight} ${entry.weightUnit}"),
            _kv("Dimension", "${entry.dimension} ${entry.dimensionUnit}"),
            if (entry.hasPackagingLabel && entry.packagingType.isNotEmpty)
              _kv("Packaging", entry.packagingType),
            _kv("Tracking Mark", entry.hasTrackingMark ? "YES" : "NO"),
            if (entry.remarks.isNotEmpty) _kv("Remarks", entry.remarks),
            const SizedBox(height: 12),
            Text("Product Images",
                style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: entry.productImages.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final f = entry.productImages[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: PickedImagePreview(path: f.path,
                      width: 140,
                      height: 92,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
            if (entry.hasPackagingLabel && entry.packagingImage != null) ...[
              const SizedBox(height: 12),
              Text("Packaging Image",
                  style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PickedImagePreview(path: entry.packagingImage!.path,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            if (entry.hasTrackingMark && entry.trackingMarkImage != null) ...[
              const SizedBox(height: 12),
              Text("Tracking Mark Image",
                  style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PickedImagePreview(path: entry.trackingMarkImage!.path,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              k,
              style: textTheme.bodySmall!.copyWith(
                color: Colors.black.withOpacity(0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.85)),
            ),
          ),
        ],
      ),
    );
  }
}