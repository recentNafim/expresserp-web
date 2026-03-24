


class InvC16Product {
  final String id;

  final String itemCode;
  final String itemName;

  final String fileUrl;
  final int sl;
  final int mSl;

  InvC16Product({
    required this.id,
    required this.itemCode,
    required this.itemName,
    required this.fileUrl,
    required this.sl,
    required this.mSl,
  });

  static const String _imageBaseUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/image_service/get/";

  String get imageUrl {
    final f = fileUrl.trim();
    if (f.isEmpty) return "";
    return _imageBaseUrl + Uri.encodeComponent(f);
  }

  Map<String, dynamic> toDetailsJson({required int psn}) => {
    "item_code": itemCode.trim(),
    "item_name": itemName.trim(),
    "psn": psn,
  };

  factory InvC16Product.fromApi(Map data) {
    int _toI(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final itemCode =
    (data["item_code"] ?? data["ITEM_CODE"] ?? "").toString().trim();

    return InvC16Product(
      id: "${itemCode}_${DateTime.now().microsecondsSinceEpoch}",
      itemCode: itemCode,
      itemName: (data["item_name"] ?? data["ITEM_NAME"] ?? "").toString(),
      fileUrl: (data["file_url"] ?? data["FILE_URL"] ?? "").toString(),
      sl: _toI(data["sl"] ?? data["SL"]),
      mSl: _toI(data["m_sl"] ?? data["M_SL"]),
    );
  }
}