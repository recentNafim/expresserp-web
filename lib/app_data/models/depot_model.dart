class DepotModel {
  final int organizationId;
  final String organizationCode;
  final String organizationName;

  DepotModel({
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
  });

  factory DepotModel.fromJson(Map<String, dynamic> json) {
    return DepotModel(
      organizationId: json['ORGANIZATION_ID'] is int
          ? json['ORGANIZATION_ID'] as int
          : int.tryParse(json['ORGANIZATION_ID'].toString()) ?? 0,
      organizationCode: (json['ORGANIZATION_CODE'] ?? '').toString(),
      organizationName: (json['ORGANIZATION_NAME'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ORGANIZATION_ID': organizationId,
      'ORGANIZATION_CODE': organizationCode,
      'ORGANIZATION_NAME': organizationName,
    };
  }
}
