import 'package:dio/dio.dart';

import '../../core/services/api_service.dart';

class UserRepository {
  Future<Map<String, dynamic>> getCurrentUser() async {
    final Response<dynamic> response = await ApiService.dio.get('/auth/me');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> updateMe(Map<String, dynamic> payload) async {
    await ApiService.dio.put('/auth/me/update', data: payload);
  }

  Future<Map<String, dynamic>> getUserById(int userId) async {
    final Response<dynamic> response = await ApiService.dio.get(
      '/users/get/$userId',
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> updateUser(int userId, Map<String, dynamic> payload) async {
    await ApiService.dio.put('/users/update/$userId', data: payload);
  }
}
