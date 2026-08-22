import '../../data/catalog/product_models.dart';

class CatalogState {
  const CatalogState({
    this.products = const [],
    this.total = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.loadMoreError,
    this.query = '',
  });

  final List<Product> products;
  final int total;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final String? loadMoreError;
  final String query;

  bool get hasMore => products.length < total;

  bool get isEmpty =>
      !isLoading && errorMessage == null && products.isEmpty;

  CatalogState copyWith({
    List<Product>? products,
    int? total,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    String? loadMoreError,
    String? query,
    bool clearError = false,
    bool clearLoadMoreError = false,
  }) {
    return CatalogState(
      products: products ?? this.products,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
      query: query ?? this.query,
    );
  }
}
