import 'package:dio/dio.dart';

class ProductsApi {
  ProductsApi(this._dio);
  final Dio _dio;

  Future<List<dynamic>> list() async {
    final res = await _dio.get('/products');
    return res.data['data'];
  }

  Future<void> create({
    required String name,
    String unit = 'un',
  }) async {
    await _dio.post('/products', data: {
      'name': name,
      'unit': unit,
    });
  }
}
