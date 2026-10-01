import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class EnergyC5Screen extends StatefulWidget {
  const EnergyC5Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "ENERGY-C-5-SCREEN";
  static const String routePath = "/ENERGY-C-5-SCREEN";

  final String fromName;

  @override
  State<EnergyC5Screen> createState() => _EnergyC5Screen();
}

class _EnergyC5Screen extends State<EnergyC5Screen> {
  late UserInfoModel loggedUser;

  bool isLoading = false;
  String? errorMessage;

  List<ProductionDataModel> productionList = [];

  static const String apiUrl =
      "https://e501.sihirbox.com:8071/ords/rpro/opm/batch/Production_data";

  @override
  void initState() {
    super.initState();

    loggedUser =
    context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _getProductionData();
  }

  Future<void> _getProductionData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          "Accept": "application/json",
        },
      );

      debugPrint("Production API Status: ${response.statusCode}");
      debugPrint("Production API Response: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData =
        jsonDecode(response.body);

        if (jsonData["status"] == "success") {
          final List<dynamic> data =
              jsonData["data"] ?? [];

          productionList = data
              .map(
                (item) =>
                ProductionDataModel.fromJson(item),
          )
              .toList();
        } else {
          errorMessage =
              jsonData["message"]?.toString() ??
                  "Failed to load production data";
        }
      } else {
        errorMessage =
        "Server Error: ${response.statusCode}";
      }
    } catch (e) {
      debugPrint("Production API Error: $e");

      errorMessage = e.toString();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        appBartitle: widget.fromName,
      ),
      body: _buildBody(),
      bottomNavigationBar:
      const UserDetailsWidget(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.red,
              ),
              const SizedBox(height: 10),
              const Text(
                "Failed to load production data",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _getProductionData,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (productionList.isEmpty) {
      return const Center(
        child: Text(
          "No production data found",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Column(
      children: [

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              15,
              5,
              15,
              15,
            ),
            itemCount: productionList.length,
            itemBuilder: (context, index) {
              return _buildProductionCard(
                productionList[index],
                index,
              );
            },
          ),
        ),
      ],
    );
  }



  Widget _summaryItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.blue.shade700,
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildProductionCard(
      ProductionDataModel item,
      int index,
      ) {
    return Card(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.sl.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Item Code: ${item.itemCode}",
                        style: TextStyle(
                          fontSize: 12,
                          color:
                          Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),

                _statusChip(item.status),
              ],
            ),

            const SizedBox(height: 12),

            const Divider(height: 1),

            const SizedBox(height: 12),

            _infoRow(
              "Machine",
              item.machineNo,
            ),

            _infoRow(
              "Machine Name",
              item.machineName,
            ),

            _infoRow(
              "Organization",
              item.orgCode,
            ),

            _infoRow(
              "Location",
              item.locationName,
            ),

            _infoRow(
              "Section",
              item.section,
            ),

            _infoRow(
              "Production Date",
              _formatDate(item.prodactionDate),
            ),

            _infoRow(
              "Production Qty",
              item.productionQty.toString(),
              valueBold: true,
            ),

            _infoRow(
              "Report Type",
              item.reportType,
            ),

            _infoRow(
              "WIP Name",
              item.wipName,
            ),

            _infoRow(
              "Customer",
              item.customer,
            ),

            _infoRow(
              "Cavity",
              item.cavity.toString(),
            ),

            _infoRow(
              "SCT",
              item.sct.toString(),
            ),

            _infoRow(
              "Capacity",
              item.capacity.toString(),
            ),

            _infoRow(
              "Weight",
              item.weight.toString(),
            ),

            _infoRow(
              "Std Quantity",
              item.stdQuantity.toString(),
            ),

            _infoRow(
              "Source",
              item.source,
            ),

            _infoRow(
              "Creation Date",
              item.creationDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
      String title,
      String value, {
        bool valueBold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),

          const Text(
            ": ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: valueBold
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    final bool isLive =
        status.toUpperCase() == "LIVE";

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isLive
            ? Colors.green.shade50
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isLive
              ? Colors.green.shade700
              : Colors.grey.shade700,
        ),
      ),
    );
  }

  String _formatDate(String date) {
    if (date.isEmpty) {
      return "-";
    }

    try {
      return date.split(" ").first;
    } catch (_) {
      return date;
    }
  }
}

class ProductionDataModel {
  final int sl;

  final String machineNo;
  final String locationName;
  final String orgCode;
  final String prodactionDate;

  final double productionQty;

  final String reportType;
  final String itemName;
  final String itemCode;
  final String wipName;
  final String customer;

  final num cavity;
  final num sct;
  final num capacity;
  final num weight;
  final num stdQuantity;

  final String section;
  final String machineName;
  final String status;
  final String source;
  final String creationDate;

  ProductionDataModel({
    required this.sl,
    required this.machineNo,
    required this.locationName,
    required this.orgCode,
    required this.prodactionDate,
    required this.productionQty,
    required this.reportType,
    required this.itemName,
    required this.itemCode,
    required this.wipName,
    required this.customer,
    required this.cavity,
    required this.sct,
    required this.capacity,
    required this.weight,
    required this.stdQuantity,
    required this.section,
    required this.machineName,
    required this.status,
    required this.source,
    required this.creationDate,
  });

  factory ProductionDataModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ProductionDataModel(
      sl: _toInt(json["sl"]),

      machineNo:
      json["machine_no"]?.toString() ?? "",

      locationName:
      json["location_name"]?.toString() ?? "",

      orgCode:
      json["org_code"]?.toString() ?? "",

      prodactionDate:
      json["prodaction_date"]?.toString() ?? "",

      productionQty:
      _toDouble(json["production_qty"]),

      reportType:
      json["report_type"]?.toString() ?? "",

      itemName:
      json["item_name"]?.toString() ?? "",

      itemCode:
      json["item_code"]?.toString() ?? "",

      wipName:
      json["wip_name"]?.toString() ?? "",

      customer:
      json["customer"]?.toString() ?? "",

      cavity: json["cavity"] ?? 0,

      sct: json["sct"] ?? 0,

      capacity: json["capacity"] ?? 0,

      weight: json["weight"] ?? 0,

      stdQuantity:
      json["std_quantity"] ?? 0,

      section:
      json["section"]?.toString() ?? "",

      machineName:
      json["machine_name"]?.toString() ?? "",

      status:
      json["status"]?.toString() ?? "",

      source:
      json["source"]?.toString() ?? "",

      creationDate:
      json["creation_date"]?.toString() ?? "",
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    return int.tryParse(
      value.toString(),
    ) ??
        0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value.toString(),
    ) ??
        0;
  }
}