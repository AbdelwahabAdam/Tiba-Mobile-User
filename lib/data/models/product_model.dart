class ProductModel {
  final String id;
  final String name;
  final String imageUrl;
  final String description;
  final String categoryId;
  final String categoryName; // ✅ NEW FIELD
  final bool approvedByAdmin;
  final int highestQuantity;
  final int lowestQuantity;
  final String manufactureCompanyNameArabic;
  final String manufactureCompanyNameEnglish;
  final String nameArabic;
  final double offer;
  final bool primary;
  final double primaryPrice;
  final int primaryStockQuantity;
  final int primaryWarningQuantity;
  final bool secondary;
  final double secondaryPrice;
  final int secondaryStockQuantity;
  final int secondaryWarningQuantity;
  final String superCategoryId;
  final String supCategoryName;
  int quantity;

  ProductModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.categoryId,
    required this.categoryName, // ✅ NEW PARAM
    this.approvedByAdmin = false,
    this.highestQuantity = 0,
    this.lowestQuantity = 0,
    this.manufactureCompanyNameArabic = '',
    this.manufactureCompanyNameEnglish = '',
    this.nameArabic = '',
    this.offer = 0.0,
    this.primary = false,
    this.primaryPrice = 0.0,
    this.primaryStockQuantity = 0,
    this.primaryWarningQuantity = 0,
    this.secondary = false,
    this.secondaryPrice = 0.0,
    this.secondaryStockQuantity = 0,
    this.secondaryWarningQuantity = 0,
    this.superCategoryId = '',
    this.supCategoryName = '',
    this.quantity = 1,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic value, {int fallback = 0}) {
      if (value == null) return fallback;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? fallback;
    }

    double toDouble(dynamic value, {double fallback = 0.0}) {
      if (value == null) return fallback;
      if (value is double) return value;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? fallback;
    }

    bool toBool(dynamic value, {bool fallback = false}) {
      if (value == null) return fallback;
      if (value is bool) return value;
      final normalized = value.toString().trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
      return fallback;
    }

    final rawSegments = json['price_segments'];
    final List<dynamic> priceSegments = rawSegments is List
        ? rawSegments
        : const [];

    Map<String, dynamic>? retailSegment;
    Map<String, dynamic>? fallbackSegment;

    for (final segment in priceSegments) {
      if (segment is! Map) continue;
      final typedSegment = Map<String, dynamic>.from(segment);
      fallbackSegment ??= typedSegment;
      if (toBool(typedSegment['is_retail'])) {
        retailSegment = typedSegment;
        break;
      }
    }

    final chosenSegment = retailSegment ?? fallbackSegment;
    final retailPrice = toDouble(chosenSegment?['retail_price']);
    final wholesalePrice = toDouble(chosenSegment?['wholesale_price']);
    final offerPercent = toDouble(chosenSegment?['offer_percent']);

    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name_english'] ?? json['name'] ?? '',
      imageUrl: json['URL'] ?? json['image_url'] ?? '',
      description: json['description'] ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: json['category_name'] ?? '',
      approvedByAdmin: toBool(
        json['Approved_by_admin'] ??
            json['approved_by_admin'] ??
            json['is_active'],
        fallback: false,
      ),
      highestQuantity: toInt(
        json['highest_quantity'] ?? chosenSegment?['retail_max_order_quantity'],
      ),
      lowestQuantity: toInt(
        json['lowest_quantity'] ??
            chosenSegment?['retail_lowest_order_quantity'],
      ),
      manufactureCompanyNameArabic:
          json['manufacture_company_name_arabic'] ??
          json['arabic_manfacturer_name'] ??
          '',
      manufactureCompanyNameEnglish:
          json['manufacture_company_name_english'] ??
          json['manfacturer_name'] ??
          '',
      nameArabic: json['name_arabic'] ?? json['arabic_name'] ?? '',
      offer: toDouble(json['offer'], fallback: offerPercent),
      primary: toBool(
        json['primary'],
        fallback: toBool(chosenSegment?['is_retail']),
      ),
      primaryPrice: toDouble(json['primary_price'], fallback: retailPrice),
      primaryStockQuantity: toInt(json['primary_stock_quantity']),
      primaryWarningQuantity: toInt(json['primary_warning_quantity']),
      secondary: toBool(
        json['secondary'],
        fallback: toBool(chosenSegment?['is_wholesale']),
      ),
      secondaryPrice: toDouble(
        json['secondary_price'],
        fallback: wholesalePrice,
      ),
      secondaryStockQuantity: toInt(json['secondary_stock_quantity']),
      secondaryWarningQuantity: toInt(json['secondary_warning_quantity']),
      superCategoryId:
          json['sup_category_id']?.toString() ??
          json['subcategory_id']?.toString() ??
          '',
      supCategoryName:
          json['sup_category_name'] ?? json['subcategory_name'] ?? '',
      quantity: toInt(json['quantity'], fallback: 1),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_english': name,
      'URL': imageUrl,
      'description': description,
      'category_id': categoryId,
      'category_name': categoryName,
      'Approved_by_admin': approvedByAdmin,
      'highest_quantity': highestQuantity,
      'lowest_quantity': lowestQuantity,
      'manufacture_company_name_arabic': manufactureCompanyNameArabic,
      'manufacture_company_name_english': manufactureCompanyNameEnglish,
      'name_arabic': nameArabic,
      'offer': offer,
      'primary': primary,
      'primary_price': primaryPrice,
      'primary_stock_quantity': primaryStockQuantity,
      'primary_warning_quantity': primaryWarningQuantity,
      'secondary': secondary,
      'secondary_price': secondaryPrice,
      'secondary_stock_quantity': secondaryStockQuantity,
      'secondary_warning_quantity': secondaryWarningQuantity,
      'sup_category_id': superCategoryId,
      'sup_category_name': supCategoryName,
      'quantity': quantity,
    };
  }
}
