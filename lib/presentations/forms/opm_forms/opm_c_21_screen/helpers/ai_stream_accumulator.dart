import '../config/ai_performance_config.dart';
import 'ai_response_sanitizer.dart';

class AiStreamAccumulator {
  StringBuffer _buffer = StringBuffer();
  DateTime _lastUiFlush = DateTime.fromMillisecondsSinceEpoch(0);

  void reset() {
    _buffer = StringBuffer();
    _lastUiFlush = DateTime.fromMillisecondsSinceEpoch(0);
  }

  void add(String token) {
    _buffer.write(token);
  }

  bool get shouldFlushUi {
    final now = DateTime.now();
    return now.difference(_lastUiFlush) >=
        AiPerformanceConfig.streamUiInterval;
  }

  String flushVisible() {
    _lastUiFlush = DateTime.now();
    return AiResponseSanitizer.finalAnswerOnly(_buffer.toString());
  }

  String finalizeVisible() {
    return AiResponseSanitizer.finalAnswerOnly(_buffer.toString());
  }
}
