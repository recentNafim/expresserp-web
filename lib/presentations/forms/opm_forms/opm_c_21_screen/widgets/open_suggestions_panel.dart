import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import '../models/erp_menu_route.dart';

class OpenSuggestionsPanel extends StatelessWidget {
  const OpenSuggestionsPanel({
    super.key,
    required this.visible,
    required this.suggestions,
    required this.onSelected,
  });

  final bool visible;
  final List<ErpMenuRoute> suggestions;
  final ValueChanged<ErpMenuRoute> onSelected;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 250),
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appTheme.primary.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final menu = suggestions[index];
          return ListTile(
            dense: true,
            leading: Icon(
              Icons.arrow_outward_rounded,
              color: appTheme.primary,
            ),
            title: Text(
              menu.menuName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => onSelected(menu),
          );
        },
      ),
    );
  }
}
