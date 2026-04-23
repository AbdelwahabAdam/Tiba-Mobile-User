class OffersModel {
  final String id;
  final String name;
  final String nameArabic;
  final String title;
  final String body;
  final String imageUrl;
  final String date;
  final bool approvedByAdmin;

  OffersModel({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.date,
    this.approvedByAdmin = false,
  });

  // Factory method to create an instance from JSON
  factory OffersModel.fromJson(Map<String, dynamic> json, [String? id]) {
    bool parseBool(dynamic value, {bool fallback = false}) {
      if (value == null) return fallback;
      if (value is bool) return value;
      if (value is num) return value != 0;
      final normalized = value.toString().trim().toLowerCase();
      if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
        return true;
      }
      if (normalized == 'false' || normalized == '0' || normalized == 'no') {
        return false;
      }
      return fallback;
    }

    return OffersModel(
      id: (id ?? json['id']?.toString() ?? ''),
      name: json['name'] ?? json['title'] ?? '',
      nameArabic: json['name_arabic'] ?? '',
      title: json['title'] ?? json['name'] ?? '',
      body: json['body'] ?? json['description'] ?? '',
      imageUrl: json['URL'] ?? json['image_url'] ?? '',
      date: json['date'] ?? json['start_date'] ?? '',
      approvedByAdmin: parseBool(
        json['Approved_by_admin'] ??
            json['approved_by_admin'] ??
            json['is_active'],
        fallback: false,
      ),
    );
  }

  // Method to convert the object to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'name_arabic': nameArabic,
      'title': title,
      'body': body,
      'URL': imageUrl,
      'date': date,
      'Approved_by_admin': approvedByAdmin,
    };
  }
}

class BannerModel {
  final String id;
  final String name;
  final String imageUrl;
  final String date;
  final bool approvedByAdmin;

  BannerModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.date,
    this.approvedByAdmin = false,
  });

  // Factory method to create an instance from JSON
  factory BannerModel.fromJson(Map<String, dynamic> json, [String? id]) {
    bool parseBool(dynamic value, {bool fallback = false}) {
      if (value == null) return fallback;
      if (value is bool) return value;
      if (value is num) return value != 0;
      final normalized = value.toString().trim().toLowerCase();
      if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
        return true;
      }
      if (normalized == 'false' || normalized == '0' || normalized == 'no') {
        return false;
      }
      return fallback;
    }

    return BannerModel(
      id: (id ?? json['id']?.toString() ?? ''),
      name: json['name'] ?? json['title'] ?? '',
      imageUrl: json['URL'] ?? json['image_url'] ?? '',
      date: json['date'] ?? json['created_at'] ?? '',
      approvedByAdmin: parseBool(
        json['Approved_by_admin'] ??
            json['approved_by_admin'] ??
            json['is_active'],
        fallback: false,
      ),
    );
  }

  // Method to convert the object to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'URL': imageUrl,
      'date': date,
      'Approved_by_admin': approvedByAdmin,
    };
  }

  @override
  String toString() {
    return 'BannerModel{id: $id, name: $name, imageUrl: $imageUrl, date: $date, approvedByAdmin: $approvedByAdmin}';
  }
}
