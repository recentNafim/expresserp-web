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














// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
//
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
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/sample_item_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/bloc/smpl_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/model/sample_item.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/widget/sample_item_card_widget.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/widget/sample_success_widget.dart';
// import 'package:pran_rfl_erp/presentations/smpl_qr_list_screen/smpl_qr_list_screen.dart';
//
// class OpmC26Screen extends StatelessWidget {
//   const OpmC26Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-26-SCREEN";
//   static const String routePath = "/OPM-C-26-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => UserOrgBloc(getService())),
//         BlocProvider(create: (context) => CustomerListBloc(getService())),
//         BlocProvider(create: (context) => SmplSaveBloc(getService())),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
//         BlocProvider(create: (context) => SampleItemBloc()),
//       ],
//       child: OpmC26ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OpmC26ScreenBody extends StatefulWidget {
//   const OpmC26ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
// }
//
// class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
//   late UserInfoModel loggedUser;
//
//   late TextEditingController _custNameController;
//   late TextEditingController _custCodeController;
//
//   late TextEditingController _crtDateController;
//   late TextEditingController _noteController;
//   late TextEditingController _assigneeController;
//
//   late TextEditingController _itemNameController;
//   late TextEditingController _itemCodeController;
//   late TextEditingController _qtyController;
//
//   late FocusNode _custNameFocusNode;
//   late FocusNode _noteFocusNode;
//   late FocusNode _assigneeFocusNode;
//   late FocusNode _itemNameFocusNode;
//   late FocusNode _itemCodeFocusNode;
//   late FocusNode _qtyFocusNode;
//
//   late GlobalKey<FormState> _fromkey;  // ✅ Header form
//   late GlobalKey<FormState> _fromkey2; // ✅ Item form
//
//   List<UserOrg> orgList = List.empty();
//   List<SampleItem> _sampleItem = List.empty();
//
//   late OverlayEntry _overlayEntry;
//   bool _isOverlayVisible = false;
//
//   // ✅ Unit dropdown items
//   final List<String> _unitItems = const [
//     "Bag","Barrel","Bi-Weekly","Book","Bottle","Box","Bundle","Can","Carton",
//     "Coil","Column Inch","Combo","Cone","Crate","Cubic Feet","Cubic Meter",
//     "Cylinder","Daily","Day","Dista","Dose","Dozen","Drum","Each","Feet",
//     "Gallon","Gram","Gross","Half Yearly","Hours","Inches","Jar","Kilogram",
//     "Kilometer","Litre","Lot","Meter","Metric Ton","Mililitre","Minute",
//     "Mnd","Monthly","Numbers","Ounze","Packet","Pair","Pieces","Pot","Pouch",
//     "Pound","Quarterly","Reel","Rim","Roll","Running Feet","Set","Sheet",
//     "Shift","Square Feet","Square Inch","Square Meter","Tin","Tray","Trolley",
//     "Units","Weekly","Wrapper","Yard","Yearly",
//   ];
//
//   String? _selectedUnit;
//
//   void _showError(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       CustomSnackBar.errorSnackber(message: msg),
//     );
//   }
//
//   void _showOverlay(BuildContext blocContext) {
//     final fieldBox = _custNameFocusNode.context!.findRenderObject() as RenderBox;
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
//                     return const Center(child: CircularProgressIndicator());
//                   }
//
//                   if (state is CustomerListSuccess) {
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         GestureDetector(
//                           onTap: _hideOverlay,
//                           child: Container(
//                             width: 20,
//                             padding: const EdgeInsets.all(3),
//                             decoration: BoxDecoration(
//                               color: appTheme.primary,
//                               borderRadius: BorderRadius.circular(5),
//                             ),
//                             child: Icon(Icons.close, color: appTheme.white, size: 15),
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
//                                   _custNameController.text = data.customerName ?? "";
//                                   _custCodeController.text = data.customerNumber ?? "";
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
//
//                   return const SizedBox.shrink();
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
//   bool _guardOrgAndCustomerOnly() {
//     final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     if (selectedOrg == null) {
//       _showError("Please Select ORG");
//       return false;
//     }
//     if (_custNameController.text.trim().isEmpty) {
//       _showError("Enter Customer Name");
//       _custNameFocusNode.requestFocus();
//       return false;
//     }
//     return true;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<UserOrgBloc>().add(UserOrgGet(userId: "", orgType: "rcving"));
//
//     _fromkey = GlobalKey<FormState>();
//     _fromkey2 = GlobalKey<FormState>();
//
//     _custNameController = TextEditingController();
//     _custCodeController = TextEditingController();
//
//     _crtDateController = TextEditingController();
//     _noteController = TextEditingController();
//     _assigneeController = TextEditingController();
//
//     _itemNameController = TextEditingController();
//     _itemCodeController = TextEditingController();
//     _qtyController = TextEditingController();
//
//     _custNameFocusNode = FocusNode();
//     _noteFocusNode = FocusNode();
//     _assigneeFocusNode = FocusNode();
//     _itemNameFocusNode = FocusNode();
//     _itemCodeFocusNode = FocusNode();
//     _qtyFocusNode = FocusNode();
//   }
//
//   @override
//   void dispose() {
//     _custNameController.dispose();
//     _custCodeController.dispose();
//     _crtDateController.dispose();
//     _noteController.dispose();
//     _assigneeController.dispose();
//     _itemNameController.dispose();
//     _itemCodeController.dispose();
//     _qtyController.dispose();
//
//     _custNameFocusNode.dispose();
//     _noteFocusNode.dispose();
//     _assigneeFocusNode.dispose();
//     _itemNameFocusNode.dispose();
//     _itemCodeFocusNode.dispose();
//     _qtyFocusNode.dispose();
//
//     if (_isOverlayVisible) _overlayEntry.remove();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true, // ✅ keyboard safe
//       appBar: CommonAppBar(appBartitle: "opm26${widget.fromName}"),
//       body: GestureDetector(
//         onTap: () => FocusScope.of(context).unfocus(),
//         child: BlocListener<SmplSaveBloc, SmplSaveState>(
//           listener: (context, state) {
//             if (state is SmplSaveSuccess) {
//               _custNameController.clear();
//               _custCodeController.clear();
//               _crtDateController.clear();
//               _noteController.clear();
//               _assigneeController.clear();
//
//               context.read<VariableStateHandlerCubit<UserOrg>>().reset();
//               context.read<SampleItemBloc>().add(SampleItemClearAll());
//
//               _itemCodeController.clear();
//               _itemNameController.clear();
//               _qtyController.clear();
//               setState(() => _selectedUnit = null);
//
//               AppModal.showCustomModal(
//                 context,
//                 content: SampleSuccessWidget(headerId: state.headerId),
//               );
//             }
//
//             if (state is SmplSaveError) {
//               _showError(state.error.toString());
//             }
//           },
//           child: BlocBuilder<UserOrgBloc, UserOrgState>(
//             builder: (context, state) {
//               if (state is UserOrgSuccess) {
//                 orgList = state.userOrg;
//               }
//
//               return Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 15),
//                 child: ListView(
//                   keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//                   padding: EdgeInsets.only(
//                     top: 5,
//                     bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//                   ),
//                   children: [
//                     // ===================== HEADER FORM =====================
//                     Form(
//                       key: _fromkey,
//                       child: Column(
//                         children: [
//                           // ORG + QR
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: BlocBuilder<VariableStateHandlerCubit<UserOrg>, UserOrg?>(
//                                   builder: (context, selectedOrg) {
//                                     return CustomDropdownSearch<UserOrg>(
//                                       hintText: "Select ORG",
//                                       value: selectedOrg,
//                                       items: orgList,
//                                       onChanged: (value) {
//                                         if (value != null) {
//                                           context
//                                               .read<VariableStateHandlerCubit<UserOrg>>()
//                                               .update(value);
//                                         }
//                                       },
//                                       validator: (value) {
//                                         if (value == null) return "Please Enter ORG";
//                                         return null;
//                                       },
//                                     );
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               GestureDetector(
//                                 onTap: () {
//                                   if (!_guardOrgAndCustomerOnly()) return;
//                                   context.pushNamed(SmplQrListScreen.routeName);
//                                 },
//                                 child: const Material(
//                                   elevation: 5,
//                                   shape: CircleBorder(),
//                                   shadowColor: Color.fromARGB(115, 78, 76, 76),
//                                   child: SizedBox(
//                                     width: 40,
//                                     height: 40,
//                                     child: Center(child: Icon(Icons.qr_code)),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           const SizedBox(height: 8),
//
//                           // Customer Name + Find
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _custNameController,
//                                   focusNode: _custNameFocusNode,
//                                   labelText: "Customer Name",
//                                   validator: (value) {
//                                     if ((value ?? '').trim().isEmpty) {
//                                       return "Enter Customer Name";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               BlocConsumer<CustomerListBloc, CustomerListState>(
//                                 listener: (context, st) {
//                                   if (st is CustomerListSuccess) {
//                                     _hideOverlay();
//                                     Future.delayed(Duration.zero, () {
//                                       if (context.mounted) _showOverlay(context);
//                                     });
//                                   }
//                                 },
//                                 builder: (context, st) => ElevatedButton(
//                                   onPressed: () {
//                                     if (!_guardOrgAndCustomerOnly()) return;
//
//                                     final searchText = _custNameController.text.trim();
//                                     context
//                                         .read<CustomerListBloc>()
//                                         .add(CustomerListGet(searchV: searchText));
//                                   },
//                                   child: Text(
//                                     st is CustomerListLoading ? "Finding.." : "Find",
//                                     style: textTheme.bodyMedium!.copyWith(
//                                       color: appTheme.white,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           const SizedBox(height: 8),
//
//                           // Receive Date + Send To
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _assigneeController,
//                                   focusNode: _assigneeFocusNode,
//                                   labelText: "Send To",
//                                   // validator: (v) {
//                                   //   if ((v ?? '').trim().isEmpty) return "Enter Send To";
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   readOnly: true,
//                                   controller: _crtDateController,
//                                   hintText: "Receive Date",
//                                   suffixIcon: const Icon(Icons.calendar_month),
//                                   onTap: () async {
//                                     final selectedDate = await showDatePicker(
//                                       context: context,
//                                       firstDate: DateTime.now().subtract(const Duration(days: 365)),
//                                       lastDate: DateTime.now().add(const Duration(days: 365)),
//                                       initialDate: DateTime.now(),
//                                     );
//                                     if (selectedDate != null && context.mounted) {
//                                       _crtDateController.text =
//                                           selectedDate.toFormatedString("dd/MM/yyyy");
//                                     }
//                                   },
//                                   validator: (v) {
//                                     if ((v ?? '').trim().isEmpty) {
//                                       return "Please Select Receive Date";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           const SizedBox(height: 8),
//
//                           // Note
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _noteController,
//                                   focusNode: _noteFocusNode,
//                                   labelText: "Note",
//                                   // validator: (v) {
//                                   //   if ((v ?? '').trim().isEmpty) return "Enter Note";
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     const SizedBox(height: 10),
//
//                     // ===================== ITEM FORM =====================
//                     Form(
//                       key: _fromkey2,
//                       child: Column(
//                         children: [
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _itemCodeController,
//                                   focusNode: _itemCodeFocusNode,
//                                   labelText: "Item Code (Optional)",
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 flex: 2,
//                                 child: CommonTextFieldWidget(
//                                   controller: _itemNameController,
//                                   focusNode: _itemNameFocusNode,
//                                   labelText: "Item Name",
//                                   validator: (value) {
//                                     if ((value ?? '').trim().isEmpty) {
//                                       return "Enter Item Name";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _qtyController,
//                                   focusNode: _qtyFocusNode,
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.allow(
//                                       RegExp(r'(^\d*\.?\d{0,2})'),
//                                     ),
//                                   ],
//                                   labelText: "Quantity",
//                                   validator: (value) {
//                                     if ((value ?? '').trim().isEmpty) return "Enter Quantity";
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: CustomDropdownSearch<String>(
//                                   hintText: "Unit",
//                                   value: _selectedUnit,
//                                   items: _unitItems,
//                                   onChanged: (value) => setState(() => _selectedUnit = value),
//                                   validator: (value) {
//                                     if ((value ?? '').trim().isEmpty) return "Enter Unit";
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     const SizedBox(height: 10),
//
//                     // ===================== BUTTONS =====================
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         BlocBuilder<SampleItemBloc, SampleItemState>(
//                           builder: (context, st) {
//                             if (st is SampleItemSuccess && st.sampleItem.isNotEmpty) {
//                               return BlocBuilder<SmplSaveBloc, SmplSaveState>(
//                                 builder: (context, saveState) {
//                                   return ElevatedButton(
//                                     onPressed: () {
//                                       final ok = _fromkey.currentState?.validate() ?? false;
//                                       if (!ok) return;
//
//                                       final rcvOrg = context
//                                           .read<VariableStateHandlerCubit<UserOrg>>()
//                                           .state
//                                           ?.organizationId ??
//                                           0;
//
//                                       context.read<SmplSaveBloc>().add(
//                                         SmplSave(
//                                           rcvOrg: rcvOrg,
//                                           customerCode: _custCodeController.text,
//                                           customerName: _custNameController.text,
//                                           rcvDate: _crtDateController.text,
//                                           note: _noteController.text,
//                                           assignee: _assigneeController.text,
//                                           userId: loggedUser.userId,
//                                           items: _sampleItem,
//                                         ),
//                                       );
//                                     },
//                                     child: Text(
//                                       saveState is SmplSaveLoading ? "Creating.." : "Create",
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white,
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               );
//                             }
//                             return const SizedBox.shrink();
//                           },
//                         ),
//                         ElevatedButton(
//                           onPressed: () {
//                             // ✅ Validate header first (required fields)
//                             final headerOk = _fromkey.currentState?.validate() ?? false;
//                             if (!headerOk) {
//                               _showError("Please fill up required fields first");
//                               return;
//                             }
//
//                             // ✅ Then validate item inputs
//                             final itemOk = _fromkey2.currentState?.validate() ?? false;
//                             if (!itemOk) return;
//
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
//                             _itemCodeController.clear();
//                             _itemNameController.clear();
//                             _qtyController.clear();
//                             setState(() => _selectedUnit = null);
//                           },
//                           child: Text(
//                             "Item Add",
//                             style: textTheme.bodyMedium!.copyWith(
//                               color: appTheme.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 12),
//
//                     // ===================== ITEM LIST =====================
//                     BlocBuilder<SampleItemBloc, SampleItemState>(
//                       builder: (context, st) {
//                         if (st is SampleItemSuccess) {
//                           _sampleItem = st.sampleItem;
//
//                           if (st.sampleItem.isEmpty) {
//                             return const SizedBox.shrink();
//                           }
//
//                           return ListView.separated(
//                             shrinkWrap: true,
//                             physics: const NeverScrollableScrollPhysics(),
//                             itemCount: st.sampleItem.length,
//                             separatorBuilder: (context, index) => const SizedBox(height: 10),
//                             itemBuilder: (context, index) {
//                               final item = st.sampleItem[index];
//                               return SampleItemCard(item: item);
//                             },
//                           );
//                         }
//                         return const SizedBox.shrink();
//                       },
//                     ),
//
//                     const SizedBox(height: 10),
//                   ],
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

























import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

// ✅ Keep your old imports if you want (not required now)
// (I kept go_router import; you can remove if unused.)

class OpmC26Screen extends StatelessWidget {
  const OpmC26Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-26-SCREEN";
  static const String routePath = "/OPM-C-26-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    // ✅ No extra blocs needed for this UI-only version
    // If you want to keep providers, you can wrap MultiBlocProvider here.
    return OpmC26ScreenBody(fromName: fromName);
  }
}

/// ------------------------------
/// ✅ Local History Model
/// ------------------------------
enum _SampleStatus { draft, complete }

class _SampleEntry {
  final String id;
  final DateTime createdAt;

  final String entryBy;
  final String receivedDate;

  final String retailer;
  final String sampleLocation;

  final String sku;
  final String department;
  final num qty;

  final num weight;
  final String weightUnit;

  final num dimension;
  final String dimensionUnit;

  final List<String> packaging;
  final XFile? packagingImage;

  final bool hasTracking;
  final XFile? trackingImage;

  final List<XFile> productImages;

  final String remarks;

  final _SampleStatus status;

  _SampleEntry({
    required this.id,
    required this.createdAt,
    required this.entryBy,
    required this.receivedDate,
    required this.retailer,
    required this.sampleLocation,
    required this.sku,
    required this.department,
    required this.qty,
    required this.weight,
    required this.weightUnit,
    required this.dimension,
    required this.dimensionUnit,
    required this.packaging,
    required this.packagingImage,
    required this.hasTracking,
    required this.trackingImage,
    required this.productImages,
    required this.remarks,
    required this.status,
  });
}

class OpmC26ScreenBody extends StatefulWidget {
  const OpmC26ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
}

class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
  late UserInfoModel loggedUser;

  // Form keys
  late GlobalKey<FormState> _formKey;

  // Controllers
  late TextEditingController _receivedDateCtrl;
  late TextEditingController _sampleLocationCtrl;

  late TextEditingController _skuCtrl;
  late TextEditingController _deptCtrl;
  late TextEditingController _qtyCtrl;

  late TextEditingController _weightCtrl;
  late TextEditingController _dimensionCtrl;

  late TextEditingController _remarksCtrl;

  // Retailer dropdown
  final List<String> _retailerItems = const [
    "Academy",
    "Aldi",
    "Amazon",
    "Dollar General",
    "Dollar Tree",
    "Family Dollar",
    "Five Below",
    "Lidl",
    "Target",
    "Walmart",
    "Other",
  ];
  String? _selectedRetailer;
  late TextEditingController _retailerOtherCtrl;

  // Weight unit / Dimension unit
  final List<String> _weightUnits = const ["gm", "lbs", "oz"];
  String? _selectedWeightUnit;

  final List<String> _dimensionUnits = const ["inch", "cm"];
  String? _selectedDimensionUnit;

  // Packaging
  final List<String> _packagingOptions = const [
    "Belly Band",
    "Blister Card",
    "Clip Strip",
    "Easy Peel Label",
    "Hang Tag",
    "Header Card",
    "Display Box",
    "Shrink Wrap",
    "Other",
  ];
  final Set<String> _packagingSelected = {};
  late TextEditingController _packagingOtherCtrl;

  // Tracking
  bool? _hasTracking;
  XFile? _trackingImage;

  // Images
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _productImages = [];
  XFile? _packagingImage;

  // History list
  final List<_SampleEntry> _history = [];

  bool _submitting = false;

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      CustomSnackBar.errorSnackber(message: msg),
    );
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _formKey = GlobalKey<FormState>();

    _receivedDateCtrl = TextEditingController();
    _sampleLocationCtrl = TextEditingController();

    _skuCtrl = TextEditingController();
    _deptCtrl = TextEditingController();
    _qtyCtrl = TextEditingController();

    _weightCtrl = TextEditingController();
    _dimensionCtrl = TextEditingController();

    _remarksCtrl = TextEditingController();

    _retailerOtherCtrl = TextEditingController();
    _packagingOtherCtrl = TextEditingController();

    // ✅ Auto today (readonly)
    _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
  }

  @override
  void dispose() {
    _receivedDateCtrl.dispose();
    _sampleLocationCtrl.dispose();

    _skuCtrl.dispose();
    _deptCtrl.dispose();
    _qtyCtrl.dispose();

    _weightCtrl.dispose();
    _dimensionCtrl.dispose();

    _remarksCtrl.dispose();

    _retailerOtherCtrl.dispose();
    _packagingOtherCtrl.dispose();

    super.dispose();
  }

  Future<void> _pickProductImages() async {
    try {
      final files = await _picker.pickMultiImage();
      if (files.isNotEmpty) setState(() => _productImages.addAll(files));
    } catch (e) {
      _showError("Image pick failed: $e");
    }
  }

  Future<void> _pickPackagingImage() async {
    try {
      final x = await _picker.pickImage(source: ImageSource.gallery);
      if (x != null) setState(() => _packagingImage = x);
    } catch (e) {
      _showError("Packaging image pick failed: $e");
    }
  }

  Future<void> _pickTrackingImage() async {
    try {
      final x = await _picker.pickImage(source: ImageSource.gallery);
      if (x != null) setState(() => _trackingImage = x);
    } catch (e) {
      _showError("Tracking image pick failed: $e");
    }
  }

  bool _extraValidation({required bool strict}) {
    // Retailer required
    if ((_selectedRetailer ?? "").trim().isEmpty) {
      _showError("Select Retailer/Customer Name");
      return false;
    }
    if (_selectedRetailer == "Other" && _retailerOtherCtrl.text.trim().isEmpty) {
      _showError("Type Retailer/Customer Name (Other)");
      return false;
    }

    // Minimal for Draft
    if (!strict) {
      if (_skuCtrl.text.trim().isEmpty) {
        _showError("Draft save করতে অন্তত SKU/UPC/VSN দিন");
        return false;
      }
      return true;
    }

    // Strict for Submit
    if (_productImages.isEmpty) {
      _showError("Upload at least 1 Product Image");
      return false;
    }
    if (_packagingSelected.isEmpty) {
      _showError("Select Packaging & Label");
      return false;
    }
    if (_packagingSelected.contains("Other") && _packagingOtherCtrl.text.trim().isEmpty) {
      _showError("Type Packaging (Other)");
      return false;
    }
    if (_hasTracking == null) {
      _showError("Select Tracking mark: Yes/No");
      return false;
    }
    if (_hasTracking == true && _trackingImage == null) {
      _showError("Tracking mark YES হলে image upload বাধ্যতামূলক");
      return false;
    }
    if ((_selectedWeightUnit ?? "").isEmpty) {
      _showError("Select weight unit (gm/lbs/oz)");
      return false;
    }
    if ((_selectedDimensionUnit ?? "").isEmpty) {
      _showError("Select dimension unit (inch/cm)");
      return false;
    }
    return true;
  }

  _SampleEntry _buildEntry(_SampleStatus status) {
    final retailer = _selectedRetailer == "Other"
        ? _retailerOtherCtrl.text.trim()
        : (_selectedRetailer ?? "").trim();

    final packaging = _packagingSelected.contains("Other")
        ? {
      ..._packagingSelected.where((e) => e != "Other"),
      _packagingOtherCtrl.text.trim(),
    }.toList()
        : _packagingSelected.toList();

    return _SampleEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      entryBy: loggedUser.userName ?? loggedUser.userId,
      receivedDate: _receivedDateCtrl.text.trim(),
      retailer: retailer,
      sampleLocation: _sampleLocationCtrl.text.trim(),
      sku: _skuCtrl.text.trim(),
      department: _deptCtrl.text.trim(),
      qty: num.tryParse(_qtyCtrl.text.trim()) ?? 0,
      weight: num.tryParse(_weightCtrl.text.trim()) ?? 0,
      weightUnit: _selectedWeightUnit ?? "",
      dimension: num.tryParse(_dimensionCtrl.text.trim()) ?? 0,
      dimensionUnit: _selectedDimensionUnit ?? "",
      packaging: packaging,
      packagingImage: _packagingImage,
      hasTracking: _hasTracking ?? false,
      trackingImage: _trackingImage,
      productImages: List<XFile>.from(_productImages),
      remarks: _remarksCtrl.text.trim(),
      status: status,
    );
  }

  void _resetForm() {
    setState(() {
      _selectedRetailer = null;
      _retailerOtherCtrl.clear();

      _sampleLocationCtrl.clear();
      _skuCtrl.clear();
      _deptCtrl.clear();
      _qtyCtrl.clear();

      _weightCtrl.clear();
      _selectedWeightUnit = null;

      _dimensionCtrl.clear();
      _selectedDimensionUnit = null;

      _packagingSelected.clear();
      _packagingOtherCtrl.clear();

      _hasTracking = null;
      _trackingImage = null;

      _productImages.clear();
      _packagingImage = null;

      _remarksCtrl.clear();

      _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
    });
  }

  void _saveDraft() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;
    if (!_extraValidation(strict: false)) return;

    final entry = _buildEntry(_SampleStatus.draft);
    setState(() => _history.insert(0, entry));
    _resetForm();
  }

  Future<void> _submit() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;
    if (!_extraValidation(strict: true)) return;

    setState(() => _submitting = true);

    // ✅ Create local history record immediately (Complete)
    final entry = _buildEntry(_SampleStatus.complete);
    setState(() => _history.insert(0, entry));

    // TODO: এখানে তোমার production API call বসাও
    // await getService<YourRepo>().submit(entry);

    setState(() => _submitting = false);
    _resetForm();

    AppModal.showCustomModal(
      context,
      content: _SuccessMiniSheet(entryId: entry.id),
    );
  }

  void _openDetails(_SampleEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SampleDetailsSheet(entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: appTheme.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _submitting ? null : _saveDraft,
                  child: const Text("Save Draft"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: Text(_submitting ? "Submitting..." : "Submit"),
                ),
              ),
            ],
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 90, // space for bottom bar
            ),
            children: [
              // ✅ Entry By + Auto Date
              _InfoHeaderCard(
                entryBy: loggedUser.userName ?? loggedUser.userId,
                receivedDate: _receivedDateCtrl.text,
              ),
              const SizedBox(height: 10),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _SectionCard(
                      title: "Retailer & Location",
                      child: Column(
                        children: [
                          CustomDropdownSearch<String>(
                            hintText: "Retailer/Customer *",
                            value: _selectedRetailer,
                            items: _retailerItems,
                            onChanged: (v) => setState(() => _selectedRetailer = v),
                            validator: (v) {
                              if ((v ?? "").trim().isEmpty) return "Select Retailer/Customer";
                              return null;
                            },
                          ),
                          if (_selectedRetailer == "Other") ...[
                            const SizedBox(height: 8),
                            CommonTextFieldWidget(
                              controller: _retailerOtherCtrl,
                              labelText: "Other (Please Specify) *",
                              validator: (v) {
                                if (_selectedRetailer == "Other" && (v ?? "").trim().isEmpty) {
                                  return "Type retailer name";
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 8),
                          CommonTextFieldWidget(
                            controller: _sampleLocationCtrl,
                            labelText: "Sample Location *",
                            validator: (v) {
                              if ((v ?? "").trim().isEmpty) return "Enter sample location";
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    _SectionCard(
                      title: "Product Details",
                      child: Column(
                        children: [
                          CommonTextFieldWidget(
                            controller: _skuCtrl,
                            labelText: "SKU / UPC / VSN *",
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z0-9\-\_\/\.\s]'),
                              ),
                            ],
                            validator: (v) {
                              if ((v ?? "").trim().isEmpty) return "Enter SKU/UPC/VSN";
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                          CommonTextFieldWidget(
                            controller: _deptCtrl,
                            labelText: "Product Department (Optional)",
                          ),
                          const SizedBox(height: 8),
                          CommonTextFieldWidget(
                            controller: _qtyCtrl,
                            labelText: "QTY Received *",
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'(^\d*\.?\d{0,2})')),
                            ],
                            validator: (v) {
                              if ((v ?? "").trim().isEmpty) return "Enter quantity";
                              final n = num.tryParse(v!.trim());
                              if (n == null || n <= 0) return "Invalid quantity";
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    _SectionCard(
                      title: "Product Images",
                      child: _MultiImagePicker(
                        files: _productImages,
                        onAdd: _pickProductImages,
                        onRemoveAt: (i) => setState(() => _productImages.removeAt(i)),
                      ),
                    ),

                    _SectionCard(
                      title: "Specs",
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _weightCtrl,
                                  labelText: "Product Weight *",
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'(^\d*\.?\d{0,3})'),
                                    ),
                                  ],
                                  validator: (v) {
                                    if ((v ?? "").trim().isEmpty) return "Enter weight";
                                    final n = num.tryParse(v!.trim());
                                    if (n == null || n <= 0) return "Invalid weight";
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: CustomDropdownSearch<String>(
                                  hintText: "Unit *",
                                  value: _selectedWeightUnit,
                                  items: _weightUnits,
                                  onChanged: (v) => setState(() => _selectedWeightUnit = v),
                                  validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _dimensionCtrl,
                                  labelText: "Product Dimension *",
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'(^\d*\.?\d{0,3})'),
                                    ),
                                  ],
                                  validator: (v) {
                                    if ((v ?? "").trim().isEmpty) return "Enter dimension";
                                    final n = num.tryParse(v!.trim());
                                    if (n == null || n <= 0) return "Invalid dimension";
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: CustomDropdownSearch<String>(
                                  hintText: "Unit *",
                                  value: _selectedDimensionUnit,
                                  items: _dimensionUnits,
                                  onChanged: (v) => setState(() => _selectedDimensionUnit = v),
                                  validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    _SectionCard(
                      title: "Packaging & Label",
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _packagingOptions.map((p) {
                              final selected = _packagingSelected.contains(p);
                              return FilterChip(
                                selected: selected,
                                label: Text(p),
                                onSelected: (v) {
                                  setState(() {
                                    if (v) {
                                      _packagingSelected.add(p);
                                    } else {
                                      _packagingSelected.remove(p);
                                      if (p == "Other") _packagingOtherCtrl.clear();
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          if (_packagingSelected.contains("Other")) ...[
                            const SizedBox(height: 8),
                            CommonTextFieldWidget(
                              controller: _packagingOtherCtrl,
                              labelText: "Other (Please Specify) *",
                            ),
                          ],
                          const SizedBox(height: 10),
                          _SingleImagePicker(
                            title: "Packaging Image (Optional)",
                            file: _packagingImage,
                            onPick: _pickPackagingImage,
                            onClear: () => setState(() => _packagingImage = null),
                          ),
                        ],
                      ),
                    ),

                    _SectionCard(
                      title: "Tracking Mark",
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Is there a tracking mark on the product? *",
                            style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: RadioListTile<bool>(
                                  value: true,
                                  groupValue: _hasTracking,
                                  onChanged: (v) => setState(() => _hasTracking = v),
                                  title: const Text("Yes"),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<bool>(
                                  value: false,
                                  groupValue: _hasTracking,
                                  onChanged: (v) => setState(() {
                                    _hasTracking = v;
                                    _trackingImage = null;
                                  }),
                                  title: const Text("No"),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ],
                          ),
                          if (_hasTracking == true) ...[
                            const SizedBox(height: 8),
                            _SingleImagePicker(
                              title: "Tracking Mark Image *",
                              file: _trackingImage,
                              onPick: _pickTrackingImage,
                              onClear: () => setState(() => _trackingImage = null),
                            ),
                          ],
                        ],
                      ),
                    ),

                    _SectionCard(
                      title: "Remarks / Notes",
                      child: CommonTextFieldWidget(
                        controller: _remarksCtrl,
                        labelText: "Remarks (Optional)",
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ✅ History list section
              _HistorySection(
                history: _history,
                onTap: _openDetails,
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

/// ------------------------------
/// UI Widgets
/// ------------------------------
class _InfoHeaderCard extends StatelessWidget {
  const _InfoHeaderCard({required this.entryBy, required this.receivedDate});
  final String entryBy;
  final String receivedDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: appTheme.primary.withOpacity(0.06),
        border: Border.all(color: appTheme.primary.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text("Entry By: $entryBy", style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)),
          // const SizedBox(height: 4),
          Text("Sample Received Date: $receivedDate", style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: appTheme.white,
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MultiImagePicker extends StatelessWidget {
  const _MultiImagePicker({
    required this.files,
    required this.onAdd,
    required this.onRemoveAt,
  });

  final List<XFile> files;
  final VoidCallback onAdd;
  final void Function(int) onRemoveAt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "Upload multiple images",
                style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.6)),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text("Add"),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: files.length == 0 ? 1 : files.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              if (files.isEmpty) {
                return Container(
                  width: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black.withOpacity(0.04),
                    border: Border.all(color: Colors.black.withOpacity(0.06)),
                  ),
                  child: Center(
                    child: Text(
                      "No images",
                      style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.5)),
                    ),
                  ),
                );
              }

              final f = files[i];
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(f.path),
                      width: 140,
                      height: 92,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: InkWell(
                      onTap: () => onRemoveAt(i),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SingleImagePicker extends StatelessWidget {
  const _SingleImagePicker({
    required this.title,
    required this.file,
    required this.onPick,
    required this.onClear,
  });

  final String title;
  final XFile? file;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.upload),
              label: Text(file == null ? "Add Image" : "Change"),
            ),
            const SizedBox(width: 10),
            if (file != null)
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.delete_outline),
                label: const Text("Remove"),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.black.withOpacity(0.04),
            border: Border.all(color: Colors.black.withOpacity(0.06)),
          ),
          child: file == null
              ? Center(
            child: Text(
              "No image selected",
              style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.5)),
            ),
          )
              : ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(File(file!.path), fit: BoxFit.cover),
          ),
        ),
      ],
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({
    required this.history,
    required this.onTap,
  });

  final List<_SampleEntry> history;
  final void Function(_SampleEntry entry) onTap;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: appTheme.primary.withOpacity(0.06),
          border: Border.all(color: appTheme.primary.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Icon(Icons.history, color: appTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Sample History empty. Save Draft / Submit করলে list হবে।",
                style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text("Sample History", style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text("${history.length} items", style: textTheme.bodySmall!.copyWith(color: appTheme.primary)),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final e = history[i];
            final statusText = e.status == _SampleStatus.complete ? "Complete" : "Draft";
            final bg = e.status == _SampleStatus.complete ? Colors.green.withOpacity(0.12) : Colors.orange.withOpacity(0.12);
            final fg = e.status == _SampleStatus.complete ? Colors.green : Colors.orange;

            return InkWell(
              onTap: () => onTap(e),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: appTheme.white,
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: appTheme.primary.withOpacity(0.10),
                      ),
                      child: Icon(Icons.inventory_2_outlined, color: appTheme.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.retailer,
                                  style: textTheme.titleSmall!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: appTheme.primary,
                                  ),
                                ),
                              ),
                              Text(
                                e.receivedDate,
                                style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.55)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "SKU: ${e.sku}  •  Qty: ${e.qty}",
                            style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.75)),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                statusText,
                                style: textTheme.bodySmall!.copyWith(color: fg, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// ------------------------------
/// Details Bottom Sheet
/// ------------------------------
class _SampleDetailsSheet extends StatelessWidget {
  const _SampleDetailsSheet({required this.entry});
  final _SampleEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text("Sample Details", style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.06),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _kv("Entry By", entry.entryBy),
            _kv("Date", entry.receivedDate),
            _kv("Retailer", entry.retailer),
            _kv("Location", entry.sampleLocation),
            _kv("SKU", entry.sku),
            if (entry.department.isNotEmpty) _kv("Dept", entry.department),
            _kv("Qty", entry.qty.toString()),
            _kv("Weight", "${entry.weight} ${entry.weightUnit}"),
            _kv("Dimension", "${entry.dimension} ${entry.dimensionUnit}"),
            _kv("Packaging", entry.packaging.join(", ")),
            _kv("Tracking", entry.hasTracking ? "Yes" : "No"),
            if (entry.remarks.isNotEmpty) _kv("Remarks", entry.remarks),

            const SizedBox(height: 12),
            Text("Product Images", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: entry.productImages.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final f = entry.productImages[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(f.path), width: 140, height: 92, fit: BoxFit.cover),
                  );
                },
              ),
            ),

            if (entry.packagingImage != null) ...[
              const SizedBox(height: 12),
              Text("Packaging Image", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(entry.packagingImage!.path), height: 160, width: double.infinity, fit: BoxFit.cover),
              ),
            ],

            if (entry.hasTracking && entry.trackingImage != null) ...[
              const SizedBox(height: 12),
              Text("Tracking Mark Image", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(entry.trackingImage!.path), height: 160, width: double.infinity, fit: BoxFit.cover),
              ),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              k,
              style: textTheme.bodySmall!.copyWith(
                color: Colors.black.withOpacity(0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.85)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessMiniSheet extends StatelessWidget {
  const _SuccessMiniSheet({required this.entryId});
  final String entryId;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: appTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 44),
            const SizedBox(height: 10),
            Text("Submitted Successfully", style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text("Ref: $entryId", style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.6))),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            )
          ],
        ),
      ),
    );
  }
}



