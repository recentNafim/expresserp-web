
class IntransitRow {
  final String organizationCode;
  final int organizationId;
  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String lotNo;
  final double rackQty;
  final String subinventory;
  final int rackLocatorId;
  final String rackLocator;

  IntransitRow({
    required this.organizationCode,
    required this.organizationId,
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemName,
    required this.lotNo,
    required this.rackQty,
    required this.subinventory,
    required this.rackLocatorId,
    required this.rackLocator,
  });

  static int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;
  static double _toDouble(dynamic v) =>
      (v is num) ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0);

  factory IntransitRow.fromJson(Map<String, dynamic> json) {
    return IntransitRow(
      organizationCode: (json['ORGANIZATION_CODE'] ?? '').toString(),
      organizationId: _toInt(json['ORGANIZATION_ID']),
      inventoryItemId: _toInt(json['INVENTORY_ITEM_ID']),
      itemCode: (json['ITEM_CODE'] ?? '').toString(),
      itemName: (json['ITEM_NAME'] ?? '').toString(),
      lotNo: (json['LOTNO'] ?? '').toString(),
      rackQty: _toDouble(json['RACK_QTY']),
      subinventory: (json['SUBINVENTORY'] ?? '').toString(),
      rackLocatorId: _toInt(json['RACK_LOCATOR_ID']),
      rackLocator: (json['RACKLOCATOR'] ?? '').toString(),
    );
  }
}