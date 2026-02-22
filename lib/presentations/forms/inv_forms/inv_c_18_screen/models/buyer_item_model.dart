

class BuyerItemModel {
  final String itemCode;
  final String itemName;
  final double perUnitPrice;
  final String uom;
  final double weight;
  final double fob;
  final String cvm;
  final String fileUrl;
  final int sl;
  final String imageUrl;

  BuyerItemModel({
    required this.itemCode,
    required this.itemName,
    required this.perUnitPrice,
    required this.uom,
    required this.weight,
    required this.fob,
    required this.cvm,
    required this.fileUrl,
    required this.sl,
    required this.imageUrl,
  });

  factory BuyerItemModel.fromApi(Map data) {
    double _toD(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    int _toI(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return BuyerItemModel(
      itemCode: (data["item_code"] ?? "").toString().trim(),
      itemName: (data["item_name"] ?? "").toString().trim(),
      perUnitPrice: _toD(data["perunit_price"]),
      uom: (data["uom"] ?? "").toString().trim(),
      weight: _toD(data["weight"]),
      fob: _toD(data["fob"]),
      cvm: (data["cvm"] ?? "").toString().trim(),
      fileUrl: (data["file_url"] ?? "").toString().trim(),
      sl: _toI(data["sl"]),
      imageUrl: (data["image_url"] ?? "").toString().trim(),
    );
  }
}