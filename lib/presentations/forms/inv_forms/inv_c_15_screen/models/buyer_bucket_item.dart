


class BuyerBucketItem {
  final String itemCode;
  final String description;
  final int? inventoryItemId;

  const BuyerBucketItem({
    required this.itemCode,
    required this.description,
    required this.inventoryItemId,
  });

  factory BuyerBucketItem.fromJson(Map<String, dynamic> j) {
    return BuyerBucketItem(
      itemCode: '${j['item_code'] ?? ''}'.trim(),
      description: '${j['description'] ?? ''}'.trim(),
      inventoryItemId: j['inventoryItemId'] is int
          ? j['inventoryItemId'] as int
          : int.tryParse('${j['inventoryItemId'] ?? ''}'),
    );
  }

  @override
  String toString() {
    if (itemCode.isNotEmpty && description.isNotEmpty) {
      return '$itemCode - $description';
    }
    return description.isNotEmpty ? description : itemCode;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is BuyerBucketItem &&
              other.itemCode == itemCode &&
              other.inventoryItemId == inventoryItemId;

  @override
  int get hashCode => Object.hash(itemCode, inventoryItemId);
}