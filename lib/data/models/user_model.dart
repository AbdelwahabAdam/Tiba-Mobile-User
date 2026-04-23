class UserModel {
  final String id;
  final String name;
  final String email;
  final String? deviceToken;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.deviceToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String id) {
    return UserModel(
      id: id,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      deviceToken: json['deviceToken'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'deviceToken': deviceToken,
    };
  }
}
