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
    final idRaw = json['ORGANIZATION_ID'];
    final orgId = idRaw is int ? idRaw : int.tryParse(idRaw?.toString() ?? '') ?? 0;

    return DepotModel(
      organizationId: orgId,
      organizationCode: (json['ORGANIZATION_CODE'] ?? '').toString(),
      organizationName: (json['ORGANIZATION_NAME'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'ORGANIZATION_ID': organizationId,
    'ORGANIZATION_CODE': organizationCode,
    'ORGANIZATION_NAME': organizationName,
  };
}
