


import 'package:flutter/material.dart';

class SearchableBottomSheetField<T> extends StatelessWidget {
  const SearchableBottomSheetField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.itemTitle,
    required this.itemKey,
    required this.queryMatch,
    required this.searchHint,
    this.validator,
    this.isLoading = false,
    this.loadErrorText,
    this.onRetry,
    this.sheetHeightFactor = 0.65,
  });

  final String label;
  final String placeholder;

  final List<T> items;
  final T? value;

  final ValueChanged<T?> onChanged;

  final String Function(T) itemTitle;
  final String Function(T) itemKey;
  final bool Function(T item, String query) queryMatch;

  final String searchHint;

  final FormFieldValidator<T>? validator;

  final bool isLoading;
  final String? loadErrorText;
  final VoidCallback? onRetry;

  final double sheetHeightFactor;

  Future<T?> _openPicker(BuildContext context) async {
    final all = List<T>.from(items);
    final searchCtrl = TextEditingController();

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        List<T> filtered = all;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            void doFilter(String q) {
              final query = q.toLowerCase().trim();
              setModalState(() {
                if (query.isEmpty) {
                  filtered = all;
                } else {
                  filtered = all.where((e) => queryMatch(e, query)).toList();
                }
              });
            }

            final selectedKey = value == null ? "" : itemKey(value as T);

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 12,
              ),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * sheetHeightFactor,
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      width: 48,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade400,
                      ),
                    ),
                    TextField(
                      controller: searchCtrl,
                      onChanged: doFilter,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: searchHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text("No data found"))
                          : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final d = filtered[i];
                          final title = itemTitle(d);
                          final isSelected = itemKey(d) == selectedKey;

                          return ListTile(
                            title: Text(title),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle,
                                color: Colors.green)
                                : null,
                            onTap: () => Navigator.pop(ctx, d),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final disableTap = (items.isEmpty && loadErrorText != null) || isLoading;

    return FormField<T>(
      validator: validator,
      builder: (state) {
        final displayText = value == null ? placeholder : itemTitle(value as T);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: disableTap
                  ? null
                  : () async {
                final picked = await _openPicker(context);
                if (picked != null) {
                  state.didChange(picked);
                  onChanged(picked);
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: label,
                  isDense: true,
                  border: const OutlineInputBorder(),
                  errorText: state.errorText,
                  suffixIcon: isLoading
                      ? const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                      : const Icon(Icons.arrow_drop_down),
                ),
                child: Text(
                  displayText,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (loadErrorText != null) ...[
              const SizedBox(height: 6),
              Text(
                loadErrorText!,
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
              const SizedBox(height: 6),
              if (onRetry != null)
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                ),
            ],
          ],
        );
      },
    );
  }
}