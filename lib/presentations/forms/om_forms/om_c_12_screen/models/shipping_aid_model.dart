class ShippingAidModel {
  final String shippingAid;
  final String shippingName; // optional display purpose

  const ShippingAidModel({
    required this.shippingAid,
    required this.shippingName,
  });

  String get displayText => "$shippingAid - $shippingName";
}
