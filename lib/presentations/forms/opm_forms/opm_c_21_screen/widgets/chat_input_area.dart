import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class ChatInputArea extends StatelessWidget {
  const ChatInputArea({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.modelLoaded,
    required this.downloadingModel,
    required this.generating,
    required this.onSend,
    required this.micButton,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool modelLoaded;
  final bool downloadingModel;
  final bool generating;
  final VoidCallback onSend;
  final Widget micButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        10,
        10,
        10,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      color: const Color.fromRGBO(179, 214, 246, 0.16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: CommonTextFieldWidget(
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.left,
              hintText: modelLoaded
                  ? 'Ask Express ERP AI...'
                  : downloadingModel
                      ? 'Downloading AI model...'
                      : 'Preparing local AI model...',
              maxLines: 3,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: generating ? null : onSend,
                    child: Container(
                      margin: const EdgeInsets.only(right: 5, left: 5),
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: generating ? Colors.grey : appTheme.primary,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.send,
                          color: appTheme.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              fillColor: appTheme.white,
              filled: true,
            ),
          ),
          micButton,
        ],
      ),
    );
  }
}
