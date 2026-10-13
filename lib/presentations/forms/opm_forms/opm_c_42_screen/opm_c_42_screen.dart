//
// import 'dart:async';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
//
// import '../opm_c_46_screen/opm_c_46_screen.dart';
//
// import '../../../../app_data/models/user_info_model.dart';
// import '../../../../app_dependency/di_container.dart';
// import '../../../../config/app_config.dart';
// import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
//
// class OpmC42Screen extends StatelessWidget {
//   const OpmC42Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-42-SCREEN";
//   static const String routePath = "/OPM-C-42-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC42Body(fromName: fromName);
//   }
// }
//
// class _OpmC42Body extends StatefulWidget {
//   const _OpmC42Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC42Body> createState() => _OpmC42BodyState();
// }
//
// class _OpmC42BodyState extends State<_OpmC42Body> {
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   final TextEditingController _batchSizeController = TextEditingController();
//   final TextEditingController _numBatchesController = TextEditingController();
//   final TextEditingController _batchSearchController = TextEditingController();
//
//   UserInfoModel? loggedUser;
//
//   bool _isLoading = false;
//   bool _isSubmitting = false;
//   bool _isRecipeLoading = false;
//
//   String? _errorMessage;
//   String? _recipeErrorMessage;
//
//   List<ConvartBatchModel> _batchList = [];
//   ConvartBatchModel? _selectedBatch;
//
//   List<FpoRecipeModel> _recipeList = [];
//   FpoRecipeModel? _selectedRecipe;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _config = getService<AppConfig>();
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     final UserInfoModel? user =
//         context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     loggedUser = user;
//
//     debugPrint("✅ OPM-C-42 FINAL DYNAMIC BASE URL FROM CONFIG => $_baseUrl");
//     debugPrint("✅ OPM-C-42 APP CONFIG TYPE => ${_config.runtimeType}");
//     debugPrint("✅ OPM-C-42 LOGGED USER ID => ${loggedUser?.userId}");
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       _loadBatchList();
//     });
//   }
//
//   @override
//   void dispose() {
//     _batchSizeController.dispose();
//     _numBatchesController.dispose();
//     _batchSearchController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadBatchList() async {
//     if (_isLoading) return;
//
//     final String userId = loggedUser?.userId.toString() ?? "";
//
//     debugPrint("✅ OPM-C-42 API USER ID PARAM => $userId");
//
//     if (userId.trim().isEmpty) {
//       setState(() {
//         _errorMessage = "Logged user not found";
//       });
//
//       _showMessage("Logged user not found", isError: true);
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//
//       _selectedBatch = null;
//       _recipeList = [];
//       _selectedRecipe = null;
//       _recipeErrorMessage = null;
//     });
//
//     try {
//       final List<ConvartBatchModel> result =
//       await OpmC42ApiService.getConvartBatchList(
//         baseUrl: _baseUrl,
//         userName: userId,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _batchList = result;
//         _selectedBatch = null;
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       final String message = e.toString().replaceFirst("Exception: ", "");
//
//       setState(() {
//         _isLoading = false;
//         _errorMessage = message;
//       });
//
//       _showMessage(message, isError: true);
//     }
//   }
//
//   Future<void> _loadRecipeList({
//     required ConvartBatchModel batch,
//   }) async {
//     if (_isRecipeLoading) return;
//
//     final String itemCode = batch.itemCode.trim();
//     final String orgCode = batch.organizationCode.trim();
//
//     if (itemCode.isEmpty) {
//       _showMessage("Item code not found", isError: true);
//       return;
//     }
//
//     if (orgCode.isEmpty) {
//       _showMessage("Organization code not found", isError: true);
//       return;
//     }
//
//     final int selectedBatchId = batch.batchId;
//
//     setState(() {
//       _isRecipeLoading = true;
//       _recipeErrorMessage = null;
//       _recipeList = [];
//       _selectedRecipe = null;
//     });
//
//     try {
//       final List<FpoRecipeModel> result =
//       await OpmC42ApiService.getRecipeList(
//         baseUrl: _baseUrl,
//         itemCode: itemCode,
//         orgCode: orgCode,
//       );
//
//       if (!mounted) return;
//
//       if (_selectedBatch?.batchId != selectedBatchId) {
//         return;
//       }
//
//       setState(() {
//         _recipeList = result;
//         _selectedRecipe = result.length == 1 ? result.first : null;
//         _isRecipeLoading = false;
//       });
//
//       if (result.isEmpty) {
//         _showMessage("No recipe found for this item", isError: true);
//       }
//     } catch (e) {
//       if (!mounted) return;
//
//       if (_selectedBatch?.batchId != selectedBatchId) {
//         return;
//       }
//
//       final String message = e.toString().replaceFirst("Exception: ", "");
//
//       setState(() {
//         _isRecipeLoading = false;
//         _recipeErrorMessage = message;
//         _recipeList = [];
//         _selectedRecipe = null;
//       });
//
//       _showMessage(message, isError: true);
//     }
//   }
//
//   Future<void> _createFpoBatch() async {
//     if (_isSubmitting) return;
//
//     final ConvartBatchModel? selectedBatch = _selectedBatch;
//     final FpoRecipeModel? selectedRecipe = _selectedRecipe;
//
//     final String userId = loggedUser?.userId.toString() ?? "";
//     final String batchSize = _batchSizeController.text.trim();
//     final String numBatches = _numBatchesController.text.trim();
//
//     if (selectedBatch == null) {
//       _showMessage("Please select a batch first", isError: true);
//       return;
//     }
//
//     if (_isRecipeLoading) {
//       _showMessage("Please wait, recipe is loading", isError: true);
//       return;
//     }
//
//     if (selectedRecipe == null) {
//       _showMessage("Please select a recipe first", isError: true);
//       return;
//     }
//
//     if (selectedRecipe.recipeValidityRuleId <= 0) {
//       _showMessage("Invalid selected recipe validity rule id", isError: true);
//       return;
//     }
//
//     if (userId.isEmpty) {
//       _showMessage("Logged user not found", isError: true);
//       return;
//     }
//
//     if (batchSize.isEmpty) {
//       _showMessage("Please enter batch size", isError: true);
//       return;
//     }
//
//     if (numBatches.isEmpty) {
//       _showMessage("Please enter number of batches", isError: true);
//       return;
//     }
//
//     final num? parsedBatchSize = num.tryParse(batchSize);
//     final int? parsedNumBatches = int.tryParse(numBatches);
//
//     if (parsedBatchSize == null || parsedBatchSize <= 0) {
//       _showMessage("Please enter valid batch size", isError: true);
//       return;
//     }
//
//     if (parsedNumBatches == null || parsedNumBatches <= 0) {
//       _showMessage("Please enter valid number of batches", isError: true);
//       return;
//     }
//
//     final int selectedRecipeValidityRuleId =
//         selectedRecipe.recipeValidityRuleId;
//
//     debugPrint(
//       "✅ SELECTED RECIPE_VALIDITY_RULE_ID => $selectedRecipeValidityRuleId",
//     );
//
//     setState(() {
//       _isSubmitting = true;
//     });
//
//     try {
//       final CreateFpoBatchResult result =
//       await OpmC42ApiService.createFpoBatch(
//         baseUrl: _baseUrl,
//         batchId: selectedBatch.batchId,
//         orgCode: selectedBatch.organizationCode,
//         userName: userId,
//         batchSizeIn: batchSize,
//         numBatchesIn: numBatches,
//         validityRuleIdIn: selectedRecipeValidityRuleId,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _isSubmitting = false;
//       });
//
//       await _showCreateFpoSuccessDialog(
//         result: result,
//         selectedBatch: selectedBatch,
//         selectedRecipe: selectedRecipe,
//         batchSize: batchSize,
//         numBatches: numBatches,
//       );
//
//       // Navigate only after FPO creation succeeds and the user closes
//       // the success dialog by tapping OK.
//       if (!mounted) return;
//
//       _batchSizeController.clear();
//       _numBatchesController.clear();
//
//       await Navigator.of(context).push<void>(
//         MaterialPageRoute<void>(
//           builder: (_) => OpmC46Screen(fromName: widget.fromName),
//         ),
//       );
//
//       // Refresh the source page if the user returns from Batch Release.
//       if (!mounted) return;
//       await _loadBatchList();
//     } catch (e) {
//       if (!mounted) return;
//
//       final String message = e.toString().replaceFirst("Exception: ", "");
//
//       setState(() {
//         _isSubmitting = false;
//       });
//
//       _showMessage(message, isError: true);
//     }
//   }
//
//   Future<void> _showCreateFpoSuccessDialog({
//     required CreateFpoBatchResult result,
//     required ConvartBatchModel selectedBatch,
//     required FpoRecipeModel selectedRecipe,
//     required String batchSize,
//     required String numBatches,
//   }) async {
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.green),
//               SizedBox(width: 8),
//               Text("Success"),
//             ],
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   result.message.trim().isEmpty
//                       ? "FPO batch created successfully."
//                       : result.message,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//
//                 _successInfoRow(
//                   "Recipe Version:",
//                   selectedRecipe.recipeVersion.toString(),
//                 ),
//                 if (selectedRecipe.recipeDescription.trim().isNotEmpty)
//                   Text(
//                     "Recipe Description:\n"+
//                         selectedRecipe.recipeDescription,
//                   ),
//                 // _successInfoRow(
//                 //   "Validity Rule ID:",
//                 //   selectedRecipe.recipeValidityRuleId.toString(),
//                 // ),
//                 // _successInfoRow("Recipe UOM:", selectedRecipe.primaryUomCode),
//
//                 const SizedBox(height: 10),
//                 const Divider(height: 1),
//                 const SizedBox(height: 10),
//
//                 if (result.createdBatches.isEmpty)
//                   const Text(
//                     "No created batch details found.",
//                     style: TextStyle(fontSize: 14),
//                   )
//                 else
//                   ...result.createdBatches.asMap().entries.map((entry) {
//                     final int index = entry.key;
//                     final CreatedBatchInfo batch = entry.value;
//
//                     return Container(
//                       width: double.infinity,
//                       margin: const EdgeInsets.only(bottom: 12),
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: Colors.green.withOpacity(0.06),
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(
//                           color: Colors.green.withOpacity(0.35),
//                         ),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Created Batch ${index + 1}",
//                             style: const TextStyle(
//                               fontSize: 15,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           // _successInfoRow("Batch ID:", batch.batchId),
//                           _successInfoRow("Batch No:", batch.batchNo),
//                           _successInfoRow("Batch Status:", batch.batchStatus),
//                           // _successInfoRow("FPO ID:", batch.fpoId),
//                           // _successInfoRow(
//                           //   "Organization ID:",
//                           //   batch.organizationId,
//                           // ),
//                           _successInfoRow("Product Qty:", batch.productQty),
//                           _successInfoRow(
//                             "Plan Start Date:",
//                             batch.planStartDate,
//                           ),
//                           // _successInfoRow(
//                           //   "Plan Complete Date:",
//                           //   batch.planCmpltDate,
//                           // ),
//                         ],
//                       ),
//                     );
//                   }).toList(),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _successInfoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 145,
//             child: Text(
//               title,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value.trim().isEmpty ? "-" : value,
//               style: const TextStyle(fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showMessage(String message, {bool isError = false}) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : Colors.green,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: 'Convert FPO to Batch'),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: _buildBody(),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }
//
//     if (_errorMessage != null) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               _errorMessage!,
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 color: Colors.red,
//                 fontSize: 14,
//               ),
//             ),
//             const SizedBox(height: 12),
//             ElevatedButton.icon(
//               onPressed: _loadBatchList,
//               icon: const Icon(Icons.refresh),
//               label: const Text("Retry"),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSearchableBatchDropdown(),
//         const SizedBox(height: 16),
//         Expanded(
//           child: _batchList.isEmpty
//               ? const Center(
//             child: Text(
//               "No batch found",
//               style: TextStyle(fontSize: 14),
//             ),
//           )
//               : SingleChildScrollView(
//             child: Column(
//               children: [
//                 if (_selectedBatch != null) ...[
//                   _SelectedBatchCard(batch: _selectedBatch!),
//                   const SizedBox(height: 12),
//                   _buildInputSection(),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   String _batchDisplayText(ConvartBatchModel item) {
//     return "${item.jobOrderNo} | ${item.organizationCode} | Batch: ${item.batchNo} | Item: ${item.itemCode}";
//   }
//
//   String _recipeDisplayText(FpoRecipeModel item) {
//     final String description = item.recipeDescription.trim();
//
//     if (description.isNotEmpty) {
//       return "$description | Version: ${item.recipeVersion} | Rule ID: ${item.recipeValidityRuleId} | UOM: ${item.primaryUomCode}";
//     }
//
//     return "Version: ${item.recipeVersion} | Rule ID: ${item.recipeValidityRuleId} | UOM: ${item.primaryUomCode}";
//   }
//
//   Widget _buildSearchableBatchDropdown() {
//     final String selectedText =
//     _selectedBatch == null ? "" : _batchDisplayText(_selectedBatch!);
//
//     return InkWell(
//       onTap: _batchList.isEmpty ? null : _showBatchSearchSheet,
//       borderRadius: BorderRadius.circular(8),
//       child: InputDecorator(
//         decoration: InputDecoration(
//           labelText: "Select Batch",
//           hintText: "Select Job Order / Batch",
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 12,
//           ),
//           suffixIcon: const Icon(Icons.keyboard_arrow_down),
//         ),
//         child: Text(
//           selectedText.isEmpty ? "Select Job Order / Batch" : selectedText,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             fontSize: 14,
//             color: selectedText.isEmpty ? Colors.grey.shade600 : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _showBatchSearchSheet() async {
//     _batchSearchController.clear();
//
//     await showModalBottomSheet<void>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(16),
//         ),
//       ),
//       builder: (BuildContext sheetContext) {
//         List<ConvartBatchModel> filteredList = List.from(_batchList);
//
//         return StatefulBuilder(
//           builder: (BuildContext context, StateSetter setSheetState) {
//             return Padding(
//               padding: EdgeInsets.only(
//                 left: 12,
//                 right: 12,
//                 top: 12,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 12,
//               ),
//               child: SizedBox(
//                 height: MediaQuery.of(context).size.height * 0.70,
//                 child: Column(
//                   children: [
//                     Container(
//                       width: 45,
//                       height: 4,
//                       margin: const EdgeInsets.only(bottom: 12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade400,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     TextField(
//                       controller: _batchSearchController,
//                       autofocus: true,
//                       decoration: InputDecoration(
//                         hintText: "Search by job order, batch, item, org",
//                         prefixIcon: const Icon(Icons.search),
//                         suffixIcon: _batchSearchController.text.trim().isEmpty
//                             ? null
//                             : IconButton(
//                           icon: const Icon(Icons.clear),
//                           onPressed: () {
//                             _batchSearchController.clear();
//
//                             setSheetState(() {
//                               filteredList = List.from(_batchList);
//                             });
//                           },
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 12,
//                         ),
//                       ),
//                       onChanged: (String value) {
//                         final String query = value.trim().toLowerCase();
//
//                         setSheetState(() {
//                           if (query.isEmpty) {
//                             filteredList = List.from(_batchList);
//                           } else {
//                             filteredList = _batchList.where((item) {
//                               final String searchableText = [
//                                 item.jobOrderNo,
//                                 item.organizationCode,
//                                 item.batchNo,
//                                 item.itemCode,
//                                 item.description,
//                               ].join(" ").toLowerCase();
//
//                               return searchableText.contains(query);
//                             }).toList();
//                           }
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     Expanded(
//                       child: filteredList.isEmpty
//                           ? const Center(
//                         child: Text(
//                           "No matching batch found",
//                           style: TextStyle(fontSize: 14),
//                         ),
//                       )
//                           : ListView.separated(
//                         itemCount: filteredList.length,
//                         separatorBuilder: (_, __) => const Divider(
//                           height: 1,
//                         ),
//                         itemBuilder: (BuildContext context, int index) {
//                           final ConvartBatchModel item =
//                           filteredList[index];
//
//                           final bool isSelected =
//                               _selectedBatch?.batchId == item.batchId;
//
//                           return ListTile(
//                             dense: true,
//                             contentPadding: EdgeInsets.zero,
//                             title: Text(
//                               _batchDisplayText(item),
//                               maxLines: 2,
//                               overflow: TextOverflow.ellipsis,
//                               style: TextStyle(
//                                 fontWeight: isSelected
//                                     ? FontWeight.w700
//                                     : FontWeight.w500,
//                               ),
//                             ),
//                             subtitle: Text(
//                               item.description.trim().isEmpty
//                                   ? "-"
//                                   : item.description,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             trailing: isSelected
//                                 ? const Icon(
//                               Icons.check_circle,
//                               color: Colors.green,
//                             )
//                                 : null,
//                             onTap: () {
//                               setState(() {
//                                 _selectedBatch = item;
//
//                                 _recipeList = [];
//                                 _selectedRecipe = null;
//                                 _recipeErrorMessage = null;
//                               });
//
//                               Navigator.pop(sheetContext);
//
//                               _loadRecipeList(batch: item);
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildInputSection() {
//     return Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: TextFormField(
//                 controller: _batchSizeController,
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 inputFormatters: [
//                   FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                 ],
//                 decoration: InputDecoration(
//                   labelText: "Batch Size",
//                   hintText: "Example: .5",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: TextFormField(
//                 controller: _numBatchesController,
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                 ],
//                 decoration: InputDecoration(
//                   labelText: "No. of Batches",
//                   hintText: "Example: 1",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         _buildRecipeDropdown(),
//         const SizedBox(height: 16),
//         SizedBox(
//           width: double.infinity,
//           height: 48,
//           child: ElevatedButton.icon(
//             onPressed: _isSubmitting ? null : _createFpoBatch,
//             icon: _isSubmitting
//                 ? const SizedBox(
//               height: 18,
//               width: 18,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: Colors.white,
//               ),
//             )
//                 : const Icon(
//               Icons.send,
//               color: Colors.white,
//             ),
//             label: Text(
//               _isSubmitting ? "Please wait..." : "Create FPO Batch",
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildRecipeDropdown() {
//     FpoRecipeModel? dropdownValue;
//
//     if (_selectedRecipe != null) {
//       for (final FpoRecipeModel item in _recipeList) {
//         if (item.recipeValidityRuleId ==
//             _selectedRecipe!.recipeValidityRuleId) {
//           dropdownValue = item;
//           break;
//         }
//       }
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         DropdownButtonFormField<FpoRecipeModel>(
//           value: dropdownValue,
//           isExpanded: true,
//           itemHeight: null,
//           menuMaxHeight: 350,
//           decoration: InputDecoration(
//             labelText: "Select Recipe",
//             hintText: "Select Recipe",
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//             suffixIcon: _isRecipeLoading
//                 ? const Padding(
//               padding: EdgeInsets.all(12),
//               child: SizedBox(
//                 height: 18,
//                 width: 18,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//             )
//                 : null,
//           ),
//           hint: Text(
//             _isRecipeLoading
//                 ? "Loading recipe..."
//                 : _recipeList.isEmpty
//                 ? "No recipe found"
//                 : "Select Recipe",
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           selectedItemBuilder: (BuildContext context) {
//             return _recipeList.map((FpoRecipeModel item) {
//               return Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   _recipeDisplayText(item),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               );
//             }).toList();
//           },
//           items: _recipeList.map((FpoRecipeModel item) {
//             return DropdownMenuItem<FpoRecipeModel>(
//               value: item,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       item.recipeDescription.trim().isEmpty
//                           ? "Recipe Version: ${item.recipeVersion}"
//                           : item.recipeDescription,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         fontSize: 13,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       "Version: ${item.recipeVersion} | Rule ID: ${item.recipeValidityRuleId} | UOM: ${item.primaryUomCode}",
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.blueGrey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//           onChanged: (_isRecipeLoading || _isSubmitting || _recipeList.isEmpty)
//               ? null
//               : (FpoRecipeModel? value) {
//             setState(() {
//               _selectedRecipe = value;
//             });
//
//             debugPrint(
//               "✅ DROPDOWN SELECTED RECIPE_DESCRIPTION => ${value?.recipeDescription}",
//             );
//             debugPrint(
//               "✅ DROPDOWN SELECTED RECIPE_VALIDITY_RULE_ID => ${value?.recipeValidityRuleId}",
//             );
//           },
//         ),
//         if (_recipeErrorMessage != null) ...[
//           const SizedBox(height: 6),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   _recipeErrorMessage!,
//                   style: const TextStyle(
//                     color: Colors.red,
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//               TextButton.icon(
//                 onPressed: _selectedBatch == null || _isRecipeLoading
//                     ? null
//                     : () {
//                   _loadRecipeList(batch: _selectedBatch!);
//                 },
//                 icon: const Icon(Icons.refresh, size: 16),
//                 label: const Text("Retry"),
//               ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }
// }
//
// class _SelectedBatchCard extends StatelessWidget {
//   const _SelectedBatchCard({required this.batch});
//
//   final ConvartBatchModel batch;
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             _infoRow("Item:", batch.description),
//             _infoRow("Batch No:", batch.batchNo),
//             _infoRow("Item Code:", batch.itemCode),
//             _infoRow("Job Order No:", batch.jobOrderNo),
//             _infoRow("Organization:", batch.organizationCode),
//             _infoRow("Original Qty:", batch.originalQty.toString()),
//             _infoRow("Plan Qty:", batch.planQty.toString()),
//             _infoRow("Convert Qty:", batch.convertQty.toString()),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _infoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 145,
//             child: Text(
//               title,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value.trim().isEmpty ? "-" : value,
//               style: const TextStyle(fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class OpmC42ApiService {
//   static Future<List<ConvartBatchModel>> getConvartBatchList({
//     required String baseUrl,
//     required String userName,
//   }) async {
//     final Uri uri = Uri.parse(
//       "$baseUrl/ords/rpro/opm/batch/FPOcreate",
//     ).replace(
//       queryParameters: {
//         "p_user_name": userName,
//       },
//     );
//
//     debugPrint("✅ OPM-C-42 FPO LIST API URL => $uri");
//     debugPrint("✅ OPM-C-42 p_user_name => $userName");
//
//     try {
//       final http.Response response = await http.get(uri).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("✅ OPM-C-42 FPO LIST STATUS => ${response.statusCode}");
//       debugPrint("✅ OPM-C-42 FPO LIST BODY => ${response.body}");
//
//       final dynamic decodedBody = jsonDecode(response.body);
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       if (decodedBody is! Map<String, dynamic>) {
//         throw Exception("Invalid response format");
//       }
//
//       final int statusCode = _toInt(decodedBody["status_code"]);
//       final String message = decodedBody["message"]?.toString() ?? "";
//       final String errorMessage =
//           decodedBody["error_message"]?.toString() ?? "";
//
//       if (statusCode != 200) {
//         throw Exception(
//           errorMessage.isNotEmpty
//               ? errorMessage
//               : message.isNotEmpty
//               ? message
//               : "Something went wrong",
//         );
//       }
//
//       final dynamic list = decodedBody["convart_batch"];
//
//       if (list is! List) {
//         return [];
//       }
//
//       return list.where((item) => item is Map).map((item) {
//         return ConvartBatchModel.fromJson(
//           Map<String, dynamic>.from(item as Map),
//         );
//       }).toList();
//     } on TimeoutException {
//       throw Exception("Request timeout. Please try again.");
//     } on FormatException {
//       throw Exception("Invalid JSON response from server.");
//     } catch (e) {
//       throw Exception(e.toString().replaceFirst("Exception: ", ""));
//     }
//   }
//
//   static Future<List<FpoRecipeModel>> getRecipeList({
//     required String baseUrl,
//     required String itemCode,
//     required String orgCode,
//   }) async {
//     final Uri uri = Uri.parse(
//       "$baseUrl/ords/rpro/opm/batch/firm_plan_order_get_data",
//     ).replace(
//       queryParameters: {
//         "P_ITEM_CODE": itemCode,
//         "P_ORG_CODE": orgCode,
//       },
//     );
//
//     debugPrint("✅ OPM-C-42 RECIPE LIST POST API URL => $uri");
//     debugPrint("✅ OPM-C-42 RECIPE P_ITEM_CODE => $itemCode");
//     debugPrint("✅ OPM-C-42 RECIPE P_ORG_CODE => $orgCode");
//
//     try {
//       final http.Response response = await http.post(uri).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("✅ OPM-C-42 RECIPE LIST STATUS => ${response.statusCode}");
//       debugPrint("✅ OPM-C-42 RECIPE LIST BODY => ${response.body}");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       if (response.body.trim().isEmpty) {
//         return [];
//       }
//
//       final dynamic decodedBody = jsonDecode(response.body);
//
//       if (decodedBody is! Map<String, dynamic>) {
//         throw Exception("Invalid recipe response format");
//       }
//
//       final int statusCode = _toInt(decodedBody["status_code"]);
//       final String message = decodedBody["message"]?.toString() ?? "";
//       final String errorMessage =
//           decodedBody["error_message"]?.toString() ?? "";
//
//       if (statusCode != 200) {
//         throw Exception(
//           errorMessage.isNotEmpty
//               ? errorMessage
//               : message.isNotEmpty
//               ? message
//               : "Something went wrong",
//         );
//       }
//
//       final dynamic list = decodedBody["Recipe List"] ??
//           decodedBody["recipe_list"] ??
//           decodedBody["RECIPE_LIST"] ??
//           decodedBody["RecipeList"] ??
//           decodedBody["recipes"];
//
//       if (list is! List) {
//         return [];
//       }
//
//       return list.where((item) => item is Map).map((item) {
//         return FpoRecipeModel.fromJson(
//           Map<String, dynamic>.from(item as Map),
//         );
//       }).toList();
//     } on TimeoutException {
//       throw Exception("Recipe request timeout. Please try again.");
//     } on FormatException {
//       throw Exception("Invalid recipe JSON response from server.");
//     } catch (e) {
//       throw Exception(e.toString().replaceFirst("Exception: ", ""));
//     }
//   }
//
//   static Future<CreateFpoBatchResult> createFpoBatch({
//     required String baseUrl,
//     required int batchId,
//     required String orgCode,
//     required String userName,
//     required String batchSizeIn,
//     required String numBatchesIn,
//     required int validityRuleIdIn,
//   }) async {
//     debugPrint(
//       "✅ FINAL PARAM p_validity_rule_id_in FROM SELECTED RECIPE => $validityRuleIdIn",
//     );
//
//     final Uri uri = Uri.parse(
//       "$baseUrl/ords/rpro/opm/batch/FPOcreate",
//     ).replace(
//       queryParameters: {
//         "p_batch_id": batchId.toString(),
//         "p_org_code": orgCode,
//         "p_user_name": userName,
//         "p_batch_size_in": batchSizeIn,
//         "p_num_batches_in": numBatchesIn,
//         "p_validity_rule_id_in": validityRuleIdIn.toString(),
//         "p_responsibility_key": "null",
//         "p_commit_flag": "null",
//         "p_plan_start_date_in": "null",
//         "p_plan_cmplt_date_in": "null",
//       },
//     );
//
//     debugPrint("✅ OPM-C-42 FPO CREATE PUT API URL => $uri");
//     debugPrint("✅ OPM-C-42 PUT p_batch_id => $batchId");
//     debugPrint("✅ OPM-C-42 PUT p_org_code => $orgCode");
//     debugPrint("✅ OPM-C-42 PUT p_user_name => $userName");
//     debugPrint("✅ OPM-C-42 PUT p_batch_size_in => $batchSizeIn");
//     debugPrint("✅ OPM-C-42 PUT p_num_batches_in => $numBatchesIn");
//     debugPrint("✅ OPM-C-42 PUT p_validity_rule_id_in => $validityRuleIdIn");
//
//     try {
//       final http.Response response = await http.put(uri).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("✅ OPM-C-42 FPO CREATE PUT STATUS => ${response.statusCode}");
//       debugPrint("✅ OPM-C-42 FPO CREATE PUT BODY => ${response.body}");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       if (response.body.trim().isEmpty) {
//         return const CreateFpoBatchResult(
//           message: "FPO batch created successfully.",
//         );
//       }
//
//       final dynamic decodedBody = jsonDecode(response.body);
//
//       if (decodedBody is! Map<String, dynamic>) {
//         return const CreateFpoBatchResult(
//           message: "FPO batch created successfully.",
//         );
//       }
//
//       final int statusCode = _toInt(decodedBody["status_code"]);
//       final String returnStatus = decodedBody["return_status"]?.toString() ?? "";
//       final String message = decodedBody["message"]?.toString() ?? "";
//       final String errorMessage =
//           decodedBody["error_message"]?.toString() ?? "";
//
//       if (statusCode != 0 && statusCode != 200) {
//         throw Exception(
//           errorMessage.isNotEmpty
//               ? errorMessage
//               : message.isNotEmpty
//               ? message
//               : "Something went wrong",
//         );
//       }
//
//       if (returnStatus.toUpperCase() == "E") {
//         throw Exception(
//           errorMessage.isNotEmpty
//               ? errorMessage
//               : message.isNotEmpty
//               ? message
//               : "Failed to create FPO batch",
//         );
//       }
//
//       return CreateFpoBatchResult.fromJson(decodedBody);
//     } on TimeoutException {
//       throw Exception("Request timeout. Please try again.");
//     } on FormatException {
//       throw Exception("Invalid JSON response from server.");
//     } catch (e) {
//       throw Exception(e.toString().replaceFirst("Exception: ", ""));
//     }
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
// class FpoRecipeModel {
//   final String organizationCode;
//   final int recipeVersion;
//   final String recipeDescription;
//   final int recipeValidityRuleId;
//   final String primaryUomCode;
//   final String itemCode;
//
//   const FpoRecipeModel({
//     required this.organizationCode,
//     required this.recipeVersion,
//     required this.recipeDescription,
//     required this.recipeValidityRuleId,
//     required this.primaryUomCode,
//     required this.itemCode,
//   });
//
//   factory FpoRecipeModel.fromJson(Map<String, dynamic> json) {
//     return FpoRecipeModel(
//       organizationCode: _readString(
//         json,
//         [
//           "ORGANIZATION_code",
//           "ORGANIZATION_CODE",
//           "organization_code",
//           "organizationCode",
//         ],
//       ),
//       recipeVersion: _toInt(json["RECIPE_VERSION"]),
//       recipeDescription: _readString(
//         json,
//         [
//           "RECIPE_DESCRIPTION",
//           "recipe_description",
//           "recipeDescription",
//         ],
//       ),
//       recipeValidityRuleId: _toInt(json["RECIPE_VALIDITY_RULE_ID"]),
//       primaryUomCode: _readString(
//         json,
//         [
//           "PRIMARY_UOM_CODE",
//           "primary_uom_code",
//           "primaryUomCode",
//         ],
//       ),
//       itemCode: _readString(
//         json,
//         [
//           "ITEM_CODE",
//           "item_code",
//           "itemCode",
//         ],
//       ),
//     );
//   }
//
//   static String _readString(
//       Map<String, dynamic> json,
//       List<String> keys, {
//         String fallback = "",
//       }) {
//     for (final String key in keys) {
//       final dynamic value = json[key];
//
//       if (value != null &&
//           value.toString().trim().isNotEmpty &&
//           value.toString().trim().toLowerCase() != "null") {
//         return value.toString().trim();
//       }
//     }
//
//     final Map<String, dynamic> lowerMap = {};
//
//     json.forEach((String key, dynamic value) {
//       lowerMap[key.toLowerCase()] = value;
//     });
//
//     for (final String key in keys) {
//       final dynamic value = lowerMap[key.toLowerCase()];
//
//       if (value != null &&
//           value.toString().trim().isNotEmpty &&
//           value.toString().trim().toLowerCase() != "null") {
//         return value.toString().trim();
//       }
//     }
//
//     return fallback;
//   }
//
//   static int _toInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is double) return value.toInt();
//
//     return int.tryParse(value.toString()) ?? 0;
//   }
// }
//
// class CreateFpoBatchResult {
//   final String message;
//   final int createdBatchCount;
//   final List<CreatedBatchInfo> createdBatches;
//   final String jobOrderNo;
//   final String organizationCode;
//
//   const CreateFpoBatchResult({
//     required this.message,
//     this.createdBatchCount = 0,
//     this.createdBatches = const [],
//     this.jobOrderNo = "",
//     this.organizationCode = "",
//   });
//
//   String get batchNo {
//     if (createdBatches.isEmpty) return "";
//     return createdBatches.first.batchNo;
//   }
//
//   String get batchId {
//     if (createdBatches.isEmpty) return "";
//     return createdBatches.first.batchId;
//   }
//
//   factory CreateFpoBatchResult.fromJson(Map<String, dynamic> json) {
//     final String message = _readString(
//       json,
//       [
//         "message",
//         "MESSAGE",
//       ],
//       fallback: "FPO batch created successfully.",
//     );
//
//     final dynamic createdBatchesJson = json["created_batches"];
//
//     final List<CreatedBatchInfo> createdBatches = [];
//
//     if (createdBatchesJson is List) {
//       for (final dynamic item in createdBatchesJson) {
//         if (item is Map) {
//           createdBatches.add(
//             CreatedBatchInfo.fromJson(
//               Map<String, dynamic>.from(item),
//             ),
//           );
//         }
//       }
//     }
//
//     return CreateFpoBatchResult(
//       message: message,
//       createdBatchCount: _toInt(json["created_batch_count"]),
//       createdBatches: createdBatches,
//       jobOrderNo: _readString(
//         json,
//         [
//           "job_order_no",
//           "jobOrderNo",
//           "JOB_ORDER_NO",
//           "JOB_ORDER",
//         ],
//       ),
//       organizationCode: _readString(
//         json,
//         [
//           "organization_code",
//           "organizationCode",
//           "ORGANIZATION_CODE",
//           "org_code",
//           "ORG_CODE",
//         ],
//       ),
//     );
//   }
//
//   static String _readString(
//       Map<String, dynamic> json,
//       List<String> keys, {
//         String fallback = "",
//       }) {
//     for (final String key in keys) {
//       final dynamic value = json[key];
//
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString();
//       }
//     }
//
//     return fallback;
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
// class CreatedBatchInfo {
//   final String batchId;
//   final String batchNo;
//   final String batchStatus;
//   final String fpoId;
//   final String organizationId;
//   final String productQty;
//   final String planStartDate;
//   final String planCmpltDate;
//
//   const CreatedBatchInfo({
//     required this.batchId,
//     required this.batchNo,
//     required this.batchStatus,
//     required this.fpoId,
//     required this.organizationId,
//     required this.productQty,
//     required this.planStartDate,
//     required this.planCmpltDate,
//   });
//
//   factory CreatedBatchInfo.fromJson(Map<String, dynamic> json) {
//     return CreatedBatchInfo(
//       batchId: _readString(
//         json,
//         [
//           "batch_id",
//           "BATCH_ID",
//           "batchId",
//         ],
//       ),
//       batchNo: _readString(
//         json,
//         [
//           "batch_no",
//           "BATCH_NO",
//           "batchNo",
//         ],
//       ),
//       batchStatus: _readString(
//         json,
//         [
//           "batch_status",
//           "BATCH_STATUS",
//           "batchStatus",
//         ],
//       ),
//       fpoId: _readString(
//         json,
//         [
//           "fpo_id",
//           "FPO_ID",
//           "fpoId",
//         ],
//       ),
//       organizationId: _readString(
//         json,
//         [
//           "organization_id",
//           "ORGANIZATION_ID",
//           "organizationId",
//         ],
//       ),
//       productQty: _readString(
//         json,
//         [
//           "product_qty",
//           "PRODUCT_QTY",
//           "productQty",
//         ],
//       ),
//       planStartDate: _readString(
//         json,
//         [
//           "plan_start_date",
//           "PLAN_START_DATE",
//           "planStartDate",
//         ],
//       ),
//       planCmpltDate: _readString(
//         json,
//         [
//           "plan_cmplt_date",
//           "PLAN_CMPLT_DATE",
//           "planCmpltDate",
//         ],
//       ),
//     );
//   }
//
//   static String _readString(
//       Map<String, dynamic> json,
//       List<String> keys, {
//         String fallback = "",
//       }) {
//     for (final String key in keys) {
//       final dynamic value = json[key];
//
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString();
//       }
//     }
//
//     return fallback;
//   }
// }
//
// class ConvartBatchModel {
//   final String jobOrderNo;
//   final String organizationCode;
//   final int batchId;
//   final String batchNo;
//   final String itemCode;
//   final String description;
//   final int recipeValidityRuleId;
//   final num originalQty;
//   final num planQty;
//   final num convertQty;
//   final String creationDate;
//
//   const ConvartBatchModel({
//     required this.jobOrderNo,
//     required this.organizationCode,
//     required this.batchId,
//     required this.batchNo,
//     required this.itemCode,
//     required this.description,
//     required this.recipeValidityRuleId,
//     required this.originalQty,
//     required this.planQty,
//     required this.convertQty,
//     required this.creationDate,
//   });
//
//   factory ConvartBatchModel.fromJson(Map<String, dynamic> json) {
//     return ConvartBatchModel(
//       jobOrderNo: json["job_order_no"]?.toString() ?? "",
//       organizationCode: json["ORGANIZATION_CODE"]?.toString() ?? "",
//       batchId: _toInt(json["BATCH_ID"]),
//       batchNo: json["batch_no"]?.toString() ?? "",
//       itemCode: json["item_code"]?.toString() ?? "",
//       description: json["description"]?.toString() ?? "",
//       recipeValidityRuleId: _toInt(json["RECIPE_VALIDITY_RULE_ID"]),
//       originalQty: _toNum(json["ORIGINAL_QTY"]),
//       planQty: _toNum(json["PLAN_QTY"]),
//       convertQty: _toNum(json["convert_qty"]),
//       creationDate: json["CREATION_DATE"]?.toString() ?? "",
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
//   static num _toNum(dynamic value) {
//     if (value == null) return 0;
//     if (value is num) return value;
//     return num.tryParse(value.toString()) ?? 0;
//   }
// }



import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

import '../opm_c_46_screen/opm_c_46_screen.dart';

import '../../../../app_data/models/user_info_model.dart';
import '../../../../app_dependency/di_container.dart';
import '../../../../config/app_config.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC42Screen extends StatelessWidget {
  const OpmC42Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-42-SCREEN";
  static const String routePath = "/OPM-C-42-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC42Body(fromName: fromName);
  }
}

class _OpmC42Body extends StatefulWidget {
  const _OpmC42Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC42Body> createState() => _OpmC42BodyState();
}

class _OpmC42BodyState extends State<_OpmC42Body> {
  late final AppConfig _config;
  late final String _baseUrl;

  final TextEditingController _batchSizeController = TextEditingController();
  final TextEditingController _numBatchesController = TextEditingController();
  final TextEditingController _batchSearchController = TextEditingController();

  UserInfoModel? loggedUser;

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isRecipeLoading = false;

  String? _errorMessage;
  String? _recipeErrorMessage;

  List<ConvartBatchModel> _batchList = [];
  ConvartBatchModel? _selectedBatch;

  List<FpoRecipeModel> _recipeList = [];
  FpoRecipeModel? _selectedRecipe;

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    final UserInfoModel? user =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    debugPrint("✅ OPM-C-42 FINAL DYNAMIC BASE URL FROM CONFIG => $_baseUrl");
    debugPrint("✅ OPM-C-42 APP CONFIG TYPE => ${_config.runtimeType}");
    debugPrint("✅ OPM-C-42 LOGGED USER ID => ${loggedUser?.userId}");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadBatchList();
    });
  }

  @override
  void dispose() {
    _batchSizeController.dispose();
    _numBatchesController.dispose();
    _batchSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadBatchList() async {
    if (_isLoading) return;

    final String userId = loggedUser?.userId.toString() ?? "";

    debugPrint("✅ OPM-C-42 API USER ID PARAM => $userId");

    if (userId.trim().isEmpty) {
      setState(() {
        _errorMessage = "Logged user not found";
      });

      _showMessage("Logged user not found", isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;

      _selectedBatch = null;
      _recipeList = [];
      _selectedRecipe = null;
      _recipeErrorMessage = null;
    });

    try {
      final List<ConvartBatchModel> result =
      await OpmC42ApiService.getConvartBatchList(
        baseUrl: _baseUrl,
        userName: userId,
      );

      if (!mounted) return;

      setState(() {
        _batchList = result;
        _selectedBatch = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      final String message = e.toString().replaceFirst("Exception: ", "");

      setState(() {
        _isLoading = false;
        _errorMessage = message;
      });

      _showMessage(message, isError: true);
    }
  }

  Future<void> _loadRecipeList({
    required ConvartBatchModel batch,
  }) async {
    if (_isRecipeLoading) return;

    final String itemCode = batch.itemCode.trim();
    final String orgCode = batch.organizationCode.trim();

    if (itemCode.isEmpty) {
      _showMessage("Item code not found", isError: true);
      return;
    }

    if (orgCode.isEmpty) {
      _showMessage("Organization code not found", isError: true);
      return;
    }

    final int selectedBatchId = batch.batchId;

    setState(() {
      _isRecipeLoading = true;
      _recipeErrorMessage = null;
      _recipeList = [];
      _selectedRecipe = null;
    });

    try {
      final List<FpoRecipeModel> result =
      await OpmC42ApiService.getRecipeList(
        baseUrl: _baseUrl,
        itemCode: itemCode,
        orgCode: orgCode,
      );

      if (!mounted) return;

      if (_selectedBatch?.batchId != selectedBatchId) {
        return;
      }

      setState(() {
        _recipeList = result;
        _selectedRecipe = result.length == 1 ? result.first : null;
        _isRecipeLoading = false;
      });

      if (result.isEmpty) {
        _showMessage("No recipe found for this item", isError: true);
      }
    } catch (e) {
      if (!mounted) return;

      if (_selectedBatch?.batchId != selectedBatchId) {
        return;
      }

      final String message = e.toString().replaceFirst("Exception: ", "");

      setState(() {
        _isRecipeLoading = false;
        _recipeErrorMessage = message;
        _recipeList = [];
        _selectedRecipe = null;
      });

      _showMessage(message, isError: true);
    }
  }

  Future<void> _createFpoBatch() async {
    if (_isSubmitting) return;

    final ConvartBatchModel? selectedBatch = _selectedBatch;
    final FpoRecipeModel? selectedRecipe = _selectedRecipe;

    final String userId = loggedUser?.userId.toString() ?? "";
    final String batchSize = _batchSizeController.text.trim();
    final String numBatches = _numBatchesController.text.trim();

    if (selectedBatch == null) {
      _showMessage("Please select a batch first", isError: true);
      return;
    }

    if (_isRecipeLoading) {
      _showMessage("Please wait, recipe is loading", isError: true);
      return;
    }

    if (selectedRecipe == null) {
      _showMessage("Please select a recipe first", isError: true);
      return;
    }

    if (selectedRecipe.recipeValidityRuleId <= 0) {
      _showMessage("Invalid selected recipe validity rule id", isError: true);
      return;
    }

    if (userId.isEmpty) {
      _showMessage("Logged user not found", isError: true);
      return;
    }

    if (batchSize.isEmpty) {
      _showMessage("Please enter batch size", isError: true);
      return;
    }

    if (numBatches.isEmpty) {
      _showMessage("Please enter number of batches", isError: true);
      return;
    }

    final num? parsedBatchSize = num.tryParse(batchSize);
    final int? parsedNumBatches = int.tryParse(numBatches);

    if (parsedBatchSize == null || parsedBatchSize <= 0) {
      _showMessage("Please enter valid batch size", isError: true);
      return;
    }

    if (parsedNumBatches == null || parsedNumBatches <= 0) {
      _showMessage("Please enter valid number of batches", isError: true);
      return;
    }

    final int selectedRecipeValidityRuleId =
        selectedRecipe.recipeValidityRuleId;

    debugPrint(
      "✅ SELECTED RECIPE_VALIDITY_RULE_ID => $selectedRecipeValidityRuleId",
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final CreateFpoBatchResult result =
      await OpmC42ApiService.createFpoBatch(
        baseUrl: _baseUrl,
        batchId: selectedBatch.batchId,
        orgCode: selectedBatch.organizationCode,
        userName: userId,
        batchSizeIn: batchSize,
        numBatchesIn: numBatches,
        validityRuleIdIn: selectedRecipeValidityRuleId,
      );

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      final bool confirmed = await _showCreateFpoSuccessDialog(
        result: result,
        selectedBatch: selectedBatch,
        selectedRecipe: selectedRecipe,
        batchSize: batchSize,
        numBatches: numBatches,
      );

      // Open Batch Release only after API success and OK is tapped.
      if (!mounted || !confirmed) return;

      _batchSizeController.clear();
      _numBatchesController.clear();

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OpmC46Screen(fromName: widget.fromName),
        ),
      );

      // Refresh the source page if the user returns from Batch Release.
      if (!mounted) return;
      await _loadBatchList();
    } catch (e) {
      if (!mounted) return;

      final String message = e.toString().replaceFirst("Exception: ", "");

      setState(() {
        _isSubmitting = false;
      });

      _showMessage(message, isError: true);
    }
  }

  Future<bool> _showCreateFpoSuccessDialog({
    required CreateFpoBatchResult result,
    required ConvartBatchModel selectedBatch,
    required FpoRecipeModel selectedRecipe,
    required String batchSize,
    required String numBatches,
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text("Success"),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  result.message.trim().isEmpty
                      ? "FPO batch created successfully."
                      : result.message,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                _successInfoRow(
                  "Recipe Version:",
                  selectedRecipe.recipeVersion.toString(),
                ),
                if (selectedRecipe.recipeDescription.trim().isNotEmpty)
                  Text(
                    "Recipe Description:\n"+
                        selectedRecipe.recipeDescription,
                  ),
                // _successInfoRow(
                //   "Validity Rule ID:",
                //   selectedRecipe.recipeValidityRuleId.toString(),
                // ),
                // _successInfoRow("Recipe UOM:", selectedRecipe.primaryUomCode),

                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),

                if (result.createdBatches.isEmpty)
                  const Text(
                    "No created batch details found.",
                    style: TextStyle(fontSize: 14),
                  )
                else
                  ...result.createdBatches.asMap().entries.map((entry) {
                    final int index = entry.key;
                    final CreatedBatchInfo batch = entry.value;

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Created Batch ${index + 1}",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // _successInfoRow("Batch ID:", batch.batchId),
                          _successInfoRow("Batch No:", batch.batchNo),
                          _successInfoRow("Batch Status:", batch.batchStatus),
                          // _successInfoRow("FPO ID:", batch.fpoId),
                          // _successInfoRow(
                          //   "Organization ID:",
                          //   batch.organizationId,
                          // ),
                          _successInfoRow("Product Qty:", batch.productQty),
                          _successInfoRow(
                            "Plan Start Date:",
                            batch.planStartDate,
                          ),
                          // _successInfoRow(
                          //   "Plan Complete Date:",
                          //   batch.planCmpltDate,
                          // ),
                        ],
                      ),
                    );
                  }).toList(),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text("OK"),
            ),
          ],
        );
      },
    ) ?? false;
  }

  Widget _successInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.trim().isEmpty ? "-" : value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'Convert FPO to Batch'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loadBatchList,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSearchableBatchDropdown(),
        const SizedBox(height: 16),
        Expanded(
          child: _batchList.isEmpty
              ? const Center(
            child: Text(
              "No batch found",
              style: TextStyle(fontSize: 14),
            ),
          )
              : SingleChildScrollView(
            child: Column(
              children: [
                if (_selectedBatch != null) ...[
                  _SelectedBatchCard(batch: _selectedBatch!),
                  const SizedBox(height: 12),
                  _buildInputSection(),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _batchDisplayText(ConvartBatchModel item) {
    return "${item.jobOrderNo} | ${item.organizationCode} | Batch: ${item.batchNo} | Item: ${item.itemCode}";
  }

  String _recipeDisplayText(FpoRecipeModel item) {
    final String description = item.recipeDescription.trim();

    if (description.isNotEmpty) {
      return "$description | Version: ${item.recipeVersion} | Rule ID: ${item.recipeValidityRuleId} | UOM: ${item.primaryUomCode}";
    }

    return "Version: ${item.recipeVersion} | Rule ID: ${item.recipeValidityRuleId} | UOM: ${item.primaryUomCode}";
  }

  Widget _buildSearchableBatchDropdown() {
    final String selectedText =
    _selectedBatch == null ? "" : _batchDisplayText(_selectedBatch!);

    return InkWell(
      onTap: _batchList.isEmpty ? null : _showBatchSearchSheet,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: "Select Batch",
          hintText: "Select Job Order / Batch",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
        child: Text(
          selectedText.isEmpty ? "Select Job Order / Batch" : selectedText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: selectedText.isEmpty ? Colors.grey.shade600 : Colors.black,
          ),
        ),
      ),
    );
  }

  Future<void> _showBatchSearchSheet() async {
    _batchSearchController.clear();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      builder: (BuildContext sheetContext) {
        List<ConvartBatchModel> filteredList = List.from(_batchList);

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 12,
                right: 12,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 12,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.70,
                child: Column(
                  children: [
                    Container(
                      width: 45,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    TextField(
                      controller: _batchSearchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: "Search by job order, batch, item, org",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _batchSearchController.text.trim().isEmpty
                            ? null
                            : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _batchSearchController.clear();

                            setSheetState(() {
                              filteredList = List.from(_batchList);
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (String value) {
                        final String query = value.trim().toLowerCase();

                        setSheetState(() {
                          if (query.isEmpty) {
                            filteredList = List.from(_batchList);
                          } else {
                            filteredList = _batchList.where((item) {
                              final String searchableText = [
                                item.jobOrderNo,
                                item.organizationCode,
                                item.batchNo,
                                item.itemCode,
                                item.description,
                              ].join(" ").toLowerCase();

                              return searchableText.contains(query);
                            }).toList();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: filteredList.isEmpty
                          ? const Center(
                        child: Text(
                          "No matching batch found",
                          style: TextStyle(fontSize: 14),
                        ),
                      )
                          : ListView.separated(
                        itemCount: filteredList.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          final ConvartBatchModel item =
                          filteredList[index];

                          final bool isSelected =
                              _selectedBatch?.batchId == item.batchId;

                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              _batchDisplayText(item),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              item.description.trim().isEmpty
                                  ? "-"
                                  : item.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: isSelected
                                ? const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                            )
                                : null,
                            onTap: () {
                              setState(() {
                                _selectedBatch = item;

                                _recipeList = [];
                                _selectedRecipe = null;
                                _recipeErrorMessage = null;
                              });

                              Navigator.pop(sheetContext);

                              _loadRecipeList(batch: item);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInputSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _batchSizeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: InputDecoration(
                  labelText: "Batch Size",
                  hintText: "Example: .5",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _numBatchesController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  labelText: "No. of Batches",
                  hintText: "Example: 1",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildRecipeDropdown(),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _createFpoBatch,
            icon: _isSubmitting
                ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(
              Icons.send,
              color: Colors.white,
            ),
            label: Text(
              _isSubmitting ? "Please wait..." : "Create FPO Batch",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeDropdown() {
    FpoRecipeModel? dropdownValue;

    if (_selectedRecipe != null) {
      for (final FpoRecipeModel item in _recipeList) {
        if (item.recipeValidityRuleId ==
            _selectedRecipe!.recipeValidityRuleId) {
          dropdownValue = item;
          break;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<FpoRecipeModel>(
          value: dropdownValue,
          isExpanded: true,
          itemHeight: null,
          menuMaxHeight: 350,
          decoration: InputDecoration(
            labelText: "Select Recipe",
            hintText: "Select Recipe",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            suffixIcon: _isRecipeLoading
                ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : null,
          ),
          hint: Text(
            _isRecipeLoading
                ? "Loading recipe..."
                : _recipeList.isEmpty
                ? "No recipe found"
                : "Select Recipe",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          selectedItemBuilder: (BuildContext context) {
            return _recipeList.map((FpoRecipeModel item) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _recipeDisplayText(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList();
          },
          items: _recipeList.map((FpoRecipeModel item) {
            return DropdownMenuItem<FpoRecipeModel>(
              value: item,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.recipeDescription.trim().isEmpty
                          ? "Recipe Version: ${item.recipeVersion}"
                          : item.recipeDescription,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Version: ${item.recipeVersion} | Rule ID: ${item.recipeValidityRuleId} | UOM: ${item.primaryUomCode}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          onChanged: (_isRecipeLoading || _isSubmitting || _recipeList.isEmpty)
              ? null
              : (FpoRecipeModel? value) {
            setState(() {
              _selectedRecipe = value;
            });

            debugPrint(
              "✅ DROPDOWN SELECTED RECIPE_DESCRIPTION => ${value?.recipeDescription}",
            );
            debugPrint(
              "✅ DROPDOWN SELECTED RECIPE_VALIDITY_RULE_ID => ${value?.recipeValidityRuleId}",
            );
          },
        ),
        if (_recipeErrorMessage != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  _recipeErrorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _selectedBatch == null || _isRecipeLoading
                    ? null
                    : () {
                  _loadRecipeList(batch: _selectedBatch!);
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text("Retry"),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SelectedBatchCard extends StatelessWidget {
  const _SelectedBatchCard({required this.batch});

  final ConvartBatchModel batch;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _infoRow("Item:", batch.description),
            _infoRow("Batch No:", batch.batchNo),
            _infoRow("Item Code:", batch.itemCode),
            _infoRow("Job Order No:", batch.jobOrderNo),
            _infoRow("Organization:", batch.organizationCode),
            _infoRow("Original Qty:", batch.originalQty.toString()),
            _infoRow("Plan Qty:", batch.planQty.toString()),
            _infoRow("Convert Qty:", batch.convertQty.toString()),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.trim().isEmpty ? "-" : value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class OpmC42ApiService {
  static Future<List<ConvartBatchModel>> getConvartBatchList({
    required String baseUrl,
    required String userName,
  }) async {
    final Uri uri = Uri.parse(
      "$baseUrl/ords/rpro/opm/batch/FPOcreate",
    ).replace(
      queryParameters: {
        "p_user_name": userName,
      },
    );

    debugPrint("✅ OPM-C-42 FPO LIST API URL => $uri");
    debugPrint("✅ OPM-C-42 p_user_name => $userName");

    try {
      final http.Response response = await http.get(uri).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("✅ OPM-C-42 FPO LIST STATUS => ${response.statusCode}");
      debugPrint("✅ OPM-C-42 FPO LIST BODY => ${response.body}");

      final dynamic decodedBody = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      if (decodedBody is! Map<String, dynamic>) {
        throw Exception("Invalid response format");
      }

      final int statusCode = _toInt(decodedBody["status_code"]);
      final String message = decodedBody["message"]?.toString() ?? "";
      final String errorMessage =
          decodedBody["error_message"]?.toString() ?? "";

      if (statusCode != 200) {
        throw Exception(
          errorMessage.isNotEmpty
              ? errorMessage
              : message.isNotEmpty
              ? message
              : "Something went wrong",
        );
      }

      final dynamic list = decodedBody["convart_batch"];

      if (list is! List) {
        return [];
      }

      return list.where((item) => item is Map).map((item) {
        return ConvartBatchModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();
    } on TimeoutException {
      throw Exception("Request timeout. Please try again.");
    } on FormatException {
      throw Exception("Invalid JSON response from server.");
    } catch (e) {
      throw Exception(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  static Future<List<FpoRecipeModel>> getRecipeList({
    required String baseUrl,
    required String itemCode,
    required String orgCode,
  }) async {
    final Uri uri = Uri.parse(
      "$baseUrl/ords/rpro/opm/batch/firm_plan_order_get_data",
    ).replace(
      queryParameters: {
        "P_ITEM_CODE": itemCode,
        "P_ORG_CODE": orgCode,
      },
    );

    debugPrint("✅ OPM-C-42 RECIPE LIST POST API URL => $uri");
    debugPrint("✅ OPM-C-42 RECIPE P_ITEM_CODE => $itemCode");
    debugPrint("✅ OPM-C-42 RECIPE P_ORG_CODE => $orgCode");

    try {
      final http.Response response = await http.post(uri).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("✅ OPM-C-42 RECIPE LIST STATUS => ${response.statusCode}");
      debugPrint("✅ OPM-C-42 RECIPE LIST BODY => ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      if (response.body.trim().isEmpty) {
        return [];
      }

      final dynamic decodedBody = jsonDecode(response.body);

      if (decodedBody is! Map<String, dynamic>) {
        throw Exception("Invalid recipe response format");
      }

      final int statusCode = _toInt(decodedBody["status_code"]);
      final String message = decodedBody["message"]?.toString() ?? "";
      final String errorMessage =
          decodedBody["error_message"]?.toString() ?? "";

      if (statusCode != 200) {
        throw Exception(
          errorMessage.isNotEmpty
              ? errorMessage
              : message.isNotEmpty
              ? message
              : "Something went wrong",
        );
      }

      final dynamic list = decodedBody["Recipe List"] ??
          decodedBody["recipe_list"] ??
          decodedBody["RECIPE_LIST"] ??
          decodedBody["RecipeList"] ??
          decodedBody["recipes"];

      if (list is! List) {
        return [];
      }

      return list.where((item) => item is Map).map((item) {
        return FpoRecipeModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();
    } on TimeoutException {
      throw Exception("Recipe request timeout. Please try again.");
    } on FormatException {
      throw Exception("Invalid recipe JSON response from server.");
    } catch (e) {
      throw Exception(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  static Future<CreateFpoBatchResult> createFpoBatch({
    required String baseUrl,
    required int batchId,
    required String orgCode,
    required String userName,
    required String batchSizeIn,
    required String numBatchesIn,
    required int validityRuleIdIn,
  }) async {
    debugPrint(
      "✅ FINAL PARAM p_validity_rule_id_in FROM SELECTED RECIPE => $validityRuleIdIn",
    );

    final Uri uri = Uri.parse(
      "$baseUrl/ords/rpro/opm/batch/FPOcreate",
    ).replace(
      queryParameters: {
        "p_batch_id": batchId.toString(),
        "p_org_code": orgCode,
        "p_user_name": userName,
        "p_batch_size_in": batchSizeIn,
        "p_num_batches_in": numBatchesIn,
        "p_validity_rule_id_in": validityRuleIdIn.toString(),
        "p_responsibility_key": "null",
        "p_commit_flag": "null",
        "p_plan_start_date_in": "null",
        "p_plan_cmplt_date_in": "null",
      },
    );

    debugPrint("✅ OPM-C-42 FPO CREATE PUT API URL => $uri");
    debugPrint("✅ OPM-C-42 PUT p_batch_id => $batchId");
    debugPrint("✅ OPM-C-42 PUT p_org_code => $orgCode");
    debugPrint("✅ OPM-C-42 PUT p_user_name => $userName");
    debugPrint("✅ OPM-C-42 PUT p_batch_size_in => $batchSizeIn");
    debugPrint("✅ OPM-C-42 PUT p_num_batches_in => $numBatchesIn");
    debugPrint("✅ OPM-C-42 PUT p_validity_rule_id_in => $validityRuleIdIn");

    try {
      final http.Response response = await http.put(uri).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("✅ OPM-C-42 FPO CREATE PUT STATUS => ${response.statusCode}");
      debugPrint("✅ OPM-C-42 FPO CREATE PUT BODY => ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      if (response.body.trim().isEmpty) {
        return const CreateFpoBatchResult(
          message: "FPO batch created successfully.",
        );
      }

      final dynamic decodedBody = jsonDecode(response.body);

      if (decodedBody is! Map<String, dynamic>) {
        return const CreateFpoBatchResult(
          message: "FPO batch created successfully.",
        );
      }

      final int statusCode = _toInt(decodedBody["status_code"]);
      final String returnStatus = decodedBody["return_status"]?.toString() ?? "";
      final String message = decodedBody["message"]?.toString() ?? "";
      final String errorMessage =
          decodedBody["error_message"]?.toString() ?? "";

      if (statusCode != 0 && statusCode != 200) {
        throw Exception(
          errorMessage.isNotEmpty
              ? errorMessage
              : message.isNotEmpty
              ? message
              : "Something went wrong",
        );
      }

      if (returnStatus.toUpperCase() == "E") {
        throw Exception(
          errorMessage.isNotEmpty
              ? errorMessage
              : message.isNotEmpty
              ? message
              : "Failed to create FPO batch",
        );
      }

      return CreateFpoBatchResult.fromJson(decodedBody);
    } on TimeoutException {
      throw Exception("Request timeout. Please try again.");
    } on FormatException {
      throw Exception("Invalid JSON response from server.");
    } catch (e) {
      throw Exception(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class FpoRecipeModel {
  final String organizationCode;
  final int recipeVersion;
  final String recipeDescription;
  final int recipeValidityRuleId;
  final String primaryUomCode;
  final String itemCode;

  const FpoRecipeModel({
    required this.organizationCode,
    required this.recipeVersion,
    required this.recipeDescription,
    required this.recipeValidityRuleId,
    required this.primaryUomCode,
    required this.itemCode,
  });

  factory FpoRecipeModel.fromJson(Map<String, dynamic> json) {
    return FpoRecipeModel(
      organizationCode: _readString(
        json,
        [
          "ORGANIZATION_code",
          "ORGANIZATION_CODE",
          "organization_code",
          "organizationCode",
        ],
      ),
      recipeVersion: _toInt(json["RECIPE_VERSION"]),
      recipeDescription: _readString(
        json,
        [
          "RECIPE_DESCRIPTION",
          "recipe_description",
          "recipeDescription",
        ],
      ),
      recipeValidityRuleId: _toInt(json["RECIPE_VALIDITY_RULE_ID"]),
      primaryUomCode: _readString(
        json,
        [
          "PRIMARY_UOM_CODE",
          "primary_uom_code",
          "primaryUomCode",
        ],
      ),
      itemCode: _readString(
        json,
        [
          "ITEM_CODE",
          "item_code",
          "itemCode",
        ],
      ),
    );
  }

  static String _readString(
      Map<String, dynamic> json,
      List<String> keys, {
        String fallback = "",
      }) {
    for (final String key in keys) {
      final dynamic value = json[key];

      if (value != null &&
          value.toString().trim().isNotEmpty &&
          value.toString().trim().toLowerCase() != "null") {
        return value.toString().trim();
      }
    }

    final Map<String, dynamic> lowerMap = {};

    json.forEach((String key, dynamic value) {
      lowerMap[key.toLowerCase()] = value;
    });

    for (final String key in keys) {
      final dynamic value = lowerMap[key.toLowerCase()];

      if (value != null &&
          value.toString().trim().isNotEmpty &&
          value.toString().trim().toLowerCase() != "null") {
        return value.toString().trim();
      }
    }

    return fallback;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();

    return int.tryParse(value.toString()) ?? 0;
  }
}

class CreateFpoBatchResult {
  final String message;
  final int createdBatchCount;
  final List<CreatedBatchInfo> createdBatches;
  final String jobOrderNo;
  final String organizationCode;

  const CreateFpoBatchResult({
    required this.message,
    this.createdBatchCount = 0,
    this.createdBatches = const [],
    this.jobOrderNo = "",
    this.organizationCode = "",
  });

  String get batchNo {
    if (createdBatches.isEmpty) return "";
    return createdBatches.first.batchNo;
  }

  String get batchId {
    if (createdBatches.isEmpty) return "";
    return createdBatches.first.batchId;
  }

  factory CreateFpoBatchResult.fromJson(Map<String, dynamic> json) {
    final String message = _readString(
      json,
      [
        "message",
        "MESSAGE",
      ],
      fallback: "FPO batch created successfully.",
    );

    final dynamic createdBatchesJson = json["created_batches"];

    final List<CreatedBatchInfo> createdBatches = [];

    if (createdBatchesJson is List) {
      for (final dynamic item in createdBatchesJson) {
        if (item is Map) {
          createdBatches.add(
            CreatedBatchInfo.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return CreateFpoBatchResult(
      message: message,
      createdBatchCount: _toInt(json["created_batch_count"]),
      createdBatches: createdBatches,
      jobOrderNo: _readString(
        json,
        [
          "job_order_no",
          "jobOrderNo",
          "JOB_ORDER_NO",
          "JOB_ORDER",
        ],
      ),
      organizationCode: _readString(
        json,
        [
          "organization_code",
          "organizationCode",
          "ORGANIZATION_CODE",
          "org_code",
          "ORG_CODE",
        ],
      ),
    );
  }

  static String _readString(
      Map<String, dynamic> json,
      List<String> keys, {
        String fallback = "",
      }) {
    for (final String key in keys) {
      final dynamic value = json[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class CreatedBatchInfo {
  final String batchId;
  final String batchNo;
  final String batchStatus;
  final String fpoId;
  final String organizationId;
  final String productQty;
  final String planStartDate;
  final String planCmpltDate;

  const CreatedBatchInfo({
    required this.batchId,
    required this.batchNo,
    required this.batchStatus,
    required this.fpoId,
    required this.organizationId,
    required this.productQty,
    required this.planStartDate,
    required this.planCmpltDate,
  });

  factory CreatedBatchInfo.fromJson(Map<String, dynamic> json) {
    return CreatedBatchInfo(
      batchId: _readString(
        json,
        [
          "batch_id",
          "BATCH_ID",
          "batchId",
        ],
      ),
      batchNo: _readString(
        json,
        [
          "batch_no",
          "BATCH_NO",
          "batchNo",
        ],
      ),
      batchStatus: _readString(
        json,
        [
          "batch_status",
          "BATCH_STATUS",
          "batchStatus",
        ],
      ),
      fpoId: _readString(
        json,
        [
          "fpo_id",
          "FPO_ID",
          "fpoId",
        ],
      ),
      organizationId: _readString(
        json,
        [
          "organization_id",
          "ORGANIZATION_ID",
          "organizationId",
        ],
      ),
      productQty: _readString(
        json,
        [
          "product_qty",
          "PRODUCT_QTY",
          "productQty",
        ],
      ),
      planStartDate: _readString(
        json,
        [
          "plan_start_date",
          "PLAN_START_DATE",
          "planStartDate",
        ],
      ),
      planCmpltDate: _readString(
        json,
        [
          "plan_cmplt_date",
          "PLAN_CMPLT_DATE",
          "planCmpltDate",
        ],
      ),
    );
  }

  static String _readString(
      Map<String, dynamic> json,
      List<String> keys, {
        String fallback = "",
      }) {
    for (final String key in keys) {
      final dynamic value = json[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }
}

class ConvartBatchModel {
  final String jobOrderNo;
  final String organizationCode;
  final int batchId;
  final String batchNo;
  final String itemCode;
  final String description;
  final int recipeValidityRuleId;
  final num originalQty;
  final num planQty;
  final num convertQty;
  final String creationDate;

  const ConvartBatchModel({
    required this.jobOrderNo,
    required this.organizationCode,
    required this.batchId,
    required this.batchNo,
    required this.itemCode,
    required this.description,
    required this.recipeValidityRuleId,
    required this.originalQty,
    required this.planQty,
    required this.convertQty,
    required this.creationDate,
  });

  factory ConvartBatchModel.fromJson(Map<String, dynamic> json) {
    return ConvartBatchModel(
      jobOrderNo: json["job_order_no"]?.toString() ?? "",
      organizationCode: json["ORGANIZATION_CODE"]?.toString() ?? "",
      batchId: _toInt(json["BATCH_ID"]),
      batchNo: json["batch_no"]?.toString() ?? "",
      itemCode: json["item_code"]?.toString() ?? "",
      description: json["description"]?.toString() ?? "",
      recipeValidityRuleId: _toInt(json["RECIPE_VALIDITY_RULE_ID"]),
      originalQty: _toNum(json["ORIGINAL_QTY"]),
      planQty: _toNum(json["PLAN_QTY"]),
      convertQty: _toNum(json["convert_qty"]),
      creationDate: json["CREATION_DATE"]?.toString() ?? "",
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static num _toNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString()) ?? 0;
  }
}
