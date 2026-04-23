class SubCategoryModel {
  final String id;
  final String main_cat;
  final String main_cat_id; // ✅ New field
  final String name; // English name
  final String nameArabic; // Arabic name
  final String imageUrl;
  final bool approvedByAdmin;

  SubCategoryModel({
    required this.id,
    required this.name,
    required this.main_cat,
    required this.main_cat_id, // ✅ Add to constructor
    required this.nameArabic,
    required this.imageUrl,
    this.approvedByAdmin = false,
  });

  /// 🔹 Convert JSON to `SubCategoryModel`
  factory SubCategoryModel.fromJson(Map<String, dynamic> json, [String? id]) {
    return SubCategoryModel(
      id: (id ?? json['id']?.toString() ?? ''),
      main_cat: json['main_cat'] ?? json['category_name'] ?? '',
      main_cat_id:
          json['main_cat_id']?.toString() ??
          json['category_id']?.toString() ??
          '', // ✅ Add from JSON
      name: json['name'] ?? '',
      nameArabic: json['arabic_name'] ?? json['name_arabic'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image_url'] ?? '',
      approvedByAdmin: json['Approved_by_admin'] ?? json['is_active'] ?? false,
    );
  }

  /// 🔹 Convert `SubCategoryModel` to JSON
  Map<String, dynamic> toJson() {
    return {
      'main_cat': main_cat,
      'main_cat_id': main_cat_id, // ✅ Add to JSON
      'name': name,
      'name_arabic': nameArabic,
      'imageUrl': imageUrl,
      'Approved_by_admin': approvedByAdmin,
    };
  }
}
