import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_1_screen/bloc/lot_trn_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/bloc/out_chalan_item_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_25_screen/opm_c_25_screen.dart';

class OmC10Screen extends StatelessWidget {
  const OmC10Screen({super.key, required this.fromName});
  static const String routeName = "OM-C-9-SCREEN";
  static const String routePath = "/OM-C-9-SCREEN";
  final String fromName;
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => OutChalanItemBloc(getService())),
      ],
      child: OmC9ScreenBody(fromName: fromName),
    );
  }
}

class OmC9ScreenBody extends StatefulWidget {
  const OmC9ScreenBody({super.key, required this.fromName});
  final String fromName;
  @override
  State<OmC9ScreenBody> createState() => _OmC8ScreenBodyState();
}

class _OmC8ScreenBodyState extends State<OmC9ScreenBody> {

  final TextEditingController _goodQtyController = TextEditingController();
  late UserInfoModel loggedUser;
  UserBatchQrData? itemQrData;
  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    super.initState();
  }



  String? _selectedFromData;
  String? _selectedToData;
  final List<String> _dataList = [
    'Rangpur',
    'Dhaka',
    'Narshindi',
  ];

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(appBartitle: "New_Out_Challan"),
      body: BlocListener<ItemQrCubit, ItemQrState>(
        listener: (context, state) {
          if (state is ItemQrDataError) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Unable to Get Item QR Data"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),





              DropdownButtonFormField<String>(
                value: _selectedFromData,
                decoration: const InputDecoration(
                  labelText: 'Select from Depot',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: _dataList
                    .map(
                      (e) => DropdownMenuItem<String>(
                    value: e,
                    child: Text(e),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFromData = value;
                  });

                  // jodi dropdown change hole kono logic chalate chao, ekhane likho
                  // example:
                  // print("Selected: $value");
                },
              ),

              const SizedBox(height: 20,),

              DropdownButtonFormField<String>(
                value: _selectedToData,
                decoration: const InputDecoration(
                  labelText: 'Select to Depot',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: _dataList
                    .map(
                      (e) => DropdownMenuItem<String>(
                    value: e,
                    child: Text(e),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedToData = value;
                  });

                  // jodi dropdown change hole kono logic chalate chao, ekhane likho
                  // example:
                  // print("Selected: $value");
                },
              ),







              Row(
                children: [
                  Expanded(
                    child: ReadQrWidget(
                      qrType: "Item QR",
                      onPressed: () async {
                        var data = await buildScanner(context, controller);
                        if (context.mounted) {
                          context.read<ItemQrCubit>().setItemData(
                            itemQrData: data,
                          );

                          print('+++++++++++++++++$data++++++++++++++++++++++');
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              BlocConsumer<ItemQrCubit, ItemQrState>(
                listener: (context, state) {},
                builder: (context, state) {
                  if (state is ItemQrInitial) {
                    itemQrData = null;
                  }
                  if (state is ItemQrDataLoaded) {
                    itemQrData = state.userBatchQrData;

                    _goodQtyController.text = itemQrData?.goodQty?.toString() ?? "";

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: appTheme.primary.withOpacity(0.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemQrData?.itemname ?? "",
                            style: textTheme.bodyMedium,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                itemQrData?.custname ?? "",
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                flex: 2,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Lot: ", style: textTheme.bodyMedium),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        itemQrData?.lotno ?? "",
                                        style: textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Qty: ", style: textTheme.bodyMedium),
                                    const SizedBox(width: 5),













                                    // Expanded(
                                    //   child: Text(
                                    //     itemQrData?.goodQty.toString() ?? "",
                                    //     textAlign: TextAlign.right,
                                    //     style: textTheme.bodyMedium,
                                    //   ),
                                    // ),



                                    Expanded(
                                      child: TextField(
                                        controller: _goodQtyController,
                                        keyboardType: TextInputType.number,
                                        textAlign: TextAlign.right,
                                        style: textTheme.bodyMedium,
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero, // extra height o chole jabe
                                          hintText: "Qty", // chaile eta o remove korte paro
                                        ),
                                      ),
                                    ),








                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }
                  return Container();
                },
              ),
              const SizedBox(height: 15),

              BlocBuilder<ItemQrCubit, ItemQrState>(
                builder: (context, state) {
                  if (state is ItemQrDataLoaded) {
                    itemQrData = state.userBatchQrData;
                    return Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(





                        onPressed: () {
                          if (itemQrData != null) {
                            // original scanned quantity
                            final originalQty = itemQrData!.goodQty ?? 0;

                            // user je value type korse
                            final editedQty = int.tryParse(_goodQtyController.text.trim());

                            // invalid number hole
                            if (editedQty == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please enter a valid quantity")),
                              );
                              return;
                            }

                            // 👉 edited qty kokhono original er chaite beshi hote parbe na
                            if (editedQty > originalQty) {
                              // text field abar max quantity te reset kore dilam
                              _goodQtyController.text = originalQty.toString();

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Qty cannot be greater than scanned qty ($originalQty).",
                                  ),
                                ),
                              );
                              return; // Add korbo na
                            }

                            // ekhane ashle safe: editedQty <= originalQty
                            try {
                              // jodi UserBatchQrData te copyWith thake:
                              final updatedItem = itemQrData!.copyWith(goodQty: editedQty);

                              context.read<OutChalanItemBloc>().add(
                                AddChalanItem(
                                  userId: loggedUser.userId,
                                  item: updatedItem,
                                ),
                              );
                            } catch (_) {
                              // jodi copyWith na thake & model mutable hoy:
                              // itemQrData!.goodQty = editedQty;
                              context.read<OutChalanItemBloc>().add(
                                AddChalanItem(
                                  userId: loggedUser.userId,
                                  item: itemQrData!,
                                ),
                              );
                            }

                            // success hole field clear + QR reset
                            _goodQtyController.clear();
                            context.read<ItemQrCubit>().resetItemData();
                          }
                        },




                        // onPressed: () {
                        //   if (itemQrData != null) {
                        //     context.read<OutChalanItemBloc>().add(
                        //       AddChalanItem(
                        //         userId: loggedUser.userId,
                        //         item: itemQrData!,
                        //       ),
                        //     );
                        //     context.read<ItemQrCubit>().resetItemData();
                        //   }
                        // },





                        child: Text(
                          "Add",
                          style: textTheme.bodyMedium!.copyWith(
                            color: appTheme.white,
                          ),
                        ),
                      ),
                    );
                  }
                  return Container();
                },
              ),
              const SizedBox(height: 15),




              // ager: BlocBuilder<OutChalanItemBloc, OutChalanItemState>( ... ),
// ekhane diye daw:
              Expanded(
                child: BlocBuilder<OutChalanItemBloc, OutChalanItemState>(
                  builder: (context, state) {
                    if (state.chalanItems.isEmpty) {
                      // list nai -> listview, button duita e dorkar nai
                      return const Center(child: Text("No items added"));
                    }

                    // list ase -> ListView + Submit button duita e dekhabo
                    return Column(
                      children: [
                        // scroll part
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: state.chalanItems.length,
                            separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final data = state.chalanItems[index];

                              return Dismissible(
                                key: ValueKey("${data.lotno}_${data.itemname}_$index"),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  color: Colors.red,
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                confirmDismiss: (direction) async {
                                  final result = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) {
                                      return AlertDialog(
                                        title: const Text("Delete item"),
                                        content: const Text(
                                            "Do you want to delete this item?"),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            child: const Text("No"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            child: const Text("Yes"),
                                          ),
                                        ],
                                      );
                                    },
                                  );

                                  if (result == true) {
                                    context.read<OutChalanItemBloc>().add(
                                      RemoveChalanItem(index: index),
                                    );

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Item removed")),
                                    );
                                  }

                                  return false; // Dismissible nijer theke remove korbe na
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              data.itemname ?? "-",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildInfoTile(
                                              "Lot No",
                                              data.lotno,
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildInfoTile(
                                              "Good Qty",
                                              data.goodQty?.toString(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              // ekhane Submit logic diba
                              // final items = context.read<OutChalanItemBloc>().state.chalanItems;
                            },
                            child: const Text(
                              'Submit',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),




              // BlocBuilder<OutChalanItemBloc, OutChalanItemState>(
              //   builder: (context, state) {
              //     if (state.chalanItems.isEmpty) {
              //       return const Center(child: Text("No items added"));
              //     }
              //     return Expanded(
              //       child: ListView.separated(
              //         padding: const EdgeInsets.all(12),
              //         itemCount: state.chalanItems.length,
              //         separatorBuilder: (context, index) =>
              //             const SizedBox(height: 12),
              //
              //
              //         itemBuilder: (context, index) {
              //           final data = state.chalanItems[index];
              //
              //           return Dismissible(
              //             key: ValueKey("${data.lotno}_${data.itemname}_$index"),
              //             direction: DismissDirection.endToStart,
              //             background: Container(
              //               alignment: Alignment.centerRight,
              //               padding: const EdgeInsets.symmetric(horizontal: 20),
              //               color: Colors.red,
              //               child: const Icon(
              //                 Icons.delete,
              //                 color: Colors.white,
              //               ),
              //             ),
              //
              //             // ✅ sob kichu ekhanei handle korbo
              //             confirmDismiss: (direction) async {
              //               final result = await showDialog<bool>(
              //                 context: context,
              //                 builder: (ctx) {
              //                   return AlertDialog(
              //                     title: const Text("Delete item"),
              //                     content: const Text("Do you want to delete this item?"),
              //                     actions: [
              //                       TextButton(
              //                         onPressed: () => Navigator.of(ctx).pop(false),
              //                         child: const Text("No"),
              //                       ),
              //                       TextButton(
              //                         onPressed: () => Navigator.of(ctx).pop(true),
              //                         child: const Text("Yes"),
              //                       ),
              //                     ],
              //                   );
              //                 },
              //               );
              //
              //               if (result == true) {
              //                 // user "Yes" boleche → Bloc diye item remove
              //                 context.read<OutChalanItemBloc>().add(
              //                   RemoveChalanItem(index: index),
              //                 );
              //
              //                 ScaffoldMessenger.of(context).showSnackBar(
              //                   const SnackBar(content: Text("Item removed")),
              //                 );
              //               }
              //
              //
              //               return false;
              //             },
              //
              //             child: Padding(
              //               padding: const EdgeInsets.all(16.0),
              //               child: Column(
              //                 crossAxisAlignment: CrossAxisAlignment.start,
              //                 children: [
              //                   Row(
              //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //                     children: [
              //                       Expanded(
              //                         child: Text(
              //                           data.itemname ?? "-",
              //                           style: const TextStyle(
              //                             fontSize: 16,
              //                             fontWeight: FontWeight.bold,
              //                           ),
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                   const SizedBox(height: 8),
              //                   const SizedBox(height: 8),
              //                   Row(
              //                     children: [
              //                       Expanded(
              //                         child: _buildInfoTile(
              //                           "Lot No",
              //                           data.lotno,
              //                         ),
              //                       ),
              //                       Expanded(
              //                         child: _buildInfoTile(
              //                           "Good Qty",
              //                           data.goodQty?.toString(),
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                 ],
              //               ),
              //             ),
              //           );
              //
              //
              //
              //
              //
              //
              //
              //
              //           //   Dismissible(
              //           //   key: ValueKey("${data.lotno}_${data.itemname}_$index"),
              //           //   direction: DismissDirection.endToStart,
              //           //   background: Container(
              //           //     alignment: Alignment.centerRight,
              //           //     padding: const EdgeInsets.symmetric(horizontal: 20),
              //           //     color: Colors.red,
              //           //     child: const Icon(
              //           //       Icons.delete, color: Colors.white,
              //           //     ),
              //           //   ),
              //           //   onDismissed: (direction) {
              //           //     context.read<OutChalanItemBloc>().add(
              //           //       RemoveChalanItem(index: index), // 🔹 ekhon index pathacchi
              //           //     );
              //           //
              //           //     ScaffoldMessenger.of(context).showSnackBar(
              //           //       const SnackBar(content: Text("Item removed")),
              //           //     );
              //           //   },
              //           //   child: Card(
              //           //     elevation: 3,
              //           //     shape: RoundedRectangleBorder(
              //           //       borderRadius: BorderRadius.circular(16),
              //           //     ),
              //           //     child: Padding(
              //           //       padding: const EdgeInsets.all(16.0),
              //           //       child: Column(
              //           //         crossAxisAlignment: CrossAxisAlignment.start,
              //           //         children: [
              //           //           Row(
              //           //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //           //             children: [
              //           //               Expanded(
              //           //                 child: Text(
              //           //                   data.itemname ?? "-",
              //           //                   style: const TextStyle(
              //           //                     fontSize: 16,
              //           //                     fontWeight: FontWeight.bold,
              //           //                   ),
              //           //                 ),
              //           //               ),
              //           //             ],
              //           //           ),
              //           //           const SizedBox(height: 8),
              //           //           const SizedBox(height: 8),
              //           //           Row(
              //           //             children: [
              //           //               Expanded(
              //           //                 child: _buildInfoTile(
              //           //                   "Lot No",
              //           //                   data.lotno,
              //           //                 ),
              //           //               ),
              //           //               Expanded(
              //           //                 child: _buildInfoTile(
              //           //                   "Good Qty",
              //           //                   data.goodQty?.toString(),
              //           //                 ),
              //           //               ),
              //           //             ],
              //           //           ),
              //           //         ],
              //           //       ),
              //           //     ),
              //           //   ),
              //           // );
              //
              //
              //
              //
              //
              //         },
              //
              //
              //
              //         // itemBuilder: (context, index) {
              //         //   final data = state.chalanItems[index];
              //         //   return Card(
              //         //     elevation: 3,
              //         //     shape: RoundedRectangleBorder(
              //         //       borderRadius: BorderRadius.circular(16),
              //         //     ),
              //         //     child: Padding(
              //         //       padding: const EdgeInsets.all(16.0),
              //         //       child: Column(
              //         //         crossAxisAlignment: CrossAxisAlignment.start,
              //         //         children: [
              //         //           // Header row
              //         //           Row(
              //         //             mainAxisAlignment:
              //         //                 MainAxisAlignment.spaceBetween,
              //         //             children: [
              //         //               Expanded(
              //         //                 child: Text(
              //         //                   data.itemname ?? "-",
              //         //                   style: const TextStyle(
              //         //                     fontSize: 16,
              //         //                     fontWeight: FontWeight.bold,
              //         //                   ),
              //         //                 ),
              //         //               ),
              //         //             ],
              //         //           ),
              //         //           const SizedBox(height: 8),
              //         //
              //         //           const SizedBox(height: 8),
              //         //
              //         //           // PO & Lot No
              //         //           Row(
              //         //             children: [
              //         //               Expanded(
              //         //                 child: _buildInfoTile(
              //         //                   "Lot No",
              //         //                   data.lotno,
              //         //                 ),
              //         //               ),
              //         //               Expanded(
              //         //                 child: _buildInfoTile(
              //         //                   "Good Qty",
              //         //                   data.goodQty?.toString(),
              //         //                 ),
              //         //               ),
              //         //             ],
              //         //           ),
              //         //         ],
              //         //       ),
              //         //     ),
              //         //   );
              //         // },
              //
              //
              //
              //
              //
              //
              //
              //
              //       ),
              //     );
              //   },
              // ),
              //
              // ElevatedButton(onPressed: (){}, child: const Text('Submit',style: TextStyle(color: Colors.white),)),

              const SizedBox(height: 45,)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value ?? "-",
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
