//
//
//
//
// import 'dart:convert';
//
// class ItemOrgModel {
//   final int inventoryItemId;
//   final int organizationId;
//   final String organizationCode;
//   final String organizationName;
//   final String? org;
//
//   ItemOrgModel({
//     required this.inventoryItemId,
//     required this.organizationId,
//     required this.organizationCode,
//     required this.organizationName,
//     this.org,
//   });
//
//   factory ItemOrgModel.fromJson(Map<String, dynamic> json) {
//     int toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;
//
//     return ItemOrgModel(
//       inventoryItemId: toInt(json['INVENTORY_ITEM_ID'] ?? json['inventory_item_id']),
//       organizationId: toInt(json['ORGANIZATION_ID'] ?? json['organization_id']),
//       organizationCode: (json['ORGANIZATION_CODE'] ?? json['organization_code'] ?? '').toString(),
//       organizationName: (json['ORGANIZATION_NAME'] ?? json['organization_name'] ?? '').toString(),
//       org: (json['org'] ?? json['ORG'])?.toString(),
//     );
//   }
// }
//
// class ItemOrgListResponse {
//   final List<ItemOrgModel> items;
//
//   ItemOrgListResponse({required this.items});
//
//   factory ItemOrgListResponse.fromRawJson(String raw) {
//     final decoded = _safeDecode(raw);
//
//     List<dynamic> list = [];
//     if (decoded is List) {
//       list = decoded;
//     } else if (decoded is Map<String, dynamic>) {
//       final v = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
//       if (v is List) list = v;
//     }
//
//     final mapped = list
//         .whereType<Map>()
//         .map((e) => ItemOrgModel.fromJson(Map<String, dynamic>.from(e)))
//         .where((e) => e.organizationId != 0 && e.inventoryItemId != 0)
//         .toList();
//
//     return ItemOrgListResponse(items: mapped);
//   }
//
//   static dynamic _safeDecode(String raw) {
//     final s = raw.trim();
//     if (s.isEmpty) throw const FormatException("Empty response");
//
//     final lower = s.toLowerCase();
//     if (lower.startsWith('<!doctype') || lower.startsWith('<html') || lower.contains('<html')) {
//       throw const FormatException("Server returned HTML instead of JSON");
//     }
//
//     try {
//       return jsonDecode(s);
//     } catch (_) {}
//
//     // fallback array extract
//     final start = s.indexOf('[');
//     final end = s.lastIndexOf(']');
//     if (start != -1 && end != -1 && end > start) {
//       return jsonDecode(s.substring(start, end + 1));
//     }
//
//     throw FormatException("Invalid JSON: ${s.substring(0, s.length > 120 ? 120 : s.length)}");
//   }
// }










import 'dart:convert';

class ItemOrgModel {
  final int inventoryItemId;
  final int organizationId;
  final String organizationCode;
  final String organizationName;
  final String? org;

  ItemOrgModel({
    required this.inventoryItemId,
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
    this.org,
  });

  factory ItemOrgModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

    return ItemOrgModel(
      inventoryItemId: toInt(json['INVENTORY_ITEM_ID'] ?? json['inventory_item_id']),
      organizationId: toInt(json['ORGANIZATION_ID'] ?? json['organization_id']),
      organizationCode: (json['ORGANIZATION_CODE'] ?? json['organization_code'] ?? '').toString(),
      organizationName: (json['ORGANIZATION_NAME'] ?? json['organization_name'] ?? '').toString(),
      org: (json['org'] ?? json['ORG'])?.toString(),
    );
  }
}

class ItemOrgListResponse {
  final List<ItemOrgModel> items;

  ItemOrgListResponse({required this.items});

  factory ItemOrgListResponse.fromRawJson(String raw) {
    final decoded = _safeDecode(raw);

    List<dynamic> list = [];
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final v = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
      if (v is List) list = v;
    }

    final mapped = list
        .whereType<Map>()
        .map((e) => ItemOrgModel.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.organizationId != 0 && e.inventoryItemId != 0)
        .toList();

    return ItemOrgListResponse(items: mapped);
  }

  static dynamic _safeDecode(String raw) {
    final s = raw.trim();
    if (s.isEmpty) throw const FormatException("Empty response");

    final lower = s.toLowerCase();

    // ✅ FIX: handle plain text responses gracefully
    if (lower == "no data found" || lower.contains("no data found")) {
      return <dynamic>[]; // return empty list instead of throwing
    }

    if (lower.startsWith('<!doctype') || lower.startsWith('<html') || lower.contains('<html')) {
      throw const FormatException("Server returned HTML instead of JSON");
    }

    try {
      return jsonDecode(s);
    } catch (_) {}

    // fallback array extract
    final start = s.indexOf('[');
    final end = s.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      return jsonDecode(s.substring(start, end + 1));
    }

    throw FormatException("Invalid JSON: ${s.substring(0, s.length > 120 ? 120 : s.length)}");
  }
}






