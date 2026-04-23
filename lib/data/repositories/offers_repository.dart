import 'package:dio/dio.dart';

import '../../core/services/api_service.dart';
import '../models/offer_model.dart';

class OffersRepository {
  Future<List<OffersModel>> fetchOffers({int page = 1, int limit = 50}) async {
    final Response<dynamic> response = await ApiService.dio.get(
      '/offers',
      queryParameters: {'page': page, 'per_page': limit},
    );

    final dynamic raw = response.data;
    final List<dynamic> items =
        raw is Map<String, dynamic> && raw['items'] is List
        ? raw['items'] as List<dynamic>
        : const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(OffersModel.fromJson)
        .where((o) => o.approvedByAdmin)
        .toList();
  }

  Future<List<BannerModel>> fetchBanners() async {
    final Response<dynamic> response = await ApiService.authDio.get('/banners');
    final dynamic raw = response.data;
    final List<dynamic> items = raw is List ? raw : const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(BannerModel.fromJson)
        .where((b) => b.approvedByAdmin)
        .toList();
  }
}
