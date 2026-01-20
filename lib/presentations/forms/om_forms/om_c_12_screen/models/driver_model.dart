
class DriverModel {
  final String driverId;
  final String driverName;

  const DriverModel({
    required this.driverId,
    required this.driverName,
  });

  String get displayText => "$driverId - $driverName";

  /// Flexible parser: API key যাই হোক handle করবে
  factory DriverModel.fromJson(Map<String, dynamic> json) {
    String pickString(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
      }
      return "";
    }

    final id = pickString([
      "driver_id",
      "driverId",
      "drv_id",
      "drvId",
      "DRIVER_ID",
      "DRIVERID",
      "id",
    ]);

    final name = pickString([
      "driver_name",
      "driverName",
      "drv_name",
      "drvName",
      "DRIVER_NAME",
      "name",
      "NAME",
    ]);

    // fallback: id থাকলে name না থাকলে id দেখাবে
    return DriverModel(
      driverId: id,
      driverName: name.isEmpty ? id : name,
    );
  }
}

