import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dio_provider.dart';
import '../data/markets_api.dart';

final marketsApiProvider = Provider<MarketsApi>((ref) {
  return MarketsApi(ref.watch(dioProvider));
});

final marketsControllerProvider = StateNotifierProvider<
    MarketsController, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return MarketsController(ref.watch(marketsApiProvider))..load();
});

class MarketsController
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  MarketsController(this._api) : super(const AsyncLoading());

  final MarketsApi _api;

  Future<void> load() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final list = await _api.list();
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    });
  }

  Future<void> create(String name, String? address) async {
    await _api.create(name: name, address: address);
    await load();
  }
}
