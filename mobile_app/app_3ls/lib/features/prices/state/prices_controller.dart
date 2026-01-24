import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dio_provider.dart';
import '../data/prices_api.dart';

final pricesApiProvider = Provider<PricesApi>((ref) {
  return PricesApi(ref.watch(dioProvider));
});

final pricesControllerProvider = StateNotifierProvider.family<
    PricesController, AsyncValue<List<Map<String, dynamic>>>, int>((ref, marketId) {
  return PricesController(ref.watch(pricesApiProvider), marketId)..load();
});

class PricesController extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  PricesController(this._api, this.marketId) : super(const AsyncLoading());
  final PricesApi _api;
  final int marketId;

  Future<void> load() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final list = await _api.listByMarket(marketId);
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    });
  }

  Future<void> setPrice(int productId, double price) async {
    await _api.upsert(marketId, productId, price);
    await load();
  }
}
