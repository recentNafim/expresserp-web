import '../models/erp_task_info.dart';
import '../models/local_ai_message.dart';

abstract final class ConversationHelper {
  static bool isGreetingMessage(String text) {
    final value = text.trim().toLowerCase();
    const greetings = <String>[
      'hi', 'hii', 'hiii', 'hello', 'hey',
      'good morning', 'good afternoon', 'good evening',
      'salam', 'assalamu alaikum', 'assalamualaikum',
      'হাই', 'হ্যালো', 'সালাম', 'আসসালামু আলাইকুম',
    ];

    return greetings.any(
      (greeting) =>
          value == greeting ||
          value.startsWith('$greeting ') ||
          value.startsWith('$greeting,') ||
          value.startsWith('$greeting!'),
    );
  }

  static bool isPositiveWellbeingReply(String text) {
    final value = text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[.!?,]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');

    const positiveReplies = <String>[
      'fine', 'good', 'great', 'very good', 'very well',
      'i am fine', "i'm fine", 'im fine',
      'i am good', "i'm good", 'im good',
      'doing good', 'doing well', 'pretty good', 'not bad',
      'awesome', 'all good',
      'valo', 'bhalo', 'valo achi', 'bhalo achi',
      'ami valo achi', 'ami bhalo achi',
      'alhamdulillah', 'alhamdulillah valo', 'alhamdulillah bhalo',
      'motamoti valo', 'motamoti bhalo',
      'ভালো', 'ভাল', 'ভালো আছি', 'ভাল আছি',
      'আমি ভালো আছি', 'আমি ভাল আছি',
      'আলহামদুলিল্লাহ', 'আলহামদুলিল্লাহ ভালো', 'আলহামদুলিল্লাহ ভাল',
      'আলহামদুলিল্লাহ ভালো আছি', 'আলহামদুলিল্লাহ ভাল আছি',
    ];

    return positiveReplies.any(
      (reply) => value == reply || value.startsWith('$reply '),
    );
  }

  static bool hasRecentGreetingOrWellbeingContext(
    List<LocalAiMessage> messages,
  ) {
    if (messages.isEmpty) return false;

    final start = messages.length > 8 ? messages.length - 8 : 0;
    final recent = messages.sublist(start);

    for (final message in recent.reversed) {
      final value = message.text.trim().toLowerCase();

      if (message.role == 'user' && isGreetingMessage(message.text)) {
        return true;
      }

      if (message.role == 'assistant') {
        const wellbeingPhrases = <String>[
          'how are you',
          'how are you doing',
          'how have you been',
          'kemon acho',
          'kemon asen',
          'kemon achen',
          'ki obostha',
          'কেমন আছ',
          'কেমন আছেন',
          'কী অবস্থা',
          'কি অবস্থা',
        ];

        if (wellbeingPhrases.any(value.contains)) return true;
      }
    }

    return false;
  }

  static bool assistantReplyMentionsTaskData(
    String reply,
    List<ErpTaskInfo> tasks,
  ) {
    final value = reply.toLowerCase();

    if (value.contains('pending task') ||
        value.contains('pending kaj') ||
        value.contains('overdue') ||
        value.contains('task ache') ||
        value.contains('task আছে') ||
        value.contains('কাজ বাকি') ||
        value.contains('বাকি কাজ') ||
        value.contains('পেন্ডিং')) {
      return true;
    }

    for (final task in tasks.take(5)) {
      final name = task.taskName.trim().toLowerCase();
      if (name.isNotEmpty && value.contains(name)) return true;
    }

    return false;
  }

  static bool containsBanglaScript(String text) {
    return RegExp(r'[\u0980-\u09FF]').hasMatch(text);
  }

  static bool looksBanglish(String text) {
    final value = text.toLowerCase();
    const banglishWords = <String>[
      'ami', 'amar', 'valo', 'bhalo', 'achi', 'asen', 'achen', 'kemon',
      'ki', 'kaj', 'task gula', 'task gulo', 'alhamdulillah', 'thik',
    ];

    return banglishWords.any(
      (word) =>
          value == word ||
          value.startsWith('$word ') ||
          value.contains(' $word ') ||
          value.endsWith(' $word'),
    );
  }

  static String buildTaskFallbackMessage(
    String userText,
    List<ErpTaskInfo> tasks,
  ) {
    final overdueCount = tasks
        .where((task) => task.taskStatus.toLowerCase().contains('over'))
        .length;

    if (tasks.isEmpty) {
      if (containsBanglaScript(userText)) {
        return 'আর তোমার নামে বর্তমানে কোনো pending ERP task পাওয়া যায়নি।';
      }
      if (looksBanglish(userText)) {
        return 'Ar tomar name ekhon kono pending ERP task pawa jayni.';
      }
      return 'Also, there are currently no pending ERP tasks listed for you.';
    }

    final taskNames = tasks
        .take(3)
        .map((task) => task.taskName.trim())
        .where((name) => name.isNotEmpty)
        .join(', ');

    if (containsBanglaScript(userText)) {
      final overdueText = overdueCount > 0
          ? ' এর মধ্যে $overdueCountটি overdue।'
          : '।';
      return 'আর তোমার ${tasks.length}টি pending ERP task আছে$overdueText '
          '${taskNames.isEmpty ? '' : 'Priority task: $taskNames।'}';
    }

    if (looksBanglish(userText)) {
      final overdueText = overdueCount > 0
          ? ', er moddhe $overdueCount ta overdue'
          : '';
      return 'Ar tomar ${tasks.length} ta pending ERP task ache$overdueText. '
          '${taskNames.isEmpty ? '' : 'Priority te ache: $taskNames.'}';
    }

    final overdueText = overdueCount > 0 ? ', with $overdueCount overdue' : '';
    return 'You also have ${tasks.length} pending ERP task'
        '${tasks.length == 1 ? '' : 's'}$overdueText. '
        '${taskNames.isEmpty ? '' : 'Priority: $taskNames.'}';
  }

  static bool looksLikeTaskQuery(String text) {
    final value = text.toLowerCase();
    const taskWords = <String>[
      'pending task', 'pending tasks', 'my task', 'my tasks',
      'task list', 'overdue task', 'overdue tasks',
      'amar task', 'amar kaj', 'pending kaj', 'task gula', 'task gulo',
      'কাজ বাকি', 'বাকি কাজ', 'আমার কাজ', 'আমার টাস্ক',
      'পেন্ডিং টাস্ক', 'টাস্ক লিস্ট',
    ];
    return taskWords.any(value.contains);
  }


  static bool wantsDetailedTaskData(String text) {
    final value = text.toLowerCase();
    const detailSignals = <String>[
      'all task', 'all tasks', 'full task', 'task details', 'details',
      'shob task', 'sob task', 'details dao', 'detail dao',
      'সব টাস্ক', 'সব কাজ', 'বিস্তারিত', 'ডিটেইল',
    ];
    return detailSignals.any(value.contains);
  }

  static String shortTaskDate(String rawDate) {
    if (rawDate.trim().isEmpty) return '';
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;

    final year = parsed.year.toString().padLeft(4, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    final day = parsed.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
