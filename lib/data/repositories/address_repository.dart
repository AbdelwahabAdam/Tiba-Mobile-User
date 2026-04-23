import 'package:dio/dio.dart';

import '../../core/services/api_service.dart';

class AddressRepository {
  Future<List<Map<String, dynamic>>> fetchAddressesByUser({
    required int userId,
    int page = 1,
    int limit = 100,
  }) async {
    final Response<dynamic> response = await ApiService.dio.get(
      '/addresses',
      queryParameters: {'user_id': userId, 'page': page, 'per_page': limit},
    );

    final raw = response.data;
    if (raw is! Map<String, dynamic>) return const [];

    final list = raw['data'];
    if (list is! List) return const [];

    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<Map<String, dynamic>> createAddress({
    required String title,
    required String details,
    required String city,
    required double latitude,
    required double longitude,
    bool isDefault = false,
  }) async {
    final Response<dynamic> response = await ApiService.dio.post(
      '/addresses/create',
      data: {
        'title': title,
        'details': details,
        'city': city,
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'is_default': isDefault,
      },
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return Map<String, dynamic>.from(data);
    }
    return const {};
  }

  Future<void> deleteAddress(int addressId) async {
    await ApiService.dio.delete('/addresses/delete/$addressId');
  }
}
