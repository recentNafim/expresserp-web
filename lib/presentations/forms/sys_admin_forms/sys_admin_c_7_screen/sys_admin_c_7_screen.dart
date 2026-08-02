


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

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

  bool isLoading = false;

  /// Tomar ORDS POST route
  static const String companySetupPostUrl =
      // "https://ego.rflgroupbd.com:8077/ords/rpro/copmanylist/add_company";
      "https://e102.ideolive.com:8020/ords/rpro/copmanylist/add_company";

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

  Future<void> _submitForm() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final String companyName = companyNameController.text.trim();
    final String baseUrl = baseUrlController.text.trim();

    /// jodi tomar UserInfoModel e userId field er name different hoy,
    /// tahole sudhu ei line ta change korba.
    final int? userId = int.tryParse(loggedUser.userId.toString());

    if (userId == null) {
      _showResponseDialog(
        title: "Error",
        message: "Valid user ID not found",
        isSuccess: false,
      );
      return;
    }

    final Map<String, dynamic> requestBody = {
      "companyName": companyName,
      "baseUrl": baseUrl,
      "userId": userId,
    };

    debugPrint("Company Setup Request => ${jsonEncode(requestBody)}");

    setState(() {
      isLoading = true;
    });

    try {
      final http.Response response = await http.post(
        Uri.parse(companySetupPostUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(requestBody),
      );

      debugPrint("Status Code => ${response.statusCode}");
      debugPrint("Response Body => ${response.body}");

      Map<String, dynamic> responseBody = {};

      if (response.body.trim().isNotEmpty) {
        responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      }

      final int apiStatusCode = responseBody["status_code"] is int
          ? responseBody["status_code"]
          : int.tryParse(responseBody["status_code"].toString()) ??
          response.statusCode;

      final String message =
          responseBody["message"]?.toString() ?? "Something went wrong";

      if (apiStatusCode == 200) {
        final String companyId = responseBody["company_id"]?.toString() ?? "";
        final String companyNameRes =
            responseBody["company_name"]?.toString() ?? companyName;
        final String baseUrlRes =
            responseBody["base_url"]?.toString() ?? baseUrl;
        final String createdBy =
            responseBody["created_by"]?.toString() ?? userId.toString();
        final String creationDate =
            responseBody["creation_date"]?.toString() ?? "";

        companyNameController.clear();
        baseUrlController.clear();

        _showResponseDialog(
          title: "Success",
          message: "$message\n\n"
              "Company ID: $companyId\n"
              "Company Name: $companyNameRes\n"
              "Base URL: $baseUrlRes\n"
              "Created By: $createdBy\n"
              "Creation Date: $creationDate",
          isSuccess: true,
        );
      } else {
        _showResponseDialog(
          title: "Failed",
          message: message,
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint("Company Setup API Error => $e");

      _showResponseDialog(
        title: "Error",
        message: e.toString(),
        isSuccess: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showResponseDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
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

                  if (!url.startsWith("http://") &&
                      !url.startsWith("https://")) {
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
                  onPressed: isLoading ? null : _submitForm,
                  child: isLoading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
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