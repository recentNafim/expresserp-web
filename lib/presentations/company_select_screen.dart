// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
//
// class CompanySelectScreen extends StatelessWidget {
//   const CompanySelectScreen({super.key});
//   static const String routePath = "/company-select-screen";
//   static const String routeName = "company-select-screen";
//   @override
//   Widget build(BuildContext context) {
//     return const CompanySelectBody();
//   }
// }
//
// class CompanySelectBody extends StatefulWidget {
//   const CompanySelectBody({super.key});
//
//   @override
//   State<CompanySelectBody> createState() => _CompanySelectBodyState();
// }
//
// class _CompanySelectBodyState extends State<CompanySelectBody> {
//   String? selectedCompany;
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         width: double.infinity,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // SizedBox(height: MediaQuery.of(context).viewPadding.top),
//             Text(
//               "Welcome To",
//               style: textTheme.bodyLarge!.copyWith(
//                 fontSize: 30,
//                 fontWeight: FontWeight.bold,
//                 color: appTheme.tertiary,
//               ),
//             ),
//             Text(
//               "ExpressERP",
//               style: textTheme.bodyLarge!.copyWith(
//                 fontWeight: FontWeight.bold,
//                 color: appTheme.tertiary,
//               ),
//             ),
//             const SizedBox(
//               height: 15,
//             ),
//             Text(
//               "Please Select Your Company",
//               style: textTheme.bodyMedium!.copyWith(
//                 fontWeight: FontWeight.bold,
//                 color: appTheme.tertiary,
//               ),
//             ),
//             const SizedBox(
//               height: 15,
//             ),
//
//             CommonDropdownButton<String>(
//               hintText: "Select",
//               items: const ["PRAN", "RFL"],
//               onChanged: (value) {
//                 setState(() {
//                   selectedCompany = value;
//                 });
//               },
//             ),
//             const SizedBox(
//               height: 10,
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (selectedCompany?.isNotEmpty ?? false) {
//                   await DIContainer.configureRemoteServices(
//                       env: selectedCompany ?? "");
//                   await getIt<LocalDataRepository>().saveCompanyToLocal(
//                       comModel: CompanyModel(
//                           baseUrl: "", comName: selectedCompany ?? ""));
//                   if (context.mounted) {
//                     context.pushReplacementNamed(LoginScreen.routeName);
//                   }
//                 }
//               },
//
//               child: Text(
//                 "Enter",
//                 style: textTheme.bodySmall!.copyWith(color: appTheme.white),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }





import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';

class CompanySelectScreen extends StatelessWidget {
  const CompanySelectScreen({super.key});

  static const String routePath = "/company-select-screen";
  static const String routeName = "company-select-screen";

  @override
  Widget build(BuildContext context) {
    return const CompanySelectBody();
  }
}

class CompanySelectBody extends StatefulWidget {
  const CompanySelectBody({super.key});

  @override
  State<CompanySelectBody> createState() => _CompanySelectBodyState();
}

class _CompanySelectBodyState extends State<CompanySelectBody> {
  static const String _companyListUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/copmanylist/add_company";

  final List<CompanyListItem> _companyList = [];

  CompanyListItem? selectedCompany;

  bool isLoading = true;
  bool isEntering = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCompanyList();
  }

  Future<void> _loadCompanyList() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      selectedCompany = null;
      _companyList.clear();
    });

    try {
      final http.Response response = await http
          .get(
        Uri.parse(_companyListUrl),
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception(
          "Server returned status code ${response.statusCode}",
        );
      }

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception("Invalid API response format");
      }

      final int apiStatusCode = int.tryParse(
        decodedResponse["status_code"]?.toString() ?? "",
      ) ??
          0;

      if (apiStatusCode != 200) {
        throw Exception(
          decodedResponse["message"]?.toString() ??
              "Failed to load company list",
        );
      }

      final dynamic companySetupData =
      decodedResponse["company_setup_list"];

      if (companySetupData is! List) {
        throw Exception("Company list not found");
      }

      final List<CompanyListItem> loadedCompanies = companySetupData
          .whereType<Map<String, dynamic>>()
          .map(CompanyListItem.fromJson)
          .where(
            (company) =>
        company.activeFlag.toUpperCase() == "Y" &&
            company.companyName.isNotEmpty &&
            company.baseUrl.isNotEmpty,
      )
          .toList();

      loadedCompanies.sort(
            (a, b) => a.companyName.toLowerCase().compareTo(
          b.companyName.toLowerCase(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _companyList.addAll(loadedCompanies);
        isLoading = false;

        if (_companyList.isEmpty) {
          errorMessage = "No active company found";
        }
      });
    } on FormatException {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = "Invalid JSON response received from server";
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = "Company list load failed.\n$error";
      });
    }
  }

  void _onCompanyChanged(String? companyName) {
    if (companyName == null || companyName.trim().isEmpty) {
      setState(() {
        selectedCompany = null;
      });
      return;
    }

    CompanyListItem? matchedCompany;

    for (final CompanyListItem company in _companyList) {
      if (company.companyName == companyName) {
        matchedCompany = company;
        break;
      }
    }

    setState(() {
      selectedCompany = matchedCompany;
    });
  }

  Future<void> _enterCompany() async {
    final CompanyListItem? company = selectedCompany;

    if (company == null || isEntering) {
      return;
    }

    final String baseUrl = company.baseUrl.trim();

    if (baseUrl.isEmpty) {
      _showMessage(
        "Selected company base URL is empty",
        isError: true,
      );
      return;
    }

    final Uri? parsedUrl = Uri.tryParse(baseUrl);

    if (parsedUrl == null ||
        !parsedUrl.hasScheme ||
        !parsedUrl.hasAuthority ||
        (parsedUrl.scheme != "http" &&
            parsedUrl.scheme != "https")) {
      _showMessage(
        "Selected company base URL is invalid",
        isError: true,
      );
      return;
    }

    setState(() {
      isEntering = true;
    });

    try {
      /*
       * API response থেকে পাওয়া company base URL দিয়ে
       * AppConfig, HttpService এবং DataRepo configure হবে।
       */
      await DIContainer.configureRemoteServices(
        baseUrl: baseUrl,
      );

      /*
       * Company name এবং base URL local database-এ save হবে।
       * App restart হওয়ার পরে এই URL restore করা যাবে।
       */
      await getIt<LocalDataRepository>().saveCompanyToLocal(
        comModel: CompanyModel(
          baseUrl: baseUrl,
          comName: company.companyName,
        ),
      );

      if (!mounted) return;

      context.pushReplacementNamed(
        LoginScreen.routeName,
      );
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        "Company configuration failed: $error",
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isEntering = false;
        });
      }
    }
  }

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> companyNameList = _companyList
        .map((company) => company.companyName)
        .toSet()
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Welcome To",
                    style: textTheme.bodyLarge!.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: appTheme.tertiary,
                    ),
                  ),
                  Text(
                    "ExpressERP",
                    style: textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: appTheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "Please Select Your Company",
                    style: textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: appTheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: 15),

                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 20,
                      ),
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 10),
                          Text("Loading company list..."),
                        ],
                      ),
                    )
                  else if (errorMessage != null)
                    _CompanyLoadErrorWidget(
                      message: errorMessage!,
                      onRetry: _loadCompanyList,
                    )
                  else
                    CommonDropdownButton<String>(
                      hintText: "Select Company",
                      items: companyNameList,
                      onChanged: _onCompanyChanged,
                    ),



                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: selectedCompany == null ||
                          isLoading ||
                          isEntering
                          ? null
                          : _enterCompany,
                      child: isEntering
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        "Enter",
                        style: textTheme.bodySmall!.copyWith(
                          color: appTheme.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}



class _CompanyLoadErrorWidget extends StatelessWidget {
  const _CompanyLoadErrorWidget({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.red.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red.shade700,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text("Retry"),
          ),
        ],
      ),
    );
  }
}

class CompanyListItem {
  const CompanyListItem({
    required this.companyId,
    required this.companyName,
    required this.baseUrl,
    required this.createdBy,
    required this.creationDate,
    required this.activeFlag,
  });

  final int companyId;
  final String companyName;
  final String baseUrl;
  final int? createdBy;
  final String creationDate;
  final String activeFlag;

  factory CompanyListItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return CompanyListItem(
      companyId: int.tryParse(
        json["company_id"]?.toString() ?? "",
      ) ??
          0,
      companyName: json["company_name"]
          ?.toString()
          .trim() ??
          "",
      baseUrl: _normalizeBaseUrl(
        json["base_url"]?.toString() ?? "",
      ),
      createdBy: int.tryParse(
        json["created_by"]?.toString() ?? "",
      ),
      creationDate: json["creation_date"]
          ?.toString()
          .trim() ??
          "",
      activeFlag: json["active_flag"]
          ?.toString()
          .trim() ??
          "N",
    );
  }

  static String _normalizeBaseUrl(String url) {
    String normalizedUrl = url.trim();

    while (normalizedUrl.endsWith("/")) {
      normalizedUrl = normalizedUrl.substring(
        0,
        normalizedUrl.length - 1,
      );
    }

    return normalizedUrl;
  }
}
