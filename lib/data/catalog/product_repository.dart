import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/error/app_exception.dart';
import '../network/dio_error_mapper.dart';
import '../network/dio_provider.dart';
import 'product_models.dart';

abstract class ProductRepository {
  Future<ProductListResponse> fetchProducts({
    int limit = 20,
    int skip = 0,
  });

  Future<ProductListResponse> searchProducts({
    required String query,
    int limit = 20,
    int skip = 0,
  });

  Future<Product> fetchProduct(int id);
}

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({required this.dio});

  final Dio dio;

  @override
  Future<ProductListResponse> fetchProducts({
    int limit = 20,
    int skip = 0,
  }) {
    return _getList(
      ApiConstants.products,
      query: {'limit': limit, 'skip': skip},
    );
  }

  @override
  Future<ProductListResponse> searchProducts({
    required String query,
    int limit = 20,
    int skip = 0,
  }) {
    return _getList(
      ApiConstants.productsSearch,
      query: {'q': query, 'limit': limit, 'skip': skip},
    );
  }

  @override
  Future<Product> fetchProduct(int id) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '${ApiConstants.products}/$id',
      );
      final body = response.data;
      if (body == null) {
        throw const ServerException('Produk gagal dimuat.');
      }
      return Product.fromJson(body);
    } on DioException catch (error) {
      throwMappedDioError(error);
    }
  }

  Future<ProductListResponse> _getList(
    String path, {
    required Map<String, dynamic> query,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      final body = response.data;
      if (body == null) {
        throw const ServerException('Katalog gagal dimuat.');
      }
      return ProductListResponse.fromJson(body);
    } on DioException catch (error) {
      throwMappedDioError(error);
    }
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(dio: ref.watch(dioProvider));
});
