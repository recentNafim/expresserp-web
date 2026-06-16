



// class RecipeResponse {
//   final int statusCode;
//   final String message;
//   final List<RecipeItem> recipeList;
//
//   RecipeResponse({
//     required this.statusCode,
//     required this.message,
//     required this.recipeList,
//   });
//
//   factory RecipeResponse.fromJson(Map<String, dynamic> json) {
//     return RecipeResponse(
//       statusCode: _toInt(json['status_code']),
//       message: json['message']?.toString() ?? '',
//       recipeList: (json['Recipe List'] as List<dynamic>? ?? [])
//           .map((item) => RecipeItem.fromJson(item))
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

// class RecipeItem {
//   final String organizationCode;
//   final String recipeVersion;
//   final String primaryUomCode;
//   final String itemCode;
//   final String pShift;
//   final String pHr;
//   final String pSubline;
//
//   RecipeItem({
//     required this.organizationCode,
//     required this.recipeVersion,
//     required this.primaryUomCode,
//     required this.itemCode,
//     required this.pShift,
//     required this.pHr,
//     required this.pSubline,
//   });
//
//   factory RecipeItem.fromJson(dynamic json) {
//     return RecipeItem(
//       organizationCode: json['ORGANIZATION_code']?.toString() ?? '',
//       recipeVersion: json['RECIPE_VERSION']?.toString() ?? '',
//       primaryUomCode: json['PRIMARY_UOM_CODE']?.toString() ?? '',
//       itemCode: json['ITEM_CODE']?.toString() ?? '',
//       pShift: json['P_SHIFT']?.toString() ?? '',
//       pHr: json['P_HR']?.toString() ?? '',
//       pSubline: json['P_SUBLINE']?.toString() ?? '',
//     );
//   }
// }



class RecipeItem {
  const RecipeItem({
    required this.organizationCode,
    required this.recipeVersion,
    required this.recipeDescription,
    required this.recipeValidityRuleId,
    required this.primaryUomCode,
    required this.itemCode,
    required this.pShift,
    required this.pHr,
    required this.pSubline,
  });

  final String organizationCode;
  final String recipeVersion;
  final String recipeDescription;
  final String recipeValidityRuleId;
  final String primaryUomCode;
  final String itemCode;

  /// Old flow fallback field.
  /// New response e egulo na thakleo screen fallback kore selected Shift/HR/Subline nibe.
  final String pShift;
  final String pHr;
  final String pSubline;

  factory RecipeItem.fromJson(Map<dynamic, dynamic> json) {
    return RecipeItem(
      organizationCode: _readString(json, const [
        "ORGANIZATION_code",
        "ORGANIZATION_CODE",
        "organization_code",
        "org_code",
      ]),
      recipeVersion: _readString(json, const [
        "RECIPE_VERSION",
        "recipe_version",
      ]),
      recipeDescription: _readString(json, const [
        "RECIPE_DESCRIPTION",
        "recipe_description",
        "Recipe Description",
        "recipeDescription",
      ]),
      recipeValidityRuleId: _readString(json, const [
        "RECIPE_VALIDITY_RULE_ID",
        "recipe_validity_rule_id",
        "VALIDITY_RULE_ID",
        "validity_rule_id",
      ]),
      primaryUomCode: _readString(json, const [
        "PRIMARY_UOM_CODE",
        "primary_uom_code",
        "UOM",
        "uom",
      ]),
      itemCode: _readString(json, const [
        "ITEM_CODE",
        "item_code",
      ]),
      pShift: _readString(json, const [
        "p_shift",
        "P_SHIFT",
        "SHIFT",
        "shift",
      ]),
      pHr: _readString(json, const [
        "p_hr",
        "P_HR",
        "HR",
        "hr",
      ]),
      pSubline: _readString(json, const [
        "p_subline",
        "P_SUBLINE",
        "SUBLINE",
        "subline",
      ]),
    );
  }

  static String _readString(
      Map<dynamic, dynamic> map,
      List<String> keys,
      ) {
    for (final String key in keys) {
      if (map.containsKey(key)) {
        final String text = (map[key] ?? "").toString().trim();

        if (text.isNotEmpty && text.toLowerCase() != "null") {
          return text;
        }
      }
    }

    final Map<String, dynamic> lowerMap = {};

    map.forEach((dynamic key, dynamic value) {
      lowerMap[key.toString().toLowerCase()] = value;
    });

    for (final String key in keys) {
      final dynamic value = lowerMap[key.toLowerCase()];
      final String text = (value ?? "").toString().trim();

      if (text.isNotEmpty && text.toLowerCase() != "null") {
        return text;
      }
    }

    return "";
  }
}

class RecipeResponse {
  const RecipeResponse({
    required this.statusCode,
    required this.message,
    required this.recipeList,
  });

  final int statusCode;
  final String message;
  final List<RecipeItem> recipeList;

  factory RecipeResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawList = json["Recipe List"] ??
        json["RECIPE_LIST"] ??
        json["recipe_list"] ??
        json["RecipeList"] ??
        json["recipes"];

    final List<RecipeItem> list = [];

    if (rawList is List) {
      for (final dynamic item in rawList) {
        if (item is Map) {
          final RecipeItem recipe = RecipeItem.fromJson(item);

          if (recipe.itemCode.trim().isNotEmpty ||
              recipe.recipeVersion.trim().isNotEmpty ||
              recipe.recipeDescription.trim().isNotEmpty ||
              recipe.recipeValidityRuleId.trim().isNotEmpty) {
            list.add(recipe);
          }
        }
      }
    }

    return RecipeResponse(
      statusCode: int.tryParse((json["status_code"] ?? "").toString()) ?? 0,
      message: (json["message"] ?? "").toString().trim(),
      recipeList: list,
    );
  }
}