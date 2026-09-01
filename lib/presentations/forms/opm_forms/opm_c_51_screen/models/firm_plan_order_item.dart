

class FirmPlanOrderResponse {
  final int statusCode;
  final String message;
  final List<FirmPlanOrderItem> joList;

  FirmPlanOrderResponse({
    required this.statusCode,
    required this.message,
    required this.joList,
  });

  factory FirmPlanOrderResponse.fromJson(Map<String, dynamic> json) {
    return FirmPlanOrderResponse(
      statusCode: _toInt(json['status_code']),
      message: json['message']?.toString() ?? '',
      joList: (json['jo_list'] as List<dynamic>? ?? [])
          .map((item) => FirmPlanOrderItem.fromJson(item))
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class FirmPlanOrderItem {
  final int fileId;
  final String jobOrderNo;
  final String orgCode;
  final String itemCode;
  final String itemName;
  final String itemUom;
  final double orderQty;

  FirmPlanOrderItem({
    required this.fileId,
    required this.jobOrderNo,
    required this.orgCode,
    required this.itemCode,
    required this.itemName,
    required this.itemUom,
    required this.orderQty,
  });

  factory FirmPlanOrderItem.fromJson(dynamic json) {
    return FirmPlanOrderItem(
      fileId: _toInt(json['FILE_ID']),
      jobOrderNo: json['JOB_ORDER_NO']?.toString() ?? '',
      orgCode: json['ORG_CODE']?.toString() ?? '',
      itemCode: json['ITEM_CODE']?.toString() ?? '',
      itemName: json['ITEM_NAME']?.toString() ?? '',
      itemUom: json['ITEM_UOM']?.toString() ?? '',
      orderQty: _toDouble(json['ORDER_QTY']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return double.tryParse(value.toString()) ?? 0;
  }

  String get orderQtyText {
    if (orderQty % 1 == 0) {
      return orderQty.toInt().toString();
    }
    return orderQty.toString();
  }
}
