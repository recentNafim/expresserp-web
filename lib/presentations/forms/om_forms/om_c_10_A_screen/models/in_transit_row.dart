

class IntransitRow {
  final String organizationCode;
  final int organizationId;
  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String uom; // ✅ ADD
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
    required this.uom,
    required this.lotNo,
    required this.rackQty,
    required this.subinventory,
    required this.rackLocatorId,
    required this.rackLocator,
  });

  static int _toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  static String _toStr(dynamic v) => (v ?? '').toString().trim();

  factory IntransitRow.fromJson(Map<String, dynamic> json) {
    return IntransitRow(
      organizationCode: _toStr(json['ORGANIZATION_CODE'] ?? json['organization_code']),
      organizationId: _toInt(json['ORGANIZATION_ID'] ?? json['organization_id']),
      inventoryItemId: _toInt(json['INVENTORY_ITEM_ID'] ?? json['inventory_item_id']),
      itemCode: _toStr(json['ITEM_CODE'] ?? json['item_code']),
      itemName: _toStr(json['ITEM_NAME'] ?? json['item_name']),
      uom: _toStr(json['UOM'] ?? json['uom']), // ✅ FIX
      lotNo: _toStr(json['LOTNO'] ?? json['LOT_NO'] ?? json['lotno'] ?? json['lot_no']),
      rackQty: _toDouble(json['RACK_QTY'] ?? json['rack_qty']),
      subinventory: _toStr(json['SUBINVENTORY'] ?? json['subinventory']),
      rackLocatorId: _toInt(json['RACK_LOCATOR_ID'] ?? json['rack_locator_id']),
      rackLocator: _toStr(json['RACKLOCATOR'] ?? json['RACK_LOCATOR'] ?? json['racklocator']),
    );
  }
}
