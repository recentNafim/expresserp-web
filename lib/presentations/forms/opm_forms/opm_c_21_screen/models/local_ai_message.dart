class LocalAiMessage {
  LocalAiMessage({
    required this.role,
    required this.text,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  final String role;
  String text;
  final DateTime time;
}
