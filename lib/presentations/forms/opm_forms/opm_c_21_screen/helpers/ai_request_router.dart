import 'package:flutter_gpt_engine/flutter_gpt_engine.dart';

abstract final class AiRequestRouter {
  static WebSearchMode webSearchMode({
    required String userText,
    required bool taskTurn,
    required bool navigationTurn,
  }) {
    if (taskTurn || navigationTurn) return WebSearchMode.never;

    final value = userText.trim().toLowerCase();
    if (value.isEmpty) return WebSearchMode.never;

    // Explicit requests to browse/search or questions that are commonly stale.
    const webSignals = <String>[
      'search web', 'web search', 'search online', 'google ', 'internet ',
      'website', 'link', 'source', 'latest', 'current', 'today', 'now',
      'recent', 'news', 'price', 'rate', 'weather', 'version', 'release',
      'update', 'exchange rate', 'stock price', 'ceo', 'president',
      'prime minister', 'chairman', 'minister', 'governor', 'who runs',
      'সর্বশেষ', 'বর্তমান', 'বর্তমানে', 'আজ', 'এখন', 'খবর', 'দাম', 'রেট',
      'আবহাওয়া', 'আপডেট',
      'ekhon', 'ajke', 'latest ta', 'current ta', 'dam koto', 'rate koto',
    ];

    if (webSignals.any(value.contains)) return WebSearchMode.auto;

    // URL/domain-like input should stay eligible for directUrlFetch.
    if (value.contains('http://') ||
        value.contains('https://') ||
        RegExp(r'\b[a-z0-9-]+\.(com|org|net|io|dev|app|bd)\b')
            .hasMatch(value)) {
      return WebSearchMode.auto;
    }

    // Fast path for normal conversation/general knowledge: no web classifier /
    // retrieval delay, generate directly with the local model.
    return WebSearchMode.never;
  }
}
