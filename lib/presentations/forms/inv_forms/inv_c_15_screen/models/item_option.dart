



import 'buyer_bucket_item.dart';

class ItemOption {
  final BuyerBucketItem? item;
  final bool isCustom;

  const ItemOption.item(this.item) : isCustom = false;

  const ItemOption.custom()
      : item = null,
        isCustom = true;

  String get label {
    if (isCustom) return "Custom / New Item";

    final itemName = (item?.description ?? "").trim();
    final itemCode = (item?.itemCode ?? "").trim();

    if (itemCode.isNotEmpty && itemName.isNotEmpty) {
      return "$itemCode - $itemName";
    }
    if (itemName.isNotEmpty) return itemName;
    if (itemCode.isNotEmpty) return itemCode;
    return "Unnamed Item";
  }

  @override
  String toString() => label;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ItemOption) return false;

    if (isCustom && other.isCustom) return true;

    return isCustom == other.isCustom &&
        (item?.inventoryItemId == other.item?.inventoryItemId) &&
        ((item?.itemCode ?? "") == (other.item?.itemCode ?? ""));
  }

  @override
  int get hashCode => Object.hash(
    isCustom,
    item?.inventoryItemId,
    item?.itemCode ?? "",
  );
}