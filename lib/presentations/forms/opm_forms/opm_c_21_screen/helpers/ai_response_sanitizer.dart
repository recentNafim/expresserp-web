abstract final class AiResponseSanitizer {
  static String finalAnswerOnly(String raw) {
    if (raw.isEmpty) return '';

    var text = raw;

    text = text.replaceAll(
      RegExp(
        r'<think\b[^>]*>.*?</think\s*>',
        caseSensitive: false,
        dotAll: true,
      ),
      '',
    );

    text = text.replaceAll(
      RegExp(
        r'<analysis\b[^>]*>.*?</analysis\s*>',
        caseSensitive: false,
        dotAll: true,
      ),
      '',
    );

    final lower = text.toLowerCase();
    final thinkOpen = lower.lastIndexOf('<think');
    final thinkClose = lower.lastIndexOf('</think');
    final analysisOpen = lower.lastIndexOf('<analysis');
    final analysisClose = lower.lastIndexOf('</analysis');

    int? cutAt;
    if (thinkOpen >= 0 && thinkOpen > thinkClose) cutAt = thinkOpen;
    if (analysisOpen >= 0 && analysisOpen > analysisClose) {
      if (cutAt == null || analysisOpen < cutAt) cutAt = analysisOpen;
    }

    if (cutAt != null) text = text.substring(0, cutAt);

    text = text
        .replaceAll(RegExp(r'</?think\b[^>]*>', caseSensitive: false), '')
        .replaceAll(RegExp(r'</?analysis\b[^>]*>', caseSensitive: false), '');

    return text.trim();
  }
}
