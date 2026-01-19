
class DManModel {
  final String dManId;
  final String dManName;

  const DManModel({
    required this.dManId,
    required this.dManName,
  });

  String get displayText => "$dManId - $dManName";
}