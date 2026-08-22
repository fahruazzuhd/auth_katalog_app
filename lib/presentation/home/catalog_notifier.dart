import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/app_exception.dart';
import '../../data/catalog/product_repository.dart';
import 'catalog_state.dart';

class CatalogNotifier extends Notifier<CatalogState> {
  static const pageSize = 20;

  @override
  CatalogState build() {
    Future<void>.microtask(loadInitial);
    return const CatalogState(isLoading: true);
  }

  Future<void> loadInitial() async {
    state = const CatalogState(isLoading: true);
    try {
      final result = await ref.read(productRepositoryProvider).fetchProducts(
            limit: pageSize,
            skip: 0,
          );
      state = CatalogState(
        products: result.products,
        total: result.total,
      );
    } on AppException catch (error) {
      state = CatalogState(errorMessage: error.message);
    } catch (_) {
      state = const CatalogState(errorMessage: 'Katalog gagal dimuat.');
    }
  }

  Future<void> refresh() async {
    try {
      final result = await ref.read(productRepositoryProvider).fetchProducts(
            limit: pageSize,
            skip: 0,
          );
      state = CatalogState(
        products: result.products,
        total: result.total,
      );
    } on AppException catch (error) {
      state = CatalogState(
        products: state.products,
        total: state.total,
        errorMessage: error.message,
      );
    } catch (_) {
      state = CatalogState(
        products: state.products,
        total: state.total,
        errorMessage: 'Katalog gagal dimuat.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.errorMessage != null ||
        state.loadMoreError != null) {
      return;
    }

    state = state.copyWith(isLoadingMore: true, clearLoadMoreError: true);
    try {
      final result = await ref.read(productRepositoryProvider).fetchProducts(
            limit: pageSize,
            skip: state.products.length,
          );
      state = state.copyWith(
        products: [...state.products, ...result.products],
        total: result.total,
        isLoadingMore: false,
      );
    } on AppException catch (error) {
      state = state.copyWith(
        isLoadingMore: false,
        loadMoreError: error.message,
      );
    } catch (_) {
      state = state.copyWith(
        isLoadingMore: false,
        loadMoreError: 'Gagal memuat produk berikutnya.',
      );
    }
  }
}

final catalogProvider = NotifierProvider<CatalogNotifier, CatalogState>(
  CatalogNotifier.new,
);
