import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dio_provider.dart';
import '../data/products_api.dart';

final productsApiProvider = Provider<ProductsApi>((ref) {
  return ProductsApi(ref.watch(dioProvider));
});

final productsControllerProvider = StateNotifierProvider<
    ProductsController, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return ProductsController(ref.watch(productsApiProvider))..load();
});

class ProductsController
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  ProductsController(this._api) : super(const AsyncLoading());

  final ProductsApi _api;

  Future<void> load() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final list = await _api.list();
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    });
  }

  Future<void> create(String name) async {
    await _api.create(name: name);
    await load();
  }
}
