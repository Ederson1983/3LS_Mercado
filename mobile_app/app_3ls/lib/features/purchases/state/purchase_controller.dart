import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dio_provider.dart';
import '../data/purchases_api.dart';

final purchasesApiProvider = Provider<PurchasesApi>((ref) {
  return PurchasesApi(ref.watch(dioProvider));
});

final purchaseControllerProvider =
    StateNotifierProvider<PurchaseController, AsyncValue<void>>((ref) {
  return PurchaseController(ref.watch(purchasesApiProvider));
});

class PurchaseController extends StateNotifier<AsyncValue<void>> {
  PurchaseController(this._api) : super(const AsyncData(null));
  final PurchasesApi _api;

  Future<void> save({
    required int marketId,
    required String purchasedAt,
    required List<Map<String, dynamic>> items,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _api.createPurchase(
        marketId: marketId,
        purchasedAt: purchasedAt,
        items: items,
      );
    });
  }
}
