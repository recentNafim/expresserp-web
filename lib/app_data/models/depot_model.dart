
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
    final idRaw = json['ORGANIZATION_ID'];
    final orgId = idRaw is int ? idRaw : int.tryParse(idRaw?.toString() ?? '') ?? 0;

    return DepotModel(
      organizationId: orgId,
      organizationCode: (json['ORGANIZATION_CODE'] ?? '').toString(),
      organizationName: (json['ORGANIZATION_NAME'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'ORGANIZATION_ID': organizationId,
    'ORGANIZATION_CODE': organizationCode,
    'ORGANIZATION_NAME': organizationName,
  };
}









class DepotListResponse {
  final List<DepotModel> items;

  DepotListResponse({required this.items});

  factory DepotListResponse.fromRawJson(String raw) {
    final decoded = _safeDecode(raw);

    // ORDS can return List directly OR {items:[...]}
    List<dynamic> list = [];
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final v = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
      if (v is List) list = v;
    }

    final depots = list
        .whereType<Map>()
        .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return DepotListResponse(items: depots);
  }

  static dynamic _safeDecode(String raw) {
    final s = raw.trim();
    if (s.isEmpty) throw const FormatException("Empty response");

    final lower = s.toLowerCase();
    if (lower.startsWith('<!doctype') || lower.startsWith('<html') || lower.contains('<html')) {
      throw const FormatException("Server returned HTML instead of JSON");
    }

    // normal json
    try {
      return jsonDecode(s);
    } catch (_) {}

    // fallback: extract array between [ ... ]
    final start = s.indexOf('[');
    final end = s.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      return jsonDecode(s.substring(start, end + 1));
    }

    throw FormatException("Invalid JSON: ${s.substring(0, s.length > 120 ? 120 : s.length)}");
  }
}

