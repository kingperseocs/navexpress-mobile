import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

final productsApiProvider = Provider<ProductsApi>((ref) => ProductsApi(ref.watch(dioProvider)));

class ProductsApi {
  const ProductsApi(this._dio);

  final Dio _dio;

  /// Creates a product in the POS. Throws [ApiException] with the reason
  /// when it can't be done.
  Future<void> register(
    String token, {
    required String barcode,
    required String name,
    required int categoryId,
    required String price,
    Uint8List? photo,
  }) => apiCall(
    () => _dio.post<Map<String, dynamic>>(
      '/products',
      data: FormData.fromMap({
        'barcode': barcode,
        'name': name,
        'categoryId': categoryId,
        'priceSale': price,
        if (photo != null) 'photo': MultipartFile.fromBytes(photo, filename: 'photo.jpg'),
      }),
      options: Options(
        contentType: Headers.multipartFormDataContentType,
        headers: {'Authorization': 'Bearer $token'},
      ),
    ),
  );
}
