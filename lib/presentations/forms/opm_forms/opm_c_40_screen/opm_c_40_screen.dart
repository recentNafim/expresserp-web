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
//   late UserInfoModel loggedUser;
//
//   bool _isLoading = false;
//   String? _errorMessage;
//
//   List<FirmPlanOrderItem> _joList = [];
//   FirmPlanOrderItem? _selectedJoItem;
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
//   Future<void> _getFirmPlanOrderData() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//       _joList = [];
//       _selectedJoItem = null;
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
//       debugPrint("========== OPM-C-40 API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("p_user_name: ${loggedUser.userId}");
//       debugPrint("========== OPM-C-40 API CALL END ==========");
//
//       final http.Response response = await http.get(
//         url,
//         headers: {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       debugPrint("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 API RESPONSE END ==========");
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
//       debugPrint("========== OPM-C-40 API ERROR ==========");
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
//             const Text(
//               "Selected Item Details",
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const Divider(),
//             _infoRow("File ID", item.fileId.toString()),
//             _infoRow("Job Order No", item.jobOrderNo),
//             _infoRow("Org Code", item.orgCode),
//             _infoRow("Item Code", item.itemCode),
//             _infoRow("Item Name", item.itemName),
//             _infoRow("UOM", item.itemUom),
//             _infoRow("Order Qty", "${item.orderQtyText} ${item.itemUom}"),
//           ],
//         ),
//       ),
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
//               Row(
//                 children: [
//                   const Expanded(
//                     child: Text(
//                       "Firm Plan Order List",
//                       style: TextStyle(
//                         fontSize: 17,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: _isLoading ? null : _getFirmPlanOrderData,
//                     icon: const Icon(Icons.refresh),
//                     tooltip: "Refresh",
//                   ),
//                 ],
//               ),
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
//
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
//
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
//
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
//
//                   onChanged: (FirmPlanOrderItem? value) {
//                     setState(() {
//                       _selectedJoItem = value;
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
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class FirmPlanOrderResponse {
//   final int statusCode;
//   final String message;
//   final List<FirmPlanOrderItem> joList;
//
//   FirmPlanOrderResponse({
//     required this.statusCode,
//     required this.message,
//     required this.joList,
//   });
//
//   factory FirmPlanOrderResponse.fromJson(Map<String, dynamic> json) {
//     return FirmPlanOrderResponse(
//       statusCode: _toInt(json['status_code']),
//       message: json['message']?.toString() ?? '',
//       joList: (json['jo_list'] as List<dynamic>? ?? [])
//           .map((item) => FirmPlanOrderItem.fromJson(item))
//           .toList(),
//     );
//   }
//
//   static int _toInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is double) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
// }
//
// class FirmPlanOrderItem {
//   final int fileId;
//   final String jobOrderNo;
//   final String orgCode;
//   final String itemCode;
//   final String itemName;
//   final String itemUom;
//   final double orderQty;
//
//   FirmPlanOrderItem({
//     required this.fileId,
//     required this.jobOrderNo,
//     required this.orgCode,
//     required this.itemCode,
//     required this.itemName,
//     required this.itemUom,
//     required this.orderQty,
//   });
//
//   factory FirmPlanOrderItem.fromJson(dynamic json) {
//     return FirmPlanOrderItem(
//       fileId: _toInt(json['FILE_ID']),
//       jobOrderNo: json['JOB_ORDER_NO']?.toString() ?? '',
//       orgCode: json['ORG_CODE']?.toString() ?? '',
//       itemCode: json['ITEM_CODE']?.toString() ?? '',
//       itemName: json['ITEM_NAME']?.toString() ?? '',
//       itemUom: json['ITEM_UOM']?.toString() ?? '',
//       orderQty: _toDouble(json['ORDER_QTY']),
//     );
//   }
//
//   static int _toInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is double) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
//
//   static double _toDouble(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value.toDouble();
//     if (value is double) return value;
//     return double.tryParse(value.toString()) ?? 0;
//   }
//
//   String get orderQtyText {
//     if (orderQty % 1 == 0) {
//       return orderQty.toInt().toString();
//     }
//     return orderQty.toString();
//   }
// }











import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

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

  late UserInfoModel loggedUser;

  bool _isLoading = false;
  bool _isRecipeLoading = false;

  String? _errorMessage;
  String? _recipeErrorMessage;
  String? _recipeSuccessMessage;

  List<FirmPlanOrderItem> _joList = [];
  FirmPlanOrderItem? _selectedJoItem;

  List<RecipeItem> _recipeList = [];

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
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

  Future<void> _getFirmPlanOrderData() async {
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
      final Uri url = Uri.parse(
        'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/firm_plan_order_get_data',
      ).replace(
        queryParameters: {
          'p_user_name': loggedUser.userId.toString(),
        },
      );

      debugPrint("========== OPM-C-40 GET API CALL START ==========");
      debugPrint("URL: $url");
      debugPrint("p_user_name: ${loggedUser.userId}");
      debugPrint("========== OPM-C-40 GET API CALL END ==========");

      final http.Response response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint("========== OPM-C-40 GET API RESPONSE START ==========");
      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");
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
      });
    } catch (e) {
      debugPrint("========== OPM-C-40 GET API ERROR ==========");
      debugPrint(e.toString());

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
    final String subline = _sublineController.text.trim();

    setState(() {
      _isRecipeLoading = true;
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _recipeList = [];
    });

    try {
      final Uri url = Uri.parse(
        'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/firm_plan_order_get_data',
      ).replace(
        queryParameters: {
          'p_hr': hr,
          'p_subline': subline,
          'P_ITEM_CODE': selectedItem.itemCode,
          'P_ORG_CODE': selectedItem.orgCode,
          'p_shift': shift,
        },
      );

      debugPrint("========== OPM-C-40 POST API CALL START ==========");
      debugPrint("URL: $url");
      debugPrint("p_hr: $hr");
      debugPrint("p_subline: $subline");
      debugPrint("P_ITEM_CODE: ${selectedItem.itemCode}");
      debugPrint("P_ORG_CODE: ${selectedItem.orgCode}");
      debugPrint("p_shift: $shift");
      debugPrint("========== OPM-C-40 POST API CALL END ==========");

      final http.Response response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint("========== OPM-C-40 POST API RESPONSE START ==========");
      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");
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

      setState(() {
        _recipeSuccessMessage = recipeResponse.message;
        _recipeList = recipeResponse.recipeList;
      });

      _showSnackBar(recipeResponse.message);
    } catch (e) {
      debugPrint("========== OPM-C-40 POST API ERROR ==========");
      debugPrint(e.toString());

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
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _selectedItemDetails() {
    if (_selectedJoItem == null) {
      return const SizedBox.shrink();
    }

    final FirmPlanOrderItem item = _selectedJoItem!;

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [




            // const Text(
            //   "Selected Item Details",
            //   style: TextStyle(
            //     fontSize: 16,
            //     fontWeight: FontWeight.bold,
            //   ),
            // ),
            // const Divider(),
            //
            // _infoRow("File ID", item.fileId.toString()),
            // _infoRow("Job Order No", item.jobOrderNo),
            // _infoRow("Org Code", item.orgCode),
            // _infoRow("Item Code", item.itemCode),
            // _infoRow("Item Name", item.itemName),
            // _infoRow("UOM", item.itemUom),
            // _infoRow("Order Qty", "${item.orderQtyText} ${item.itemUom}"),
            //
            // const SizedBox(height: 14),
            // const Divider(),
            //
            // const Text(
            //   "Production Input",
            //   style: TextStyle(
            //     fontSize: 15,
            //     fontWeight: FontWeight.bold,
            //   ),
            // ),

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
              textInputAction: TextInputAction.next,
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
              // Row(
              //   children: [
              //     const Expanded(
              //       child: Text(
              //         "Firm Plan Order List",
              //         style: TextStyle(
              //           fontSize: 17,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //     ),
              //     IconButton(
              //       onPressed: _isLoading ? null : _getFirmPlanOrderData,
              //       icon: const Icon(Icons.refresh),
              //       tooltip: "Refresh",
              //     ),
              //   ],
              // ),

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
                    });

                    debugPrint("========== OPM-C-40 SELECTED ITEM ==========");
                    debugPrint("FILE_ID: ${value?.fileId}");
                    debugPrint("JOB_ORDER_NO: ${value?.jobOrderNo}");
                    debugPrint("ORG_CODE: ${value?.orgCode}");
                    debugPrint("ITEM_CODE: ${value?.itemCode}");
                    debugPrint("ITEM_NAME: ${value?.itemName}");
                    debugPrint("ITEM_UOM: ${value?.itemUom}");
                    debugPrint("ORDER_QTY: ${value?.orderQty}");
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
    );
  }
}

class FirmPlanOrderResponse {
  final int statusCode;
  final String message;
  final List<FirmPlanOrderItem> joList;

  FirmPlanOrderResponse({
    required this.statusCode,
    required this.message,
    required this.joList,
  });

  factory FirmPlanOrderResponse.fromJson(Map<String, dynamic> json) {
    return FirmPlanOrderResponse(
      statusCode: _toInt(json['status_code']),
      message: json['message']?.toString() ?? '',
      joList: (json['jo_list'] as List<dynamic>? ?? [])
          .map((item) => FirmPlanOrderItem.fromJson(item))
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class FirmPlanOrderItem {
  final int fileId;
  final String jobOrderNo;
  final String orgCode;
  final String itemCode;
  final String itemName;
  final String itemUom;
  final double orderQty;

  FirmPlanOrderItem({
    required this.fileId,
    required this.jobOrderNo,
    required this.orgCode,
    required this.itemCode,
    required this.itemName,
    required this.itemUom,
    required this.orderQty,
  });

  factory FirmPlanOrderItem.fromJson(dynamic json) {
    return FirmPlanOrderItem(
      fileId: _toInt(json['FILE_ID']),
      jobOrderNo: json['JOB_ORDER_NO']?.toString() ?? '',
      orgCode: json['ORG_CODE']?.toString() ?? '',
      itemCode: json['ITEM_CODE']?.toString() ?? '',
      itemName: json['ITEM_NAME']?.toString() ?? '',
      itemUom: json['ITEM_UOM']?.toString() ?? '',
      orderQty: _toDouble(json['ORDER_QTY']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return double.tryParse(value.toString()) ?? 0;
  }

  String get orderQtyText {
    if (orderQty % 1 == 0) {
      return orderQty.toInt().toString();
    }
    return orderQty.toString();
  }
}

class RecipeResponse {
  final int statusCode;
  final String message;
  final List<RecipeItem> recipeList;

  RecipeResponse({
    required this.statusCode,
    required this.message,
    required this.recipeList,
  });

  factory RecipeResponse.fromJson(Map<String, dynamic> json) {
    return RecipeResponse(
      statusCode: _toInt(json['status_code']),
      message: json['message']?.toString() ?? '',
      recipeList: (json['Recipe List'] as List<dynamic>? ?? [])
          .map((item) => RecipeItem.fromJson(item))
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class RecipeItem {
  final String organizationCode;
  final String recipeVersion;
  final String primaryUomCode;
  final String itemCode;
  final String pShift;
  final String pHr;
  final String pSubline;

  RecipeItem({
    required this.organizationCode,
    required this.recipeVersion,
    required this.primaryUomCode,
    required this.itemCode,
    required this.pShift,
    required this.pHr,
    required this.pSubline,
  });

  factory RecipeItem.fromJson(dynamic json) {
    return RecipeItem(
      organizationCode: json['ORGANIZATION_code']?.toString() ?? '',
      recipeVersion: json['RECIPE_VERSION']?.toString() ?? '',
      primaryUomCode: json['PRIMARY_UOM_CODE']?.toString() ?? '',
      itemCode: json['ITEM_CODE']?.toString() ?? '',
      pShift: json['P_SHIFT']?.toString() ?? '',
      pHr: json['P_HR']?.toString() ?? '',
      pSubline: json['P_SUBLINE']?.toString() ?? '',
    );
  }
}