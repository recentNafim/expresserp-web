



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