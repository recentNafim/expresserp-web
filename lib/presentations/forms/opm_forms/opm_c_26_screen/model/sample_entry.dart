



import 'package:image_picker/image_picker.dart';

import '../opm_c_26_screen.dart';

class SampleEntry {
  final String id;
  final DateTime createdAt;

  final String receivedDate;

  final String retailer;
  final String sampleLocation;

  final String sku;
  final String department;
  final String productName;
  final num qty;

  final num weight;
  final String weightUnit;

  final String dimension;
  final String dimensionUnit;

  /// ✅ Packaging toggle (checkbox)
  final bool hasPackagingLabel;

  /// ✅ Packaging fields (optional if toggle off)
  final String packagingType; // e.g. "Belly Band, Shrink Wrap" etc.
  final XFile? packagingImage;

  /// ✅ Tracking Mark
  final bool hasTrackingMark;
  final XFile? trackingMarkImage;

  final List<XFile> productImages;

  final String remarks;

  final SampleStatus status;

  // ✅ API ids
  final int? headerId;
  final int? detailId;

  SampleEntry({
    required this.id,
    required this.createdAt,
    required this.receivedDate,
    required this.retailer,
    required this.sampleLocation,
    required this.sku,
    required this.department,
    required this.productName,
    required this.qty,
    required this.weight,
    required this.weightUnit,
    required this.dimension,
    required this.dimensionUnit,
    required this.hasPackagingLabel,
    required this.packagingType,
    required this.packagingImage,
    required this.hasTrackingMark,
    required this.trackingMarkImage,
    required this.productImages,
    required this.remarks,
    required this.status,
    this.headerId,
    this.detailId,
  });
}