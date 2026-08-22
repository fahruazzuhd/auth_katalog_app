import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog/product_models.dart';
import '../../data/catalog/product_repository.dart';

class ProductDetailNotifier extends FamilyAsyncNotifier<Product, int> {
  @override
  Future<Product> build(int productId) {
    return ref.read(productRepositoryProvider).fetchProduct(productId);
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(
      () => ref.read(productRepositoryProvider).fetchProduct(arg),
    );
  }
}

final productDetailProvider =
    AsyncNotifierProvider.family<ProductDetailNotifier, Product, int>(
      ProductDetailNotifier.new,
    );
