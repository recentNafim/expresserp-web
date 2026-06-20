

import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

class OpmC45Screen extends StatelessWidget {
  const OpmC45Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-45-SCREEN";
  static const String routePath = "/OPM-C-45-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC45Body(fromName: fromName);
  }
}

class _OpmC45Body extends StatefulWidget {
  const _OpmC45Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC45Body> createState() => _OpmC45BodyState();
}

class _OpmC45BodyState extends State<_OpmC45Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _marketSizeController = TextEditingController();
  final TextEditingController _marketShareController = TextEditingController();

  String? _selectedMarketName;
  String? _selectedProductCompanyName;
  String? _selectedProductGroup;
  String? _selectedProductList;

  final List<String> _marketNameList = [];
  final List<String> _productCompanyNameList = [];
  final List<String> _productGroupList = [];
  final List<String> _productList = [];

  ButtonStyle get _positiveButtonStyle {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
    );
  }

  @override
  void dispose() {
    _marketSizeController.dispose();
    _marketShareController.dispose();
    super.dispose();
  }

  bool _containsIgnoreCase(List<String> items, String value) {
    return items.any(
          (item) => item.trim().toLowerCase() == value.trim().toLowerCase(),
    );
  }

  Future<String?> _showSelectorBottomSheet({
    required String title,
    required List<String> items,
  }) async {
    final GlobalKey<FormState> addFormKey = GlobalKey<FormState>();
    String newItemText = "";
    bool showAddOption = false;

    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, sheetSetState) {
            final mediaQuery = MediaQuery.of(sheetContext);

            final double keyboardBottom = mediaQuery.viewInsets.bottom;
            final double systemBottom = mediaQuery.viewPadding.bottom;

            final double bottomPadding = keyboardBottom > 0
                ? keyboardBottom + 20
                : systemBottom + 36;

            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: bottomPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    if (items.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.35),
                          ),
                        ),
                        child: const Text(
                          "No item found. Please add new item.",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 240,
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final item = items[index];

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                item,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: () {
                                Navigator.of(sheetContext).pop(item);
                              },
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: _positiveButtonStyle,
                        onPressed: () {
                          sheetSetState(() {
                            showAddOption = !showAddOption;
                          });
                        },
                        icon: Icon(
                          showAddOption ? Icons.close : Icons.add,
                          color: Colors.white,
                        ),
                        label: Text(
                          showAddOption ? "Close Add Option" : "Add New",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    if (showAddOption) ...[
                      const SizedBox(height: 14),

                      Form(
                        key: addFormKey,
                        child: TextFormField(
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText: "Enter $title",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                          ),
                          onChanged: (value) {
                            newItemText = value.trim();
                          },
                          validator: (value) {
                            final text = value?.trim() ?? "";

                            if (text.isEmpty) {
                              return "Name is required";
                            }

                            if (_containsIgnoreCase(items, text)) {
                              return "This item already exists";
                            }

                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: _positiveButtonStyle,
                          onPressed: () {
                            if (addFormKey.currentState!.validate()) {
                              Navigator.of(sheetContext).pop(newItemText);
                            }
                          },
                          icon: const Icon(
                            Icons.check,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Add & Select",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openSelector({
    required String title,
    required List<String> itemList,
    required void Function(String value) onSelected,
  }) async {
    FocusScope.of(context).unfocus();

    final selectedItem = await _showSelectorBottomSheet(
      title: title,
      items: List<String>.from(itemList),
    );

    if (!mounted) return;

    if (selectedItem == null || selectedItem.trim().isEmpty) return;

    final cleanItem = selectedItem.trim();

    setState(() {
      if (!_containsIgnoreCase(itemList, cleanItem)) {
        itemList.add(cleanItem);
      }

      onSelected(cleanItem);
    });
  }

  Widget _buildAddableSelectorField({
    required String label,
    required String? selectedValue,
    required List<String> items,
    required VoidCallback onTap,
  }) {
    return FormField<String>(
      key: ValueKey("$label-$selectedValue-${items.length}"),
      initialValue: selectedValue,
      validator: (_) {
        if (selectedValue == null || selectedValue.trim().isEmpty) {
          return "$label is required";
        }
        return null;
      },
      builder: (fieldState) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              errorText: fieldState.errorText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedValue == null || selectedValue.trim().isEmpty
                        ? "Select $label"
                        : selectedValue,
                    style: TextStyle(
                      color: selectedValue == null || selectedValue.trim().isEmpty
                          ? Colors.black54
                          : Colors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNumberField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      validator: (value) {
        final text = value?.trim() ?? "";

        if (text.isEmpty) {
          return "$label is required";
        }

        final number = double.tryParse(text.replaceAll(",", ""));

        if (number == null) {
          return "Enter valid number";
        }

        return null;
      },
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> formData = {
      "market_name": _selectedMarketName,
      "product_company_name": _selectedProductCompanyName,
      "product_group": _selectedProductGroup,
      "product_list": _selectedProductList,
      "market_size": _marketSizeController.text.trim(),
      "market_share": _marketShareController.text.trim(),
    };

    debugPrint("OPM C45 Form Data: ${jsonEncode(formData)}");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Form data ready successfully."),
      ),
    );
  }

  void _clearForm() {
    setState(() {
      _selectedMarketName = null;
      _selectedProductCompanyName = null;
      _selectedProductGroup = null;
      _selectedProductList = null;
      _marketSizeController.clear();
      _marketShareController.clear();
    });

    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Market Information",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 16),

                _buildAddableSelectorField(
                  label: "Market Name",
                  selectedValue: _selectedMarketName,
                  items: _marketNameList,
                  onTap: () {
                    _openSelector(
                      title: "Market Name",
                      itemList: _marketNameList,
                      onSelected: (value) {
                        _selectedMarketName = value;
                      },
                    );
                  },
                ),

                const SizedBox(height: 14),

                _buildAddableSelectorField(
                  label: "Product Company Name",
                  selectedValue: _selectedProductCompanyName,
                  items: _productCompanyNameList,
                  onTap: () {
                    _openSelector(
                      title: "Product Company Name",
                      itemList: _productCompanyNameList,
                      onSelected: (value) {
                        _selectedProductCompanyName = value;
                      },
                    );
                  },
                ),

                const SizedBox(height: 14),

                _buildAddableSelectorField(
                  label: "Product Group",
                  selectedValue: _selectedProductGroup,
                  items: _productGroupList,
                  onTap: () {
                    _openSelector(
                      title: "Product Group",
                      itemList: _productGroupList,
                      onSelected: (value) {
                        _selectedProductGroup = value;
                      },
                    );
                  },
                ),

                const SizedBox(height: 14),

                _buildAddableSelectorField(
                  label: "Product Name",
                  selectedValue: _selectedProductList,
                  items: _productList,
                  onTap: () {
                    _openSelector(
                      title: "Product Name",
                      itemList: _productList,
                      onSelected: (value) {
                        _selectedProductList = value;
                      },
                    );
                  },
                ),

                const SizedBox(height: 14),

                _buildNumberField(
                  label: "Market Size",
                  controller: _marketSizeController,
                ),

                const SizedBox(height: 14),

                _buildNumberField(
                  label: "Market Share",
                  controller: _marketShareController,
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _clearForm,
                        child: const Text("Clear"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: _positiveButtonStyle,
                        onPressed: _submitForm,
                        child: const Text(
                          "Submit",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}