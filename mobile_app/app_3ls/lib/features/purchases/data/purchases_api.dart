import 'package:dio/dio.dart';

class PurchasesApi {
  PurchasesApi(this._dio);
  final Dio _dio;

  Future<void> createPurchase({
    required int marketId,
    required String purchasedAt, // yyyy-mm-dd
    required List<Map<String, dynamic>> items,
  }) async {
    await _dio.post('/purchases', data: {
      'market_id': marketId,
      'purchased_at': purchasedAt,
      'items': items,
    });
  }
}
