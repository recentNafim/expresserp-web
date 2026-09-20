import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/erp_menu_route.dart';

class ErpMenuService {
  const ErpMenuService();

  Uri buildUserMenuUri(String baseUrl) {
    final base = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final lower = base.toLowerCase();

    final fullUrl = lower.endsWith('/ords/rpro')
        ? '$base/batch/usermenu'
        : '$base/ords/rpro/batch/usermenu';

    return Uri.parse(fullUrl);
  }

  Future<List<ErpMenuRoute>> fetchUserMenus({
    required String baseUrl,
    required String userId,
  }) async {
    final userMenuUri = buildUserMenuUri(baseUrl);

    final response = await http
        .post(
          userMenuUri,
          headers: const <String, String>{
            'Content-Type': 'application/json',
          },
          body: jsonEncode(<String, dynamic>{'userid': userId}),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      throw HttpException(
        'User menu API returned HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid user menu response.');
    }

    final statusCode = int.tryParse(decoded['status_code']?.toString() ?? '');
    if (statusCode != null && statusCode != 200) {
      throw Exception(
        decoded['message']?.toString() ?? 'User menu request failed.',
      );
    }

    final parsedMenus = <ErpMenuRoute>[];
    final modules = decoded['user_menu_items'];

    if (modules is List) {
      for (final moduleValue in modules) {
        if (moduleValue is! Map) continue;

        final module = Map<String, dynamic>.from(moduleValue);
        final moduleName = module['module_name']?.toString().trim() ?? '';
        final parentMenus = module['user_pmenu_items'];
        if (parentMenus is! List) continue;

        for (final parentValue in parentMenus) {
          if (parentValue is! Map) continue;

          final parent = Map<String, dynamic>.from(parentValue);
          final parentName = parent['MENU_NAME']?.toString().trim() ?? '';
          final childMenus = parent['user_cmenu_items'];
          if (childMenus is! List) continue;

          for (final childValue in childMenus) {
            if (childValue is! Map) continue;

            final child = Map<String, dynamic>.from(childValue);
            final menuName = child['MENU_NAME']?.toString().trim() ?? '';
            final route = child['LINK_ADDRS']?.toString().trim() ?? '';
            if (menuName.isEmpty || route.isEmpty) continue;

            parsedMenus.add(
              ErpMenuRoute(
                moduleName: moduleName,
                parentMenuName: parentName,
                menuName: menuName,
                route: route.toUpperCase(),
              ),
            );
          }
        }
      }
    }

    final uniqueByRoute = <String, ErpMenuRoute>{};
    for (final menu in parsedMenus) {
      uniqueByRoute.putIfAbsent(menu.route, () => menu);
    }

    return uniqueByRoute.values.toList();
  }
}
