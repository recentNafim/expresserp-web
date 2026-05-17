//
//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// import 'models/firm_plan_order_item.dart';
// import 'models/recipe_item.dart';
//
// class OpmC40Screen extends StatelessWidget {
//   const OpmC40Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-40-SCREEN";
//   static const String routePath = "/OPM-C-40-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC40Body(fromName: fromName);
//   }
// }
//
// class _OpmC40Body extends StatefulWidget {
//   const _OpmC40Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC40Body> createState() => _OpmC40BodyState();
// }
//
// class _OpmC40BodyState extends State<_OpmC40Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _shiftController = TextEditingController();
//   final TextEditingController _hrController = TextEditingController();
//   final TextEditingController _sublineController = TextEditingController();
//
//   late UserInfoModel loggedUser;
//
//   bool _isLoading = false;
//   bool _isRecipeLoading = false;
//
//   String? _errorMessage;
//   String? _recipeErrorMessage;
//   String? _recipeSuccessMessage;
//
//   List<FirmPlanOrderItem> _joList = [];
//   FirmPlanOrderItem? _selectedJoItem;
//
//   List<RecipeItem> _recipeList = [];
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _getFirmPlanOrderData();
//     });
//   }
//
//   @override
//   void dispose() {
//     _shiftController.dispose();
//     _hrController.dispose();
//     _sublineController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _getFirmPlanOrderData() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//       _joList = [];
//       _selectedJoItem = null;
//       _recipeList = [];
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//     });
//
//     try {
//       final Uri url = Uri.parse(
//         'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/firm_plan_order_get_data',
//       ).replace(
//         queryParameters: {
//           'p_user_name': loggedUser.userId.toString(),
//         },
//       );
//
//       debugPrint("========== OPM-C-40 GET API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("p_user_name: ${loggedUser.userId}");
//       debugPrint("========== OPM-C-40 GET API CALL END ==========");
//
//       final http.Response response = await http.get(
//         url,
//         headers: {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 GET API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       debugPrint("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 GET API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final Map<String, dynamic> decodedJson = jsonDecode(response.body);
//
//       final FirmPlanOrderResponse firmPlanOrderResponse =
//       FirmPlanOrderResponse.fromJson(decodedJson);
//
//       if (firmPlanOrderResponse.statusCode != 200) {
//         throw Exception(
//           firmPlanOrderResponse.message.isNotEmpty
//               ? firmPlanOrderResponse.message
//               : "Failed to load data.",
//         );
//       }
//
//       if (firmPlanOrderResponse.joList.isEmpty) {
//         setState(() {
//           _joList = [];
//           _selectedJoItem = null;
//           _errorMessage = "No pending job order data found.";
//         });
//         return;
//       }
//
//       setState(() {
//         _joList = firmPlanOrderResponse.joList;
//         _selectedJoItem = firmPlanOrderResponse.joList.first;
//       });
//     } catch (e) {
//       debugPrint("========== OPM-C-40 GET API ERROR ==========");
//       debugPrint(e.toString());
//
//       setState(() {
//         _errorMessage = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       _showSnackBar(_errorMessage ?? "Something went wrong.");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _submitRecipeData() async {
//     FocusScope.of(context).unfocus();
//
//     if (_selectedJoItem == null) {
//       _showSnackBar("Please select an item first.");
//       return;
//     }
//
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }
//
//     final FirmPlanOrderItem selectedItem = _selectedJoItem!;
//
//     final String shift = _shiftController.text.trim();
//     final String hr = _hrController.text.trim();
//     final bool isPranCompany = _isPranCompany;
//     final String subline = isPranCompany ? _sublineController.text.trim() : "";
//
//     setState(() {
//       _isRecipeLoading = true;
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//       _recipeList = [];
//     });
//
//     try {
//       final Uri url = Uri.parse(
//         'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/firm_plan_order_get_data',
//       ).replace(
//         queryParameters: {
//           'p_hr': hr,
//           'p_subline': subline,
//           'P_ITEM_CODE': selectedItem.itemCode,
//           'P_ORG_CODE': selectedItem.orgCode,
//           'p_shift': shift,
//         },
//       );
//
//       debugPrint("========== OPM-C-40 POST API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("p_hr: $hr");
//       debugPrint("p_subline: $subline");
//       debugPrint("P_ITEM_CODE: ${selectedItem.itemCode}");
//       debugPrint("P_ORG_CODE: ${selectedItem.orgCode}");
//       debugPrint("p_shift: $shift");
//       debugPrint("========== OPM-C-40 POST API CALL END ==========");
//
//       final http.Response response = await http.post(
//         url,
//         headers: {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 POST API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       debugPrint("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 POST API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final Map<String, dynamic> decodedJson = jsonDecode(response.body);
//
//       final RecipeResponse recipeResponse = RecipeResponse.fromJson(decodedJson);
//
//       if (recipeResponse.statusCode != 200) {
//         throw Exception(
//           recipeResponse.message.isNotEmpty
//               ? recipeResponse.message
//               : "Failed to submit data.",
//         );
//       }
//
//       setState(() {
//         _recipeSuccessMessage = recipeResponse.message;
//         _recipeList = recipeResponse.recipeList;
//       });
//
//       _showSnackBar(recipeResponse.message);
//     } catch (e) {
//       debugPrint("========== OPM-C-40 POST API ERROR ==========");
//       debugPrint(e.toString());
//
//       setState(() {
//         _recipeErrorMessage = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       _showSnackBar(_recipeErrorMessage ?? "Something went wrong.");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isRecipeLoading = false;
//         });
//       }
//     }
//   }
//
//   void _showSnackBar(String message) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//       ),
//     );
//   }
//
//   InputDecoration _inputDecoration({
//     required String label,
//     String? hintText,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       hintText: hintText,
//       border: const OutlineInputBorder(),
//       enabledBorder: const OutlineInputBorder(),
//       focusedBorder: const OutlineInputBorder(
//         borderSide: BorderSide(color: Colors.green, width: 1.5),
//       ),
//       contentPadding: const EdgeInsets.symmetric(
//         horizontal: 12,
//         vertical: 14,
//       ),
//     );
//   }
//
//   Widget _infoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 7),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 115,
//             child: Text(
//               "$title:",
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(value),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _selectedItemDetails() {
//     if (_selectedJoItem == null) {
//       return const SizedBox.shrink();
//     }
//
//     final FirmPlanOrderItem item = _selectedJoItem!;
//
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.zero,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//
//
//
//
//             // const Text(
//             //   "Selected Item Details",
//             //   style: TextStyle(
//             //     fontSize: 16,
//             //     fontWeight: FontWeight.bold,
//             //   ),
//             // ),
//             // const Divider(),
//             //
//             // _infoRow("File ID", item.fileId.toString()),
//             // _infoRow("Job Order No", item.jobOrderNo),
//             // _infoRow("Org Code", item.orgCode),
//             // _infoRow("Item Code", item.itemCode),
//             // _infoRow("Item Name", item.itemName),
//             // _infoRow("UOM", item.itemUom),
//             // _infoRow("Order Qty", "${item.orderQtyText} ${item.itemUom}"),
//             //
//             // const SizedBox(height: 14),
//             // const Divider(),
//             //
//             // const Text(
//             //   "Production Input",
//             //   style: TextStyle(
//             //     fontSize: 15,
//             //     fontWeight: FontWeight.bold,
//             //   ),
//             // ),
//
//             const SizedBox(height: 12),
//
//             TextFormField(
//               controller: _shiftController,
//               textInputAction: TextInputAction.next,
//               decoration: _inputDecoration(
//                 label: "Shift",
//                 hintText: "Example: CAT2",
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return "Please enter shift";
//                 }
//                 return null;
//               },
//             ),
//
//             const SizedBox(height: 12),
//
//             TextFormField(
//               controller: _hrController,
//               keyboardType: TextInputType.number,
//               textInputAction: _isPranCompany ? TextInputAction.next : TextInputAction.done,
//               decoration: _inputDecoration(
//                 label: "HR",
//                 hintText: "Example: 2",
//               ),
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return "Please enter HR";
//                 }
//                 return null;
//               },
//             ),
//
//             const SizedBox(height: 12),
//
//             // TextFormField(
//             //   controller: _sublineController,
//             //   textInputAction: TextInputAction.done,
//             //   decoration: _inputDecoration(
//             //     label: "Subline",
//             //     hintText: "Example: subline",
//             //   ),
//             //   validator: (value) {
//             //     if (value == null || value.trim().isEmpty) {
//             //       return "Please enter subline";
//             //     }
//             //     return null;
//             //   },
//             // ),
//
//
//             if (_isPranCompany) ...[
//               const SizedBox(height: 12),
//
//               TextFormField(
//                 controller: _sublineController,
//                 textInputAction: TextInputAction.done,
//                 decoration: _inputDecoration(
//                   label: "Subline",
//                   hintText: "Example: subline",
//                 ),
//                 validator: (value) {
//                   if (value == null || value.trim().isEmpty) {
//                     return "Please enter subline";
//                   }
//                   return null;
//                 },
//               ),
//             ] else ...[
//               Builder(
//                 builder: (_) {
//                   _sublineController.clear();
//                   return const SizedBox.shrink();
//                 },
//               ),
//             ],
//
//             const SizedBox(height: 14),
//
//             SizedBox(
//               height: 48,
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: _isRecipeLoading ? null : _submitRecipeData,
//                 icon: _isRecipeLoading
//                     ? const SizedBox(
//                   height: 18,
//                   width: 18,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 )
//                     : const Icon(Icons.send),
//                 label: Text(_isRecipeLoading ? "Submitting..." : "Submit"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
//   bool get _isPranCompany {
//     final String orgCode = _selectedJoItem?.orgCode.trim().toUpperCase() ?? "";
//
//     // PRAN org code normally P দিয়ে শুরু হলে true হবে।
//     // তোমার project-এ companyName/companyCode থাকলে এই logic সেখানে replace করতে পারো।
//     return orgCode.startsWith("P") || orgCode.contains("PRAN");
//   }
//
//   Widget _recipeResultWidget() {
//     if (_recipeErrorMessage == null &&
//         _recipeSuccessMessage == null &&
//         _recipeList.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     return Column(
//       children: [
//         const SizedBox(height: 16),
//
//         if (_recipeErrorMessage != null)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               border: Border.all(color: Colors.red.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _recipeErrorMessage!,
//               style: const TextStyle(
//                 color: Colors.red,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//
//         if (_recipeSuccessMessage != null)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade50,
//               border: Border.all(color: Colors.green.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _recipeSuccessMessage!,
//               style: const TextStyle(
//                 color: Colors.green,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//
//         if (_recipeList.isNotEmpty) ...[
//           const SizedBox(height: 12),
//
//           Card(
//             elevation: 2,
//             margin: EdgeInsets.zero,
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Recipe List",
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const Divider(),
//
//                   ..._recipeList.map((RecipeItem recipe) {
//                     return Container(
//                       width: double.infinity,
//                       margin: const EdgeInsets.only(bottom: 10),
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade50,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.grey.shade300),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _infoRow("Org Code", recipe.organizationCode),
//                           _infoRow("Recipe Version", recipe.recipeVersion),
//                           _infoRow("Primary UOM", recipe.primaryUomCode),
//                           _infoRow("Item Code", recipe.itemCode),
//                           _infoRow("Shift", recipe.pShift),
//                           _infoRow("HR", recipe.pHr),
//                           if (_isPranCompany) _infoRow("Subline", recipe.pSubline),
//                         ],
//                       ),
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _loadingWidget() {
//     return const Center(
//       child: Padding(
//         padding: EdgeInsets.only(top: 30),
//         child: CircularProgressIndicator(),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               // Row(
//               //   children: [
//               //     const Expanded(
//               //       child: Text(
//               //         "Firm Plan Order List",
//               //         style: TextStyle(
//               //           fontSize: 17,
//               //           fontWeight: FontWeight.bold,
//               //         ),
//               //       ),
//               //     ),
//               //     IconButton(
//               //       onPressed: _isLoading ? null : _getFirmPlanOrderData,
//               //       icon: const Icon(Icons.refresh),
//               //       tooltip: "Refresh",
//               //     ),
//               //   ],
//               // ),
//
//               const SizedBox(height: 12),
//
//               if (_isLoading) _loadingWidget(),
//
//               if (!_isLoading && _errorMessage != null) ...[
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     border: Border.all(color: Colors.red.shade200),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     _errorMessage!,
//                     style: const TextStyle(
//                       color: Colors.red,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ],
//
//               if (!_isLoading && _joList.isNotEmpty) ...[
//                 DropdownButtonFormField<FirmPlanOrderItem>(
//                   value: _selectedJoItem,
//                   isExpanded: true,
//                   menuMaxHeight: 420,
//                   itemHeight: null,
//                   decoration: _inputDecoration(
//                     label: "Select Job Order Item",
//                   ),
//                   selectedItemBuilder: (BuildContext context) {
//                     return _joList.map((FirmPlanOrderItem item) {
//                       return Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           "JO: ${item.jobOrderNo} | Org: ${item.orgCode} | Item: ${item.itemCode} | Qty: ${item.orderQtyText}",
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 1,
//                           style: const TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       );
//                     }).toList();
//                   },
//                   items: _joList.map((FirmPlanOrderItem item) {
//                     return DropdownMenuItem<FirmPlanOrderItem>(
//                       value: item,
//                       child: Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "JO No: ${item.jobOrderNo}",
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 13,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               "Org Code: ${item.orgCode}",
//                               style: const TextStyle(fontSize: 12),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               "Item Code: ${item.itemCode}",
//                               style: const TextStyle(fontSize: 12),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               "Quantity: ${item.orderQtyText} ${item.itemUom}",
//                               style: const TextStyle(
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             const Divider(),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                   onChanged: (FirmPlanOrderItem? value) {
//                     setState(() {
//                       _selectedJoItem = value;
//                       _recipeList = [];
//                       _recipeErrorMessage = null;
//                       _recipeSuccessMessage = null;
//
//                       if (value != null) {
//                         final String orgCode = value.orgCode.trim().toUpperCase();
//                         final bool isPran = orgCode.startsWith("P") || orgCode.contains("PRAN");
//
//                         if (!isPran) {
//                           _sublineController.clear();
//                         }
//                       }
//                     });
//
//                     debugPrint("========== OPM-C-40 SELECTED ITEM ==========");
//                     debugPrint("FILE_ID: ${value?.fileId}");
//                     debugPrint("JOB_ORDER_NO: ${value?.jobOrderNo}");
//                     debugPrint("ORG_CODE: ${value?.orgCode}");
//                     debugPrint("ITEM_CODE: ${value?.itemCode}");
//                     debugPrint("ITEM_NAME: ${value?.itemName}");
//                     debugPrint("ITEM_UOM: ${value?.itemUom}");
//                     debugPrint("ORDER_QTY: ${value?.orderQty}");
//                   },
//                 ),
//
//                 const SizedBox(height: 16),
//
//                 _selectedItemDetails(),
//
//                 _recipeResultWidget(),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//



import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'models/firm_plan_order_item.dart';
import 'models/recipe_item.dart';

class OpmC40Screen extends StatelessWidget {
  const OpmC40Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-40-SCREEN";
  static const String routePath = "/OPM-C-40-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC40Body(fromName: fromName);
  }
}

class _OpmC40Body extends StatefulWidget {
  const _OpmC40Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC40Body> createState() => _OpmC40BodyState();
}

class _OpmC40BodyState extends State<_OpmC40Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _shiftController = TextEditingController();
  final TextEditingController _hrController = TextEditingController();
  final TextEditingController _sublineController = TextEditingController();

  UserInfoModel? loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  bool _isLoading = false;
  bool _isRecipeLoading = false;

  String? _errorMessage;
  String? _recipeErrorMessage;
  String? _recipeSuccessMessage;

  List<FirmPlanOrderItem> _joList = [];
  FirmPlanOrderItem? _selectedJoItem;

  List<RecipeItem> _recipeList = [];

  String _companyText = "";
  bool _isPranCompanyValue = false;

  bool get _isPranCompany => _isPranCompanyValue;

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    final UserInfoModel? user =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user != null) {
      _syncCompanyFromUser(user);
    } else {
      _isPranCompanyValue = _resolveIsPranCompany();
    }

    debugPrint("✅ OPM-C-40 FINAL DYNAMIC BASE URL FROM CONFIG => $_baseUrl");
    debugPrint("✅ OPM-C-40 APP CONFIG TYPE => ${_config.runtimeType}");
    debugPrint("✅ OPM-C-40 LOGGED USER COMPANY TEXT => $_companyText");
    debugPrint("✅ OPM-C-40 IS PRAN COMPANY => $_isPranCompanyValue");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _getFirmPlanOrderData();
    });
  }

  @override
  void dispose() {
    _shiftController.dispose();
    _hrController.dispose();
    _sublineController.dispose();
    super.dispose();
  }

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final String safePath = path.startsWith('/') ? path : '/$path';
    final Uri uri = Uri.parse("$_baseUrl$safePath");

    debugPrint("🌐 OPM-C-40 BASE URL => $_baseUrl");
    debugPrint("🌐 OPM-C-40 REQUEST URI BEFORE QUERY => $uri");

    if (query == null) return uri;

    final Uri finalUri = uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );

    debugPrint("🌐 OPM-C-40 FINAL REQUEST URI => $finalUri");

    return finalUri;
  }

  void _syncCompanyFromUser(UserInfoModel user) {
    final String text = _readCompanyTextFromUser(user);

    if (text.trim().isNotEmpty) {
      _companyText = text.trim();
    }

    _isPranCompanyValue = _resolveIsPranCompany();

    if (!_isPranCompanyValue) {
      _sublineController.clear();
    }

    debugPrint("========== OPM-C-40 COMPANY SYNC ==========");
    debugPrint("companyText: $_companyText");
    debugPrint("configType: ${_config.runtimeType}");
    debugPrint("isPranCompany: $_isPranCompanyValue");
    debugPrint("==========================================");
  }

  bool _resolveIsPranCompany() {
    final String company = _companyText.trim().toUpperCase();

    if (company.contains("RFL")) {
      return false;
    }

    if (company.contains("PRAN")) {
      return true;
    }

    final String configType = _config.runtimeType.toString().toUpperCase();

    if (configType.contains("RFL")) {
      return false;
    }

    if (configType.contains("PRAN")) {
      return true;
    }

    /*
      Default false রাখা হয়েছে।
      কারণ company detect না হলে RFL ধরে Subline hide থাকবে।
      PRAN হলে AppConfig type বা logged user company text থেকে PRAN detect হবে।
    */
    return false;
  }

  String _readCompanyTextFromUser(UserInfoModel user) {
    final dynamic dynamicUser = user;

    final List<String> values = [];

    void addValue(dynamic value) {
      if (value == null) return;

      final String text = value.toString().trim();

      if (text.isNotEmpty && text.toLowerCase() != "null") {
        values.add(text);
      }
    }

    try {
      addValue(dynamicUser.company);
    } catch (_) {}

    try {
      addValue(dynamicUser.companyName);
    } catch (_) {}

    try {
      addValue(dynamicUser.companyCode);
    } catch (_) {}

    try {
      addValue(dynamicUser.companyShortName);
    } catch (_) {}

    try {
      addValue(dynamicUser.compName);
    } catch (_) {}

    try {
      addValue(dynamicUser.compCode);
    } catch (_) {}

    try {
      addValue(dynamicUser.businessGroup);
    } catch (_) {}

    try {
      addValue(dynamicUser.groupName);
    } catch (_) {}

    try {
      addValue(dynamicUser.organizationName);
    } catch (_) {}

    try {
      final dynamic jsonData = dynamicUser.toJson();

      if (jsonData is Map) {
        final List<String> keys = [
          "company",
          "companyName",
          "company_name",
          "companyCode",
          "company_code",
          "companyShortName",
          "company_short_name",
          "compName",
          "comp_name",
          "compCode",
          "comp_code",
          "businessGroup",
          "business_group",
          "groupName",
          "group_name",
          "organizationName",
          "organization_name",
        ];

        for (final String key in keys) {
          addValue(jsonData[key]);
        }
      }
    } catch (_) {}

    return values.join(" | ");
  }

  Future<void> _getFirmPlanOrderData() async {
    final UserInfoModel? user =
        loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = "User information not found. Please login again.";
        _joList = [];
        _selectedJoItem = null;
        _recipeList = [];
        _recipeErrorMessage = null;
        _recipeSuccessMessage = null;
      });

      _showSnackBar("User information not found. Please login again.");
      return;
    }

    _syncCompanyFromUser(user);

    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _joList = [];
      _selectedJoItem = null;
      _recipeList = [];
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
    });

    try {
      final Uri url = _u(
        '/ords/rpro/opm/batch/firm_plan_order_get_data',
        query: {
          'p_user_name': user.userId.toString(),
        },
      );

      debugPrint("========== OPM-C-40 GET API CALL START ==========");
      debugPrint("URL: $url");
      debugPrint("p_user_name: ${user.userId}");
      debugPrint("companyText: $_companyText");
      debugPrint("isPranCompany: $_isPranCompany");
      debugPrint("========== OPM-C-40 GET API CALL END ==========");

      final http.Response response = await http.get(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      debugPrint("========== OPM-C-40 GET API RESPONSE START ==========");
      debugPrint("Status Code: ${response.statusCode}");
      _debugPrintLong("Response Body: ${response.body}");
      debugPrint("========== OPM-C-40 GET API RESPONSE END ==========");

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final Map<String, dynamic> decodedJson = jsonDecode(response.body);

      final FirmPlanOrderResponse firmPlanOrderResponse =
      FirmPlanOrderResponse.fromJson(decodedJson);

      if (firmPlanOrderResponse.statusCode != 200) {
        throw Exception(
          firmPlanOrderResponse.message.isNotEmpty
              ? firmPlanOrderResponse.message
              : "Failed to load data.",
        );
      }

      if (!mounted) return;

      if (firmPlanOrderResponse.joList.isEmpty) {
        setState(() {
          _joList = [];
          _selectedJoItem = null;
          _errorMessage = "No pending job order data found.";
        });
        return;
      }

      setState(() {
        _joList = firmPlanOrderResponse.joList;
        _selectedJoItem = firmPlanOrderResponse.joList.first;
        _recipeList = [];
        _recipeErrorMessage = null;
        _recipeSuccessMessage = null;

        if (!_isPranCompany) {
          _sublineController.clear();
        }
      });
    } catch (e) {
      debugPrint("========== OPM-C-40 GET API ERROR ==========");
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
      });

      _showSnackBar(_errorMessage ?? "Something went wrong.");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitRecipeData() async {
    FocusScope.of(context).unfocus();

    if (_isRecipeLoading) {
      return;
    }

    if (_selectedJoItem == null) {
      _showSnackBar("Please select an item first.");
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final FirmPlanOrderItem selectedItem = _selectedJoItem!;

    final String shift = _shiftController.text.trim();
    final String hr = _hrController.text.trim();

    final bool isPranCompany = _isPranCompany;
    final String subline = isPranCompany ? _sublineController.text.trim() : "";

    final Map<String, dynamic> queryParams = {
      'p_hr': hr,
      'P_ITEM_CODE': selectedItem.itemCode,
      'P_ORG_CODE': selectedItem.orgCode,
      'p_shift': shift,
    };

    if (isPranCompany) {
      queryParams['p_subline'] = subline;
    }

    if (!mounted) return;

    setState(() {
      _isRecipeLoading = true;
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _recipeList = [];
    });

    try {
      final Uri url = _u(
        '/ords/rpro/opm/batch/firm_plan_order_get_data',
        query: queryParams,
      );

      debugPrint("========== OPM-C-40 POST API CALL START ==========");
      debugPrint("URL: $url");
      debugPrint("companyText: $_companyText");
      debugPrint("configType: ${_config.runtimeType}");
      debugPrint("isPranCompany: $isPranCompany");
      debugPrint("p_hr: $hr");
      debugPrint(
        isPranCompany ? "p_subline: $subline" : "p_subline: skipped for RFL",
      );
      debugPrint("P_ITEM_CODE: ${selectedItem.itemCode}");
      debugPrint("P_ORG_CODE: ${selectedItem.orgCode}");
      debugPrint("p_shift: $shift");
      debugPrint("========== OPM-C-40 POST API CALL END ==========");

      final http.Response response = await http.post(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      debugPrint("========== OPM-C-40 POST API RESPONSE START ==========");
      debugPrint("Status Code: ${response.statusCode}");
      _debugPrintLong("Response Body: ${response.body}");
      debugPrint("========== OPM-C-40 POST API RESPONSE END ==========");

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final Map<String, dynamic> decodedJson = jsonDecode(response.body);

      final RecipeResponse recipeResponse = RecipeResponse.fromJson(decodedJson);

      if (recipeResponse.statusCode != 200) {
        throw Exception(
          recipeResponse.message.isNotEmpty
              ? recipeResponse.message
              : "Failed to submit data.",
        );
      }

      if (!mounted) return;

      setState(() {
        _recipeSuccessMessage = recipeResponse.message;
        _recipeList = recipeResponse.recipeList;
      });

      _showSnackBar(recipeResponse.message);
    } catch (e) {
      debugPrint("========== OPM-C-40 POST API ERROR ==========");
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        _recipeErrorMessage = e.toString().replaceFirst("Exception: ", "");
      });

      _showSnackBar(_recipeErrorMessage ?? "Something went wrong.");
    } finally {
      if (mounted) {
        setState(() {
          _isRecipeLoading = false;
        });
      }
    }
  }

  void _debugPrintLong(String text) {
    const int chunkSize = 800;

    if (text.length <= chunkSize) {
      debugPrint(text);
      return;
    }

    for (int i = 0; i < text.length; i += chunkSize) {
      final int end =
      (i + chunkSize < text.length) ? i + chunkSize : text.length;
      debugPrint(text.substring(i, end));
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      border: const OutlineInputBorder(),
      enabledBorder: const OutlineInputBorder(),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.green, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value.isEmpty ? "-" : value),
          ),
        ],
      ),
    );
  }

  Widget _selectedItemDetails() {
    if (_selectedJoItem == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            TextFormField(
              controller: _shiftController,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                label: "Shift",
                hintText: "Example: CAT2",
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter shift";
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _hrController,
              keyboardType: TextInputType.number,
              textInputAction:
              _isPranCompany ? TextInputAction.next : TextInputAction.done,
              decoration: _inputDecoration(
                label: "HR",
                hintText: "Example: 2",
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter HR";
                }
                return null;
              },
            ),

            if (_isPranCompany) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _sublineController,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration(
                  label: "Subline",
                  hintText: "Example: subline",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter subline";
                  }
                  return null;
                },
              ),
            ],

            const SizedBox(height: 14),

            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRecipeLoading ? null : _submitRecipeData,
                icon: _isRecipeLoading
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.send),
                label: Text(_isRecipeLoading ? "Submitting..." : "Submit"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recipeResultWidget() {
    if (_recipeErrorMessage == null &&
        _recipeSuccessMessage == null &&
        _recipeList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        const SizedBox(height: 16),

        if (_recipeErrorMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _recipeErrorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

        if (_recipeSuccessMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _recipeSuccessMessage!,
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

        if (_recipeList.isNotEmpty) ...[
          const SizedBox(height: 12),

          Card(
            elevation: 2,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recipe List",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(),

                  ..._recipeList.map((RecipeItem recipe) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow("Org Code", recipe.organizationCode),
                          _infoRow("Recipe Version", recipe.recipeVersion),
                          _infoRow("Primary UOM", recipe.primaryUomCode),
                          _infoRow("Item Code", recipe.itemCode),
                          _infoRow("Shift", recipe.pShift),
                          _infoRow("HR", recipe.pHr),
                          if (_isPranCompany)
                            _infoRow("Subline", recipe.pSubline),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _loadingWidget() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 30),
        child: CircularProgressIndicator(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 12),

              if (_isLoading) _loadingWidget(),

              if (!_isLoading && _errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],

              if (!_isLoading && _joList.isNotEmpty) ...[
                DropdownButtonFormField<FirmPlanOrderItem>(
                  value: _selectedJoItem,
                  isExpanded: true,
                  menuMaxHeight: 420,
                  itemHeight: null,
                  decoration: _inputDecoration(
                    label: "Select Job Order Item",
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return _joList.map((FirmPlanOrderItem item) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "JO: ${item.jobOrderNo} | Org: ${item.orgCode} | Item: ${item.itemCode} | Qty: ${item.orderQtyText}",
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  items: _joList.map((FirmPlanOrderItem item) {
                    return DropdownMenuItem<FirmPlanOrderItem>(
                      value: item,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "JO No: ${item.jobOrderNo}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Org Code: ${item.orgCode}",
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Item Code: ${item.itemCode}",
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Quantity: ${item.orderQtyText} ${item.itemUom}",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Divider(),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (FirmPlanOrderItem? value) {
                    setState(() {
                      _selectedJoItem = value;
                      _recipeList = [];
                      _recipeErrorMessage = null;
                      _recipeSuccessMessage = null;

                      if (!_isPranCompany) {
                        _sublineController.clear();
                      }
                    });

                    debugPrint("========== OPM-C-40 SELECTED ITEM ==========");
                    debugPrint("FILE_ID: ${value?.fileId}");
                    debugPrint("JOB_ORDER_NO: ${value?.jobOrderNo}");
                    debugPrint("ORG_CODE: ${value?.orgCode}");
                    debugPrint("ITEM_CODE: ${value?.itemCode}");
                    debugPrint("ITEM_NAME: ${value?.itemName}");
                    debugPrint("ITEM_UOM: ${value?.itemUom}");
                    debugPrint("ORDER_QTY: ${value?.orderQty}");
                    debugPrint("companyText: $_companyText");
                    debugPrint("configType: ${_config.runtimeType}");
                    debugPrint("isPranCompany: $_isPranCompany");
                  },
                ),

                const SizedBox(height: 16),

                _selectedItemDetails(),

                _recipeResultWidget(),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}
