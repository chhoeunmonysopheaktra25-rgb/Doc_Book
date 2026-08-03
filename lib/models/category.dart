class CategoryModel {
  final String id;
  final String name;
  final String iconPath;
  final int doctorCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconPath,
    required this.doctorCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      iconPath: json['iconPath'] ?? '',
      doctorCount: json['doctorCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconPath': iconPath,
      'doctorCount': doctorCount,
    };
  }
}