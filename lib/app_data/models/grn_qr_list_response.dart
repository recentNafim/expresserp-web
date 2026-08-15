//
// import 'dart:convert';
//
// class GrnQrListResponse {
//   final int? statusCode;
//   final String? message;
//   final String? errmsg;
//   final List<GrnQr> grnQr;
//
//   GrnQrListResponse({
//     this.statusCode,
//     this.message,
//     this.errmsg,
//     this.grnQr = const [],
//   });
//
//   GrnQrListResponse copyWith({
//     int? statusCode,
//     String? message,
//     String? errmsg,
//     List<GrnQr>? grnQr,
//   }) {
//     return GrnQrListResponse(
//       statusCode: statusCode ?? this.statusCode,
//       message: message ?? this.message,
//       errmsg: errmsg ?? this.errmsg,
//       grnQr: grnQr ?? this.grnQr,
//     );
//   }
//
//   factory GrnQrListResponse.fromJson(String str) =>
//       GrnQrListResponse.fromMap(json.decode(str) as Map<String, dynamic>);
//
//   String toJson() => json.encode(toMap());
//
//   factory GrnQrListResponse.fromMap(Map<String, dynamic> jsonMap) {
//     final list = jsonMap["GRN_QR"];
//     // final list = jsonMap["STOCK_QR"];
//
//
//
//     return GrnQrListResponse(
//       statusCode: _toInt(jsonMap["status_code"]),
//       message: jsonMap["message"]?.toString(),
//       errmsg: jsonMap["errmsg"]?.toString(),
//       grnQr: (list is List)
//           ? list
//           .map((e) => GrnQr.fromMap(e as Map<String, dynamic>))
//           .toList()
//           : const [],
//     );
//   }
//
//   Map<String, dynamic> toMap() => {
//     "status_code": statusCode,
//     "message": message,
//     "errmsg": errmsg,
//     "GRN_QR": grnQr.map((x) => x.toMap()).toList(),
//   };
// }
//
// class GrnQr {
//   final int? organizationId;
//   final String? organizationCode;
//   final String? organizationName;
//
//   final String? itemName;
//   final String? itemCode;
//   final int? inventoryItemId;
//
//   final String? jobOrderNo;
//   final String? lotNumber;
//   final num? qty;
//
//   // ✅ New fields from your response
//   final int? poLineId;
//   final int? poHeaderId;
//   final int? poDistributionId;
//   final String? parentLotNumber;
//
//   // ✅ keep optional (API may send sometimes)
//   final String? subInventoryCode;
//   final int? locatorId;
//   final String? locatorDesc;
//   final String? qrType;
//
//   GrnQr({
//     this.organizationId,
//     this.organizationCode,
//     this.organizationName,
//     this.itemName,
//     this.itemCode,
//     this.inventoryItemId,
//     this.jobOrderNo,
//     this.lotNumber,
//     this.qty,
//     this.poLineId,
//     this.poHeaderId,
//     this.poDistributionId,
//     this.parentLotNumber,
//     this.subInventoryCode,
//     this.locatorId,
//     this.locatorDesc,
//     this.qrType,
//   });
//
//   GrnQr copyWith({
//     int? organizationId,
//     String? organizationCode,
//     String? organizationName,
//     String? itemName,
//     String? itemCode,
//     int? inventoryItemId,
//     String? jobOrderNo,
//     String? lotNumber,
//     num? qty,
//     int? poLineId,
//     int? poHeaderId,
//     int? poDistributionId,
//     String? parentLotNumber,
//     String? subInventoryCode,
//     int? locatorId,
//     String? locatorDesc,
//     String? qrType,
//   }) {
//     return GrnQr(
//       organizationId: organizationId ?? this.organizationId,
//       organizationCode: organizationCode ?? this.organizationCode,
//       organizationName: organizationName ?? this.organizationName,
//       itemName: itemName ?? this.itemName,
//       itemCode: itemCode ?? this.itemCode,
//       inventoryItemId: inventoryItemId ?? this.inventoryItemId,
//       jobOrderNo: jobOrderNo ?? this.jobOrderNo,
//       lotNumber: lotNumber ?? this.lotNumber,
//       qty: qty ?? this.qty,
//       poLineId: poLineId ?? this.poLineId,
//       poHeaderId: poHeaderId ?? this.poHeaderId,
//       poDistributionId: poDistributionId ?? this.poDistributionId,
//       parentLotNumber: parentLotNumber ?? this.parentLotNumber,
//       subInventoryCode: subInventoryCode ?? this.subInventoryCode,
//       locatorId: locatorId ?? this.locatorId,
//       locatorDesc: locatorDesc ?? this.locatorDesc,
//       qrType: qrType ?? this.qrType,
//     );
//   }
//
//   factory GrnQr.fromJson(String str) =>
//       GrnQr.fromMap(json.decode(str) as Map<String, dynamic>);
//
//   String toJson() => json.encode(toMap());
//
//   factory GrnQr.fromMap(Map<String, dynamic> jsonMap) => GrnQr(
//     organizationId: _toInt(jsonMap["ORGANIZATION_ID"]),
//     organizationCode: jsonMap["ORGANIZATION_CODE"]?.toString(),
//     organizationName: jsonMap["ORGANIZATION_NAME"]?.toString(),
//
//     itemName: jsonMap["Item_Name"]?.toString(),
//     itemCode: jsonMap["Item_code"]?.toString(),
//     inventoryItemId: _toInt(jsonMap["INVENTORY_ITEM_ID"]),
//
//     jobOrderNo: jsonMap["JOB_ORDER_NO"]?.toString(),
//     lotNumber: jsonMap["LOT_NUMBER"]?.toString(),
//     qty: _toNum(jsonMap["qty"]),
//
//     // ✅ new
//     poLineId: _toInt(jsonMap["PO_LINE_ID"]),
//     poHeaderId: _toInt(jsonMap["PO_HEADER_ID"]),
//     poDistributionId: _toInt(jsonMap["PO_DISTRIBUTION_ID"]),
//     parentLotNumber: jsonMap["PARENT_LOT_NUMBER"]?.toString(),
//
//     // ✅ optional keys (support multiple possible spellings)
//     subInventoryCode:
//     (jsonMap["SUBINVENTORY_CODE"] ?? jsonMap["subinventory_code"])
//         ?.toString(),
//     locatorId: _toInt(jsonMap["LOCATOR_ID"] ??
//         jsonMap["locator_Id"] ??
//         jsonMap["locator_id"]),
//     locatorDesc:
//     (jsonMap["LOCATOR_DESC"] ?? jsonMap["Locator_desc"] ?? jsonMap["locator_desc"])
//         ?.toString(),
//     qrType: (jsonMap["QR_TYPE"] ?? jsonMap["qr_type"])?.toString(),
//   );
//
//   Map<String, dynamic> toMap() => {
//     "ORGANIZATION_ID": organizationId,
//     "ORGANIZATION_CODE": organizationCode,
//     "ORGANIZATION_NAME": organizationName,
//     "Item_Name": itemName,
//     "Item_code": itemCode,
//     "INVENTORY_ITEM_ID": inventoryItemId,
//     "JOB_ORDER_NO": jobOrderNo,
//     "LOT_NUMBER": lotNumber,
//     "qty": qty,
//
//     // ✅ new
//     "PO_LINE_ID": poLineId,
//     "PO_HEADER_ID": poHeaderId,
//     "PO_DISTRIBUTION_ID": poDistributionId,
//     "PARENT_LOT_NUMBER": parentLotNumber,
//
//     // ✅ optional
//     "SUBINVENTORY_CODE": subInventoryCode,
//     "LOCATOR_ID": locatorId,
//     "LOCATOR_DESC": locatorDesc,
//     "QR_TYPE": qrType,
//   };
// }
//
// /// small helpers
// int? _toInt(dynamic v) {
//   if (v == null) return null;
//   if (v is int) return v;
//   return int.tryParse(v.toString());
// }
//
// num? _toNum(dynamic v) {
//   if (v == null) return null;
//   if (v is num) return v;
//   return num.tryParse(v.toString());
// }






import 'dart:convert';

class GrnQrListResponse {
  final int? statusCode;
  final String? message;
  final String? errmsg;
  final List<GrnQr> grnQr;

  GrnQrListResponse({
    this.statusCode,
    this.message,
    this.errmsg,
    this.grnQr = const [],
  });

  GrnQrListResponse copyWith({
    int? statusCode,
    String? message,
    String? errmsg,
    List<GrnQr>? grnQr,
  }) {
    return GrnQrListResponse(
      statusCode: statusCode ?? this.statusCode,
      message: message ?? this.message,
      errmsg: errmsg ?? this.errmsg,
      grnQr: grnQr ?? this.grnQr,
    );
  }

  factory GrnQrListResponse.fromJson(String str) =>
      GrnQrListResponse.fromMap(
        json.decode(str) as Map<String, dynamic>,
      );

  String toJson() => json.encode(toMap());

  factory GrnQrListResponse.fromMap(Map<String, dynamic> jsonMap) {
    final list = jsonMap["GRN_QR"];

    return GrnQrListResponse(
      statusCode: _toInt(jsonMap["status_code"]),
      message: jsonMap["message"]?.toString(),
      errmsg: jsonMap["errmsg"]?.toString(),
      grnQr: (list is List)
          ? list
          .map(
            (e) => GrnQr.fromMap(
          e as Map<String, dynamic>,
        ),
      )
          .toList()
          : const [],
    );
  }

  Map<String, dynamic> toMap() => {
    "status_code": statusCode,
    "message": message,
    "errmsg": errmsg,
    "GRN_QR": grnQr.map((x) => x.toMap()).toList(),
  };
}

class GrnQr {
  final int? organizationId;
  final String? organizationCode;
  final String? organizationName;

  final String? itemName;
  final String? itemCode;
  final int? inventoryItemId;

  final String? subInventoryCode;
  final int? locatorId;

  final String? lotNumber;
  final num? qty;

  final int? poLineId;
  final int? poHeaderId;
  final int? poDistributionId;

  final String? parentLotNumber;

  /// নতুন response-এ এসেছে
  final String? poNumber;

  /// নতুন response-এ এসেছে
  final String? grnNo;

  /// API-এর অন্য response-এ থাকলে support করার জন্য
  final String? jobOrderNo;
  final String? locatorDesc;
  final String? qrType;

  GrnQr({
    this.organizationId,
    this.organizationCode,
    this.organizationName,
    this.itemName,
    this.itemCode,
    this.inventoryItemId,
    this.subInventoryCode,
    this.locatorId,
    this.lotNumber,
    this.qty,
    this.poLineId,
    this.poHeaderId,
    this.poDistributionId,
    this.parentLotNumber,
    this.poNumber,
    this.grnNo,
    this.jobOrderNo,
    this.locatorDesc,
    this.qrType,
  });

  GrnQr copyWith({
    int? organizationId,
    String? organizationCode,
    String? organizationName,
    String? itemName,
    String? itemCode,
    int? inventoryItemId,
    String? subInventoryCode,
    int? locatorId,
    String? lotNumber,
    num? qty,
    int? poLineId,
    int? poHeaderId,
    int? poDistributionId,
    String? parentLotNumber,
    String? poNumber,
    String? grnNo,
    String? jobOrderNo,
    String? locatorDesc,
    String? qrType,
  }) {
    return GrnQr(
      organizationId: organizationId ?? this.organizationId,
      organizationCode: organizationCode ?? this.organizationCode,
      organizationName: organizationName ?? this.organizationName,
      itemName: itemName ?? this.itemName,
      itemCode: itemCode ?? this.itemCode,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      subInventoryCode: subInventoryCode ?? this.subInventoryCode,
      locatorId: locatorId ?? this.locatorId,
      lotNumber: lotNumber ?? this.lotNumber,
      qty: qty ?? this.qty,
      poLineId: poLineId ?? this.poLineId,
      poHeaderId: poHeaderId ?? this.poHeaderId,
      poDistributionId:
      poDistributionId ?? this.poDistributionId,
      parentLotNumber:
      parentLotNumber ?? this.parentLotNumber,
      poNumber: poNumber ?? this.poNumber,
      grnNo: grnNo ?? this.grnNo,
      jobOrderNo: jobOrderNo ?? this.jobOrderNo,
      locatorDesc: locatorDesc ?? this.locatorDesc,
      qrType: qrType ?? this.qrType,
    );
  }

  factory GrnQr.fromJson(String str) =>
      GrnQr.fromMap(
        json.decode(str) as Map<String, dynamic>,
      );

  String toJson() => json.encode(toMap());

  factory GrnQr.fromMap(Map<String, dynamic> jsonMap) {
    return GrnQr(
      organizationId:
      _toInt(jsonMap["ORGANIZATION_ID"]),

      organizationCode:
      jsonMap["ORGANIZATION_CODE"]?.toString(),

      organizationName:
      jsonMap["ORGANIZATION_NAME"]?.toString(),

      itemName:
      jsonMap["Item_Name"]?.toString(),

      itemCode:
      jsonMap["Item_code"]?.toString(),

      inventoryItemId:
      _toInt(jsonMap["INVENTORY_ITEM_ID"]),

      subInventoryCode:
      (jsonMap["SUBINVENTORY_CODE"] ??
          jsonMap["subinventory_code"])
          ?.toString(),

      locatorId:
      _toInt(
        jsonMap["locator_Id"] ??
            jsonMap["LOCATOR_ID"] ??
            jsonMap["locator_id"],
      ),

      lotNumber:
      jsonMap["LOT_NUMBER"]?.toString(),

      qty:
      _toNum(jsonMap["qty"]),

      poLineId:
      _toInt(jsonMap["PO_LINE_ID"]),

      poHeaderId:
      _toInt(jsonMap["PO_HEADER_ID"]),

      poDistributionId:
      _toInt(jsonMap["PO_DISTRIBUTION_ID"]),

      parentLotNumber:
      jsonMap["PARENT_LOT_NUMBER"]?.toString(),

      /// ✅ New
      poNumber:
      jsonMap["PO_NUMBER"]?.toString(),

      /// ✅ New
      grnNo:
      jsonMap["GRN_NO"]?.toString(),

      /// Optional old fields
      jobOrderNo:
      jsonMap["JOB_ORDER_NO"]?.toString(),

      locatorDesc:
      (jsonMap["LOCATOR_DESC"] ??
          jsonMap["Locator_desc"] ??
          jsonMap["locator_desc"])
          ?.toString(),

      qrType:
      (jsonMap["QR_TYPE"] ??
          jsonMap["qr_type"])
          ?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    "ORGANIZATION_ID": organizationId,
    "ORGANIZATION_CODE": organizationCode,
    "ORGANIZATION_NAME": organizationName,

    "Item_Name": itemName,
    "Item_code": itemCode,
    "INVENTORY_ITEM_ID": inventoryItemId,

    "SUBINVENTORY_CODE": subInventoryCode,
    "locator_Id": locatorId,

    "LOT_NUMBER": lotNumber,
    "qty": qty,

    "PO_LINE_ID": poLineId,
    "PO_HEADER_ID": poHeaderId,
    "PO_DISTRIBUTION_ID": poDistributionId,

    "PARENT_LOT_NUMBER": parentLotNumber,

    "PO_NUMBER": poNumber,

    "GRN_NO": grnNo,

    "JOB_ORDER_NO": jobOrderNo,
    "Locator_desc": locatorDesc,
    "QR_TYPE": qrType,
  };
}

/// int / String number দুটোই handle করবে
int? _toInt(dynamic value) {
  if (value == null) return null;

  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString());
}

/// int / double / String number সব handle করবে
num? _toNum(dynamic value) {
  if (value == null) return null;

  if (value is num) {
    return value;
  }

  return num.tryParse(value.toString());
}
