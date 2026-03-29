




import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/display_room.dart';

class DisplayRoomService {
  static const String roomUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/order';

  Future<List<DisplayRoom>> fetchRooms() async {
    final uri = Uri.parse(roomUrl);

    final resp = await http.get(
      uri,
      headers: const {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ).timeout(const Duration(seconds: 60));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Display_Room2/order failed: HTTP ${resp.statusCode}");
    }

    final body = resp.body.trim();
    if (body.startsWith('<')) {
      throw Exception("Display_Room2/order returned HTML (ORDS error page).");
    }

    final decoded = jsonDecode(body);
    List<dynamic> rows = [];

    if (decoded is Map && decoded['data'] is List) {
      rows = decoded['data'];
    } else if (decoded is List) {
      rows = decoded;
    }

    return rows
        .whereType<Map>()
        .map((e) => DisplayRoom.fromJson(e.cast<String, dynamic>()))
        .where((r) => r.roomNo.isNotEmpty)
        .toList();
  }
}