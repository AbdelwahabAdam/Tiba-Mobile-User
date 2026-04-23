class CategoryModel {
  final String id;
  final String name; // English name
  final String nameArabic; // Arabic name
  final String imageUrl;
  final bool approvedByAdmin;
  final bool isArabic;

  CategoryModel({
    required this.id,
    required this.name,
    required this.nameArabic, // Added Arabic name
    required this.imageUrl,
    this.approvedByAdmin = false,
    this.isArabic = false,
  });

  /// 🔹 Convert JSON to `CategoryModel`
  factory CategoryModel.fromJson(Map<String, dynamic> json, [String? id]) {
    return CategoryModel(
      id: (id ?? json['id']?.toString() ?? ''),
      name: json['name'] ?? '',
      nameArabic: json['arabic_name'] ?? json['name_arabic'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image_url'] ?? '',
      approvedByAdmin: json['Approved_by_admin'] ?? json['is_active'] ?? false,
      isArabic: json['isArabic'] ?? false,
    );
  }

  /// 🔹 Convert `CategoryModel` to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'name_arabic': nameArabic, // Added Arabic name
      'imageUrl': imageUrl,
      'Approved_by_admin': approvedByAdmin,
      'isArabic': isArabic,
    };
  }
}
