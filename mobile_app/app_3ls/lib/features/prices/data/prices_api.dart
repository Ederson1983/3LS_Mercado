import 'package:dio/dio.dart';

class PricesApi {
  PricesApi(this._dio);
  final Dio _dio;

  Future<List<dynamic>> listByMarket(int marketId) async {
    final res = await _dio.get('/markets/$marketId/prices');
    return res.data['data'];
  }

  Future<void> upsert(int marketId, int productId, double price) async {
    await _dio.post('/markets/$marketId/prices', data: {
      'product_id': productId,
      'price': price,
    });
  }
}
