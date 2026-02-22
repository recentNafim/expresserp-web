


import 'buyer_item_model.dart';

class BuyerModel {
  final String customerEmail;
  final String customerName;
  final int totalItems;
  final List<BuyerItemModel> items;

  BuyerModel({
    required this.customerEmail,
    required this.customerName,
    required this.totalItems,
    required this.items,
  });

  factory BuyerModel.fromApi(Map data) {
    int _toI(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final email = (data["customer_email"] ?? "").toString().trim();
    final name = (data["customer_name"] ?? "").toString().trim();
    final total = _toI(data["total_items"]);

    final rawItems = data["items"];
    final items = (rawItems is List)
        ? rawItems
        .whereType<Map>()
        .map((m) => BuyerItemModel.fromApi(m))
        .toList()
        : <BuyerItemModel>[];

    return BuyerModel(
      customerEmail: email,
      customerName: name,
      totalItems: total == 0 ? items.length : total,
      items: items,
    );
  }
}