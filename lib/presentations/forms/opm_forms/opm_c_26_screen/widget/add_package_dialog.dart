


import 'package:flutter/material.dart';

import '../../../../../common_widgets/custom_snackBar_widget.dart';

/// ✅ Packaging dialog (2 fields: Pack Type Name + Remarks)
class AddPackageDialog extends StatefulWidget {
  const AddPackageDialog({
    required this.onSubmit,
    required this.showError,
    this.initialName = "",
  });

  final String initialName;
  final Future<void> Function(String packName, String remarks) onSubmit;
  final void Function(String msg) showError;

  @override
  State<AddPackageDialog> createState() => _AddPackageDialogState();
}

class _AddPackageDialogState extends State<AddPackageDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController packNameCtrl;
  late final TextEditingController remarksCtrl;

  bool saving = false;

  @override
  void initState() {
    super.initState();
    packNameCtrl = TextEditingController(text: widget.initialName);
    remarksCtrl = TextEditingController();
  }

  @override
  void dispose() {
    packNameCtrl.dispose();
    remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    setState(() => saving = true);

    try {
      await widget.onSubmit(packNameCtrl.text, remarksCtrl.text);

      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.successSnackber(message: "Packaging type created successfully"),
      );
    } catch (e) {
      widget.showError(e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Packaging Type"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: packNameCtrl,
                decoration: const InputDecoration(
                  labelText: "Pack Type Name *",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? "Enter pack type name" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: remarksCtrl,
                decoration: const InputDecoration(
                  labelText: "Remarks",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        ElevatedButton.icon(
          onPressed: saving ? null : _submit,
          icon: saving
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
              : const Icon(Icons.send, color: Colors.white, size: 18),
          label: Text(saving ? "Saving..." : "Create",
              style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}