//
//
//
//
//
// import 'dart:convert';
//
// import 'package:http/http.dart' as http;
//
// import '../models/display_room.dart';
//
// class DisplayRoomService {
//   static const String roomUrl =
//       'https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/order';
//
//   Future<List<DisplayRoom>> fetchRooms() async {
//     final uri = Uri.parse(roomUrl);
//
//     final resp = await http.get(
//       uri,
//       headers: const {
//         "Accept": "application/json",
//         "Content-Type": "application/json",
//       },
//     ).timeout(const Duration(seconds: 60));
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("Display_Room2/order failed: HTTP ${resp.statusCode}");
//     }
//
//     final body = resp.body.trim();
//     if (body.startsWith('<')) {
//       throw Exception("Display_Room2/order returned HTML (ORDS error page).");
//     }
//
//     final decoded = jsonDecode(body);
//     List<dynamic> rows = [];
//
//     if (decoded is Map && decoded['data'] is List) {
//       rows = decoded['data'];
//     } else if (decoded is List) {
//       rows = decoded;
//     }
//
//     return rows
//         .whereType<Map>()
//         .map((e) => DisplayRoom.fromJson(e.cast<String, dynamic>()))
//         .where((r) => r.roomNo.isNotEmpty)
//         .toList();
//   }
// }




import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';

import '../models/display_room.dart';

class DisplayRoomService {
  late final AppConfig _config;
  late final String _baseUrl;

  DisplayRoomService() {
    _config = getService<AppConfig>();
    _baseUrl = _normalizeRproBaseUrl(_config.baseUrl);
  }

  String _normalizeRproBaseUrl(String rawBaseUrl) {
    var baseUrl = rawBaseUrl.trim();

    // Remove trailing slash
    baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');

    // Jodi already /ords/rpro thake
    if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
      return baseUrl;
    }

    // Jodi only host thake
    return '$baseUrl/ords/rpro';
  }

  Future<List<DisplayRoom>> fetchRooms() async {
    final uri = Uri.parse(
      '$_baseUrl/Display_Room2/order',
    );

    print('==========================================');
    print('Display Room RAW BASE URL => ${_config.baseUrl}');
    print('Display Room FINAL URL    => $uri');
    print('==========================================');

    final resp = await http.get(
      uri,
      headers: const {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ).timeout(
      const Duration(seconds: 60),
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception(
        "Display_Room2/order failed: HTTP ${resp.statusCode}",
      );
    }

    final body = resp.body.trim();

    if (body.startsWith('<')) {
      throw Exception(
        "Display_Room2/order returned HTML (ORDS error page).",
      );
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
        .map(
          (e) => DisplayRoom.fromJson(
        e.cast<String, dynamic>(),
      ),
    )
        .where(
          (r) => r.roomNo.isNotEmpty,
    )
        .toList();
  }
}

