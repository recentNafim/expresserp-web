class TripNo {
  List<LotTrnDatum>? lotTrnData;

  TripNo({this.lotTrnData});

  factory TripNo.fromJson(Map<String, dynamic> json) => TripNo(
    lotTrnData: json["lot_trn_data"] == null
        ? []
        : List<LotTrnDatum>.from(
      (json["lot_trn_data"] as List).map((x) => LotTrnDatum.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "lot_trn_data": lotTrnData == null
        ? []
        : List<dynamic>.from(lotTrnData!.map((x) => x.toJson())),
  };
}

class LotTrnDatum {
  final String tripNo;
  final String driverId;
  final String trip;

  const LotTrnDatum({
    required this.tripNo,
    required this.driverId,
    required this.trip,
  });

  factory LotTrnDatum.fromJson(Map<String, dynamic> json) {
    String _s(dynamic v) => (v ?? "").toString().trim();

    return LotTrnDatum(
      tripNo: _s(json["TRIP_NO"]),
      driverId: _s(json["DRIVER_ID"]),
      trip: _s(json["Trip"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "TRIP_NO": tripNo,
    "DRIVER_ID": driverId,
    "Trip": trip,
  };

  /// ✅ Dropdown / UI label
  String get displayText {
    final tn = tripNo.trim();
    final tr = trip.trim();
    final dr = driverId.trim();

    final left = tn.isNotEmpty ? tn : (tr.isNotEmpty ? tr : "-");
    final mid = (tr.isNotEmpty && tr != left) ? "$tr" : "";
    final right = dr.isNotEmpty ? " (Driver: $dr)" : "";
    return "$mid";
  }

  @override
  String toString() => displayText;

  /// ✅ Important for Dropdown selected match
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is LotTrnDatum &&
              other.tripNo == tripNo &&
              other.driverId == driverId &&
              other.trip == trip;

  @override
  int get hashCode => Object.hash(tripNo, driverId, trip);
}

