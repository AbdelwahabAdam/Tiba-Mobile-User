import 'package:dio/dio.dart';

import '../../core/services/api_service.dart';
import '../models/category_model.dart';
import '../models/sub_category_model.dart';

class CategoryRepository {
  Future<List<CategoryModel>> fetchCategories({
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
      '/categories',
      queryParameters: params,
    );

    final dynamic raw = response.data;
    final List<dynamic> items =
        raw is Map<String, dynamic> && raw['items'] is List
        ? raw['items'] as List<dynamic>
        : const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(CategoryModel.fromJson)
        .where((c) => c.approvedByAdmin)
        .toList();
  }

  Future<List<SubCategoryModel>> fetchSubCategories({
    required String categoryId,
    int page = 1,
    int limit = 100,
  }) async {
    final Response<dynamic> response = await ApiService.dio.get(
      '/subcategories',
      queryParameters: {
        'category_id': categoryId,
        'page': page,
        'per_page': limit,
      },
    );

    final dynamic raw = response.data;
    final List<dynamic> items =
        raw is Map<String, dynamic> && raw['items'] is List
        ? raw['items'] as List<dynamic>
        : const [];

    return items
        .whereType<Map<String, dynamic>>()
        .map(SubCategoryModel.fromJson)
        .where((s) => s.approvedByAdmin)
        .toList();
  }
}
