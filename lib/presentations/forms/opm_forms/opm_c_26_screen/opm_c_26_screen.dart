// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/core/extentions/extentions.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/app_modal.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/customer_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/smpl_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/model/sample_item.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/sample_item_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/widget/sample_item_card_widget.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/widget/sample_success_widget.dart';
// import 'package:pran_rfl_erp/presentations/smpl_qr_list_screen/smpl_qr_list_screen.dart';
//
// class OpmC26Screen extends StatelessWidget {
//   const OpmC26Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-26-SCREEN";
//   static const String routePath = "/OPM-C-26-SCREEN";
//   final String fromName;
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => UserOrgBloc(getService()),
//         ),
//         BlocProvider(
//           create: (context) => CustomerListBloc(getService()),
//         ),
//         BlocProvider(
//           create: (context) => SmplSaveBloc(getService()),
//         ),
//         BlocProvider(
//           create: (context) => VariableStateHandlerCubit<UserOrg>(),
//         ),
//         BlocProvider(
//           create: (context) => SampleItemBloc(),
//         ),
//       ],
//       child: OpmC26ScreenBody(
//         fromName: fromName,
//       ),
//     );
//   }
// }
//
// class OpmC26ScreenBody extends StatefulWidget {
//   const OpmC26ScreenBody({super.key, required this.fromName});
//   final String fromName;
//   @override
//   State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
// }
//
// class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
//   late UserInfoModel loggedUser;
//   late TextEditingController _custNameController;
//   late TextEditingController _custCodeController;
//
//   late TextEditingController _crtDateController;
//
//   late TextEditingController _noteController;
//   late TextEditingController _assigneeController;
//   late TextEditingController _itemNameController;
//   late TextEditingController _itemCodeController;
//
//   late TextEditingController _qtyController;
//   late TextEditingController _unitController;
//
//   late FocusNode _custNameFocusNode;
//
//   late FocusNode _noteFocusNode;
//   late FocusNode _assigneeFocusNode;
//   late FocusNode _itemNameFocusNode;
//   late FocusNode _itemCodeFocusNode;
//
//   late FocusNode _qtyFocusNode;
//   late FocusNode _unitFocusNode;
//   late GlobalKey<FormState> _fromkey;
//   late GlobalKey<FormState> _fromkey2;
//   List<UserOrg> orgList = List.empty();
//   List<SampleItem> _sampleItem = List.empty();
//   late OverlayEntry _overlayEntry;
//   bool _isOverlayVisible = false;
//
//   void _showOverlay(BuildContext blocContext) {
//     final fieldBox =
//         _custNameFocusNode.context!.findRenderObject() as RenderBox;
//     final fieldOffset = fieldBox.localToGlobal(Offset.zero);
//
//     _overlayEntry = OverlayEntry(
//       builder: (context) => Positioned(
//         left: fieldOffset.dx,
//         top: fieldOffset.dy + fieldBox.size.height + 5,
//         width: fieldBox.size.width,
//         child: BlocProvider.value(
//           value: BlocProvider.of<CustomerListBloc>(blocContext),
//           child: Material(
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Color.fromRGBO(8, 105, 236, 0.25),
//                     Color.fromRGBO(0, 74, 173, 0.25),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               height: 300,
//               child: BlocBuilder<CustomerListBloc, CustomerListState>(
//                 builder: (context, state) {
//                   if (state is CustomerListLoading) {
//                     return const Center(
//                       child: CircularProgressIndicator(),
//                     );
//                   }
//                   if (state is CustomerListSuccess) {
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         GestureDetector(
//                           onTap: () {
//                             _hideOverlay();
//                           },
//                           child: Container(
//                             width: 20,
//                             padding: const EdgeInsets.all(3),
//                             decoration: BoxDecoration(
//                               color: appTheme.primary,
//                               borderRadius: BorderRadius.circular(5),
//                             ),
//                             child: Icon(
//                               Icons.close,
//                               color: appTheme.white,
//                               size: 15,
//                             ),
//                           ),
//                         ),
//                         Expanded(
//                           child: ListView.builder(
//                             padding: EdgeInsets.zero,
//                             itemCount: state.customerList.length,
//                             itemBuilder: (context, index) {
//                               final data = state.customerList[index];
//                               return GestureDetector(
//                                 onTap: () {
//                                   _custNameController.text =
//                                       data.customerName ?? "";
//                                   _custCodeController.text =
//                                       data.customerNumber ?? "";
//                                   _hideOverlay();
//                                 },
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: Text(
//                                     "${data.customerNumber}-${data.customerName}",
//                                     style: textTheme.bodySmall!.copyWith(
//                                       color: appTheme.primary,
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 14,
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     );
//                   }
//                   return Container();
//                 },
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//
//     Overlay.of(context).insert(_overlayEntry);
//     _isOverlayVisible = true;
//   }
//
//   void _hideOverlay() {
//     if (_isOverlayVisible) {
//       _overlayEntry.remove();
//       _isOverlayVisible = false;
//     }
//   }
//
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<UserOrgBloc>().add(UserOrgGet(userId: "", orgType: "rcving"));
//     _fromkey = GlobalKey<FormState>();
//     _fromkey2 = GlobalKey<FormState>();
//     _custNameController = TextEditingController();
//     _custCodeController = TextEditingController();
//
//     _crtDateController = TextEditingController();
//     _noteController = TextEditingController();
//     _assigneeController = TextEditingController();
//     _itemNameController = TextEditingController();
//     _itemCodeController = TextEditingController();
//     _qtyController = TextEditingController();
//     _unitController = TextEditingController();
//     _custNameFocusNode = FocusNode();
//
//     _noteFocusNode = FocusNode();
//     _assigneeFocusNode = FocusNode();
//     _itemNameFocusNode = FocusNode();
//     _itemCodeFocusNode = FocusNode();
//     _qtyFocusNode = FocusNode();
//     _unitFocusNode = FocusNode();
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     _custNameController.dispose();
//     _custCodeController.dispose();
//
//     _crtDateController.dispose();
//     _noteController.dispose();
//     _assigneeController.dispose();
//     _itemNameController.dispose();
//     _itemCodeController.dispose();
//     _qtyController.dispose();
//     _unitController.dispose();
//     _custNameFocusNode.dispose();
//
//     _noteFocusNode.dispose();
//     _assigneeFocusNode.dispose();
//     _itemNameFocusNode.dispose();
//     _itemCodeFocusNode.dispose();
//     _qtyFocusNode.dispose();
//     _unitFocusNode.dispose();
//     if (_isOverlayVisible) {
//       _overlayEntry.remove();
//     }
//
//     super.dispose();
//   }
//
//
//
//
//
//   // ✅ Unit dropdown items
//   final List<String> _unitItems = const [
//     "Bag",
//     "Barrel",
//     "Bi-Weekly",
//     "Book",
//     "Bottle",
//     "Box",
//     "Bundle",
//     "Can",
//     "Carton",
//     "Coil",
//     "Column Inch",
//     "Combo",
//     "Cone",
//     "Crate",
//     "Cubic Feet",
//     "Cubic Meter",
//     "Cylinder",
//     "Daily",
//     "Day",
//     "Dista",
//     "Dose",
//     "Dozen",
//     "Drum",
//     "Each",
//     "Feet",
//     "Gallon",
//     "Gram",
//     "Gross",
//     "Half Yearly",
//     "Hours",
//     "Inches",
//     "Jar",
//     "Kilogram",
//     "Kilometer",
//     "Litre",
//     "Lot",
//     "Meter",
//     "Metric Ton",
//     "Mililitre",
//     "Minute",
//     "Mnd",
//     "Monthly",
//     "Numbers",
//     "Ounze",
//     "Packet",
//     "Pair",
//     "Pieces",
//     "Pot",
//     "Pouch",
//     "Pound",
//     "Quarterly",
//     "Reel",
//     "Rim",
//     "Roll",
//     "Running Feet",
//     "Set",
//     "Sheet",
//     "Shift",
//     "Square Feet",
//     "Square Inch",
//     "Square Meter",
//     "Tin",
//     "Tray",
//     "Trolley",
//     "Units",
//     "Weekly",
//     "Wrapper",
//     "Yard",
//     "Yearly",
//   ];
//
// // ✅ Selected unit
//   String? _selectedUnit;
//
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//
//
//
//
//
//
//
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: CommonAppBar(
//         appBartitle: "opm26"+widget.fromName,
//       ),
//       body: BlocListener<SmplSaveBloc, SmplSaveState>(
//         listener: (context, state) {
//           if (state is SmplSaveSuccess) {
//             _custNameController.clear();
//
//             _crtDateController.clear();
//             _noteController.clear();
//             _assigneeController.clear();
//             // _itemCodeController.clear();
//             // _itemNameController.clear();
//             // _qtyController.clear();
//             // _unitController.clear();
//             context.read<VariableStateHandlerCubit<UserOrg>>().reset();
//             context.read<SampleItemBloc>().add(
//                   SampleItemClearAll(),
//                 );
//
//             AppModal.showCustomModal(
//               context,
//               content: SampleSuccessWidget(
//                 headerId: state.headerId,
//               ),
//             );
//           }
//           if (state is SmplSaveError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               CustomSnackBar.errorSnackber(
//                 message: state.error.toString(),
//               ),
//             );
//           }
//         },
//         child: BlocBuilder<UserOrgBloc, UserOrgState>(
//           builder: (context, state) {
//             if (state is UserOrgSuccess) {
//               orgList = state.userOrg;
//             }
//             return Container(
//               padding: const EdgeInsets.symmetric(horizontal: 15),
//               child: Form(
//                 key: _fromkey,
//                 child: Column(
//                   children: [
//                     const SizedBox(
//                       height: 5,
//                     ),
//
//
//
//
//
//
//                     // Row(
//                     //   children: [
//                     //     Expanded(
//                     //       child: BlocBuilder<VariableStateHandlerCubit<UserOrg>,
//                     //           UserOrg?>(
//                     //         builder: (context, state) {
//                     //           return CustomDropdownSearch<UserOrg>(
//                     //             hintText: "Select ORG",
//                     //             value: state,
//                     //             items: orgList,
//                     //             onChanged: (value) {
//                     //               if (value != null) {
//                     //                 context
//                     //                     .read<
//                     //                         VariableStateHandlerCubit<
//                     //                             UserOrg>>()
//                     //                     .update(value);
//                     //               }
//                     //             },
//                     //             validator: (value) {
//                     //               if (value == null) {
//                     //                 return "Please Enter ORG";
//                     //               }
//                     //               return null;
//                     //             },
//                     //           );
//                     //         },
//                     //       ),
//                     //     ),
//                     //     const SizedBox(
//                     //       width: 10,
//                     //     ),
//                     //     GestureDetector(
//                     //       onTap: () {
//                     //         context.pushNamed(SmplQrListScreen.routeName);
//                     //       },
//                     //       child: const Material(
//                     //         elevation: 5,
//                     //         shape: CircleBorder(),
//                     //         shadowColor: Color.fromARGB(115, 78, 76, 76),
//                     //         child: SizedBox(
//                     //           width: 40,
//                     //           height: 40,
//                     //           child: Center(
//                     //             child: Icon(
//                     //               Icons.qr_code,
//                     //             ),
//                     //           ),
//                     //         ),
//                     //       ),
//                     //     )
//                     //   ],
//                     // ),
//                     // const SizedBox(
//                     //   height: 10,
//                     // ),
//                     // Row(
//                     //   children: [
//                     //     Expanded(
//                     //       child: CommonTextFieldWidget(
//                     //         controller: _custNameController,
//                     //         focusNode: _custNameFocusNode,
//                     //         labelText: "Customer Name",
//                     //         validator: (value) {
//                     //           if (value == null || value.isEmpty) {
//                     //             return "Enter Customer Name";
//                     //           }
//                     //           return null;
//                     //         },
//                     //       ),
//                     //     ),
//                     //     const SizedBox(
//                     //       width: 10,
//                     //     ),
//                     //     BlocConsumer<CustomerListBloc, CustomerListState>(
//                     //       listener: (context, state) {
//                     //         if (state is CustomerListSuccess) {
//                     //           _hideOverlay(); // Hide if already visible
//                     //           Future.delayed(
//                     //             Duration.zero,
//                     //             () {
//                     //               if (context.mounted) {
//                     //                 _showOverlay(context);
//                     //               }
//                     //             },
//                     //           );
//                     //         }
//                     //       },
//                     //       builder: (context, state) => ElevatedButton(
//                     //         onPressed: () {
//                     //           context.read<CustomerListBloc>().add(
//                     //               CustomerListGet(
//                     //                   searchV: _custNameController.text));
//                     //         },
//                     //         child: Text(
//                     //           state is CustomerListLoading
//                     //               ? "Finding.."
//                     //               : "Find",
//                     //           style: textTheme.bodyMedium!.copyWith(
//                     //             color: appTheme.white,
//                     //           ),
//                     //         ),
//                     //       ),
//                     //     )
//                     //   ],
//                     // ),
//
//
//
//
//
//
//                     // -------------------- ORG + QR Row --------------------
//                     Row(
//                       children: [
//                         Expanded(
//                           child: BlocBuilder<VariableStateHandlerCubit<UserOrg>, UserOrg?>(
//                             builder: (context, selectedOrg) {
//                               return CustomDropdownSearch<UserOrg>(
//                                 hintText: "Select ORG",
//                                 value: selectedOrg,
//                                 items: orgList,
//                                 onChanged: (value) {
//                                   if (value != null) {
//                                     context
//                                         .read<VariableStateHandlerCubit<UserOrg>>()
//                                         .update(value);
//                                   }
//                                 },
//                                 validator: (value) {
//                                   if (value == null) return "Please Enter ORG";
//                                   return null;
//                                 },
//                               );
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                         GestureDetector(
//                           onTap: () {
//                             final selectedOrg =
//                                 context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//                             if (selectedOrg == null) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 CustomSnackBar.errorSnackber(message: "Please Select ORG"),
//                               );
//                               return;
//                             }
//
//                             if (_custNameController.text.trim().isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 CustomSnackBar.errorSnackber(message: "Enter Customer Name"),
//                               );
//                               _custNameFocusNode.requestFocus();
//                               return;
//                             }
//
//                             context.pushNamed(SmplQrListScreen.routeName);
//                           },
//                           child: const Material(
//                             elevation: 5,
//                             shape: CircleBorder(),
//                             shadowColor: Color.fromARGB(115, 78, 76, 76),
//                             child: SizedBox(
//                               width: 40,
//                               height: 40,
//                               child: Center(
//                                 child: Icon(Icons.qr_code),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 5),
//
// // -------------------- Customer Name + Find Row --------------------
//                     Row(
//                       children: [
//                         Expanded(
//                           child: CommonTextFieldWidget(
//                             controller: _custNameController,
//                             focusNode: _custNameFocusNode,
//                             labelText: "Customer Name",
//                             validator: (value) {
//                               if ((value ?? '').trim().isEmpty) {
//                                 return "Enter Customer Name";
//                               }
//                               return null;
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                         BlocConsumer<CustomerListBloc, CustomerListState>(
//                           listener: (context, state) {
//                             if (state is CustomerListSuccess) {
//                               _hideOverlay(); // Hide if already visible
//                               Future.delayed(Duration.zero, () {
//                                 if (context.mounted) {
//                                   _showOverlay(context);
//                                 }
//                               });
//                             }
//                           },
//                           builder: (context, state) => ElevatedButton(
//                             onPressed: () {
//                               final selectedOrg =
//                                   context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//                               if (selectedOrg == null) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   CustomSnackBar.errorSnackber(message: "Please Select ORG"),
//                                 );
//                                 return;
//                               }
//
//                               final searchText = _custNameController.text.trim();
//                               if (searchText.isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   CustomSnackBar.errorSnackber(message: "Enter Customer Name"),
//                                 );
//                                 _custNameFocusNode.requestFocus();
//                                 return;
//                               }
//
//                               context
//                                   .read<CustomerListBloc>()
//                                   .add(CustomerListGet(searchV: searchText));
//                             },
//                             child: Text(
//                               state is CustomerListLoading ? "Finding.." : "Find",
//                               style: textTheme.bodyMedium!.copyWith(
//                                 color: appTheme.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//
//
//
//
//
//
//
//
//
//
//
//                     const SizedBox(
//                       height: 5,
//                     ),
//
//
//
//                     // Row(
//                     //   mainAxisSize: MainAxisSize.min,
//                     //   children: [
//                     //
//                     //     Expanded(
//                     //       child: CommonTextFieldWidget(
//                     //         readOnly: true,
//                     //         controller: _crtDateController,
//                     //         hintText: "Receive Date",
//                     //         suffixIcon: const Icon(
//                     //           Icons.calendar_month,
//                     //         ),
//                     //         onTap: () async {
//                     //           var selectedDate = await showDatePicker(
//                     //             context: context,
//                     //             firstDate: DateTime.now()
//                     //                 .subtract(const Duration(days: 365)),
//                     //             lastDate: DateTime.now()
//                     //                 .add(const Duration(days: 365)),
//                     //             initialDate: DateTime.now(),
//                     //           );
//                     //           if (selectedDate != null && context.mounted) {
//                     //             _crtDateController.text =
//                     //                 selectedDate.toFormatedString("dd/MM/yyyy");
//                     //           }
//                     //         },
//                     //         validator: (value) {
//                     //           if ((value ?? '').trim().isEmpty) {
//                     //             return "Please Select Receive Date";
//                     //           }
//                     //           return null;
//                     //         },
//                     //       ),
//                     //     ),
//                     //
//                     //   ],
//                     // ),
//
//
//
//
//                     const SizedBox(
//                       height: 5,
//                     ),
//
//
//                     Form(
//                       key: _fromkey2,
//                       child: Column(
//                         children: [
//                           Row(
//                             children: [
//                               // Expanded(
//                               //   child: CommonTextFieldWidget(
//                               //     controller: _itemCodeController,
//                               //     focusNode: _itemCodeFocusNode,
//                               //     labelText: "Item Code",
//                               //     // validator: (value) {
//                               //     //   if (value == null || value.isEmpty) {
//                               //     //     return "Enter Item Code";
//                               //     //   }
//                               //     //   return null;
//                               //     // },
//                               //   ),
//                               // ),
//                               // const SizedBox(
//                               //   width: 10,
//                               // ),
//                               Expanded(
//                                 flex: 2,
//                                 child: CommonTextFieldWidget(
//                                   controller: _itemNameController,
//                                   focusNode: _itemNameFocusNode,
//                                   labelText: "Item Name",
//                                   validator: (value) {
//                                     if (value == null || value.isEmpty) {
//                                       return "Enter Item Name";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(
//                             height: 5,
//                           ),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _qtyController,
//                                   focusNode: _qtyFocusNode,
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.allow(
//                                       RegExp(r'(^\d*\.?\d{0,2})'),
//                                     )
//                                   ],
//                                   labelText: "Quantity",
//                                   validator: (value) {
//                                     if (value == null || value.isEmpty) {
//                                       return "Enter Quantity";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(
//                                 width: 5,
//                               ),
//
//
//
//
//
//
//                               // Expanded(
//                               //   child: CommonTextFieldWidget(
//                               //     controller: _unitController,
//                               //     focusNode: _unitFocusNode,
//                               //     labelText: "Unit",
//                               //     validator: (value) {
//                               //       if (value == null || value.isEmpty) {
//                               //         return "Enter Unit";
//                               //       }
//                               //       return null;
//                               //     },
//                               //   ),
//                               // ),
//
//
//                               Expanded(
//                                 child: CustomDropdownSearch<String>(
//                                   hintText: "Unit",
//                                   value: _selectedUnit,
//                                   items: _unitItems,
//                                   onChanged: (value) {
//                                     setState(() {
//                                       _selectedUnit = value;
//                                     });
//                                   },
//                                   validator: (value) {
//                                     if (value == null || value.isEmpty) {
//                                       return "Enter Unit";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//
//
//
//
//
//                             ],
//                           ),
//
//                         ///////////////////////////////////////////////////
//
//                           const SizedBox(
//                             height: 5,
//                           ),
//                           Row(
//                             children: [
//
//
//
//
//
//
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _assigneeController,
//                                   focusNode: _assigneeFocusNode,
//                                   labelText: "Send To",
//                                   // validator: (value) {
//                                   //   if (value == null || value.isEmpty) {
//                                   //     return "Enter Send To";
//                                   //   }
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//
//
//                               const SizedBox(
//                                 width: 5,
//                               ),
//
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   readOnly: true,
//                                   controller: _crtDateController,
//                                   hintText: "Receive Date",
//                                   suffixIcon: const Icon(
//                                     Icons.calendar_month,
//                                   ),
//                                   onTap: () async {
//                                     var selectedDate = await showDatePicker(
//                                       context: context,
//                                       firstDate: DateTime.now()
//                                           .subtract(const Duration(days: 365)),
//                                       lastDate: DateTime.now()
//                                           .add(const Duration(days: 365)),
//                                       initialDate: DateTime.now(),
//                                     );
//                                     if (selectedDate != null && context.mounted) {
//                                       _crtDateController.text =
//                                           selectedDate.toFormatedString("dd/MM/yyyy");
//                                     }
//                                   },
//                                   validator: (value) {
//                                     if ((value ?? '').trim().isEmpty) {
//                                       return "Please Select Receive Date";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//
//
//                             ],
//                           ),
//
//                           const SizedBox(
//                             height: 5,
//                           ),
//
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _noteController,
//                                   focusNode: _noteFocusNode,
//                                   labelText: "Note",
//                                   // validator: (value) {
//                                   //   if (value == null || value.isEmpty) {
//                                   //     return "Enter Note";
//                                   //   }
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//
//
//                             ],
//                           ),
//
//
//                           const SizedBox(
//                             height: 5,
//                           ),
//
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _itemCodeController,
//                                   focusNode: _itemCodeFocusNode,
//                                   labelText: "Item Code",
//                                   // validator: (value) {
//                                   //   if (value == null || value.isEmpty) {
//                                   //     return "Enter Item Code";
//                                   //   }
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//                               const SizedBox(
//                                 width: 5,
//                               ),
//                             ],
//                           )
//
//
//
//                           ////////////////////////////////////////////////////
//
//                         ],
//                       ),
//                     ),
//                     const SizedBox(
//                       height: 5,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         BlocBuilder<SampleItemBloc, SampleItemState>(
//                           builder: (context, state) {
//                             if (state is SampleItemSuccess &&
//                                 state.sampleItem.isNotEmpty) {
//                               return BlocBuilder<SmplSaveBloc, SmplSaveState>(
//                                 builder: (context, state) {
//                                   return ElevatedButton(
//                                     onPressed: () {
//                                       if (_fromkey.currentState!.validate()) {
//                                         var rcvOrg = context
//                                                 .read<
//                                                     VariableStateHandlerCubit<
//                                                         UserOrg>>()
//                                                 .state!
//                                                 .organizationId ??
//                                             0;
//                                         context.read<SmplSaveBloc>().add(
//                                               SmplSave(
//                                                 rcvOrg: rcvOrg,
//                                                 customerCode:
//                                                     _custCodeController.text,
//                                                 customerName:
//                                                     _custNameController.text,
//                                                 rcvDate:
//                                                     _crtDateController.text,
//                                                 note: _noteController.text,
//                                                 assignee:
//                                                     _assigneeController.text,
//                                                 userId: loggedUser.userId,
//                                                 items: _sampleItem,
//                                               ),
//                                             );
//                                       }
//                                     },
//                                     child: Text(
//                                       state is SmplSaveLoading
//                                           ? "Creating.."
//                                           : "Create",
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white,
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               );
//                             }
//                             return Container();
//                           },
//                         ),
//                         const SizedBox(
//                           width: 10,
//                         ),
//                         ElevatedButton(
//                           onPressed: () {
//                             // 1) ✅ First validate Header/Main form (ORG, Customer, Receive Date, Send To, Note etc.)
//                             final mainOk = _fromkey.currentState?.validate() ?? false;
//                             if (!mainOk) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 CustomSnackBar.errorSnackber(
//                                   message: "Please fill up required fields first",
//                                 ),
//                               );
//                               return;
//                             }
//
//                             // 2) ✅ Then validate Item form (Item Name, Qty, Unit etc.)
//                             final itemOk = _fromkey2.currentState?.validate() ?? false;
//                             if (!itemOk) return;
//
//                             // 3) ✅ Add item
//                             final sampleItem = SampleItem(
//                               itemCode: _itemCodeController.text.trim(),
//                               itemName: _itemNameController.text.trim(),
//                               qty: num.parse(_qtyController.text.trim()),
//                               unit: _selectedUnit ?? "",
//                             );
//
//                             context.read<SampleItemBloc>().add(
//                               SampleItemAdd(sampleItem: sampleItem),
//                             );
//
//                             // 4) ✅ Clear only after successful add
//                             _itemCodeController.clear();
//                             _itemNameController.clear();
//                             _qtyController.clear();
//                             setState(() => _selectedUnit = null);
//                           },
//
//
//                           child: Text(
//                             "Item Add",
//                             style: textTheme.bodyMedium!.copyWith(
//                               color: appTheme.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(
//                       height: 5,
//                     ),
//                     Expanded(
//                       child: BlocBuilder<SampleItemBloc, SampleItemState>(
//                         builder: (context, state) {
//                           if (state is SampleItemSuccess) {
//                             _sampleItem = state.sampleItem;
//                             return ListView.separated(
//                               itemCount: state.sampleItem.length,
//                               separatorBuilder: (context, index) =>
//                                   const SizedBox(
//                                 height: 10,
//                               ),
//                               itemBuilder: (context, index) {
//                                 var item = state.sampleItem[index];
//                                 return SampleItemCard(item: item);
//                               },
//                             );
//                           }
//                           return Container();
//                         },
//                       ),
//                     ),
//                     const SizedBox(
//                       height: 10,
//                     )
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//
//
//
//
//
//
//   }
// }














import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/customer_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/sample_item_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/smpl_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/model/sample_item.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/widget/sample_item_card_widget.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/widget/sample_success_widget.dart';
import 'package:pran_rfl_erp/presentations/smpl_qr_list_screen/smpl_qr_list_screen.dart';

class OpmC26Screen extends StatelessWidget {
  const OpmC26Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-26-SCREEN";
  static const String routePath = "/OPM-C-26-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => UserOrgBloc(getService())),
        BlocProvider(create: (context) => CustomerListBloc(getService())),
        BlocProvider(create: (context) => SmplSaveBloc(getService())),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(create: (context) => SampleItemBloc()),
      ],
      child: OpmC26ScreenBody(fromName: fromName),
    );
  }
}

class OpmC26ScreenBody extends StatefulWidget {
  const OpmC26ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
}

class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
  late UserInfoModel loggedUser;

  late TextEditingController _custNameController;
  late TextEditingController _custCodeController;

  late TextEditingController _crtDateController;
  late TextEditingController _noteController;
  late TextEditingController _assigneeController;

  late TextEditingController _itemNameController;
  late TextEditingController _itemCodeController;
  late TextEditingController _qtyController;

  late FocusNode _custNameFocusNode;
  late FocusNode _noteFocusNode;
  late FocusNode _assigneeFocusNode;
  late FocusNode _itemNameFocusNode;
  late FocusNode _itemCodeFocusNode;
  late FocusNode _qtyFocusNode;

  late GlobalKey<FormState> _fromkey;  // ✅ Header form
  late GlobalKey<FormState> _fromkey2; // ✅ Item form

  List<UserOrg> orgList = List.empty();
  List<SampleItem> _sampleItem = List.empty();

  late OverlayEntry _overlayEntry;
  bool _isOverlayVisible = false;

  // ✅ Unit dropdown items
  final List<String> _unitItems = const [
    "Bag","Barrel","Bi-Weekly","Book","Bottle","Box","Bundle","Can","Carton",
    "Coil","Column Inch","Combo","Cone","Crate","Cubic Feet","Cubic Meter",
    "Cylinder","Daily","Day","Dista","Dose","Dozen","Drum","Each","Feet",
    "Gallon","Gram","Gross","Half Yearly","Hours","Inches","Jar","Kilogram",
    "Kilometer","Litre","Lot","Meter","Metric Ton","Mililitre","Minute",
    "Mnd","Monthly","Numbers","Ounze","Packet","Pair","Pieces","Pot","Pouch",
    "Pound","Quarterly","Reel","Rim","Roll","Running Feet","Set","Sheet",
    "Shift","Square Feet","Square Inch","Square Meter","Tin","Tray","Trolley",
    "Units","Weekly","Wrapper","Yard","Yearly",
  ];

  String? _selectedUnit;

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      CustomSnackBar.errorSnackber(message: msg),
    );
  }

  void _showOverlay(BuildContext blocContext) {
    final fieldBox = _custNameFocusNode.context!.findRenderObject() as RenderBox;
    final fieldOffset = fieldBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: fieldOffset.dx,
        top: fieldOffset.dy + fieldBox.size.height + 5,
        width: fieldBox.size.width,
        child: BlocProvider.value(
          value: BlocProvider.of<CustomerListBloc>(blocContext),
          child: Material(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromRGBO(8, 105, 236, 0.25),
                    Color.fromRGBO(0, 74, 173, 0.25),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              height: 300,
              child: BlocBuilder<CustomerListBloc, CustomerListState>(
                builder: (context, state) {
                  if (state is CustomerListLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is CustomerListSuccess) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: _hideOverlay,
                          child: Container(
                            width: 20,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: appTheme.primary,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Icon(Icons.close, color: appTheme.white, size: 15),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: state.customerList.length,
                            itemBuilder: (context, index) {
                              final data = state.customerList[index];
                              return GestureDetector(
                                onTap: () {
                                  _custNameController.text = data.customerName ?? "";
                                  _custCodeController.text = data.customerNumber ?? "";
                                  _hideOverlay();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "${data.customerNumber}-${data.customerName}",
                                    style: textTheme.bodySmall!.copyWith(
                                      color: appTheme.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry);
    _isOverlayVisible = true;
  }

  void _hideOverlay() {
    if (_isOverlayVisible) {
      _overlayEntry.remove();
      _isOverlayVisible = false;
    }
  }

  bool _guardOrgAndCustomerOnly() {
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (selectedOrg == null) {
      _showError("Please Select ORG");
      return false;
    }
    if (_custNameController.text.trim().isEmpty) {
      _showError("Enter Customer Name");
      _custNameFocusNode.requestFocus();
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<UserOrgBloc>().add(UserOrgGet(userId: "", orgType: "rcving"));

    _fromkey = GlobalKey<FormState>();
    _fromkey2 = GlobalKey<FormState>();

    _custNameController = TextEditingController();
    _custCodeController = TextEditingController();

    _crtDateController = TextEditingController();
    _noteController = TextEditingController();
    _assigneeController = TextEditingController();

    _itemNameController = TextEditingController();
    _itemCodeController = TextEditingController();
    _qtyController = TextEditingController();

    _custNameFocusNode = FocusNode();
    _noteFocusNode = FocusNode();
    _assigneeFocusNode = FocusNode();
    _itemNameFocusNode = FocusNode();
    _itemCodeFocusNode = FocusNode();
    _qtyFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _custNameController.dispose();
    _custCodeController.dispose();
    _crtDateController.dispose();
    _noteController.dispose();
    _assigneeController.dispose();
    _itemNameController.dispose();
    _itemCodeController.dispose();
    _qtyController.dispose();

    _custNameFocusNode.dispose();
    _noteFocusNode.dispose();
    _assigneeFocusNode.dispose();
    _itemNameFocusNode.dispose();
    _itemCodeFocusNode.dispose();
    _qtyFocusNode.dispose();

    if (_isOverlayVisible) _overlayEntry.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // ✅ keyboard safe
      appBar: CommonAppBar(appBartitle: "opm26${widget.fromName}"),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: BlocListener<SmplSaveBloc, SmplSaveState>(
          listener: (context, state) {
            if (state is SmplSaveSuccess) {
              _custNameController.clear();
              _custCodeController.clear();
              _crtDateController.clear();
              _noteController.clear();
              _assigneeController.clear();

              context.read<VariableStateHandlerCubit<UserOrg>>().reset();
              context.read<SampleItemBloc>().add(SampleItemClearAll());

              _itemCodeController.clear();
              _itemNameController.clear();
              _qtyController.clear();
              setState(() => _selectedUnit = null);

              AppModal.showCustomModal(
                context,
                content: SampleSuccessWidget(headerId: state.headerId),
              );
            }

            if (state is SmplSaveError) {
              _showError(state.error.toString());
            }
          },
          child: BlocBuilder<UserOrgBloc, UserOrgState>(
            builder: (context, state) {
              if (state is UserOrgSuccess) {
                orgList = state.userOrg;
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    top: 5,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                  ),
                  children: [
                    // ===================== HEADER FORM =====================
                    Form(
                      key: _fromkey,
                      child: Column(
                        children: [
                          // ORG + QR
                          Row(
                            children: [
                              Expanded(
                                child: BlocBuilder<VariableStateHandlerCubit<UserOrg>, UserOrg?>(
                                  builder: (context, selectedOrg) {
                                    return CustomDropdownSearch<UserOrg>(
                                      hintText: "Select ORG",
                                      value: selectedOrg,
                                      items: orgList,
                                      onChanged: (value) {
                                        if (value != null) {
                                          context
                                              .read<VariableStateHandlerCubit<UserOrg>>()
                                              .update(value);
                                        }
                                      },
                                      validator: (value) {
                                        if (value == null) return "Please Enter ORG";
                                        return null;
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  if (!_guardOrgAndCustomerOnly()) return;
                                  context.pushNamed(SmplQrListScreen.routeName);
                                },
                                child: const Material(
                                  elevation: 5,
                                  shape: CircleBorder(),
                                  shadowColor: Color.fromARGB(115, 78, 76, 76),
                                  child: SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: Center(child: Icon(Icons.qr_code)),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // Customer Name + Find
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _custNameController,
                                  focusNode: _custNameFocusNode,
                                  labelText: "Customer Name",
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) {
                                      return "Enter Customer Name";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              BlocConsumer<CustomerListBloc, CustomerListState>(
                                listener: (context, st) {
                                  if (st is CustomerListSuccess) {
                                    _hideOverlay();
                                    Future.delayed(Duration.zero, () {
                                      if (context.mounted) _showOverlay(context);
                                    });
                                  }
                                },
                                builder: (context, st) => ElevatedButton(
                                  onPressed: () {
                                    if (!_guardOrgAndCustomerOnly()) return;

                                    final searchText = _custNameController.text.trim();
                                    context
                                        .read<CustomerListBloc>()
                                        .add(CustomerListGet(searchV: searchText));
                                  },
                                  child: Text(
                                    st is CustomerListLoading ? "Finding.." : "Find",
                                    style: textTheme.bodyMedium!.copyWith(
                                      color: appTheme.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // Receive Date + Send To
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _assigneeController,
                                  focusNode: _assigneeFocusNode,
                                  labelText: "Send To",
                                  // validator: (v) {
                                  //   if ((v ?? '').trim().isEmpty) return "Enter Send To";
                                  //   return null;
                                  // },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: CommonTextFieldWidget(
                                  readOnly: true,
                                  controller: _crtDateController,
                                  hintText: "Receive Date",
                                  suffixIcon: const Icon(Icons.calendar_month),
                                  onTap: () async {
                                    final selectedDate = await showDatePicker(
                                      context: context,
                                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                      lastDate: DateTime.now().add(const Duration(days: 365)),
                                      initialDate: DateTime.now(),
                                    );
                                    if (selectedDate != null && context.mounted) {
                                      _crtDateController.text =
                                          selectedDate.toFormatedString("dd/MM/yyyy");
                                    }
                                  },
                                  validator: (v) {
                                    if ((v ?? '').trim().isEmpty) {
                                      return "Please Select Receive Date";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // Note
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _noteController,
                                  focusNode: _noteFocusNode,
                                  labelText: "Note",
                                  // validator: (v) {
                                  //   if ((v ?? '').trim().isEmpty) return "Enter Note";
                                  //   return null;
                                  // },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ===================== ITEM FORM =====================
                    Form(
                      key: _fromkey2,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _itemCodeController,
                                  focusNode: _itemCodeFocusNode,
                                  labelText: "Item Code (Optional)",
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: CommonTextFieldWidget(
                                  controller: _itemNameController,
                                  focusNode: _itemNameFocusNode,
                                  labelText: "Item Name",
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) {
                                      return "Enter Item Name";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _qtyController,
                                  focusNode: _qtyFocusNode,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'(^\d*\.?\d{0,2})'),
                                    ),
                                  ],
                                  labelText: "Quantity",
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) return "Enter Quantity";
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: CustomDropdownSearch<String>(
                                  hintText: "Unit",
                                  value: _selectedUnit,
                                  items: _unitItems,
                                  onChanged: (value) => setState(() => _selectedUnit = value),
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) return "Enter Unit";
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ===================== BUTTONS =====================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        BlocBuilder<SampleItemBloc, SampleItemState>(
                          builder: (context, st) {
                            if (st is SampleItemSuccess && st.sampleItem.isNotEmpty) {
                              return BlocBuilder<SmplSaveBloc, SmplSaveState>(
                                builder: (context, saveState) {
                                  return ElevatedButton(
                                    onPressed: () {
                                      final ok = _fromkey.currentState?.validate() ?? false;
                                      if (!ok) return;

                                      final rcvOrg = context
                                          .read<VariableStateHandlerCubit<UserOrg>>()
                                          .state
                                          ?.organizationId ??
                                          0;

                                      context.read<SmplSaveBloc>().add(
                                        SmplSave(
                                          rcvOrg: rcvOrg,
                                          customerCode: _custCodeController.text,
                                          customerName: _custNameController.text,
                                          rcvDate: _crtDateController.text,
                                          note: _noteController.text,
                                          assignee: _assigneeController.text,
                                          userId: loggedUser.userId,
                                          items: _sampleItem,
                                        ),
                                      );
                                    },
                                    child: Text(
                                      saveState is SmplSaveLoading ? "Creating.." : "Create",
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: appTheme.white,
                                      ),
                                    ),
                                  );
                                },
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                        ElevatedButton(
                          onPressed: () {
                            // ✅ Validate header first (required fields)
                            final headerOk = _fromkey.currentState?.validate() ?? false;
                            if (!headerOk) {
                              _showError("Please fill up required fields first");
                              return;
                            }

                            // ✅ Then validate item inputs
                            final itemOk = _fromkey2.currentState?.validate() ?? false;
                            if (!itemOk) return;

                            final sampleItem = SampleItem(
                              itemCode: _itemCodeController.text.trim(),
                              itemName: _itemNameController.text.trim(),
                              qty: num.parse(_qtyController.text.trim()),
                              unit: _selectedUnit ?? "",
                            );

                            context.read<SampleItemBloc>().add(
                              SampleItemAdd(sampleItem: sampleItem),
                            );

                            _itemCodeController.clear();
                            _itemNameController.clear();
                            _qtyController.clear();
                            setState(() => _selectedUnit = null);
                          },
                          child: Text(
                            "Item Add",
                            style: textTheme.bodyMedium!.copyWith(
                              color: appTheme.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ===================== ITEM LIST =====================
                    BlocBuilder<SampleItemBloc, SampleItemState>(
                      builder: (context, st) {
                        if (st is SampleItemSuccess) {
                          _sampleItem = st.sampleItem;

                          if (st.sampleItem.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: st.sampleItem.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = st.sampleItem[index];
                              return SampleItemCard(item: item);
                            },
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}






