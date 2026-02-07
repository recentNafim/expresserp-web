


import 'dart:convert';

class DepotModel {
  final int organizationId;
  final String organizationCode;
  final String organizationName;

  DepotModel({
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
  });

  factory DepotModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;

    return DepotModel(
      organizationId: toInt(json['ORGANIZATION_ID'] ?? json['organizationId']),
      organizationCode:
      (json['ORGANIZATION_CODE'] ?? json['organizationCode'] ?? '')
          .toString(),
      organizationName:
      (json['ORGANIZATION_NAME'] ?? json['organizationName'] ?? '')
          .toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'ORGANIZATION_ID': organizationId,
    'ORGANIZATION_CODE': organizationCode,
    'ORGANIZATION_NAME': organizationName,
  };

  /// ✅ dropdown এ সুন্দর টেক্সট দেখাবে
  @override
  String toString() => "$organizationCode - $organizationName";

  /// ✅ Dropdown / List filter এ object compare ঠিকমতো কাজ করবে
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is DepotModel && other.organizationId == organizationId;

  @override
  int get hashCode => organizationId.hashCode;

  /// Optional helpers
  static List<DepotModel> listFromRawJson(String raw) {
    final decoded = _safeDecode(raw);

    List<dynamic> list = [];

    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map) {
      final v = decoded['user_orgs'] ??
          decoded['USER_ORGS'] ??
          decoded['items'] ??
          decoded['ITEMS'] ??
          decoded['Items'];
      if (v is List) list = v;
    }

    return list
        .whereType<Map>()
        .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static dynamic _safeDecode(String raw) {
    final s = raw.trim();
    if (s.isEmpty) throw const FormatException("Empty response");

    final lower = s.toLowerCase();
    if (lower.startsWith('<!doctype') ||
        lower.startsWith('<html') ||
        lower.contains('<html')) {
      throw const FormatException("Server returned HTML instead of JSON");
    }

    try {
      return jsonDecode(s);
    } catch (_) {}

    final start = s.indexOf('[');
    final end = s.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      return jsonDecode(s.substring(start, end + 1));
    }

    throw FormatException(
      "Invalid JSON: ${s.substring(0, s.length > 120 ? 120 : s.length)}",
    );
  }
}
