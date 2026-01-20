
class DManModel {
  final String dManId;
  final String dManName;

  const DManModel({
    required this.dManId,
    required this.dManName,
  });

  String get displayText => "$dManId - $dManName";

  factory DManModel.fromJson(Map<String, dynamic> json) {
    // ✅ key mismatch safe (API ভেদে key ভিন্ন হতে পারে)
    String pickAny(Map<String, dynamic> m, List<String> keys) {
      for (final k in keys) {
        final v = m[k];
        if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
      }
      return "";
    }

    return DManModel(
      dManId: pickAny(json, ["D_MAN_ID", "d_man_id", "DMAN_ID", "dManId", "id"]),
      dManName: pickAny(json, ["NAME", "name", "DMAN_NAME", "dManName", "title"]),
    );
  }
}
