//
// import 'dart:convert';
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:image/image.dart' as img;
// import 'package:image_picker/image_picker.dart';
//
// // ✅ project imports
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/dispaly_room_service.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/inv_c15_pdf_service.dart';
//
// import 'blocks/buyer_bucket_bloc.dart';
// import 'blocks/display_room_bloc.dart';
// import 'models/buyer_bucket_item.dart';
// import 'models/display_room.dart';
// import 'models/inv_c15_label_data.dart';
// import 'models/item_option.dart';
//
// Uint8List _compressImageToMaxBytesWorker(Map<String, dynamic> args) {
//   final Uint8List bytes = args['bytes'] as Uint8List;
//   final int maxBytes = args['maxBytes'] as int;
//
//   if (bytes.lengthInBytes <= maxBytes) return bytes;
//
//   final decoded = img.decodeImage(bytes);
//   if (decoded == null) return bytes;
//
//   img.Image working = img.bakeOrientation(decoded);
//
//   int quality = 90;
//   Uint8List best = bytes;
//   int guard = 0;
//
//   Uint8List encodeNow() =>
//       Uint8List.fromList(img.encodeJpg(working, quality: quality));
//
//   while (guard < 50) {
//     guard++;
//     final out = encodeNow();
//
//     if (out.lengthInBytes < best.lengthInBytes) best = out;
//     if (out.lengthInBytes <= maxBytes) return out;
//
//     if (quality > 20) {
//       quality -= 10;
//       continue;
//     }
//
//     final newW = (working.width * 0.85).round();
//     final newH = (working.height * 0.85).round();
//     if (newW < 200 || newH < 200) break;
//
//     working = img.copyResize(
//       working,
//       width: newW,
//       height: newH,
//       interpolation: img.Interpolation.linear,
//     );
//     quality = 90;
//   }
//
//   return best;
// }
//
// class InvC15Screen extends StatelessWidget {
//   const InvC15Screen({super.key, required this.fromName});
//
//   static const String routeName = "INV-C-15-SCREEN";
//   static const String routePath = "/INV-C-15-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => GrnRcvBloc(getService())),
//         BlocProvider(create: (context) => RackQrCubit()),
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
//         BlocProvider(
//           create: (context) =>
//           DisplayRoomBloc(DisplayRoomService())..add(DisplayRoomFetch()),
//         ),
//         BlocProvider(
//           create: (context) => BuyerBucketBloc(BuyerBucketService()),
//         ),
//       ],
//       child: InvC15ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class InvC15ScreenBody extends StatefulWidget {
//   const InvC15ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<InvC15ScreenBody> createState() => _InvC15ScreenBodyState();
// }
//
// class _InvC15ScreenBodyState extends State<InvC15ScreenBody> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController itemNameController = TextEditingController();
//
//   final TextEditingController perUnitPriceController = TextEditingController();
//   final TextEditingController currencyController = TextEditingController();
//   final TextEditingController uomController = TextEditingController();
//   final TextEditingController materialSpecificationController =
//   TextEditingController();
//   final TextEditingController cvmController = TextEditingController();
//   final TextEditingController weightController = TextEditingController();
//   final TextEditingController fobController = TextEditingController();
//
//   final TextEditingController colorController = TextEditingController();
//   final TextEditingController ftUpperController = TextEditingController();
//   final TextEditingController linningController = TextEditingController();
//   final TextEditingController soleController = TextEditingController();
//
//   final TextEditingController _uomSearchController = TextEditingController();
//   final TextEditingController _itemSearchController = TextEditingController();
//
//   final TextEditingController _weightUnitController = TextEditingController();
//   final TextEditingController _dimensionUnitController =
//   TextEditingController();
//
//   final TextEditingController _weightUnitSearchController =
//   TextEditingController();
//   final TextEditingController _dimensionUnitSearchController =
//   TextEditingController();
//
//   bool _isSubmitting = false;
//
//   Uint8List? _pictureBytes;
//   String? _pictureName;
//   bool _pictureError = false;
//
//   ItemOption? _selectedItemOption;
//
//   late UserInfoModel loggedUser;
//
//   static const String _postUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Display_Room2";
//
//   static const int _maxImageBytes = 250 * 1024;
//   static const double _fieldHeight = 40;
//
//   String _generateUniqueItemCode() {
//     final now = DateTime.now();
//     return '0${now.year}'
//         '${now.month.toString().padLeft(2, '0')}'
//         '${now.day.toString().padLeft(2, '0')}'
//         '${now.hour.toString().padLeft(2, '0')}'
//         '${now.minute.toString().padLeft(2, '0')}'
//         '${now.second.toString().padLeft(2, '0')}'
//         '${now.millisecond.toString().padLeft(3, '0')}';
//   }
//
//   static const List<String> _uomItems = [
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
//   static const List<String> _dimensionUnitItems = [
//     "CM",
//     "MM",
//     "M",
//     "INCH",
//     "FT",
//   ];
//
//   static const List<String> _currencyItems = [
//     "BDT",
//     "USD",
//   ];
//
//   String? _selectedUom;
//   String? _selectedWeightUnit;
//   String? _selectedDimensionUnit;
//   String? _selectedCurrency;
//
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     _selectedCurrency = "BDT";
//     currencyController.text = "BDT";
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     itemNameController.dispose();
//     perUnitPriceController.dispose();
//     currencyController.dispose();
//     uomController.dispose();
//     materialSpecificationController.dispose();
//     cvmController.dispose();
//     weightController.dispose();
//     fobController.dispose();
//
//     colorController.dispose();
//     ftUpperController.dispose();
//     linningController.dispose();
//     soleController.dispose();
//
//     _uomSearchController.dispose();
//     _itemSearchController.dispose();
//     _weightUnitController.dispose();
//     _dimensionUnitController.dispose();
//     _weightUnitSearchController.dispose();
//     _dimensionUnitSearchController.dispose();
//     super.dispose();
//   }
//
//   void _resetAfterSubmit() {
//     setState(() {
//       _pictureBytes = null;
//       _pictureName = null;
//       _pictureError = false;
//       _selectedUom = null;
//       _selectedItemOption = null;
//       _selectedWeightUnit = null;
//       _selectedDimensionUnit = null;
//       _selectedCurrency = "BDT";
//       _uomSearchController.clear();
//       _itemSearchController.clear();
//       _weightUnitSearchController.clear();
//       _dimensionUnitSearchController.clear();
//     });
//
//     itemNameController.clear();
//     perUnitPriceController.clear();
//     currencyController.text = "BDT";
//     uomController.clear();
//     materialSpecificationController.clear();
//     cvmController.clear();
//     weightController.clear();
//     fobController.clear();
//
//     colorController.clear();
//     ftUpperController.clear();
//     linningController.clear();
//     soleController.clear();
//
//     _weightUnitController.clear();
//     _dimensionUnitController.clear();
//
//     FocusScope.of(context).unfocus();
//
//     context.read<BuyerBucketBloc>().add(BuyerBucketClear());
//   }
//
//   num _numOrZero(String v) {
//     final s = v.trim().replaceAll(',', '.');
//     return num.tryParse(s) ?? 0;
//   }
//
//   num _cbmForApi(String raw) {
//     final s = raw.trim();
//     if (s.isEmpty) return 0;
//
//     final direct = num.tryParse(s.replaceAll(',', '.'));
//     if (direct != null) return direct;
//
//     final cleaned = s.toLowerCase().replaceAll(' ', '');
//     final parts = cleaned.split(RegExp(r'[x×*]'));
//     if (parts.length == 3) {
//       final a = num.tryParse(parts[0].replaceAll(',', '.'));
//       final b = num.tryParse(parts[1].replaceAll(',', '.'));
//       final c = num.tryParse(parts[2].replaceAll(',', '.'));
//       if (a != null && b != null && c != null) {
//         return (a * b * c) / 1000000;
//       }
//     }
//     return 0;
//   }
//
//   Future<ImageSource?> _askImageSource() async {
//     if (!mounted) return null;
//     return showModalBottomSheet<ImageSource>(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
//       ),
//       builder: (ctx) {
//         return SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ListTile(
//                   leading: const Icon(Icons.photo_camera_outlined),
//                   title: const Text("Camera"),
//                   onTap: () => Navigator.pop(ctx, ImageSource.camera),
//                 ),
//                 ListTile(
//                   leading: const Icon(Icons.photo_library_outlined),
//                   title: const Text("Gallery"),
//                   onTap: () => Navigator.pop(ctx, ImageSource.gallery),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Future<Uint8List> _compressToLimit(Uint8List bytes) async {
//     if (bytes.lengthInBytes <= _maxImageBytes) return bytes;
//     return compute(_compressImageToMaxBytesWorker, <String, dynamic>{
//       'bytes': bytes,
//       'maxBytes': _maxImageBytes,
//     });
//   }
//
//   Future<void> _pickPicture() async {
//     try {
//       final source = await _askImageSource();
//       if (source == null) return;
//
//       final picker = ImagePicker();
//       final XFile? file = await picker.pickImage(
//         source: source,
//         imageQuality: 95,
//         maxWidth: 1600,
//       );
//       if (file == null) return;
//
//       final rawBytes = await file.readAsBytes();
//       final compressedBytes = await _compressToLimit(rawBytes);
//
//       setState(() {
//         _pictureBytes = compressedBytes;
//         _pictureName = file.name.isNotEmpty ? file.name : "captured.jpg";
//         _pictureError = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Picture pick failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   Future<void> _openUomPicker() async {
//     if (_isSubmitting) return;
//
//     FocusScope.of(context).unfocus();
//     _uomSearchController.clear();
//
//     await showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
//       ),
//       builder: (ctx) {
//         return SafeArea(
//           top: false,
//           child: StatefulBuilder(
//             builder: (ctx, setSheetState) {
//               final q = _uomSearchController.text.trim().toLowerCase();
//               final filtered = q.isEmpty
//                   ? _uomItems
//                   : _uomItems.where((e) => e.toLowerCase().contains(q)).toList();
//
//               return Padding(
//                 padding: EdgeInsets.only(
//                   left: 16,
//                   right: 16,
//                   top: 14,
//                   bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       height: 4,
//                       width: 44,
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade300,
//                         borderRadius: BorderRadius.circular(99),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: _uomSearchController,
//                       autofocus: true,
//                       decoration: InputDecoration(
//                         hintText: "Search UOM...",
//                         prefixIcon: const Icon(Icons.search),
//                         suffixIcon: q.isEmpty
//                             ? null
//                             : IconButton(
//                           icon: const Icon(Icons.clear),
//                           onPressed: () {
//                             _uomSearchController.clear();
//                             setSheetState(() {});
//                           },
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade300),
//                         ),
//                       ),
//                       onChanged: (_) => setSheetState(() {}),
//                     ),
//                     const SizedBox(height: 12),
//                     Flexible(
//                       child: filtered.isEmpty
//                           ? Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 24),
//                         child: Text(
//                           "No result found",
//                           style: TextStyle(
//                             color: Colors.grey.shade700,
//                           ),
//                         ),
//                       )
//                           : ListView.separated(
//                         shrinkWrap: true,
//                         itemCount: filtered.length,
//                         separatorBuilder: (_, __) => Divider(
//                           height: 1,
//                           color: Colors.grey.shade200,
//                         ),
//                         itemBuilder: (ctx, i) {
//                           final u = filtered[i];
//                           final isSelected = u == _selectedUom;
//
//                           return ListTile(
//                             dense: true,
//                             title: Text(u),
//                             trailing: isSelected
//                                 ? Icon(
//                               Icons.check,
//                               color: appTheme.primary,
//                             )
//                                 : null,
//                             onTap: () {
//                               setState(() {
//                                 _selectedUom = u;
//                                 uomController.text = u;
//                               });
//                               Navigator.pop(ctx);
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
//
//   static const double _dropdownFieldHeight = 40;
//
//
//
//
//   Future<void> _openUnitPicker({
//     required String title,
//     required List<String> items,
//     required TextEditingController searchController,
//     required String? selectedValue,
//     required ValueChanged<String> onSelected,
//   }) async {
//     if (_isSubmitting) return;
//
//     FocusScope.of(context).unfocus();
//     searchController.clear();
//
//     await showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
//       ),
//       builder: (ctx) {
//         return SafeArea(
//           top: false,
//           child: StatefulBuilder(
//             builder: (ctx, setSheetState) {
//               final q = searchController.text.trim().toLowerCase();
//               final filtered = q.isEmpty
//                   ? items
//                   : items.where((e) => e.toLowerCase().contains(q)).toList();
//
//               return Padding(
//                 padding: EdgeInsets.only(
//                   left: 16,
//                   right: 16,
//                   top: 14,
//                   bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       height: 4,
//                       width: 44,
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade300,
//                         borderRadius: BorderRadius.circular(99),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Align(
//                       alignment: Alignment.centerLeft,
//                       child: Text(
//                         title,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: searchController,
//                       autofocus: true,
//                       decoration: InputDecoration(
//                         hintText: "Search...",
//                         prefixIcon: const Icon(Icons.search),
//                         suffixIcon: q.isEmpty
//                             ? null
//                             : IconButton(
//                           icon: const Icon(Icons.clear),
//                           onPressed: () {
//                             searchController.clear();
//                             setSheetState(() {});
//                           },
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade300),
//                         ),
//                       ),
//                       onChanged: (_) => setSheetState(() {}),
//                     ),
//                     const SizedBox(height: 12),
//                     Flexible(
//                       child: filtered.isEmpty
//                           ? Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 24),
//                         child: Text(
//                           "No result found",
//                           style: TextStyle(color: Colors.grey.shade700),
//                         ),
//                       )
//                           : ListView.separated(
//                         shrinkWrap: true,
//                         itemCount: filtered.length,
//                         separatorBuilder: (_, __) => Divider(
//                           height: 1,
//                           color: Colors.grey.shade200,
//                         ),
//                         itemBuilder: (ctx, i) {
//                           final value = filtered[i];
//                           final isSelected = value == selectedValue;
//
//                           return ListTile(
//                             dense: true,
//                             title: Text(value),
//                             trailing: isSelected
//                                 ? Icon(
//                               Icons.check,
//                               color: appTheme.primary,
//                             )
//                                 : null,
//                             onTap: () {
//                               onSelected(value);
//                               Navigator.pop(ctx);
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
//
//   void _searchBuyerBucketItems({
//     required BuyerBucketBloc bloc,
//     void Function(void Function())? dialogSetState,
//     bool force = false,
//   }) {
//     dialogSetState?.call(() {});
//
//     final text = _itemSearchController.text.trim();
//     final normalized = text.toLowerCase();
//     final lastNormalized = bloc.state.lastSearch.trim().toLowerCase();
//
//     if (text.isEmpty) {
//       bloc.add(BuyerBucketClear());
//       return;
//     }
//
//     if (!force && normalized.length < 2) {
//       return;
//     }
//
//     if (!force && normalized == lastNormalized) {
//       return;
//     }
//
//     bloc.add(BuyerBucketFetch(searchText: text));
//   }
//
//   Future<void> _openItemSearchDialog() async {
//     if (_isSubmitting) return;
//
//     final parentContext = context;
//     final buyerBucketBloc = parentContext.read<BuyerBucketBloc>();
//
//     FocusScope.of(parentContext).unfocus();
//     _itemSearchController.clear();
//     buyerBucketBloc.add(BuyerBucketClear());
//
//     final result = await showDialog<ItemOption>(
//       context: parentContext,
//       barrierDismissible: true,
//       builder: (dialogOuterContext) {
//         return BlocProvider.value(
//           value: buyerBucketBloc,
//           child: StatefulBuilder(
//             builder: (dialogContext, dialogSetState) {
//               return AlertDialog(
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
//                 contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//                 title: const Text(
//                   "Search Item",
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 content: SizedBox(
//                   width: 500,
//                   height: 430,
//                   child: BlocBuilder<BuyerBucketBloc, BuyerBucketState>(
//                     builder: (context, state) {
//                       return Column(
//                         children: [
//                           TextFormField(
//                             controller: _itemSearchController,
//                             autofocus: true,
//                             textInputAction: TextInputAction.search,
//                             onChanged: (_) {
//                               _searchBuyerBucketItems(
//                                 bloc: buyerBucketBloc,
//                                 dialogSetState: dialogSetState,
//                                 force: false,
//                               );
//                             },
//                             onFieldSubmitted: (_) {
//                               _searchBuyerBucketItems(
//                                 bloc: buyerBucketBloc,
//                                 dialogSetState: dialogSetState,
//                                 force: true,
//                               );
//                             },
//                             decoration: InputDecoration(
//                               hintText: "Search Item (e.g. pen)",
//                               prefixIcon: const Icon(Icons.search),
//                               suffixIcon: SizedBox(
//                                 width: 96,
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     if (_itemSearchController.text.isNotEmpty)
//                                       IconButton(
//                                         icon: const Icon(Icons.clear),
//                                         onPressed: () {
//                                           _itemSearchController.clear();
//                                           buyerBucketBloc.add(BuyerBucketClear());
//                                           dialogSetState(() {});
//                                         },
//                                       ),
//                                     IconButton(
//                                       icon: const Icon(Icons.search),
//                                       onPressed: () {
//                                         _searchBuyerBucketItems(
//                                           bloc: buyerBucketBloc,
//                                           dialogSetState: dialogSetState,
//                                           force: true,
//                                         );
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide:
//                                 BorderSide(color: Colors.grey.shade400),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(
//                                   color: appTheme.primary,
//                                   width: 1.2,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           Expanded(
//                             child: state.isLoading
//                                 ? const Center(
//                               child: CircularProgressIndicator(),
//                             )
//                                 : state.error != null
//                                 ? Center(
//                               child: Text(
//                                 state.error!,
//                                 style:
//                                 const TextStyle(color: Colors.red),
//                                 textAlign: TextAlign.center,
//                               ),
//                             )
//                                 : Column(
//                               children: [
//                                 Expanded(
//                                   child: state.items.isEmpty
//                                       ? Center(
//                                     child: Text(
//                                       state.lastSearch.isEmpty
//                                           ? "Type something to search"
//                                           : "No item found",
//                                       style: TextStyle(
//                                         color: Colors
//                                             .grey.shade700,
//                                       ),
//                                     ),
//                                   )
//                                       : ListView.separated(
//                                     itemCount: state.items.length,
//                                     separatorBuilder: (_, __) =>
//                                         Divider(
//                                           height: 1,
//                                           color: Colors
//                                               .grey.shade200,
//                                         ),
//                                     itemBuilder:
//                                         (context, index) {
//                                       final item =
//                                       state.items[index];
//                                       return ListTile(
//                                         dense: true,
//                                         title: Text(
//                                           item.description
//                                               .isNotEmpty
//                                               ? item.description
//                                               : item.itemCode,
//                                         ),
//                                         subtitle: item.itemCode
//                                             .trim()
//                                             .isNotEmpty
//                                             ? Text(item.itemCode)
//                                             : null,
//                                         onTap: () {
//                                           Navigator.pop(
//                                             dialogContext,
//                                             ItemOption.item(item),
//                                           );
//                                         },
//                                       );
//                                     },
//                                   ),
//                                 ),
//                                 Divider(
//                                   height: 1,
//                                   color: Colors.grey.shade300,
//                                 ),
//                                 ListTile(
//                                   leading: const Icon(
//                                     Icons.add_circle_outline,
//                                   ),
//                                   title: const Text(
//                                     "Custom / New Item",
//                                   ),
//                                   onTap: () {
//                                     Navigator.pop(
//                                       dialogContext,
//                                       const ItemOption.custom(),
//                                     );
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//
//     if (!mounted || result == null) return;
//
//     setState(() {
//       _selectedItemOption = result;
//
//       if (result.isCustom) {
//         itemNameController.clear();
//       } else {
//         itemNameController.text = result.item?.description ?? '';
//       }
//     });
//
//     buyerBucketBloc.add(BuyerBucketSelect(item: result.item));
//   }
//
//
//
//
//
//   Widget _uomSearchField() {
//     return SizedBox(
//       height: _fieldHeight,
//       child: TextFormField(
//         controller: uomController,
//         readOnly: true,
//         onTap: _openUomPicker,
//         style: const TextStyle(fontSize: 14),
//         decoration: InputDecoration(
//           hintText: "UOM",
//           filled: true,
//           fillColor: Colors.white,
//           isDense: true,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 10,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: Colors.grey.shade400),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: appTheme.primary, width: 1.2),
//           ),
//           suffixIcon: const Icon(Icons.arrow_drop_down),
//         ),
//         validator: (v) =>
//         (v == null || v.trim().isEmpty) ? "UOM required" : null,
//       ),
//     );
//   }
//
//
//
//
//   Widget _currencyDropdownField() {
//     return SizedBox(
//       height: _fieldHeight,
//       child: DropdownButtonFormField<String>(
//         value: _selectedCurrency,
//         isExpanded: true,
//         isDense: true,
//         itemHeight: 48,
//         decoration: InputDecoration(
//           hintText: "Currency",
//           filled: true,
//           fillColor: Colors.white,
//           isDense: true,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 10,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: Colors.grey.shade400),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: appTheme.primary, width: 1.2),
//           ),
//         ),
//         items: _currencyItems
//             .map(
//               (e) => DropdownMenuItem<String>(
//             value: e,
//             child: Text(
//               e,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         )
//             .toList(),
//         onChanged: _isSubmitting
//             ? null
//             : (value) {
//           setState(() {
//             _selectedCurrency = value;
//             currencyController.text = value ?? "";
//           });
//         },
//         validator: (v) =>
//         (v == null || v.trim().isEmpty) ? "Currency required" : null,
//         icon: const Icon(Icons.arrow_drop_down),
//         dropdownColor: Colors.white,
//         menuMaxHeight: 250,
//       ),
//     );
//   }
//
//
//
//   Widget _dimensionUnitField() {
//     return SizedBox(
//       height: _fieldHeight,
//       child: TextFormField(
//         controller: _dimensionUnitController,
//         readOnly: true,
//         style: const TextStyle(fontSize: 14),
//         onTap: () {
//           _openUnitPicker(
//             title: "Select Dimension Unit",
//             items: _dimensionUnitItems,
//             searchController: _dimensionUnitSearchController,
//             selectedValue: _selectedDimensionUnit,
//             onSelected: (value) {
//               setState(() {
//                 _selectedDimensionUnit = value;
//                 _dimensionUnitController.text = value;
//               });
//             },
//           );
//         },
//         decoration: InputDecoration(
//           hintText: "Dim Unit",
//           filled: true,
//           fillColor: Colors.white,
//           isDense: true,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 10,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: Colors.grey.shade400),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: appTheme.primary, width: 1.2),
//           ),
//           suffixIcon: const Icon(Icons.arrow_drop_down),
//         ),
//         validator: (_) => null,
//       ),
//     );
//   }
//
//
//
//
//
//   Widget _weightUnitField() {
//     return SizedBox(
//       height: _fieldHeight,
//       child: TextFormField(
//         controller: _weightUnitController,
//         readOnly: true,
//         style: const TextStyle(fontSize: 14),
//         onTap: () {
//           _openUnitPicker(
//             title: "Select Weight Unit",
//             items: _uomItems,
//             searchController: _weightUnitSearchController,
//             selectedValue: _selectedWeightUnit,
//             onSelected: (value) {
//               setState(() {
//                 _selectedWeightUnit = value;
//                 _weightUnitController.text = value;
//               });
//             },
//           );
//         },
//         decoration: InputDecoration(
//           hintText: "Wt Unit",
//           filled: true,
//           fillColor: Colors.white,
//           isDense: true,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 10,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: Colors.grey.shade400),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(color: appTheme.primary, width: 1.2),
//           ),
//           suffixIcon: const Icon(Icons.arrow_drop_down),
//         ),
//         validator: (v) =>
//         (v == null || v.trim().isEmpty) ? "Weight unit required" : null,
//       ),
//     );
//   }
//
//
//
//
//
//
//   Widget _fixedHeightDropdown<T>({
//     required String hintText,
//     required T? value,
//     required List<T> items,
//     required ValueChanged<T?> onChanged,
//     String? Function(T?)? validator,
//     bool enabled = true,
//   }) {
//     return SizedBox(
//       height: _fieldHeight,
//       child: CustomDropdownSearch<T>(
//         hintText: hintText,
//         value: value,
//         enabled: enabled,
//         items: items,
//         validator: validator == null
//             ? null
//             : (dynamic v) {
//           if (v == null) return validator(null);
//           if (v is T) return validator(v);
//           return "Invalid selection";
//         },
//         onChanged: onChanged,
//       ),
//     );
//   }
//
//   Widget _fixedHeightRefreshButton({
//     required VoidCallback? onPressed,
//     required String tooltip,
//     IconData icon = Icons.refresh,
//   }) {
//     return Tooltip(
//       message: tooltip,
//       child: SizedBox(
//         height: _fieldHeight,
//         width: _fieldHeight,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(12),
//           onTap: onPressed,
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.grey.shade400),
//             ),
//             child: Icon(
//               icon,
//               color: onPressed == null ? Colors.grey : Colors.black87,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _postToDisplayRoom2({
//     required int organizationId,
//     required String displayRoomNo,
//     required String displayRoomName,
//     required String createdBy,
//     required Map<String, dynamic> detail,
//   }) async {
//     final uri = Uri.parse(_postUrl);
//
//     final payload = <String, dynamic>{
//       "organization_id": organizationId,
//       "display_room_no": displayRoomNo,
//       "display_room_name": displayRoomName,
//       "created_by": createdBy,
//       "details": [detail],
//     };
//
//     log("INV-C-15 PAYLOAD => ${jsonEncode(payload)}");
//
//     final resp = await http
//         .post(
//       uri,
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(payload),
//     )
//         .timeout(const Duration(seconds: 90));
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("POST failed: HTTP ${resp.statusCode} => ${resp.body}");
//     }
//   }
//
//   Widget _sectionTitle(String t) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Text(
//         t,
//         style: const TextStyle(fontWeight: FontWeight.w700),
//       ),
//     );
//   }
//
//   Widget _buildItemSection() {
//     final selectedLabel = _selectedItemOption == null
//         ? ""
//         : _selectedItemOption!.isCustom
//         ? "Custom / New Item"
//         : _selectedItemOption!.label;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         InkWell(
//           onTap: _isSubmitting ? null : _openItemSearchDialog,
//           borderRadius: BorderRadius.circular(12),
//           child: Container(
//             height: _fieldHeight,
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.grey.shade400),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.search),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     selectedLabel.isEmpty
//                         ? "Search / Select Item"
//                         : selectedLabel,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: TextStyle(
//                       color: selectedLabel.isEmpty
//                           ? Colors.grey.shade600
//                           : Colors.black87,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//                 const Icon(Icons.arrow_drop_down),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 10),
//         if (_selectedItemOption?.isCustom == true)
//           CommonTextFieldWidget(
//             controller: itemNameController,
//             labelText: "Custom / New Item Name",
//             hintText: "Enter Item Name",
//             inputFormatters: [LengthLimitingTextInputFormatter(120)],
//             validator: (v) {
//               if (_selectedItemOption?.isCustom == true &&
//                   (v == null || v.trim().isEmpty)) {
//                 return "Item Name required";
//               }
//               return null;
//             },
//           ),
//       ],
//     );
//   }
//
//   Future<void> _submit() async {
//     if (_isSubmitting) return;
//
//     final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     if (selectedOrg == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select Organization"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//     final organizationId = selectedOrg.organizationId ?? 0;
//
//     final roomState = context.read<DisplayRoomBloc>().state;
//     final selectedRoom = roomState.selected;
//     if (selectedRoom == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select Display Room"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     final selectedItem = _selectedItemOption?.item;
//
//     final isValid = _formKey.currentState?.validate() ?? false;
//     if (!isValid) return;
//
//     final typedItemName = itemNameController.text.trim();
//     final bool customSelected = _selectedItemOption?.isCustom == true;
//     final selectedItemName = (selectedItem?.description ?? "").trim();
//
//     final bool useManualItem = customSelected ||
//         selectedItem == null ||
//         (typedItemName.isNotEmpty && typedItemName != selectedItemName);
//
//     final String itemName = useManualItem
//         ? typedItemName
//         : (selectedItemName.isNotEmpty ? selectedItemName : typedItemName);
//
//     if (itemName.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select item or enter custom item"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (_pictureBytes == null) {
//       setState(() => _pictureError = true);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select a picture"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       final createdBy = '${loggedUser.userId}';
//       final roomNo = selectedRoom.roomNo;
//       final roomName = selectedRoom.roomName;
//
//       final invItemId = useManualItem ? 0 : (selectedItem?.inventoryItemId ?? 0);
//       final locatorId = 0;
//       final subInv = "MAIN";
//       final qty = 1;
//
//       // final itemCode = useManualItem
//       //     ? _generateUniqueItemCode()//"CUSTOM"
//       //     : ((selectedItem?.itemCode ?? "").trim().isEmpty
//       //     ? _generateUniqueItemCode()//"CUSTOM"
//       //     : selectedItem!.itemCode.trim());
//
//       final itemCode = useManualItem
//           ? _generateUniqueItemCode()
//           : ((selectedItem?.itemCode ?? "").trim().isEmpty
//           ? _generateUniqueItemCode()
//           : selectedItem!.itemCode.trim());
//
//       final unitPrice = _numOrZero(perUnitPriceController.text);
//       final currency = currencyController.text.trim();
//       final uom = uomController.text.trim();
//       final materialSpecification = materialSpecificationController.text.trim();
//       final fob = _numOrZero(fobController.text);
//       final weight = _numOrZero(weightController.text);
//       final cbmValue = _cbmForApi(cvmController.text);
//
//       final color = colorController.text.trim();
//       final ftUpper = ftUpperController.text.trim();
//       final linning = linningController.text.trim();
//       final sole = soleController.text.trim();
//
//       final pictureDataUri =
//           "data:image/jpeg;base64,${base64Encode(_pictureBytes!)}";
//
//       final detail = <String, dynamic>{
//         "inventory_item_id": invItemId,
//         "sub_inventory_code": subInv,
//         "locator_id": locatorId,
//         "material_specification":
//         materialSpecification.isEmpty ? null : materialSpecification,
//         "uom": uom,
//         "quantity": qty,
//         "currency": currency,
//         "item_code": itemCode,
//         "unit_price": unitPrice,
//         "cbm": cbmValue,
//         "description": itemName,
//         "color": color,
//         "ft_upper": ftUpper,
//         "linning": linning,
//         "sole": sole,
//         "fob": fob,
//         "weight": weight,
//         "picture_base64": pictureDataUri,
//       };
//
//       final priceWithCurrency = [
//         perUnitPriceController.text.trim(),
//         currencyController.text.trim(),
//       ].where((e) => e.isNotEmpty).join(' ');
//
//       final labelData = InvC15LabelData(
//         itemCode: itemCode,
//         itemName: itemName,
//         perUnitPrice: priceWithCurrency,//perUnitPriceController.text.trim(),
//         uom: uom,
//         weight:
//         "${weightController.text.trim()} ${_selectedWeightUnit ?? ''}".trim(),
//         cvm:
//         "${cvmController.text.trim()} ${_selectedDimensionUnit ?? ''}".trim(),
//         fob: fobController.text.trim(),
//         color: colorController.text.trim(),
//         ftUpper: ftUpperController.text.trim(),
//         linning: linningController.text.trim(),
//         sole: soleController.text.trim(),
//         pictureBytes: _pictureBytes,
//       );
//
//       log(
//         "INV-C-15 => ORG=$organizationId, ROOM=$roomNo, ITEM=$itemCode, CREATED_BY=$createdBy",
//       );
//       log("INV-C-15 DETAIL => ${jsonEncode(detail)}");
//
//       await _postToDisplayRoom2(
//         organizationId: organizationId,
//         displayRoomNo: roomNo,
//         displayRoomName: roomName,
//         createdBy: createdBy,
//         detail: detail,
//       );
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text("Data saved successfully ✅"),
//           backgroundColor: appTheme.primary,
//         ),
//       );
//
//       _resetAfterSubmit();
//       await InvC15PdfService.previewAndPrint(labelData);
//     } catch (e, st) {
//       log("INV-C-15 SUBMIT ERROR => $e", stackTrace: st);
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Submit Failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) setState(() => _isSubmitting = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               children: [
//                 _sectionTitle("Header Information"),
//                 const SizedBox(height: 12),
//
//                 BlocBuilder<UserOrgBloc, UserOrgState>(
//                   builder: (context, state) {
//                     final orgList =
//                     (state is UserOrgSuccess) ? state.userOrg : <UserOrg>[];
//
//                     final enabled = (state is UserOrgSuccess) &&
//                         orgList.isNotEmpty &&
//                         !_isSubmitting;
//
//                     return BlocBuilder<VariableStateHandlerCubit<UserOrg>,
//                         UserOrg?>(
//                       builder: (context, selectedOrg) {
//                         return _fixedHeightDropdown<UserOrg>(
//                           hintText: "Select Organization",
//                           value: selectedOrg,
//                           enabled: enabled,
//                           items: orgList,
//                           validator: (value) =>
//                           value == null ? "Please Select Organization" : null,
//                           onChanged: (value) {
//                             if (value != null) {
//                               context
//                                   .read<VariableStateHandlerCubit<UserOrg>>()
//                                   .update(value);
//                             }
//                           },
//                         );
//                       },
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 BlocBuilder<DisplayRoomBloc, DisplayRoomState>(
//                   builder: (context, state) {
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Expanded(
//                               child: _fixedHeightDropdown<DisplayRoom>(
//                                 hintText: "Select Display Room",
//                                 value: state.selected,
//                                 enabled: state.isSuccess &&
//                                     state.rooms.isNotEmpty &&
//                                     !state.isLoading &&
//                                     !_isSubmitting,
//                                 items: state.rooms,
//                                 validator: (value) => value == null
//                                     ? "Please Select Display Room"
//                                     : null,
//                                 onChanged: (value) {
//                                   if (value != null) {
//                                     context
//                                         .read<DisplayRoomBloc>()
//                                         .add(DisplayRoomSelect(value: value));
//                                   }
//                                 },
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             _fixedHeightRefreshButton(
//                               onPressed: _isSubmitting
//                                   ? null
//                                   : () => context
//                                   .read<DisplayRoomBloc>()
//                                   .add(DisplayRoomFetch()),
//                               tooltip: "Reload Rooms",
//                             ),
//                           ],
//                         ),
//                         if (state.isLoading)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 6),
//                             child: Text(
//                               "Loading rooms.",
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey.shade700,
//                               ),
//                             ),
//                           ),
//                         if (state.error != null)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 6),
//                             child: Text(
//                               state.error!,
//                               style: const TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.red,
//                               ),
//                             ),
//                           ),
//                       ],
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 16),
//                 _sectionTitle("Item Detail"),
//                 const SizedBox(height: 12),
//
//                 _buildItemSection(),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         controller: colorController,
//                         labelText: "Color",
//                         hintText: "Enter Color",
//                         inputFormatters: [LengthLimitingTextInputFormatter(80)],
//                         validator: null,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         controller: ftUpperController,
//                         labelText: "FT Upper",
//                         hintText: "Enter FT Upper",
//                         inputFormatters: [LengthLimitingTextInputFormatter(120)],
//                         validator: null,
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         controller: linningController,
//                         labelText: "Linning",
//                         hintText: "Enter Linning",
//                         inputFormatters: [LengthLimitingTextInputFormatter(120)],
//                         validator: null,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         controller: soleController,
//                         labelText: "Sole",
//                         hintText: "Enter Sole",
//                         inputFormatters: [LengthLimitingTextInputFormatter(120)],
//                         validator: null,
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       flex: 3,
//                       child: CommonTextFieldWidget(
//                         controller: perUnitPriceController,
//                         labelText: "Unit Price",
//                         hintText: "e.g. 12.50",
//                         keyboardType:
//                         const TextInputType.numberWithOptions(decimal: true),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(
//                             RegExp(r'^\d*\.?\d{0,4}'),
//                           ),
//                           LengthLimitingTextInputFormatter(12),
//                         ],
//                         validator: (v) {
//                           if (v == null || v.trim().isEmpty) {
//                             return "Unit price required";
//                           }
//                           final d =
//                           double.tryParse(v.trim().replaceAll(',', '.'));
//                           if (d == null || d <= 0) {
//                             return "Enter valid unit price";
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       flex: 2,
//                       child: _currencyDropdownField(),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       flex: 2,
//                       child: _uomSearchField(),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       flex: 3,
//                       child: CommonTextFieldWidget(
//                         controller: materialSpecificationController,
//                         labelText: "Material Specification",
//                         hintText: "Enter material specification",
//                         inputFormatters: [
//                           LengthLimitingTextInputFormatter(200),
//                         ],
//                         validator: (_) => null,
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       flex: 3,
//                       child: CommonTextFieldWidget(
//                         controller: cvmController,
//                         labelText: "CBM / Dimension",
//                         hintText: "e.g. 12x34x15 or 0.34",
//                         inputFormatters: [LengthLimitingTextInputFormatter(30)],
//                         validator: (v) {
//                           final value = v?.trim() ?? '';
//
//                           if (value.isEmpty) return null;
//
//                           final cbm = _cbmForApi(value);
//                           if (cbm == 0 && value != "0") {
//                             final cleaned =
//                             value.toLowerCase().replaceAll(' ', '');
//                             final parts = cleaned.split(RegExp(r'[x×*]'));
//                             final direct =
//                             num.tryParse(cleaned.replaceAll(',', '.'));
//
//                             if (direct == null && parts.length != 3) {
//                               return "Enter number or format 12x34x15";
//                             }
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       flex: 2,
//                       child: _dimensionUnitField(),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       flex: 3,
//                       child: CommonTextFieldWidget(
//                         controller: weightController,
//                         labelText: "Weight",
//                         hintText: "e.g. 1.23",
//                         keyboardType:
//                         const TextInputType.numberWithOptions(decimal: true),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(
//                             RegExp(r'^\d*\.?\d{0,4}'),
//                           ),
//                           LengthLimitingTextInputFormatter(12),
//                         ],
//                         validator: (v) {
//                           if (v == null || v.trim().isEmpty) {
//                             return "Weight required";
//                           }
//                           final d =
//                           double.tryParse(v.trim().replaceAll(',', '.'));
//                           if (d == null || d <= 0) {
//                             return "Enter valid weight";
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       flex: 2,
//                       child: _weightUnitField(),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         controller: fobController,
//                         labelText: "FOB (Optional)",
//                         hintText: "e.g. 10",
//                         keyboardType:
//                         const TextInputType.numberWithOptions(decimal: true),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(
//                             RegExp(r'^\d*\.?\d{0,4}'),
//                           ),
//                           LengthLimitingTextInputFormatter(12),
//                         ],
//                         validator: (v) {
//                           final value = v?.trim() ?? "";
//                           if (value.isEmpty) return null;
//
//                           final d = double.tryParse(value.replaceAll(',', '.'));
//                           if (d == null || d <= 0) {
//                             return "Enter valid FOB";
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           InkWell(
//                             onTap: _isSubmitting ? null : _pickPicture,
//                             borderRadius: BorderRadius.circular(12),
//                             child: Container(
//                               height: _fieldHeight,
//                               padding:
//                               const EdgeInsets.symmetric(horizontal: 12),
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(
//                                   color: _pictureError
//                                       ? Colors.red
//                                       : Colors.grey.shade400,
//                                 ),
//                                 color: Colors.white,
//                               ),
//                               child: Row(
//                                 children: [
//                                   const Icon(Icons.image_outlined),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Text(
//                                       _pictureName ??
//                                           "Select picture (Camera/Gallery)",
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: TextStyle(
//                                         color: Colors.grey.shade700,
//                                       ),
//                                     ),
//                                   ),
//                                   const Icon(Icons.upload_file),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           if (_pictureBytes != null) ...[
//                             const SizedBox(height: 8),
//                             ClipRRect(
//                               borderRadius: BorderRadius.circular(12),
//                               child: Container(
//                                 height: 90,
//                                 width: double.infinity,
//                                 color: Colors.grey.shade100,
//                                 child: Image.memory(
//                                   _pictureBytes!,
//                                   fit: BoxFit.cover,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 16),
//
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: appTheme.primary,
//                       foregroundColor: Colors.white,
//                       disabledForegroundColor: Colors.white70,
//                       textStyle: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onPressed: _isSubmitting ? null : _submit,
//                     child: _isSubmitting
//                         ? const SizedBox(
//                       height: 18,
//                       width: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         valueColor:
//                         AlwaysStoppedAnimation<Color>(Colors.white),
//                       ),
//                     )
//                         : const Text(
//                       "Save",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }



















import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

// ✅ project imports
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/dispaly_room_service.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/inv_c15_pdf_service.dart';

import 'blocks/buyer_bucket_bloc.dart';
import 'blocks/display_room_bloc.dart';
import 'models/buyer_bucket_item.dart';
import 'models/display_room.dart';
import 'models/inv_c15_label_data.dart';
import 'models/item_option.dart';

Uint8List _compressImageToMaxBytesWorker(Map<String, dynamic> args) {
  final Uint8List bytes = args['bytes'] as Uint8List;
  final int maxBytes = args['maxBytes'] as int;

  if (bytes.lengthInBytes <= maxBytes) return bytes;

  final decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;

  img.Image working = img.bakeOrientation(decoded);

  int quality = 90;
  Uint8List best = bytes;
  int guard = 0;

  Uint8List encodeNow() =>
      Uint8List.fromList(img.encodeJpg(working, quality: quality));

  while (guard < 50) {
    guard++;
    final out = encodeNow();

    if (out.lengthInBytes < best.lengthInBytes) best = out;
    if (out.lengthInBytes <= maxBytes) return out;

    if (quality > 20) {
      quality -= 10;
      continue;
    }

    final newW = (working.width * 0.85).round();
    final newH = (working.height * 0.85).round();
    if (newW < 200 || newH < 200) break;

    working = img.copyResize(
      working,
      width: newW,
      height: newH,
      interpolation: img.Interpolation.linear,
    );
    quality = 90;
  }

  return best;
}

class InvC15Screen extends StatelessWidget {
  const InvC15Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-15-SCREEN";
  static const String routePath = "/INV-C-15-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GrnRcvBloc(getService())),
        BlocProvider(create: (context) => RackQrCubit()),
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(
          create: (context) =>
          DisplayRoomBloc(DisplayRoomService())..add(DisplayRoomFetch()),
        ),
        BlocProvider(
          create: (context) => BuyerBucketBloc(BuyerBucketService()),
        ),
      ],
      child: InvC15ScreenBody(fromName: fromName),
    );
  }
}

class InvC15ScreenBody extends StatefulWidget {
  const InvC15ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<InvC15ScreenBody> createState() => _InvC15ScreenBodyState();
}

class _InvC15ScreenBodyState extends State<InvC15ScreenBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController itemNameController = TextEditingController();

  final TextEditingController perUnitPriceController = TextEditingController();
  final TextEditingController currencyController = TextEditingController();
  final TextEditingController uomController = TextEditingController();
  final TextEditingController materialSpecificationController =
  TextEditingController();
  final TextEditingController cvmController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController fobController = TextEditingController();

  final TextEditingController colorController = TextEditingController();
  final TextEditingController ftUpperController = TextEditingController();
  final TextEditingController linningController = TextEditingController();
  final TextEditingController soleController = TextEditingController();

  final TextEditingController _uomSearchController = TextEditingController();
  final TextEditingController _itemSearchController = TextEditingController();

  final TextEditingController _weightUnitController = TextEditingController();
  final TextEditingController _dimensionUnitController =
  TextEditingController();

  final TextEditingController _weightUnitSearchController =
  TextEditingController();
  final TextEditingController _dimensionUnitSearchController =
  TextEditingController();

  bool _isSubmitting = false;

  Uint8List? _pictureBytes;
  String? _pictureName;
  bool _pictureError = false;

  ItemOption? _selectedItemOption;

  late UserInfoModel loggedUser;

  static const String _postUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Display_Room2";

  static const int _maxImageBytes = 250 * 1024;
  static const double _fieldHeight = 40;

  String _generateUniqueItemCode() {
    final now = DateTime.now();
    return '0${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}'
        '${now.millisecond.toString().padLeft(3, '0')}';
  }

  static const List<String> _uomItems = [
    "Bag",
    "Barrel",
    "Bi-Weekly",
    "Book",
    "Bottle",
    "Box",
    "Bundle",
    "Can",
    "Carton",
    "Coil",
    "Column Inch",
    "Combo",
    "Cone",
    "Crate",
    "Cubic Feet",
    "Cubic Meter",
    "Cylinder",
    "Daily",
    "Day",
    "Dista",
    "Dose",
    "Dozen",
    "Drum",
    "Each",
    "Feet",
    "Gallon",
    "Gram",
    "Gross",
    "Half Yearly",
    "Hours",
    "Inches",
    "Jar",
    "Kilogram",
    "Kilometer",
    "Litre",
    "Lot",
    "Meter",
    "Metric Ton",
    "Mililitre",
    "Minute",
    "Mnd",
    "Monthly",
    "Numbers",
    "Ounze",
    "Packet",
    "Pair",
    "Pieces",
    "Pot",
    "Pouch",
    "Pound",
    "Quarterly",
    "Reel",
    "Rim",
    "Roll",
    "Running Feet",
    "Set",
    "Sheet",
    "Shift",
    "Square Feet",
    "Square Inch",
    "Square Meter",
    "Tin",
    "Tray",
    "Trolley",
    "Units",
    "Weekly",
    "Wrapper",
    "Yard",
    "Yearly",
  ];

  static const List<String> _dimensionUnitItems = [
    "CM",
    "MM",
    "M",
    "INCH",
    "FT",
  ];

  static const List<String> _currencyItems = [
    "BDT",
    "USD",
  ];

  String? _selectedUom;
  String? _selectedWeightUnit;
  String? _selectedDimensionUnit;
  String? _selectedCurrency;

  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    _selectedCurrency = "BDT";
    currencyController.text = "BDT";
    super.initState();
  }

  @override
  void dispose() {
    itemNameController.dispose();
    perUnitPriceController.dispose();
    currencyController.dispose();
    uomController.dispose();
    materialSpecificationController.dispose();
    cvmController.dispose();
    weightController.dispose();
    fobController.dispose();

    colorController.dispose();
    ftUpperController.dispose();
    linningController.dispose();
    soleController.dispose();

    _uomSearchController.dispose();
    _itemSearchController.dispose();
    _weightUnitController.dispose();
    _dimensionUnitController.dispose();
    _weightUnitSearchController.dispose();
    _dimensionUnitSearchController.dispose();
    super.dispose();
  }

  void _resetAfterSubmit() {
    setState(() {
      _pictureBytes = null;
      _pictureName = null;
      _pictureError = false;
      _selectedUom = null;
      _selectedItemOption = null;
      _selectedWeightUnit = null;
      _selectedDimensionUnit = null;
      _selectedCurrency = "BDT";
      _uomSearchController.clear();
      _itemSearchController.clear();
      _weightUnitSearchController.clear();
      _dimensionUnitSearchController.clear();
    });

    itemNameController.clear();
    perUnitPriceController.clear();
    currencyController.text = "BDT";
    uomController.clear();
    materialSpecificationController.clear();
    cvmController.clear();
    weightController.clear();
    fobController.clear();

    colorController.clear();
    ftUpperController.clear();
    linningController.clear();
    soleController.clear();

    _weightUnitController.clear();
    _dimensionUnitController.clear();

    FocusScope.of(context).unfocus();

    context.read<BuyerBucketBloc>().add(BuyerBucketClear());
  }

  num _numOrZero(String v) {
    final s = v.trim().replaceAll(',', '.');
    return num.tryParse(s) ?? 0;
  }

  num _cbmForApi(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return 0;

    final direct = num.tryParse(s.replaceAll(',', '.'));
    if (direct != null) return direct;

    final cleaned = s.toLowerCase().replaceAll(' ', '');
    final parts = cleaned.split(RegExp(r'[x×*]'));
    if (parts.length == 3) {
      final a = num.tryParse(parts[0].replaceAll(',', '.'));
      final b = num.tryParse(parts[1].replaceAll(',', '.'));
      final c = num.tryParse(parts[2].replaceAll(',', '.'));
      if (a != null && b != null && c != null) {
        return (a * b * c) / 1000000;
      }
    }
    return 0;
  }

  Future<ImageSource?> _askImageSource() async {
    if (!mounted) return null;
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text("Camera"),
                  onTap: () => Navigator.pop(ctx, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text("Gallery"),
                  onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Uint8List> _compressToLimit(Uint8List bytes) async {
    if (bytes.lengthInBytes <= _maxImageBytes) return bytes;
    return compute(_compressImageToMaxBytesWorker, <String, dynamic>{
      'bytes': bytes,
      'maxBytes': _maxImageBytes,
    });
  }

  Future<void> _pickPicture() async {
    try {
      final source = await _askImageSource();
      if (source == null) return;

      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        imageQuality: 95,
        maxWidth: 1600,
      );
      if (file == null) return;

      final rawBytes = await file.readAsBytes();
      final compressedBytes = await _compressToLimit(rawBytes);

      setState(() {
        _pictureBytes = compressedBytes;
        _pictureName = file.name.isNotEmpty ? file.name : "captured.jpg";
        _pictureError = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Picture pick failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _openUomPicker() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    _uomSearchController.clear();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (ctx, setSheetState) {
              final q = _uomSearchController.text.trim().toLowerCase();
              final filtered = q.isEmpty
                  ? _uomItems
                  : _uomItems.where((e) => e.toLowerCase().contains(q)).toList();

              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 14,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 4,
                      width: 44,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _uomSearchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: "Search UOM...",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: q.isEmpty
                            ? null
                            : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _uomSearchController.clear();
                            setSheetState(() {});
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      onChanged: (_) => setSheetState(() {}),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: filtered.isEmpty
                          ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          "No result found",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: Colors.grey.shade200,
                        ),
                        itemBuilder: (ctx, i) {
                          final u = filtered[i];
                          final isSelected = u == _selectedUom;

                          return ListTile(
                            dense: true,
                            title: Text(u),
                            trailing: isSelected
                                ? Icon(
                              Icons.check,
                              color: appTheme.primary,
                            )
                                : null,
                            onTap: () {
                              setState(() {
                                _selectedUom = u;
                                uomController.text = u;
                              });
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openUnitPicker({
    required String title,
    required List<String> items,
    required TextEditingController searchController,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
  }) async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    searchController.clear();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (ctx, setSheetState) {
              final q = searchController.text.trim().toLowerCase();
              final filtered = q.isEmpty
                  ? items
                  : items.where((e) => e.toLowerCase().contains(q)).toList();

              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 14,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 4,
                      width: 44,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: "Search...",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: q.isEmpty
                            ? null
                            : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchController.clear();
                            setSheetState(() {});
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      onChanged: (_) => setSheetState(() {}),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: filtered.isEmpty
                          ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          "No result found",
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: Colors.grey.shade200,
                        ),
                        itemBuilder: (ctx, i) {
                          final value = filtered[i];
                          final isSelected = value == selectedValue;

                          return ListTile(
                            dense: true,
                            title: Text(value),
                            trailing: isSelected
                                ? Icon(
                              Icons.check,
                              color: appTheme.primary,
                            )
                                : null,
                            onTap: () {
                              onSelected(value);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _searchBuyerBucketItems({
    required BuyerBucketBloc bloc,
    void Function(void Function())? dialogSetState,
    bool force = false,
  }) {
    dialogSetState?.call(() {});

    final text = _itemSearchController.text.trim();
    final normalized = text.toLowerCase();
    final lastNormalized = bloc.state.lastSearch.trim().toLowerCase();

    if (text.isEmpty) {
      bloc.add(BuyerBucketClear());
      return;
    }

    if (!force && normalized.length < 2) {
      return;
    }

    if (!force && normalized == lastNormalized) {
      return;
    }

    bloc.add(BuyerBucketFetch(searchText: text));
  }

  Future<void> _openItemSearchDialog() async {
    if (_isSubmitting) return;

    final parentContext = context;
    final buyerBucketBloc = parentContext.read<BuyerBucketBloc>();

    FocusScope.of(parentContext).unfocus();
    _itemSearchController.clear();
    buyerBucketBloc.add(BuyerBucketClear());

    final result = await showDialog<ItemOption>(
      context: parentContext,
      barrierDismissible: true,
      builder: (dialogOuterContext) {
        return BlocProvider.value(
          value: buyerBucketBloc,
          child: StatefulBuilder(
            builder: (dialogContext, dialogSetState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                title: const Text(
                  "Search Item",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                content: SizedBox(
                  width: 500,
                  height: 430,
                  child: BlocBuilder<BuyerBucketBloc, BuyerBucketState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          TextFormField(
                            controller: _itemSearchController,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            onChanged: (_) {
                              _searchBuyerBucketItems(
                                bloc: buyerBucketBloc,
                                dialogSetState: dialogSetState,
                                force: false,
                              );
                            },
                            onFieldSubmitted: (_) {
                              _searchBuyerBucketItems(
                                bloc: buyerBucketBloc,
                                dialogSetState: dialogSetState,
                                force: true,
                              );
                            },
                            decoration: InputDecoration(
                              hintText: "Search Item (e.g. pen)",
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: SizedBox(
                                width: 96,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_itemSearchController.text.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _itemSearchController.clear();
                                          buyerBucketBloc.add(BuyerBucketClear());
                                          dialogSetState(() {});
                                        },
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.search),
                                      onPressed: () {
                                        _searchBuyerBucketItems(
                                          bloc: buyerBucketBloc,
                                          dialogSetState: dialogSetState,
                                          force: true,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                BorderSide(color: Colors.grey.shade400),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: appTheme.primary,
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: state.isLoading
                                ? const Center(
                              child: CircularProgressIndicator(),
                            )
                                : state.error != null
                                ? Center(
                              child: Text(
                                state.error!,
                                style:
                                const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            )
                                : Column(
                              children: [
                                Expanded(
                                  child: state.items.isEmpty
                                      ? Center(
                                    child: Text(
                                      state.lastSearch.isEmpty
                                          ? "Type something to search"
                                          : "No item found",
                                      style: TextStyle(
                                        color: Colors
                                            .grey.shade700,
                                      ),
                                    ),
                                  )
                                      : ListView.separated(
                                    itemCount: state.items.length,
                                    separatorBuilder: (_, __) =>
                                        Divider(
                                          height: 1,
                                          color: Colors
                                              .grey.shade200,
                                        ),
                                    itemBuilder:
                                        (context, index) {
                                      final item =
                                      state.items[index];
                                      return ListTile(
                                        dense: true,
                                        title: Text(
                                          item.description
                                              .isNotEmpty
                                              ? item.description
                                              : item.itemCode,
                                        ),
                                        subtitle: item.itemCode
                                            .trim()
                                            .isNotEmpty
                                            ? Text(item.itemCode)
                                            : null,
                                        onTap: () {
                                          Navigator.pop(
                                            dialogContext,
                                            ItemOption.item(item),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: Colors.grey.shade300,
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.add_circle_outline,
                                  ),
                                  title: const Text(
                                    "Custom / New Item",
                                  ),
                                  onTap: () {
                                    Navigator.pop(
                                      dialogContext,
                                      const ItemOption.custom(),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      _selectedItemOption = result;

      if (result.isCustom) {
        itemNameController.clear();
      } else {
        itemNameController.text = result.item?.description ?? '';
      }
    });

    buyerBucketBloc.add(BuyerBucketSelect(item: result.item));
  }





  InputDecoration _commonFieldDecoration({
    String? labelText,
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: appTheme.primary, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.2),
      ),
      errorMaxLines: 2,
      errorStyle: const TextStyle(
        fontSize: 10,
        height: 1.15,
      ),
      suffixIcon: suffixIcon,
    );
  }

  Widget _appTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(fontSize: 14),
      decoration: _commonFieldDecoration(
        labelText: labelText,
        hintText: hintText,
      ),
    );
  }

  Widget _uomSearchField() {
    return TextFormField(
      controller: uomController,
      readOnly: true,
      onTap: _openUomPicker,
      style: const TextStyle(fontSize: 14),
      decoration: _commonFieldDecoration(
        labelText: "UOM",
        hintText: "UOM",
        suffixIcon: const Icon(Icons.arrow_drop_down),
      ),
      validator: (v) =>
      (v == null || v.trim().isEmpty) ? "UOM required" : null,
    );
  }

  Widget _currencyDropdownField() {
    return DropdownButtonFormField<String>(
      value: _selectedCurrency,
      isExpanded: true,
      isDense: true,
      itemHeight: 48,
      decoration: _commonFieldDecoration(
        labelText: "Currency",
        hintText: "Currency",
      ),
      items: _currencyItems
          .map(
            (e) => DropdownMenuItem<String>(
          value: e,
          child: Text(
            e,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      )
          .toList(),
      onChanged: _isSubmitting
          ? null
          : (value) {
        setState(() {
          _selectedCurrency = value;
          currencyController.text = value ?? "";
        });
      },
      validator: (v) =>
      (v == null || v.trim().isEmpty) ? "Currency required" : null,
      icon: const Icon(Icons.arrow_drop_down),
      dropdownColor: Colors.white,
      menuMaxHeight: 250,
    );
  }

  Widget _dimensionUnitField() {
    return TextFormField(
      controller: _dimensionUnitController,
      readOnly: true,
      style: const TextStyle(fontSize: 14),
      onTap: () {
        _openUnitPicker(
          title: "Select Dimension Unit",
          items: _dimensionUnitItems,
          searchController: _dimensionUnitSearchController,
          selectedValue: _selectedDimensionUnit,
          onSelected: (value) {
            setState(() {
              _selectedDimensionUnit = value;
              _dimensionUnitController.text = value;
            });
          },
        );
      },
      decoration: _commonFieldDecoration(
        labelText: "Dim Unit",
        hintText: "Dim Unit",
        suffixIcon: const Icon(Icons.arrow_drop_down),
      ),
      validator: (_) => null,
    );
  }

  Widget _weightUnitField() {
    return TextFormField(
      controller: _weightUnitController,
      readOnly: true,
      style: const TextStyle(fontSize: 14),
      onTap: () {
        _openUnitPicker(
          title: "Select Weight Unit",
          items: _uomItems,
          searchController: _weightUnitSearchController,
          selectedValue: _selectedWeightUnit,
          onSelected: (value) {
            setState(() {
              _selectedWeightUnit = value;
              _weightUnitController.text = value;
            });
          },
        );
      },
      decoration: _commonFieldDecoration(
        labelText: "Wt Unit",
        hintText: "Wt Unit",
        suffixIcon: const Icon(Icons.arrow_drop_down),
      ),
      validator: (v) =>
      (v == null || v.trim().isEmpty) ? "Weight unit required" : null,
    );
  }

  Widget _fixedHeightDropdown<T>({
    required String hintText,
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String? Function(T?)? validator,
    bool enabled = true,
  }) {
    return CustomDropdownSearch<T>(
      hintText: hintText,
      value: value,
      enabled: enabled,
      items: items,
      validator: validator == null
          ? null
          : (dynamic v) {
        if (v == null) return validator(null);
        if (v is T) return validator(v);
        return "Invalid selection";
      },
      onChanged: onChanged,
    );
  }

  Widget _fixedHeightRefreshButton({
    required VoidCallback? onPressed,
    required String tooltip,
    IconData icon = Icons.refresh,
  }) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        height: _fieldHeight,
        width: _fieldHeight,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: Icon(
              icon,
              color: onPressed == null ? Colors.grey : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _postToDisplayRoom2({
    required int organizationId,
    required String displayRoomNo,
    required String displayRoomName,
    required String createdBy,
    required Map<String, dynamic> detail,
  }) async {
    final uri = Uri.parse(_postUrl);

    final payload = <String, dynamic>{
      "organization_id": organizationId,
      "display_room_no": displayRoomNo,
      "display_room_name": displayRoomName,
      "created_by": createdBy,
      "details": [detail],
    };

    log("INV-C-15 PAYLOAD => ${jsonEncode(payload)}");

    final resp = await http
        .post(
      uri,
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(payload),
    )
        .timeout(const Duration(seconds: 90));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("POST failed: HTTP ${resp.statusCode} => ${resp.body}");
    }
  }

  Widget _sectionTitle(String t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        t,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildItemSection() {
    final selectedLabel = _selectedItemOption == null
        ? ""
        : _selectedItemOption!.isCustom
        ? "Custom / New Item"
        : _selectedItemOption!.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _isSubmitting ? null : _openItemSearchDialog,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: _fieldHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: Row(
              children: [
                const Icon(Icons.search),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedLabel.isEmpty
                        ? "Search / Select Item"
                        : selectedLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selectedLabel.isEmpty
                          ? Colors.grey.shade600
                          : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_selectedItemOption?.isCustom == true)
          _appTextField(
            controller: itemNameController,
            labelText: "Custom / New Item Name",
            hintText: "Enter Item Name",
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            validator: (v) {
              if (_selectedItemOption?.isCustom == true &&
                  (v == null || v.trim().isEmpty)) {
                return "Item Name required";
              }
              return null;
            },
          ),
      ],
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (selectedOrg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Organization"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final organizationId = selectedOrg.organizationId ?? 0;

    final roomState = context.read<DisplayRoomBloc>().state;
    final selectedRoom = roomState.selected;
    if (selectedRoom == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Display Room"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final selectedItem = _selectedItemOption?.item;

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final typedItemName = itemNameController.text.trim();
    final bool customSelected = _selectedItemOption?.isCustom == true;
    final selectedItemName = (selectedItem?.description ?? "").trim();

    final bool useManualItem = customSelected ||
        selectedItem == null ||
        (typedItemName.isNotEmpty && typedItemName != selectedItemName);

    final String itemName = useManualItem
        ? typedItemName
        : (selectedItemName.isNotEmpty ? selectedItemName : typedItemName);

    if (itemName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select item or enter custom item"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_pictureBytes == null) {
      setState(() => _pictureError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a picture"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final createdBy = '${loggedUser.userId}';
      final roomNo = selectedRoom.roomNo;
      final roomName = selectedRoom.roomName;

      final invItemId = useManualItem ? 0 : (selectedItem?.inventoryItemId ?? 0);
      final locatorId = 0;
      final subInv = "MAIN";
      final qty = 1;

      // final itemCode = useManualItem
      //     ? _generateUniqueItemCode()//"CUSTOM"
      //     : ((selectedItem?.itemCode ?? "").trim().isEmpty
      //     ? _generateUniqueItemCode()//"CUSTOM"
      //     : selectedItem!.itemCode.trim());

      final itemCode = useManualItem
          ? _generateUniqueItemCode()
          : ((selectedItem?.itemCode ?? "").trim().isEmpty
          ? _generateUniqueItemCode()
          : selectedItem!.itemCode.trim());

      final unitPrice = _numOrZero(perUnitPriceController.text);
      final currency = currencyController.text.trim();
      final uom = uomController.text.trim();
      final materialSpecification = materialSpecificationController.text.trim();
      final fob = _numOrZero(fobController.text);
      final weight = _numOrZero(weightController.text);
      final cbmValue = _cbmForApi(cvmController.text);

      final color = colorController.text.trim();
      final ftUpper = ftUpperController.text.trim();
      final linning = linningController.text.trim();
      final sole = soleController.text.trim();

      final pictureDataUri =
          "data:image/jpeg;base64,${base64Encode(_pictureBytes!)}";

      final detail = <String, dynamic>{
        "inventory_item_id": invItemId,
        "sub_inventory_code": subInv,
        "locator_id": locatorId,
        "material_specification":
        materialSpecification.isEmpty ? null : materialSpecification,
        "uom": uom,
        "quantity": qty,
        "currency": currency,
        "item_code": itemCode,
        "unit_price": unitPrice,
        "cbm": cbmValue,
        "description": itemName,
        "color": color,
        "ft_upper": ftUpper,
        "linning": linning,
        "sole": sole,
        "fob": fob,
        "weight": weight,
        "picture_base64": pictureDataUri,
      };

      final priceWithCurrency = [
        perUnitPriceController.text.trim(),
        currencyController.text.trim(),
      ].where((e) => e.isNotEmpty).join(' ');

      final labelData = InvC15LabelData(
        itemCode: itemCode,
        itemName: itemName,
        perUnitPrice: priceWithCurrency,//perUnitPriceController.text.trim(),
        uom: uom,
        weight:
        "${weightController.text.trim()} ${_selectedWeightUnit ?? ''}".trim(),
        cvm:
        "${cvmController.text.trim()} ${_selectedDimensionUnit ?? ''}".trim(),
        fob: fobController.text.trim(),
        color: colorController.text.trim(),
        ftUpper: ftUpperController.text.trim(),
        linning: linningController.text.trim(),
        sole: soleController.text.trim(),
        pictureBytes: _pictureBytes,
      );

      log(
        "INV-C-15 => ORG=$organizationId, ROOM=$roomNo, ITEM=$itemCode, CREATED_BY=$createdBy",
      );
      log("INV-C-15 DETAIL => ${jsonEncode(detail)}");

      await _postToDisplayRoom2(
        organizationId: organizationId,
        displayRoomNo: roomNo,
        displayRoomName: roomName,
        createdBy: createdBy,
        detail: detail,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Data saved successfully ✅"),
          backgroundColor: appTheme.primary,
        ),
      );

      _resetAfterSubmit();
      await InvC15PdfService.previewAndPrint(labelData);
    } catch (e, st) {
      log("INV-C-15 SUBMIT ERROR => $e", stackTrace: st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Submit Failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _sectionTitle("Header Information"),
                const SizedBox(height: 12),

                BlocBuilder<UserOrgBloc, UserOrgState>(
                  builder: (context, state) {
                    final orgList =
                    (state is UserOrgSuccess) ? state.userOrg : <UserOrg>[];

                    final enabled = (state is UserOrgSuccess) &&
                        orgList.isNotEmpty &&
                        !_isSubmitting;

                    return BlocBuilder<VariableStateHandlerCubit<UserOrg>,
                        UserOrg?>(
                      builder: (context, selectedOrg) {
                        return _fixedHeightDropdown<UserOrg>(
                          hintText: "Select Organization",
                          value: selectedOrg,
                          enabled: enabled,
                          items: orgList,
                          validator: (value) =>
                          value == null ? "Please Select Organization" : null,
                          onChanged: (value) {
                            if (value != null) {
                              context
                                  .read<VariableStateHandlerCubit<UserOrg>>()
                                  .update(value);
                            }
                          },
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 12),

                BlocBuilder<DisplayRoomBloc, DisplayRoomState>(
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _fixedHeightDropdown<DisplayRoom>(
                                hintText: "Select Display Room",
                                value: state.selected,
                                enabled: state.isSuccess &&
                                    state.rooms.isNotEmpty &&
                                    !state.isLoading &&
                                    !_isSubmitting,
                                items: state.rooms,
                                validator: (value) => value == null
                                    ? "Please Select Display Room"
                                    : null,
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<DisplayRoomBloc>()
                                        .add(DisplayRoomSelect(value: value));
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            _fixedHeightRefreshButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () => context
                                  .read<DisplayRoomBloc>()
                                  .add(DisplayRoomFetch()),
                              tooltip: "Reload Rooms",
                            ),
                          ],
                        ),
                        if (state.isLoading)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              "Loading rooms.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        if (state.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              state.error!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),
                _sectionTitle("Item Detail"),
                const SizedBox(height: 12),

                _buildItemSection(),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _appTextField(
                        controller: colorController,
                        labelText: "Color",
                        hintText: "Enter Color",
                        inputFormatters: [LengthLimitingTextInputFormatter(80)],
                        validator: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _appTextField(
                        controller: ftUpperController,
                        labelText: "FT Upper",
                        hintText: "Enter FT Upper",
                        inputFormatters: [LengthLimitingTextInputFormatter(120)],
                        validator: null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _appTextField(
                        controller: linningController,
                        labelText: "Linning",
                        hintText: "Enter Linning",
                        inputFormatters: [LengthLimitingTextInputFormatter(120)],
                        validator: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _appTextField(
                        controller: soleController,
                        labelText: "Sole",
                        hintText: "Enter Sole",
                        inputFormatters: [LengthLimitingTextInputFormatter(120)],
                        validator: null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _appTextField(
                        controller: perUnitPriceController,
                        labelText: "Unit Price",
                        hintText: "e.g. 12.50",
                        keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,4}'),
                          ),
                          LengthLimitingTextInputFormatter(12),
                        ],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return "Unit price required";
                          }
                          final d =
                          double.tryParse(v.trim().replaceAll(',', '.'));
                          if (d == null || d <= 0) {
                            return "Enter valid unit price";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _currencyDropdownField(),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _uomSearchField(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: _appTextField(
                        controller: materialSpecificationController,
                        labelText: "Material Specification",
                        hintText: "Enter material specification",
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(200),
                        ],
                        validator: (_) => null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _appTextField(
                        controller: cvmController,
                        labelText: "CBM / Dimension",
                        hintText: "e.g. 12x34x15 or 0.34",
                        inputFormatters: [LengthLimitingTextInputFormatter(30)],
                        validator: (v) {
                          final value = v?.trim() ?? '';

                          if (value.isEmpty) return null;

                          final cbm = _cbmForApi(value);
                          if (cbm == 0 && value != "0") {
                            final cleaned =
                            value.toLowerCase().replaceAll(' ', '');
                            final parts = cleaned.split(RegExp(r'[x×*]'));
                            final direct =
                            num.tryParse(cleaned.replaceAll(',', '.'));

                            if (direct == null && parts.length != 3) {
                              return "Enter number or format 12x34x15";
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _dimensionUnitField(),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _appTextField(
                        controller: weightController,
                        labelText: "Weight",
                        hintText: "e.g. 1.23",
                        keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,4}'),
                          ),
                          LengthLimitingTextInputFormatter(12),
                        ],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return "Weight required";
                          }
                          final d =
                          double.tryParse(v.trim().replaceAll(',', '.'));
                          if (d == null || d <= 0) {
                            return "Enter valid weight";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _weightUnitField(),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _appTextField(
                        controller: fobController,
                        labelText: "FOB (Optional)",
                        hintText: "e.g. 10",
                        keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,4}'),
                          ),
                          LengthLimitingTextInputFormatter(12),
                        ],
                        validator: (v) {
                          final value = v?.trim() ?? "";
                          if (value.isEmpty) return null;

                          final d = double.tryParse(value.replaceAll(',', '.'));
                          if (d == null || d <= 0) {
                            return "Enter valid FOB";
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: _isSubmitting ? null : _pickPicture,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: _fieldHeight,
                              padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _pictureError
                                      ? Colors.red
                                      : Colors.grey.shade400,
                                ),
                                color: Colors.white,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.image_outlined),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _pictureName ??
                                          "Select picture (Camera/Gallery)",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.upload_file),
                                ],
                              ),
                            ),
                          ),
                          if (_pictureBytes != null) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 90,
                                width: double.infinity,
                                color: Colors.grey.shade100,
                                child: Image.memory(
                                  _pictureBytes!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appTheme.primary,
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white70,
                      textStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : const Text(
                      "Save",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}













