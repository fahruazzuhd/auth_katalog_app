import '../../core/error/app_exception.dart';
import '../../data/catalog/product_models.dart';

class CatalogState {
  const CatalogState({
    this.products = const [],
    this.total = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.failure,
    this.loadMoreFailure,
    this.query = '',
  });

  final List<Product> products;
  final int total;
  final bool isLoading;
  final bool isLoadingMore;
  final AppException? failure;
  final AppException? loadMoreFailure;
  final String query;

  String? get errorMessage => failure?.message;

  String? get loadMoreError => loadMoreFailure?.message;

  bool get hasMore => products.length < total;

  bool get isEmpty => !isLoading && failure == null && products.isEmpty;

  CatalogState copyWith({
    List<Product>? products,
    int? total,
    bool? isLoading,
    bool? isLoadingMore,
    AppException? failure,
    AppException? loadMoreFailure,
    String? query,
    bool clearError = false,
    bool clearLoadMoreError = false,
  }) {
    return CatalogState(
      products: products ?? this.products,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      failure: clearError ? null : (failure ?? this.failure),
      loadMoreFailure:
          clearLoadMoreError ? null : (loadMoreFailure ?? this.loadMoreFailure),
      query: query ?? this.query,
    );
  }
}
