//
//
//
// class InvC16Product {
//   final String id;
//
//   final String itemCode;
//   final String itemName;
//
//   final String fileUrl;
//   final int sl;
//   final int mSl;
//
//   InvC16Product({
//     required this.id,
//     required this.itemCode,
//     required this.itemName,
//     required this.fileUrl,
//     required this.sl,
//     required this.mSl,
//   });
//
//   static const String _imageBaseUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/image_service/get/";
//
//   String get imageUrl {
//     final f = fileUrl.trim();
//     if (f.isEmpty) return "";
//     return _imageBaseUrl + Uri.encodeComponent(f);
//   }
//
//   Map<String, dynamic> toDetailsJson({required int psn}) => {
//     "item_code": itemCode.trim(),
//     "item_name": itemName.trim(),
//     "psn": psn,
//   };
//
//   factory InvC16Product.fromApi(Map data) {
//     int _toI(dynamic v) {
//       if (v == null) return 0;
//       if (v is int) return v;
//       if (v is num) return v.toInt();
//       return int.tryParse(v.toString()) ?? 0;
//     }
//
//     final itemCode =
//     (data["item_code"] ?? data["ITEM_CODE"] ?? "").toString().trim();
//
//     return InvC16Product(
//       id: "${itemCode}_${DateTime.now().microsecondsSinceEpoch}",
//       itemCode: itemCode,
//       itemName: (data["item_name"] ?? data["ITEM_NAME"] ?? "").toString(),
//       fileUrl: (data["file_url"] ?? data["FILE_URL"] ?? "").toString(),
//       sl: _toI(data["sl"] ?? data["SL"]),
//       mSl: _toI(data["m_sl"] ?? data["M_SL"]),
//     );
//   }
// }




class InvC16Product {
  final String id;

  final String itemCode;
  final String itemName;

  final String fileUrl;
  final int sl;
  final int mSl;

  final String uom;
  final double quantity;
  final double unitPrice;
  final String color;
  final int displayRoomDetailSl;

  const InvC16Product({
    required this.id,
    required this.itemCode,
    required this.itemName,
    required this.fileUrl,
    required this.sl,
    required this.mSl,
    required this.uom,
    required this.quantity,
    required this.unitPrice,
    required this.color,
    required this.displayRoomDetailSl,
  });

  static const String _imageBaseUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/image_service/get/";

  /// Image URL generate
  String get imageUrl {
    String file = fileUrl.trim();

    if (file.isEmpty) {
      return "";
    }

    // API যদি সরাসরি full URL দেয়
    if (file.startsWith("http://") || file.startsWith("https://")) {
      return file;
    }

    // Windows path থাকলে normalize করবে
    file = file.replaceAll("\\", "/");

    // শুরুতে slash থাকলে remove করবে
    while (file.startsWith("/")) {
      file = file.substring(1);
    }

    // Folder path preserve করে প্রতিটি segment encode করবে
    final encodedPath = file
        .split("/")
        .where((segment) => segment.trim().isNotEmpty)
        .map((segment) => Uri.encodeComponent(segment.trim()))
        .join("/");

    return "$_imageBaseUrl$encodedPath";
  }

  factory InvC16Product.fromApi(Map<dynamic, dynamic> json) {
    // সব key lowercase করে নিচ্ছে।
    // ফলে API uppercase/lowercase যেভাবেই পাঠাক কাজ করবে।
    final Map<String, dynamic> data = {
      for (final entry in json.entries)
        entry.key.toString().trim().toLowerCase(): entry.value,
    };

    final String itemCode = _stringValue(
      data["item_code"] ??
          data["itemcode"] ??
          data["code"],
    );

    final int sl = _intValue(
      data["sl"] ??
          data["display_room_detail_sl"],
    );

    final int displayRoomDetailSl = _intValue(
      data["display_room_detail_sl"] ??
          data["detail_sl"] ??
          data["sl"],
    );

    String itemName = _stringValue(
      data["item_name"] ??
          data["itemname"] ??
          data["description"] ??
          data["item_description"],
    );

    if (itemName.isEmpty) {
      itemName = itemCode;
    }

    String uom = _stringValue(
      data["uom"] ??
          data["uom_code"] ??
          data["primary_uom_code"] ??
          data["unit"],
    );

    if (uom.isEmpty) {
      uom = "PCS";
    }

    String color = _stringValue(
      data["color"] ??
          data["colour"] ??
          data["color_name"] ??
          data["item_color"],
    );

    if (color.isEmpty) {
      color = "N/A";
    }

    double quantity = _doubleValue(
      data["quantity"] ??
          data["qty"] ??
          data["order_qty"] ??
          data["item_qty"],
      defaultValue: 1,
    );

    if (quantity <= 0) {
      quantity = 1;
    }

    final double unitPrice = _doubleValue(
      data["unit_price"] ??
          data["price"] ??
          data["rate"] ??
          data["item_price"],
      defaultValue: 0,
    );

    String id = _stringValue(
      data["id"] ??
          data["detail_id"],
    );

    if (id.isEmpty && sl > 0) {
      id = sl.toString();
    }

    if (id.isEmpty && displayRoomDetailSl > 0) {
      id = displayRoomDetailSl.toString();
    }

    if (id.isEmpty) {
      id = itemCode;
    }

    return InvC16Product(
      id: id,
      itemCode: itemCode,
      itemName: itemName,
      fileUrl: _stringValue(
        data["file_url"] ??
            data["file"] ??
            data["picture"] ??
            data["image_url"],
      ),
      sl: sl,
      mSl: _intValue(
        data["m_sl"] ??
            data["master_sl"],
      ),
      uom: uom,
      quantity: quantity,
      unitPrice: unitPrice,
      color: color,
      displayRoomDetailSl:
      displayRoomDetailSl > 0 ? displayRoomDetailSl : sl,
    );
  }

  /// Buyer Bucket Order POST API details JSON
  Map<String, dynamic> toDetailsJson({
    required int psn,
  }) {
    return {
      "item_code": itemCode.trim(),
      "item_name":
      itemName.trim().isEmpty ? itemCode.trim() : itemName.trim(),
      "uom": uom.trim().isEmpty ? "PCS" : uom.trim(),
      "quantity": quantity <= 0 ? 1 : quantity,
      "unit_price": unitPrice < 0 ? 0 : unitPrice,
      "color": color.trim().isEmpty ? "N/A" : color.trim(),
      "display_room_detail_sl":
      displayRoomDetailSl > 0 ? displayRoomDetailSl : sl,
      "psn": psn,
    };
  }

  /// UI থেকে quantity, price বা color পরিবর্তনের জন্য
  InvC16Product copyWith({
    String? id,
    String? itemCode,
    String? itemName,
    String? fileUrl,
    int? sl,
    int? mSl,
    String? uom,
    double? quantity,
    double? unitPrice,
    String? color,
    int? displayRoomDetailSl,
  }) {
    return InvC16Product(
      id: id ?? this.id,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      fileUrl: fileUrl ?? this.fileUrl,
      sl: sl ?? this.sl,
      mSl: mSl ?? this.mSl,
      uom: uom ?? this.uom,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      color: color ?? this.color,
      displayRoomDetailSl:
      displayRoomDetailSl ?? this.displayRoomDetailSl,
    );
  }

  static String _stringValue(dynamic value) {
    if (value == null) {
      return "";
    }

    final String result = value.toString().trim();

    if (result.toLowerCase() == "null") {
      return "";
    }

    return result;
  }

  static int _intValue(
      dynamic value, {
        int defaultValue = 0,
      }) {
    if (value == null) {
      return defaultValue;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    final String text = value.toString().trim();

    if (text.isEmpty || text.toLowerCase() == "null") {
      return defaultValue;
    }

    return int.tryParse(text) ??
        double.tryParse(text)?.toInt() ??
        defaultValue;
  }

  static double _doubleValue(
      dynamic value, {
        double defaultValue = 0,
      }) {
    if (value == null) {
      return defaultValue;
    }

    if (value is num) {
      return value.toDouble();
    }

    final String text = value
        .toString()
        .trim()
        .replaceAll(",", "");

    if (text.isEmpty || text.toLowerCase() == "null") {
      return defaultValue;
    }

    return double.tryParse(text) ?? defaultValue;
  }

  @override
  String toString() {
    return "InvC16Product("
        "id: $id, "
        "itemCode: $itemCode, "
        "itemName: $itemName, "
        "uom: $uom, "
        "quantity: $quantity, "
        "unitPrice: $unitPrice, "
        "color: $color, "
        "displayRoomDetailSl: $displayRoomDetailSl"
        ")";
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is InvC16Product &&
        other.id == id &&
        other.itemCode == itemCode &&
        other.displayRoomDetailSl == displayRoomDetailSl;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      itemCode,
      displayRoomDetailSl,
    );
  }
}