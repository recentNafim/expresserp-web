import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/ai_performance_config.dart';
import '../models/erp_task_info.dart';

class ErpTaskService {
  ErpTaskService();

  static const String taskApiUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/taskapi/taskupdt';

  final Map<String, _TaskCacheEntry> _cache = <String, _TaskCacheEntry>{};

  Future<List<ErpTaskInfo>> fetchPendingTasks(
    String userId, {
    bool forceRefresh = false,
  }) async {
    final now = DateTime.now();
    final cached = _cache[userId];

    if (!forceRefresh &&
        cached != null &&
        now.difference(cached.loadedAt) < AiPerformanceConfig.taskCacheTtl) {
      return cached.tasks;
    }

    final response = await http
        .post(
          Uri.parse(taskApiUrl),
          headers: const <String, String>{
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(<String, dynamic>{'userid': userId}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw HttpException(
        'Task API returned HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid task API response.');
    }

    final statusCode = int.tryParse(decoded['status_code']?.toString() ?? '');
    if (statusCode != 200) {
      throw Exception(
        decoded['message']?.toString() ?? 'Task API request failed.',
      );
    }

    final parsedTasks = <ErpTaskInfo>[];
    final rawTasks = decoded['task_info'];

    if (rawTasks is List) {
      for (final rawTask in rawTasks) {
        if (rawTask is! Map) continue;
        final task = ErpTaskInfo.fromJson(
          Map<String, dynamic>.from(rawTask),
        );
        if (task.taskName.isEmpty) continue;
        if (!_isPendingTaskStatus(task.taskStatus)) continue;
        parsedTasks.add(task);
      }
    }

    parsedTasks.sort((a, b) {
      final aOverdue = a.taskStatus.toLowerCase().contains('over');
      final bOverdue = b.taskStatus.toLowerCase().contains('over');
      if (aOverdue != bOverdue) return aOverdue ? -1 : 1;

      final aDate = _taskDueDate(a);
      final bDate = _taskDueDate(b);
      if (aDate != null && bDate != null) return aDate.compareTo(bDate);
      if (aDate != null) return -1;
      if (bDate != null) return 1;
      return a.taskName.compareTo(b.taskName);
    });

    final immutable = List<ErpTaskInfo>.unmodifiable(parsedTasks);
    _cache[userId] = _TaskCacheEntry(tasks: immutable, loadedAt: now);
    return immutable;
  }

  void clearCache([String? userId]) {
    if (userId == null) {
      _cache.clear();
    } else {
      _cache.remove(userId);
    }
  }

  bool _isPendingTaskStatus(String status) {
    final value = status
        .trim()
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');

    const completedStatuses = <String>{
      'completed',
      'complete',
      'done',
      'closed',
      'finished',
      'cancelled',
      'canceled',
    };

    return !completedStatuses.contains(value);
  }

  DateTime? _taskDueDate(ErpTaskInfo task) {
    if (task.completionDate.isEmpty) return null;
    return DateTime.tryParse(task.completionDate);
  }
}

class _TaskCacheEntry {
  const _TaskCacheEntry({
    required this.tasks,
    required this.loadedAt,
  });

  final List<ErpTaskInfo> tasks;
  final DateTime loadedAt;
}
