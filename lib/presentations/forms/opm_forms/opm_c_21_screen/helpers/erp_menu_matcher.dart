import '../models/erp_menu_route.dart';

abstract final class ErpMenuMatcher {
  static bool looksLikeNavigationRequest(String value) {
    final text = value.toLowerCase();
    const navigationWords = <String>[
      'open ', 'open koro', 'open kor', 'go to', 'goto', 'navigate',
      'take me', 'take me to', 'take to', 'bring me', 'bring me to',
      'bring to', 'bring me into', 'bring me on', 'page e jao',
      'page a jao', 'page e nao', 'page a nao', 'page e nia jao',
      'page a nia jao', 'page e niye jao', 'page a niye jao',
      'screen e jao', 'screen a jao', 'form e jao', 'form a jao',
      'dhuko', 'khulo', 'খুলো', 'ওপেন', 'নিয়ে যাও', 'নিয়া যাও', 'যাও',
    ];
    return navigationWords.any(text.contains);
  }

  static String normalizeMenuText(String value) {
    return value
        .toLowerCase()
        .replaceAll('&', ' and ')
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static Set<String> menuTokens(String value) {
    const ignored = <String>{
      'open', 'koro', 'kor', 'page', 'screen', 'form', 'go', 'to', 'take',
      'bring', 'me', 'into', 'on', 'navigate', 'jao', 'nao', 'nia', 'niye',
      'the', 'please', 'amar', 'amake', 'e', 'a', 'c',
    };

    return normalizeMenuText(value)
        .split(' ')
        .where(
          (token) => token.isNotEmpty && token.length > 1 && !ignored.contains(token),
        )
        .toSet();
  }

  static double menuMatchScore(String userText, ErpMenuRoute menu) {
    final query = normalizeMenuText(userText);
    final menuName = normalizeMenuText(menu.menuName);
    final route = normalizeMenuText(menu.route);
    final module = normalizeMenuText(menu.moduleName);
    final parent = normalizeMenuText(menu.parentMenuName);

    var score = 0.0;
    if (route.isNotEmpty && query.contains(route)) score += 1000;
    if (menuName.isNotEmpty && query.contains(menuName)) {
      score += 700 + menuName.length;
    }
    if (query == menuName) score += 1000;

    final queryTokens = menuTokens(userText);
    final menuTokenSet = menuTokens(
      '${menu.menuName} ${menu.moduleName} ${menu.parentMenuName}',
    );

    if (queryTokens.isNotEmpty && menuTokenSet.isNotEmpty) {
      final overlap = queryTokens.intersection(menuTokenSet).length;
      score += overlap * 80;
      score += (overlap / menuTokenSet.length) * 120;
      score += (overlap / queryTokens.length) * 180;
    }

    if (module.isNotEmpty && query.contains(module)) score += 40;
    if (parent.isNotEmpty && query.contains(parent)) score += 30;
    return score;
  }

  static List<ErpMenuRoute> rankMenuCandidates(
    String userText,
    List<ErpMenuRoute> menus, {
    int limit = 8,
  }) {
    final scored = menus
        .map((menu) => MapEntry(menu, menuMatchScore(userText, menu)))
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return scored.take(limit).map((entry) => entry.key).toList();
  }

  static ErpMenuRoute? findConfidentDirectMenu(
    String userText,
    List<ErpMenuRoute> menus,
  ) {
    if (!looksLikeNavigationRequest(userText) || menus.isEmpty) return null;

    final query = normalizeMenuText(userText);
    for (final menu in menus) {
      final route = normalizeMenuText(menu.route);
      if (route.isNotEmpty && query.contains(route)) return menu;
    }

    final exactNameMatches = menus.where((menu) {
      final name = normalizeMenuText(menu.menuName);
      return name.isNotEmpty && query.contains(name);
    }).toList()
      ..sort(
        (a, b) => normalizeMenuText(b.menuName)
            .length
            .compareTo(normalizeMenuText(a.menuName).length),
      );

    if (exactNameMatches.isNotEmpty) return exactNameMatches.first;

    final scored = menus
        .map((menu) => MapEntry(menu, menuMatchScore(userText, menu)))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (scored.isEmpty || scored.first.value < 180) return null;
    if (scored.length == 1) return scored.first.key;
    if (scored.first.value - scored[1].value >= 90) return scored.first.key;
    return null;
  }

  static List<ErpMenuRoute> findSuggestionsForText(
    String value,
    List<ErpMenuRoute> menus, {
    int limit = 8,
  }) {
    final query = normalizeMenuText(value);
    if (query.isEmpty || menus.isEmpty) return const [];

    final queryTokens = menuTokens(value);
    final scored = <MapEntry<ErpMenuRoute, double>>[];

    for (final menu in menus) {
      final menuName = normalizeMenuText(menu.menuName);
      final module = normalizeMenuText(menu.moduleName);
      final parent = normalizeMenuText(menu.parentMenuName);
      final route = normalizeMenuText(menu.route);

      var score = 0.0;
      if (menuName == query) {
        score += 1000;
      } else if (menuName.startsWith(query)) {
        score += 700;
      } else if (menuName.contains(query)) {
        score += 500;
      } else if (query.contains(menuName)) {
        score += 450;
      }

      if (route == query || route.contains(query)) score += 800;

      if (queryTokens.isNotEmpty) {
        final menuTokenSet = menuTokens(
          '${menu.menuName} ${menu.moduleName} ${menu.parentMenuName}',
        );
        final overlap = queryTokens.intersection(menuTokenSet).length;
        if (overlap > 0) {
          score += overlap * 120;
          score += (overlap / queryTokens.length) * 140;
        }
      }

      if (module == query || parent == query) score += 80;
      if (score >= 180) scored.add(MapEntry(menu, score));
    }

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(limit).map((entry) => entry.key).toList();
  }

  static String? extractExplicitNavigationTarget(String userText) {
    final value = userText.trim();
    final lower = value.toLowerCase();

    const prefixes = <String>[
      'open ', 'go to ', 'goto ', 'navigate to ', 'take me to ',
      'bring me to ', 'page e jao ', 'page a jao ', 'page e nao ',
      'page a nao ', 'page e nia jao ', 'page a nia jao ',
      'page e niye jao ', 'page a niye jao ', 'screen e jao ',
      'screen a jao ', 'form e jao ', 'form a jao ',
    ];

    for (final prefix in prefixes) {
      if (lower.startsWith(prefix)) {
        final target = value.substring(prefix.length).trim();
        return target.isEmpty ? null : target;
      }
    }
    return null;
  }

  static ErpMenuRoute? findExactExplicitMenu(
    String userText,
    List<ErpMenuRoute> menus,
  ) {
    final target = extractExplicitNavigationTarget(userText);
    if (target == null || menus.isEmpty) return null;

    final normalizedTarget = normalizeMenuText(target);
    for (final menu in menus) {
      if (normalizeMenuText(menu.menuName) == normalizedTarget) return menu;
      if (normalizeMenuText(menu.route) == normalizedTarget) return menu;
    }
    return null;
  }

  static List<ErpMenuRoute> findExplicitTargetSuggestions(
    String userText,
    List<ErpMenuRoute> menus, {
    int limit = 5,
  }) {
    final target = extractExplicitNavigationTarget(userText);
    if (target == null || target.trim().isEmpty) return const [];

    final q = normalizeMenuText(target);
    final matches = menus.where((menu) {
      final name = normalizeMenuText(menu.menuName);
      return name.contains(q) || q.contains(name);
    }).toList()
      ..sort(
        (a, b) => a.menuName.toLowerCase().compareTo(b.menuName.toLowerCase()),
      );

    return matches.take(limit).toList();
  }

  static ErpMenuRoute? menuByRoute(
    String route,
    List<ErpMenuRoute> menus,
  ) {
    final normalized = route.toUpperCase();
    for (final menu in menus) {
      if (menu.route.toUpperCase() == normalized) return menu;
    }
    return null;
  }
}
