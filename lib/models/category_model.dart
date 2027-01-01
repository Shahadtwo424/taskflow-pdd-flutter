class CategoryModel {
  const CategoryModel({
    required this.categoryId,
    required this.workspaceId,
    required this.name,
    required this.colorCode,
  });

  final String categoryId;
  final String workspaceId;
  final String name;
  final String colorCode;

  factory CategoryModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return CategoryModel(
      categoryId: documentId ?? map['categoryId'] as String? ?? '',
      workspaceId: map['workspaceId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      colorCode: map['colorCode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'categoryId': categoryId,
    'workspaceId': workspaceId,
    'name': name,
    'colorCode': colorCode,
  };
}

