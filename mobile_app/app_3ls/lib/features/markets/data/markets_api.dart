import 'package:dio/dio.dart';

class MarketsApi {
  MarketsApi(this._dio);
  final Dio _dio;

  Future<List<dynamic>> list() async {
    final res = await _dio.get('/markets');
    return res.data['data'];
  }

  Future<void> create({
    required String name,
    String? address,
  }) async {
    await _dio.post('/markets', data: {
      'name': name,
      'address': address,
    });
  }
}
