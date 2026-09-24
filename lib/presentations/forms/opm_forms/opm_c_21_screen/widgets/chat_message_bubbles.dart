import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class SentMessage extends StatelessWidget {
  const SentMessage({
    super.key,
    required this.message,
    required this.time,
  });

  final String message;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
              border: Border.all(
                color: Colors.grey.withOpacity(0.4),
                width: 0.5,
              ),
              color: appTheme.primary,
            ),
            child: SelectableText(
              message,
              textAlign: TextAlign.left,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                color: appTheme.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: textTheme.bodySmall?.copyWith(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class ReceivedMessage extends StatelessWidget {
  const ReceivedMessage({
    super.key,
    required this.message,
    required this.time,
    this.isGenerating = false,
    this.streamingMessage,
  });

  final String message;
  final String time;
  final bool isGenerating;

  /// When supplied, only the assistant text subtree rebuilds while tokens stream.
  /// The parent screen/ListView does not need a setState for every UI flush.
  final ValueListenable<String>? streamingMessage;

  @override
  Widget build(BuildContext context) {
    Widget buildText(String value) {
      final visibleMessage =
          value.isEmpty && isGenerating ? 'Thinking...' : value;

      return SelectableText(
        visibleMessage,
        style: textTheme.bodyMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 330),
            margin: const EdgeInsets.only(right: 10, left: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
              border: Border.all(
                color: Colors.grey.withOpacity(0.4),
                width: 0.5,
              ),
              color: appTheme.white,
            ),
            child: streamingMessage == null
                ? buildText(message)
                : ValueListenableBuilder<String>(
                    valueListenable: streamingMessage!,
                    builder: (_, value, __) => buildText(value),
                  ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(
              time,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
