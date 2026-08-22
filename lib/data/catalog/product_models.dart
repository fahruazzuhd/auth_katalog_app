import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_models.freezed.dart';
part 'product_models.g.dart';

double _toDouble(Object? value) => (value! as num).toDouble();

double? _toDoubleOrNull(Object? value) {
  if (value == null) return null;
  return (value as num).toDouble();
}

@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String title,
    String? description,
    @JsonKey(fromJson: _toDouble) required double price,
    @JsonKey(fromJson: _toDoubleOrNull) double? rating,
    String? thumbnail,
    @Default([]) List<String> images,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}

@freezed
abstract class ProductListResponse with _$ProductListResponse {
  const factory ProductListResponse({
    required List<Product> products,
    required int total,
    required int skip,
    required int limit,
  }) = _ProductListResponse;

  factory ProductListResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductListResponseFromJson(json);
}
