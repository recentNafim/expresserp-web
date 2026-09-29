

class ShiftResponse {
  final int statusCode;
  final String message;
  final List<ShiftItem> shiftList;

  ShiftResponse({
    required this.statusCode,
    required this.message,
    required this.shiftList,
  });

  factory ShiftResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawStatusCode = json['status_code'];

    return ShiftResponse(
      statusCode: rawStatusCode is int
          ? rawStatusCode
          : int.tryParse(rawStatusCode?.toString() ?? '') ?? 0,
      message: json['message']?.toString() ?? '',
      shiftList: (json['Shift'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> item) => ShiftItem.fromJson(item))
          .where((ShiftItem item) => item.categoryName.trim().isNotEmpty)
          .toList(),
    );
  }
}

class ShiftItem {
  final String categoryName;
  final String hrRate;

  ShiftItem({
    required this.categoryName,
    required this.hrRate,
  });

  factory ShiftItem.fromJson(Map<String, dynamic> json) {
    return ShiftItem(
      categoryName: json['CATEGORY_NAME']?.toString().trim() ?? '',
      hrRate: json['HR_RATE']?.toString().trim() ?? '',
    );
  }
}