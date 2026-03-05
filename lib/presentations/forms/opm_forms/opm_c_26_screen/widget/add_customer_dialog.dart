



import 'package:flutter/material.dart';

import '../../../../../common_widgets/custom_snackBar_widget.dart';

class AddCustomerDialog extends StatefulWidget {
  const AddCustomerDialog({
    required this.onSubmit,
    required this.showError,
    this.initialName = "",
  });

  final String initialName;
  final Future<void> Function(String name, String email, String contact, String address) onSubmit;
  final void Function(String msg) showError;

  @override
  State<AddCustomerDialog> createState() => _AddCustomerDialogState();
}



class _AddCustomerDialogState extends State<AddCustomerDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController contactCtrl;
  late final TextEditingController addressCtrl;

  bool saving = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.initialName);
    emailCtrl = TextEditingController();
    contactCtrl = TextEditingController();
    addressCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    contactCtrl.dispose();
    addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    setState(() => saving = true);

    try {
      await widget.onSubmit(
        nameCtrl.text,
        emailCtrl.text,
        contactCtrl.text,
        addressCtrl.text,
      );

      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.successSnackber(message: "Customer created successfully"),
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
      title: const Text("Add Customer"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Customer Name *",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? "Enter customer name" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Customer Email",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: contactCtrl,
                decoration: const InputDecoration(
                  labelText: "Customer Contact",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: "Customer Address",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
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