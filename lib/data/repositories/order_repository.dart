import 'package:dio/dio.dart';

import '../../core/services/api_service.dart';

class OrderRepository {
  Future<List<Map<String, dynamic>>> fetchOrdersByUser({
    required int userId,
    int page = 1,
    int limit = 100,
  }) async {
    final Response<dynamic> response = await ApiService.dio.get(
      '/orders',
      queryParameters: {'user_id': userId, 'page': page, 'per_page': limit},
    );

    final raw = response.data;
    if (raw is! Map<String, dynamic>) return const [];

    final list = raw['items'];
    if (list is! List) return const [];

    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<int> createOrder({
    required int userId,
    required int addressId,
    required double total,
    required List<Map<String, dynamic>> items,
    String status = 'PENDING',
  }) async {
    final Response<dynamic> response = await ApiService.dio.post(
      '/orders/create',
      data: {
        'user_id': userId,
        'address_id': addressId,
        'status': status,
        'total': total,
        'items': items,
      },
    );

    final raw = response.data;
    if (raw is Map<String, dynamic> && raw['id'] != null) {
      return int.tryParse(raw['id'].toString()) ?? 0;
    }
    return 0;
  }
}
