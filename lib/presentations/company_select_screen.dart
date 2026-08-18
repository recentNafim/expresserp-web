//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
//
// class CompanySelectScreen extends StatelessWidget {
//   const CompanySelectScreen({super.key});
//
//   static const String routePath = "/company-select-screen";
//   static const String routeName = "company-select-screen";
//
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
//   static const String _companyListUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/copmanylist/add_company";
//
//   final List<CompanyListItem> _companyList = [];
//
//   CompanyListItem? selectedCompany;
//
//   bool isLoading = true;
//   bool isEntering = false;
//
//   String? errorMessage;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadCompanyList();
//   }
//
//   Future<void> _loadCompanyList() async {
//     if (!mounted) return;
//
//     setState(() {
//       isLoading = true;
//       errorMessage = null;
//       selectedCompany = null;
//       _companyList.clear();
//     });
//
//     try {
//       final http.Response response = await http
//           .get(
//         Uri.parse(_companyListUrl),
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           "Server returned status code ${response.statusCode}",
//         );
//       }
//
//       final dynamic decodedResponse = jsonDecode(response.body);
//
//       if (decodedResponse is! Map<String, dynamic>) {
//         throw Exception("Invalid API response format");
//       }
//
//       final int apiStatusCode = int.tryParse(
//         decodedResponse["status_code"]?.toString() ?? "",
//       ) ??
//           0;
//
//       if (apiStatusCode != 200) {
//         throw Exception(
//           decodedResponse["message"]?.toString() ??
//               "Failed to load company list",
//         );
//       }
//
//       final dynamic companySetupData =
//       decodedResponse["company_setup_list"];
//
//       if (companySetupData is! List) {
//         throw Exception("Company list not found");
//       }
//
//       final List<CompanyListItem> loadedCompanies = companySetupData
//           .whereType<Map<String, dynamic>>()
//           .map(CompanyListItem.fromJson)
//           .where(
//             (company) =>
//         company.activeFlag.toUpperCase() == "Y" &&
//             company.companyName.isNotEmpty &&
//             company.baseUrl.isNotEmpty,
//       )
//           .toList();
//
//       loadedCompanies.sort(
//             (a, b) => a.companyName.toLowerCase().compareTo(
//           b.companyName.toLowerCase(),
//         ),
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _companyList.addAll(loadedCompanies);
//         isLoading = false;
//
//         if (_companyList.isEmpty) {
//           errorMessage = "No active company found";
//         }
//       });
//     } on FormatException {
//       if (!mounted) return;
//
//       setState(() {
//         isLoading = false;
//         errorMessage = "Invalid JSON response received from server";
//       });
//     } catch (error) {
//       if (!mounted) return;
//
//       setState(() {
//         isLoading = false;
//         errorMessage = "Company list load failed.\n$error";
//       });
//     }
//   }
//
//   void _onCompanyChanged(String? companyName) {
//     if (companyName == null || companyName.trim().isEmpty) {
//       setState(() {
//         selectedCompany = null;
//       });
//       return;
//     }
//
//     CompanyListItem? matchedCompany;
//
//     for (final CompanyListItem company in _companyList) {
//       if (company.companyName == companyName) {
//         matchedCompany = company;
//         break;
//       }
//     }
//
//     setState(() {
//       selectedCompany = matchedCompany;
//     });
//   }
//
//   Future<void> _enterCompany() async {
//     final CompanyListItem? company = selectedCompany;
//
//     if (company == null || isEntering) {
//       return;
//     }
//
//     final String baseUrl = company.baseUrl.trim();
//
//     if (baseUrl.isEmpty) {
//       _showMessage(
//         "Selected company base URL is empty",
//         isError: true,
//       );
//       return;
//     }
//
//     final Uri? parsedUrl = Uri.tryParse(baseUrl);
//
//     if (parsedUrl == null ||
//         !parsedUrl.hasScheme ||
//         !parsedUrl.hasAuthority ||
//         (parsedUrl.scheme != "http" &&
//             parsedUrl.scheme != "https")) {
//       _showMessage(
//         "Selected company base URL is invalid",
//         isError: true,
//       );
//       return;
//     }
//
//     setState(() {
//       isEntering = true;
//     });
//
//     try {
//       /*
//        * API response থেকে পাওয়া company base URL দিয়ে
//        * AppConfig, HttpService এবং DataRepo configure হবে।
//        */
//       await DIContainer.configureRemoteServices(
//         baseUrl: baseUrl,
//       );
//
//       /*
//        * Company name এবং base URL local database-এ save হবে।
//        * App restart হওয়ার পরে এই URL restore করা যাবে।
//        */
//       await getIt<LocalDataRepository>().saveCompanyToLocal(
//         comModel: CompanyModel(
//           baseUrl: baseUrl,
//           comName: company.companyName,
//         ),
//       );
//
//       if (!mounted) return;
//
//       context.pushReplacementNamed(
//         LoginScreen.routeName,
//       );
//     } catch (error) {
//       if (!mounted) return;
//
//       _showMessage(
//         "Company configuration failed: $error",
//         isError: true,
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           isEntering = false;
//         });
//       }
//     }
//   }
//
//   void _showMessage(
//       String message, {
//         bool isError = false,
//       }) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: isError ? Colors.red : Colors.green,
//         ),
//       );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final List<String> companyNameList = _companyList
//         .map((company) => company.companyName)
//         .toSet()
//         .toList();
//
//     return Scaffold(
//       body: SafeArea(
//         child: Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(
//             horizontal: 15,
//           ),
//           child: Center(
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Text(
//                     "Welcome To",
//                     style: textTheme.bodyLarge!.copyWith(
//                       fontSize: 30,
//                       fontWeight: FontWeight.bold,
//                       color: appTheme.tertiary,
//                     ),
//                   ),
//                   Text(
//                     "ExpressERP",
//                     style: textTheme.bodyLarge!.copyWith(
//                       fontWeight: FontWeight.bold,
//                       color: appTheme.tertiary,
//                     ),
//                   ),
//                   const SizedBox(height: 15),
//                   Text(
//                     "Please Select Your Company",
//                     style: textTheme.bodyMedium!.copyWith(
//                       fontWeight: FontWeight.bold,
//                       color: appTheme.tertiary,
//                     ),
//                   ),
//                   const SizedBox(height: 15),
//
//                   if (isLoading)
//                     const Padding(
//                       padding: EdgeInsets.symmetric(
//                         vertical: 20,
//                       ),
//                       child: Column(
//                         children: [
//                           CircularProgressIndicator(),
//                           SizedBox(height: 10),
//                           Text("Loading company list..."),
//                         ],
//                       ),
//                     )
//                   else if (errorMessage != null)
//                     _CompanyLoadErrorWidget(
//                       message: errorMessage!,
//                       onRetry: _loadCompanyList,
//                     )
//                   else
//                     CommonDropdownButton<String>(
//                       hintText: "Select Company",
//                       items: companyNameList,
//                       onChanged: _onCompanyChanged,
//                     ),
//
//
//
//                   const SizedBox(height: 15),
//
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: selectedCompany == null ||
//                           isLoading ||
//                           isEntering
//                           ? null
//                           : _enterCompany,
//                       child: isEntering
//                           ? const SizedBox(
//                         height: 22,
//                         width: 22,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                           : Text(
//                         "Enter",
//                         style: textTheme.bodySmall!.copyWith(
//                           color: appTheme.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
//
// class _CompanyLoadErrorWidget extends StatelessWidget {
//   const _CompanyLoadErrorWidget({
//     required this.message,
//     required this.onRetry,
//   });
//
//   final String message;
//   final VoidCallback onRetry;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: Colors.red.shade50,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(
//           color: Colors.red.shade200,
//         ),
//       ),
//       child: Column(
//         children: [
//           Icon(
//             Icons.error_outline,
//             color: Colors.red.shade700,
//             size: 32,
//           ),
//           const SizedBox(height: 8),
//           Text(
//             message,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.red.shade700,
//             ),
//           ),
//           const SizedBox(height: 10),
//           OutlinedButton.icon(
//             onPressed: onRetry,
//             icon: const Icon(Icons.refresh),
//             label: const Text("Retry"),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class CompanyListItem {
//   const CompanyListItem({
//     required this.companyId,
//     required this.companyName,
//     required this.baseUrl,
//     required this.createdBy,
//     required this.creationDate,
//     required this.activeFlag,
//   });
//
//   final int companyId;
//   final String companyName;
//   final String baseUrl;
//   final int? createdBy;
//   final String creationDate;
//   final String activeFlag;
//
//   factory CompanyListItem.fromJson(
//       Map<String, dynamic> json,
//       ) {
//     return CompanyListItem(
//       companyId: int.tryParse(
//         json["company_id"]?.toString() ?? "",
//       ) ??
//           0,
//       companyName: json["company_name"]
//           ?.toString()
//           .trim() ??
//           "",
//       baseUrl: _normalizeBaseUrl(
//         json["base_url"]?.toString() ?? "",
//       ),
//       createdBy: int.tryParse(
//         json["created_by"]?.toString() ?? "",
//       ),
//       creationDate: json["creation_date"]
//           ?.toString()
//           .trim() ??
//           "",
//       activeFlag: json["active_flag"]
//           ?.toString()
//           .trim() ??
//           "N",
//     );
//   }
//
//   static String _normalizeBaseUrl(String url) {
//     String normalizedUrl = url.trim();
//
//     while (normalizedUrl.endsWith("/")) {
//       normalizedUrl = normalizedUrl.substring(
//         0,
//         normalizedUrl.length - 1,
//       );
//     }
//
//     return normalizedUrl;
//   }
// }






import 'dart:async';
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

  static const String routePath = '/company-select-screen';
  static const String routeName = 'company-select-screen';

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
      // 'https://ego.rflgroupbd.com:8077/ords/rpro/copmanylist/add_company';
      'https://e102.ideolive.com:8020/ords/rpro/copmanylist/add_company';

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
      final Uri uri = Uri.parse(_companyListUrl);

      debugPrint('Company list API: $uri');

      final http.Response response = await http
          .get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint('Company API status: ${response.statusCode}');
      debugPrint('Company API response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned status code ${response.statusCode}',
        );
      }

      final String responseBody = response.body.trim();

      if (responseBody.isEmpty) {
        throw Exception('Server returned an empty response');
      }

      final dynamic decodedResponse = jsonDecode(responseBody);

      if (decodedResponse is! Map) {
        throw Exception('Invalid API response format');
      }

      final Map<String, dynamic> responseMap =
      Map<String, dynamic>.from(decodedResponse);

      final int apiStatusCode = _toInt(
        responseMap['status_code'],
      );

      if (apiStatusCode != 200) {
        throw Exception(
          responseMap['message']?.toString() ??
              'Failed to load company list',
        );
      }

      final dynamic companySetupData =
      responseMap['company_setup_list'];

      if (companySetupData is! List) {
        throw Exception(
          'company_setup_list not found in API response',
        );
      }

      final List<CompanyListItem> loadedCompanies = [];

      for (final dynamic item in companySetupData) {
        if (item is! Map) {
          continue;
        }

        final CompanyListItem company =
        CompanyListItem.fromJson(
          Map<String, dynamic>.from(item),
        );

        final bool isActive =
            company.activeFlag.toUpperCase() == 'Y';

        final bool hasCompanyName =
            company.companyName.trim().isNotEmpty;

        final bool hasBaseUrl =
            company.baseUrl.trim().isNotEmpty;

        if (isActive && hasCompanyName && hasBaseUrl) {
          loadedCompanies.add(company);
        }
      }

      /*
       * একই company name একাধিকবার থাকলে
       * duplicate entry remove করা হবে।
       */
      final Map<String, CompanyListItem> uniqueCompanies = {};

      for (final CompanyListItem company in loadedCompanies) {
        uniqueCompanies.putIfAbsent(
          company.companyName.trim().toUpperCase(),
              () => company,
        );
      }

      final List<CompanyListItem> finalCompanyList =
      uniqueCompanies.values.toList()
        ..sort(
              (CompanyListItem a, CompanyListItem b) {
            return a.companyName
                .toLowerCase()
                .compareTo(
              b.companyName.toLowerCase(),
            );
          },
        );

      if (!mounted) return;

      setState(() {
        _companyList
          ..clear()
          ..addAll(finalCompanyList);

        isLoading = false;

        if (_companyList.isEmpty) {
          errorMessage = 'No active company found';
        }
      });
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
        'Company list request timed out.\n'
            'Please check your internet connection.';
      });
    } on FormatException catch (error) {
      debugPrint('JSON error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
        'Invalid JSON response received from server.';
      });
    } catch (error, stackTrace) {
      debugPrint('Company list error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
        'Company list load failed.\n'
            '${_cleanError(error)}';
      });
    }
  }

  void _onCompanyChanged(String? companyName) {
    if (companyName == null ||
        companyName.trim().isEmpty) {
      setState(() {
        selectedCompany = null;
      });

      return;
    }

    final String normalizedCompanyName =
    companyName.trim().toUpperCase();

    CompanyListItem? matchedCompany;

    for (final CompanyListItem company in _companyList) {
      if (company.companyName.trim().toUpperCase() ==
          normalizedCompanyName) {
        matchedCompany = company;
        break;
      }
    }

    setState(() {
      selectedCompany = matchedCompany;
    });

    if (matchedCompany != null) {
      debugPrint(
        'Selected company: ${matchedCompany.companyName}',
      );

      debugPrint(
        'Selected base URL: ${matchedCompany.baseUrl}',
      );
    }
  }

  Future<void> _enterCompany() async {
    final CompanyListItem? company = selectedCompany;

    if (company == null || isEntering) {
      return;
    }

    final String companyName =
    company.companyName.trim();

    final String baseUrl =
    CompanyListItem.normalizeBaseUrl(
      company.baseUrl,
    );

    if (companyName.isEmpty) {
      _showMessage(
        'Selected company name is empty.',
        isError: true,
      );

      return;
    }

    if (baseUrl.isEmpty) {
      _showMessage(
        'Selected company base URL is empty.',
        isError: true,
      );

      return;
    }

    final Uri? parsedUrl = Uri.tryParse(baseUrl);

    final bool isValidUrl = parsedUrl != null &&
        parsedUrl.hasScheme &&
        parsedUrl.hasAuthority &&
        (parsedUrl.scheme.toLowerCase() == 'http' ||
            parsedUrl.scheme.toLowerCase() == 'https');

    if (!isValidUrl) {
      _showMessage(
        'Selected company base URL is invalid.',
        isError: true,
      );

      return;
    }

    setState(() {
      isEntering = true;
    });

    try {
      debugPrint('Configuring company: $companyName');
      debugPrint('Configuring base URL: $baseUrl');

      /*
       * আপনার DIContainer এখন required baseUrl parameter নেয়।
       *
       * এখানে env ব্যবহার করা যাবে না।
       */
      await DIContainer.configureRemoteServices(
        baseUrl: baseUrl,
      );

      /*
       * Selected company local database-এ save হবে।
       */
      await getIt<LocalDataRepository>().saveCompanyToLocal(
        comModel: CompanyModel(
          baseUrl: baseUrl,
          comName: companyName,
        ),
      );

      if (!mounted) return;

      context.pushReplacementNamed(
        LoginScreen.routeName,
      );

      // context.pushNamed(
      //   LoginScreen.routeName,
      // );


    } catch (error, stackTrace) {
      debugPrint('Company configuration error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      _showMessage(
        'Company configuration failed.\n'
            '${_cleanError(error)}',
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
          backgroundColor:
          isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString().trim() ?? '',
    ) ??
        0;
  }

  static String _cleanError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> companyNameList = _companyList
        .map(
          (CompanyListItem company) =>
          company.companyName.trim(),
    )
        .toList();

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (
              BuildContext context,
              BoxConstraints constraints,
              ) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    crossAxisAlignment:
                    CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Welcome To',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge!.copyWith(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: appTheme.tertiary,
                        ),
                      ),
                      Text(
                        'ExpressERP',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: appTheme.tertiary,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Please Select Your Company',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: appTheme.tertiary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (isLoading)
                        const _CompanyLoadingWidget()
                      else if (errorMessage != null)
                        _CompanyLoadErrorWidget(
                          message: errorMessage!,
                          onRetry: _loadCompanyList,
                        )
                      else
                        CommonDropdownButton<String>(
                          hintText: 'Select Company',
                          items: companyNameList,
                          onChanged: _onCompanyChanged,
                        ),

                      // if (selectedCompany != null) ...[
                      //   const SizedBox(height: 12),
                      //   _SelectedCompanyInfoWidget(
                      //     company: selectedCompany!,
                      //   ),
                      // ],

                      const SizedBox(height: 20),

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
                            width: 22,
                            height: 22,
                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : Text(
                            'Enter',
                            style: textTheme.bodySmall!
                                .copyWith(
                              color: appTheme.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CompanyLoadingWidget extends StatelessWidget {
  const _CompanyLoadingWidget();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        vertical: 20,
      ),
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text(
            'Loading company list...',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// class _SelectedCompanyInfoWidget extends StatelessWidget {
//   const _SelectedCompanyInfoWidget({
//     required this.company,
//   });
//
//   final CompanyListItem company;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.blue.shade50,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(
//           color: Colors.blue.shade200,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Company: ${company.companyName}',
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             'Base URL: ${company.baseUrl}',
//             style: const TextStyle(
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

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
            label: const Text('Retry'),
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
      companyId: _toInt(
        json['company_id'],
      ),
      companyName:
      json['company_name']?.toString().trim() ?? '',
      baseUrl: normalizeBaseUrl(
        json['base_url']?.toString() ?? '',
      ),
      createdBy: _toNullableInt(
        json['created_by'],
      ),
      creationDate:
      json['creation_date']?.toString().trim() ?? '',
      activeFlag:
      json['active_flag']?.toString().trim() ?? 'N',
    );
  }

  static String normalizeBaseUrl(String value) {
    String normalizedUrl = value.trim();

    while (normalizedUrl.endsWith('/')) {
      normalizedUrl = normalizedUrl.substring(
        0,
        normalizedUrl.length - 1,
      );
    }

    return normalizedUrl;
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString().trim() ?? '',
    ) ??
        0;
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString().trim(),
    );
  }
}