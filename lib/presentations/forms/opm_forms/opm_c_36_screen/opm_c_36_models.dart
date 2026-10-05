part of 'opm_c_36_screen.dart';

// =============================================================
// ORGANIZATION OPTION MODEL
// =============================================================

class _OrganizationOption {
  final int organizationId;
  final String organizationCode;
  final String organizationName;

  const _OrganizationOption({
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
  });

  String get label {
    final String code = organizationCode.trim();
    final String name = organizationName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return '$code - $name';
    }

    if (name.isNotEmpty) {
      return name;
    }

    if (code.isNotEmpty) {
      return code;
    }

    return organizationId.toString();
  }
}

// =============================================================
// ORGANIZATION-WISE ITEM OPTION MODEL
// =============================================================

class _OrgItemOption {
  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String uom;

  const _OrgItemOption({
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemName,
    required this.uom,
  });

  String get label {
    final String code = itemCode.trim();
    final String name = itemName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return '$code - $name';
    }

    if (name.isNotEmpty) {
      return name;
    }

    if (code.isNotEmpty) {
      return code;
    }

    return inventoryItemId.toString();
  }
}

// =============================================================
// BATCH MATERIAL MODEL
// =============================================================

class BatchMaterial {
  final int? materialDetailId;
  final int? lineNo;
  final int? lineType;

  final String materialType;

  final int? inventoryItemId;

  final String itemCode;
  final String itemDescription;

  final num planQty;
  final num actualQty;

  final String uom;
  final String primaryUom;

  final num currentStock;
  final num costAlloc;

  final int? releaseType;

  final String? yieldType;

  final String contributeYield;
  final String contributeStepQty;

  const BatchMaterial({
    required this.materialDetailId,
    required this.lineNo,
    required this.lineType,
    required this.materialType,
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemDescription,
    required this.planQty,
    required this.actualQty,
    required this.uom,
    required this.primaryUom,
    required this.currentStock,
    required this.costAlloc,
    required this.releaseType,
    required this.yieldType,
    required this.contributeYield,
    required this.contributeStepQty,
  });

  factory BatchMaterial.fromJson(
      Map<String, dynamic> json,
      ) {
    return BatchMaterial(
      materialDetailId:
      _parseInt(
        json['material_detail_id'],
      ),

      lineNo:
      _parseInt(
        json['line_no'],
      ),

      lineType:
      _parseInt(
        json['line_type'],
      ),

      materialType:
      json['material_type']
          ?.toString() ??
          '',

      inventoryItemId:
      _parseInt(
        json['inventory_item_id'],
      ),

      itemCode:
      json['item_code']
          ?.toString() ??
          '',

      itemDescription:
      json['item_description']
          ?.toString() ??
          '',

      planQty:
      _parseNum(
        json['plan_qty'],
      ),

      actualQty:
      _parseNum(
        json['actual_qty'],
      ),

      uom:
      json['uom']
          ?.toString() ??
          '',

      primaryUom:
      json['primary_uom']
          ?.toString() ??
          '',

      currentStock:
      _parseNum(
        json['current_stock'],
      ),

      costAlloc:
      _parseNum(
        json['cost_alloc'],
      ),

      releaseType:
      _parseInt(
        json['release_type'],
      ),

      yieldType:
      json['yield_type']
          ?.toString(),

      contributeYield:
      json['contribute_yield']
          ?.toString() ??
          '',

      contributeStepQty:
      json['contribute_step_qty']
          ?.toString() ??
          '',
    );
  }

  BatchMaterial copyWith({
    num? planQty,
    num? costAlloc,
  }) {
    return BatchMaterial(
      materialDetailId:
      materialDetailId,

      lineNo:
      lineNo,

      lineType:
      lineType,

      materialType:
      materialType,

      inventoryItemId:
      inventoryItemId,

      itemCode:
      itemCode,

      itemDescription:
      itemDescription,

      planQty:
      planQty ?? this.planQty,

      actualQty:
      actualQty,

      uom:
      uom,

      primaryUom:
      primaryUom,

      currentStock:
      currentStock,

      costAlloc:
      costAlloc ?? this.costAlloc,

      releaseType:
      releaseType,

      yieldType:
      yieldType,

      contributeYield:
      contributeYield,

      contributeStepQty:
      contributeStepQty,
    );
  }

  static int? _parseInt(
      dynamic value,
      ) {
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
      value.toString(),
    );
  }

  static num _parseNum(
      dynamic value,
      ) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value;
    }

    return num.tryParse(
      value.toString(),
    ) ??
        0;
  }
}

// =============================================================
// PENDING INGREDIENT MODEL
// =============================================================

class PendingIngredient {
  final int inventoryItemId;
  final num planQty;
  final String uom;
  final String itemCode;

  const PendingIngredient({
    required this.inventoryItemId,
    required this.planQty,
    required this.uom,
    this.itemCode = '',
  });
}

// =============================================================
// PRODUCT REPLACEMENT MODEL
// =============================================================

class ProductReplacement {
  final int inventoryItemId;
  final num planQty;
  final double costAlloc;

  const ProductReplacement({
    required this.inventoryItemId,
    required this.planQty,
    required this.costAlloc,
  });

  Map<String, dynamic> toJson() {
    return {
      'inventory_item_id':
      inventoryItemId,

      'plan_qty':
      planQty,

      'cost_alloc':
      costAlloc,
    };
  }
}

// =============================================================
// PRODUCT CHANGE CONTROLLERS
// =============================================================

class _ProductDraftControllers {
  _ProductDraftControllers({
    String inventoryItemId = '',
    String planQty = '',
    String costAlloc = '',
  })  : inventoryItemId =
  TextEditingController(
    text:
    inventoryItemId,
  ),
        planQty =
        TextEditingController(
          text:
          planQty,
        ),
        costAlloc =
        TextEditingController(
          text:
          costAlloc,
        );

  final TextEditingController
  inventoryItemId;

  final TextEditingController
  planQty;

  final TextEditingController
  costAlloc;
}
