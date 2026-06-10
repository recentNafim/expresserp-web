

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class SysAdminC7Screen extends StatelessWidget {
  const SysAdminC7Screen({super.key, required this.fromName});

  static const String routeName = "SYSTEM-ADMINISTRATOR-C-7-SCREEN";
  static const String routePath = "/SYSTEM-ADMINISTRATOR-C-7-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return SysAdminC7ScreenBody(
      fromName: fromName,
    );
  }
}

class SysAdminC7ScreenBody extends StatefulWidget {
  const SysAdminC7ScreenBody({
    super.key,
    required this.fromName,
  });

  final String fromName;

  @override
  State<SysAdminC7ScreenBody> createState() => _SysAdminC7ScreenBodyState();
}

class _SysAdminC7ScreenBodyState extends State<SysAdminC7ScreenBody> {
  late UserInfoModel loggedUser;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController baseUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
  }

  @override
  void dispose() {
    companyNameController.dispose();
    baseUrlController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final String companyName = companyNameController.text.trim();
    final String baseUrl = baseUrlController.text.trim();

    debugPrint("Company Name => $companyName");
    debugPrint("Base URL => $baseUrl");



    // ekhane API call / local save logic add korba
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Company Setup",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: companyNameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: "Company Name",
                  hintText: "Enter company name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter company name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: baseUrlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: "Base URL",
                  hintText: "https://example.com/ords",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                validator: (value) {
                  final String url = value?.trim() ?? "";

                  if (url.isEmpty) {
                    return "Please enter base URL";
                  }

                  if (!url.startsWith("http://") && !url.startsWith("https://")) {
                    return "Base URL must start with http:// or https://";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  child: const Text(
                    "Submit",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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