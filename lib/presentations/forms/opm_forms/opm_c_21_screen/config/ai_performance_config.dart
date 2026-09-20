abstract final class AiPerformanceConfig {
  // Smaller context/history = less prompt-evaluation work for local GGUF models.
  static const int contextSize = 3072;
  static const int maxHistoryMessages = 4;
  static const int maxTokens = 256;

  // Reduce web retrieval payload/latency when a live lookup is actually needed.
  static const int webMaxResults = 2;
  static const int webMaxPageCharacters = 3000;
  static const int webMaxTotalContextCharacters = 4500;
  static const Duration webTimeout = Duration(seconds: 8);

  // Do not rebuild/scroll the entire chat widget for every generated token.
  static const Duration streamUiInterval = Duration(milliseconds: 40);

  // Reuse the latest ERP task result for short follow-up conversations.
  static const Duration taskCacheTtl = Duration(seconds: 45);
}
