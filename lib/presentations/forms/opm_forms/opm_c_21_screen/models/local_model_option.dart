class LocalModelOption {
  const LocalModelOption({
    required this.id,
    required this.displayName,
    required this.fileName,
    required this.downloadUrl,
    required this.sizeLabel,
    required this.description,
  });

  final String id;
  final String displayName;
  final String fileName;
  final String downloadUrl;
  final String sizeLabel;
  final String description;
}
