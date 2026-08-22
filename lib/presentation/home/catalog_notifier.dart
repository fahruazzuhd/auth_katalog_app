import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/app_exception.dart';
import '../../data/catalog/product_models.dart';
import '../../data/catalog/product_repository.dart';
import 'catalog_state.dart';

class CatalogNotifier extends Notifier<CatalogState> {
  static const pageSize = 20;
  static const debounce = Duration(milliseconds: 400);

  Timer? _debounce;
  var _requestId = 0;

  @override
  CatalogState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future<void>.microtask(loadInitial);
    return const CatalogState(isLoading: true);
  }

  void onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => loadInitial(query: value.trim()));
  }

  void submitQuery(String value) {
    _debounce?.cancel();
    loadInitial(query: value.trim());
  }

  Future<void> loadInitial({String? query}) async {
    final nextQuery = query ?? state.query;
    final id = ++_requestId;
    state = CatalogState(isLoading: true, query: nextQuery);

    try {
      final result = await _fetchPage(query: nextQuery, skip: 0);
      if (id != _requestId) return;
      state = CatalogState(
        products: result.products,
        total: result.total,
        query: nextQuery,
      );
    } on AppException catch (error) {
      if (id != _requestId) return;
      state = CatalogState(errorMessage: error.message, query: nextQuery);
    } catch (_) {
      if (id != _requestId) return;
      state = CatalogState(
        errorMessage: 'Katalog gagal dimuat.',
        query: nextQuery,
      );
    }
  }

  Future<void> refresh() async {
    final query = state.query;
    final id = ++_requestId;
    try {
      final result = await _fetchPage(query: query, skip: 0);
      if (id != _requestId) return;
      state = CatalogState(
        products: result.products,
        total: result.total,
        query: query,
      );
    } on AppException catch (error) {
      if (id != _requestId) return;
      state = CatalogState(
        products: state.products,
        total: state.total,
        query: query,
        errorMessage: error.message,
      );
    } catch (_) {
      if (id != _requestId) return;
      state = CatalogState(
        products: state.products,
        total: state.total,
        query: query,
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

    final query = state.query;
    final id = _requestId;
    state = state.copyWith(isLoadingMore: true, clearLoadMoreError: true);
    try {
      final result = await _fetchPage(
        query: query,
        skip: state.products.length,
      );
      if (id != _requestId) return;
      state = state.copyWith(
        products: [...state.products, ...result.products],
        total: result.total,
        isLoadingMore: false,
      );
    } on AppException catch (error) {
      if (id != _requestId) return;
      state = state.copyWith(
        isLoadingMore: false,
        loadMoreError: error.message,
      );
    } catch (_) {
      if (id != _requestId) return;
      state = state.copyWith(
        isLoadingMore: false,
        loadMoreError: 'Gagal memuat produk berikutnya.',
      );
    }
  }

  Future<ProductListResponse> _fetchPage({
    required String query,
    required int skip,
  }) {
    final repo = ref.read(productRepositoryProvider);
    if (query.isEmpty) {
      return repo.fetchProducts(limit: pageSize, skip: skip);
    }
    return repo.searchProducts(query: query, limit: pageSize, skip: skip);
  }
}

final catalogProvider = NotifierProvider<CatalogNotifier, CatalogState>(
  CatalogNotifier.new,
);
