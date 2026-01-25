// import 'dart:convert';
//
// class GrnQrListResponse {
//   final int? statusCode;
//   final String? message;
//   final String? errmsg;
//   final List<GrnQr>? grnQr;
//
//   GrnQrListResponse({this.statusCode, this.message, this.errmsg, this.grnQr});
//
//   GrnQrListResponse copyWith({
//     int? statusCode,
//     String? message,
//     String? errmsg,
//     List<GrnQr>? grnQr,
//   }) => GrnQrListResponse(
//     statusCode: statusCode ?? this.statusCode,
//     message: message ?? this.message,
//     errmsg: errmsg ?? this.errmsg,
//     grnQr: grnQr ?? this.grnQr,
//   );
//
//   factory GrnQrListResponse.fromJson(String str) =>
//       GrnQrListResponse.fromMap(json.decode(str));
//
//   String toJson() => json.encode(toMap());
//
//   factory GrnQrListResponse.fromMap(Map<String, dynamic> json) =>
//       GrnQrListResponse(
//         statusCode: json["status_code"],
//         message: json["message"],
//         errmsg: json["errmsg"],
//         grnQr: json["GRN_QR"] == null
//             ? []
//             : List<GrnQr>.from(json["GRN_QR"]!.map((x) => GrnQr.fromMap(x))),
//       );
//
//   Map<String, dynamic> toMap() => {
//     "status_code": statusCode,
//     "message": message,
//     "errmsg": errmsg,
//     "GRN_QR": grnQr == null
//         ? []
//         : List<dynamic>.from(grnQr!.map((x) => x.toMap())),
//   };
// }
//
// class GrnQr {
//   final int? organizationId;
//   final String? organizationCode;
//   final String? organizationName;
//   final String? itemName;
//   final String? itemCode;
//   final int? inventoryItemId;
//   final String? subInventoryCode;
//   final int? locatorId;
//   final String? locatorDesc;
//   final String? lotNumber;
//   final num? qty;
//   final String? qrType;
//   final String? jobOrderNo;
//   GrnQr({
//     this.organizationId,
//     this.organizationCode,
//     this.organizationName,
//     this.itemName,
//     this.itemCode,
//     this.inventoryItemId,
//     this.subInventoryCode,
//     this.locatorId,
//     this.locatorDesc,
//     this.lotNumber,
//     this.qty,
//     this.qrType,
//     this.jobOrderNo,
//   });
//
//   GrnQr copyWith({
//     int? organizationId,
//     String? organizationCode,
//     String? organizationName,
//     String? itemName,
//     String? itemCode,
//     int? inventoryItemId,
//     String? subInventoryCode,
//     int? locatorId,
//     String? locatorDesc,
//     String? lotNumber,
//     num? qty,
//     String? qrType,
//     String? jobOrderNo,
//   }) => GrnQr(
//     organizationId: organizationId ?? this.organizationId,
//     organizationCode: organizationCode ?? this.organizationCode,
//     organizationName: organizationName ?? this.organizationName,
//     itemName: itemName ?? this.itemName,
//     itemCode: itemCode ?? this.itemCode,
//     inventoryItemId: inventoryItemId ?? this.inventoryItemId,
//     subInventoryCode: subInventoryCode ?? this.subInventoryCode,
//     locatorId: locatorId ?? this.locatorId,
//     locatorDesc: locatorDesc ?? this.locatorDesc,
//     lotNumber: lotNumber ?? this.lotNumber,
//     qty: qty ?? this.qty,
//     qrType: qrType ?? this.qrType,
//     jobOrderNo: jobOrderNo ?? this.jobOrderNo,
//   );
//
//   factory GrnQr.fromJson(String str) => GrnQr.fromMap(json.decode(str));
//
//   String toJson() => json.encode(toMap());
//
//   factory GrnQr.fromMap(Map<String, dynamic> json) => GrnQr(
//     organizationId: json["ORGANIZATION_ID"],
//     organizationCode: json["ORGANIZATION_CODE"],
//     organizationName: json["ORGANIZATION_NAME"],
//     itemName: json["Item_Name"],
//     itemCode: json["Item_code"],
//     inventoryItemId: json["INVENTORY_ITEM_ID"],
//     subInventoryCode: json["SUBINVENTORY_CODE"],
//     locatorId: json["locator_Id"],
//     locatorDesc: json["Locator_desc"],
//     lotNumber: json["LOT_NUMBER"],
//     qty: json["qty"],
//     qrType: json["QR_TYPE"],
//     jobOrderNo: json["JOB_ORDER_NO"],
//   );
//
//   Map<String, dynamic> toMap() => {
//     "ORG_ID": organizationId,
//     "ORGANIZATION_CODE": organizationCode,
//     "ORGANIZATION_NAME": organizationName,
//     "Item_Name": itemName,
//     "Item_code": itemCode,
//     "INVENTORY_ITEM_ID": inventoryItemId,
//     "SUBINVENTORY_CODE": subInventoryCode,
//     "locator_Id": locatorId,
//     "Locator_desc": locatorDesc,
//     "LOT_NUMBER": lotNumber,
//     "qty": qty,
//     "QR_TYPE": qrType,
//     "JOB_ORDER_NO": jobOrderNo,
//   };
// }











//////////////Latest///////////////////////////////////////////////////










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






/////////////////Latest///////////////////////////////////////












import 'dart:convert';

class GrnQrListResponse {
  final int? statusCode;
  final String? message;
  final String? errmsg;
  final List<GrnQr>? grnQr;

  GrnQrListResponse({this.statusCode, this.message, this.errmsg, this.grnQr});

  GrnQrListResponse copyWith({
    int? statusCode,
    String? message,
    String? errmsg,
    List<GrnQr>? grnQr,
  }) => GrnQrListResponse(
    statusCode: statusCode ?? this.statusCode,
    message: message ?? this.message,
    errmsg: errmsg ?? this.errmsg,
    grnQr: grnQr ?? this.grnQr,
  );

  factory GrnQrListResponse.fromJson(String str) =>
      GrnQrListResponse.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory GrnQrListResponse.fromMap(Map<String, dynamic> json) =>
      GrnQrListResponse(
        statusCode: json["status_code"],
        message: json["message"],
        errmsg: json["errmsg"],
        grnQr: json["GRN_QR"] == null
            ? []
            : List<GrnQr>.from(json["GRN_QR"]!.map((x) => GrnQr.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
    "status_code": statusCode,
    "message": message,
    "errmsg": errmsg,
    "GRN_QR": grnQr == null
        ? []
        : List<dynamic>.from(grnQr!.map((x) => x.toMap())),
  };
}

class GrnQr {
  final int? orgId;
  final String? organizationCode;
  final String? organizationName;
  final String? itemName;
  final String? itemCode;
  final int? inventoryItemId;
  final String? subInv;
  final int? locatorId;
  final String? locatorDesc;
  final String? trnid;
  final num? qty;

  GrnQr({
    this.orgId,
    this.organizationCode,
    this.organizationName,
    this.itemName,
    this.itemCode,
    this.inventoryItemId,
    this.subInv,
    this.locatorId,
    this.locatorDesc,
    this.trnid,
    this.qty,
  });

  GrnQr copyWith({
    int? orgId,
    String? organizationCode,
    String? organizationName,
    String? itemName,
    String? itemCode,
    int? inventoryItemId,
    String? subInv,
    int? locatorId,
    String? locatorDesc,
    String? trnid,
    num? qty,
  }) => GrnQr(
    orgId: orgId ?? this.orgId,
    organizationCode: organizationCode ?? this.organizationCode,
    organizationName: organizationName ?? this.organizationName,
    itemName: itemName ?? this.itemName,
    itemCode: itemCode ?? this.itemCode,
    inventoryItemId: inventoryItemId ?? this.inventoryItemId,
    subInv: subInv ?? this.subInv,
    locatorId: locatorId ?? this.locatorId,
    locatorDesc: locatorDesc ?? this.locatorDesc,
    trnid: trnid ?? this.trnid,
    qty: qty ?? this.qty,
  );

  factory GrnQr.fromJson(String str) => GrnQr.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory GrnQr.fromMap(Map<String, dynamic> json) => GrnQr(
    orgId: json["ORG_ID"],
    organizationCode: json["ORGANIZATION_CODE"],
    organizationName: json["ORGANIZATION_NAME"],
    itemName: json["Item_Name"],
    itemCode: json["Item_code"],
    inventoryItemId: json["INVENTORY_ITEM_ID"],
    subInv: json["SUB_INV"],
    locatorId: json["locator_Id"],
    locatorDesc: json["Locator_desc"],
    trnid: json["TRNID"],
    qty: json["qty"],
  );

  Map<String, dynamic> toMap() => {
    "ORG_ID": orgId,
    "ORGANIZATION_CODE": organizationCode,
    "ORGANIZATION_NAME": organizationName,
    "Item_Name": itemName,
    "Item_code": itemCode,
    "INVENTORY_ITEM_ID": inventoryItemId,
    "SUB_INV": subInv,
    "locator_Id": locatorId,
    "Locator_desc": locatorDesc,
    "TRNID": trnid,
    "qty": qty,
  };
}


