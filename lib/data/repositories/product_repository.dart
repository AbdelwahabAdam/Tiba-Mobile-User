import 'package:dio/dio.dart';

import '../../core/services/api_service.dart';
import '../models/product_model.dart';

class ProductRepository {
  Future<List<ProductModel>> fetchProducts({
    int page = 1,
    int limit = 100,
    String? query,
  }) async {
    final Map<String, dynamic> params = {
      'page': page,
      'per_page': limit,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
    };

    final Response<dynamic> response = await ApiService.dio.get(
      '/products',
      queryParameters: params,
    );

    final dynamic raw = response.data;
    final List<dynamic> items =
        raw is Map<String, dynamic> && raw['items'] is List
        ? raw['items'] as List<dynamic>
        : const [];

    final List<ProductModel> products = [];

    for (final item in items) {
      if (item is! Map) continue;
      try {
        final product = ProductModel.fromJson(Map<String, dynamic>.from(item));
        if (product.approvedByAdmin) {
          products.add(product);
        }
      } catch (_) {
        // Skip malformed product payloads so one bad item does not break the whole screen.
      }
    }

    return products;
  }
}
