
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import '../widgets/energy_c2_pdf_service.dart';
import 'models/energy_C2_label_data.dart';



class EnergyC2Screen extends StatefulWidget {
  const EnergyC2Screen({super.key, required this.fromName});

  static const String routeName = "ENERGY-C-2-SCREEN";
  static const String routePath = "/ENERGY-C-2-SCREEN";

  final String fromName;

  @override
  State<EnergyC2Screen> createState() => _EnergyC2Screen();
}

class _EnergyC2Screen extends State<EnergyC2Screen> {
  late UserInfoModel loggedUser;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _machineNameController = TextEditingController();
  final TextEditingController _machineNoController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _apiUrlController = TextEditingController();

  bool _isApiEnabled = false;
  bool _isSubmitting = false;
  String _capacityUnit = 'KW';

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
  }

  @override
  void dispose() {
    _machineNameController.dispose();
    _machineNoController.dispose();
    _typeController.dispose();
    _capacityController.dispose();
    _apiUrlController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hint,
  }) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Colors.grey,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      errorStyle: const TextStyle(fontSize: 0, height: 0),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        SizedBox(
          height: 40,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.1,
            ),
            decoration: _inputDecoration(hint: hint),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel("Unit"),
        SizedBox(
          height: 40,
          child: DropdownButtonFormField<String>(
            value: _capacityUnit,
            isDense: true,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black,
            ),
            decoration: _inputDecoration(hint: "Unit"),
            items: const [
              DropdownMenuItem(value: 'KW', child: Text('KW')),
              DropdownMenuItem(value: 'HP', child: Text('HP')),
              DropdownMenuItem(value: 'Ton', child: Text('Ton')),
              DropdownMenuItem(value: 'Kg', child: Text('Kg')),
              DropdownMenuItem(value: 'Litre', child: Text('Litre')),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _capacityUnit = value;
              });
            },
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName is required";
    }
    return null;
  }

  String? _capacityValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Capacity is required";
    }

    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return "Enter valid capacity";
    }

    return null;
  }

  String? _apiUrlValidator(String? value) {
    if (!_isApiEnabled) return null;

    if (value == null || value.trim().isEmpty) {
      return "API URL is required";
    }

    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return "Enter valid API URL";
    }

    return null;
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required fields correctly"),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final payload = {
      "machine_name": _machineNameController.text.trim(),
      "machine_no": _machineNoController.text.trim(),
      "type": _typeController.text.trim(),
      "capacity": _capacityController.text.trim(),
      "capacity_unit": _capacityUnit,
      "is_api_enable": _isApiEnabled ? 'Y' : 'N',
      "api_url": _isApiEnabled ? _apiUrlController.text.trim() : '',
      "entry_by": loggedUser.userId,
    };

    try {
      // final response = await http.post(
      //   Uri.parse("YOUR_API_URL_HERE"),
      //   headers: {"Content-Type": "application/json"},
      //   body: jsonEncode(payload),
      // );

      await Future.delayed(const Duration(milliseconds: 300));

      final labelData = EnergyC2LabelData(
        machineName: _machineNameController.text.trim(),
        machineNo: _machineNoController.text.trim(),
        type: _typeController.text.trim(),
        capacity: _capacityController.text.trim(),
        unit: _capacityUnit,
        isApiEnabled: _isApiEnabled ? 'YES' : 'NO',
        apiUrl: _isApiEnabled ? _apiUrlController.text.trim() : '-',
        entryBy: loggedUser.userId?.toString() ?? '-',
        printDate: DateTime.now().toString().split('.').first,
      );

      await EnergyC2PdfService.previewAndPrint(labelData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Saved & Print Ready: ${jsonEncode(payload)}")),
      );

      _clearForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _clearForm() {
    _machineNameController.clear();
    _machineNoController.clear();
    _typeController.clear();
    _capacityController.clear();
    _apiUrlController.clear();

    setState(() {
      _isApiEnabled = false;
      _capacityUnit = 'KW';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Machine Information",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _machineNameController,
                        label: "Machine Name",
                        hint: "Enter machine name",
                        validator: (v) =>
                            _requiredValidator(v, "Machine Name"),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _machineNoController,
                              label: "Machine No",
                              hint: "Enter machine no",
                              validator: (v) =>
                                  _requiredValidator(v, "Machine No"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _typeController,
                              label: "Type",
                              hint: "Enter type",
                              validator: (v) => _requiredValidator(v, "Type"),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              controller: _capacityController,
                              label: "Capacity",
                              hint: "Enter capacity",
                              keyboardType:
                              const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: _capacityValidator,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildUnitDropdown(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      _buildFieldLabel("Is API Enable"),
                      Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade500),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Theme(
                              data: Theme.of(context).copyWith(
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Checkbox(
                                value: _isApiEnabled,
                                onChanged: (value) {
                                  setState(() {
                                    _isApiEnabled = value ?? false;
                                    if (!_isApiEnabled) {
                                      _apiUrlController.clear();
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Expanded(
                              child: Text(
                                "Enable API",
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_isApiEnabled) ...[
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _apiUrlController,
                          label: "API URL",
                          hint: "Enter API URL",
                          keyboardType: TextInputType.url,
                          validator: _apiUrlValidator,
                        ),
                      ],

                      const SizedBox(height: 18),

                      SizedBox(
                        height: 45,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                              : const Text(
                            "Save",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}



