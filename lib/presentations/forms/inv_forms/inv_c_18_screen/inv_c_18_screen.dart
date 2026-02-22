import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import 'models/buyer_model.dart';
import 'widgets/error_view.dart';
import 'widgets/item_row.dart';

class InvC18Screen extends StatefulWidget {
  const InvC18Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-18-SCREEN";
  static const String routePath = "/INV-C-18-SCREEN";

  final String fromName;

  @override
  State<InvC18Screen> createState() => _InvC18ScreenState();
}

class _InvC18ScreenState extends State<InvC18Screen> {
  // ✅ Buyer List API
  static const String _buyerListApi =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room/Buyer_list";

  bool _isLoading = false;
  String? _error;

  final TextEditingController _searchController = TextEditingController();

  List<BuyerModel> _buyers = [];
  List<BuyerModel> _filtered = [];

  @override
  void initState() {
    super.initState();
    _load();
    _searchController.addListener(() {
      _applySearch(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final buyers = await _fetchBuyerList();
      if (!mounted) return;

      setState(() {
        _buyers = buyers;
        _filtered = buyers;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applySearch(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filtered = _buyers);
      return;
    }

    final res = _buyers.where((b) {
      final email = b.customerEmail.toLowerCase();
      final name = b.customerName.toLowerCase();

      final buyerMatch = email.contains(query) || name.contains(query);
      if (buyerMatch) return true;

      // item-wise search
      for (final it in b.items) {
        final code = it.itemCode.toLowerCase();
        final itemName = it.itemName.toLowerCase();
        if (code.contains(query) || itemName.contains(query)) return true;
      }
      return false;
    }).toList();

    setState(() => _filtered = res);
  }

  Future<List<BuyerModel>> _fetchBuyerList() async {
    final uri = Uri.parse(_buyerListApi);

    final resp = await http
        .get(uri, headers: const {"Accept": "application/json"})
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
    }

    final decoded = jsonDecode(resp.body);
    if (decoded is! Map) {
      throw Exception("Invalid JSON (not a map)");
    }

    final status = (decoded["status"] ?? "").toString();
    if (status.toUpperCase() != "SUCCESS") {
      throw Exception("API status != SUCCESS: ${resp.body}");
    }

    final data = decoded["data"];
    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((m) => BuyerModel.fromApi(m))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // ✅ Search box (buyer/email/item)
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by buyer / email / item",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.trim().isEmpty
                    ? null
                    : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _applySearch("");
                  },
                  icon: const Icon(Icons.close),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : (_error != null)
                  ? ErrorView(
                error: _error!,
                onRetry: _load,
              )
                  : RefreshIndicator(
                onRefresh: _load,
                child: _filtered.isEmpty
                    ? ListView(
                  children: const [
                    SizedBox(height: 80),
                    Center(child: Text("No buyer data found")),
                  ],
                )
                    : ListView.separated(
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final b = _filtered[index];
                    return _BuyerCard(buyer: b);
                  },
                ),
              ),
            ),

            const SizedBox(height: 6),
          ],
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

class _BuyerCard extends StatelessWidget {
  const _BuyerCard({required this.buyer});

  final BuyerModel buyer;

  @override
  Widget build(BuildContext context) {
    final initialsSource =
    (buyer.customerName.trim().isEmpty ? buyer.customerEmail.trim() : buyer.customerName.trim());
    final initial = initialsSource.isEmpty ? "B" : initialsSource.characters.first.toUpperCase();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Header (always visible)
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: appTheme.primary.withOpacity(0.12),
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: appTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        buyer.customerName.isEmpty ? "Unnamed Buyer" : buyer.customerName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        buyer.customerEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: appTheme.primary.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    "${buyer.totalItems}",
                    style: TextStyle(
                      color: appTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(color: Colors.grey.shade200, height: 1),
            const SizedBox(height: 10),

            // ✅ Items (always open)
            if (buyer.items.isEmpty)
              const Text("No items found for this buyer")
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: buyer.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final it = buyer.items[index];
                  return ItemRow(item: it);
                },
              ),
          ],
        ),
      ),
    );
  }
}









/* -----------------------
   MODELS
------------------------ */



