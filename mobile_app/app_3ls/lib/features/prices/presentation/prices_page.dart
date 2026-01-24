import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/prices_controller.dart';

class PricesPage extends ConsumerWidget {
  const PricesPage({
    super.key,
    required this.marketId,
    required this.marketName,
  });

  final int marketId;
  final String marketName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pricesControllerProvider(marketId));

    return Scaffold(
      appBar: AppBar(title: Text('Preços - $marketName')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await _openDialog(context);
          if (result == null) return;

          final productId = int.parse(result['productId']!);
          final price = double.parse(result['price']!.replaceAll(',', '.'));

          await ref
              .read(pricesControllerProvider(marketId).notifier)
              .setPrice(productId, price);
        },
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum preço cadastrado.\nToque no + para adicionar.',
              ),
            );
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final mp = items[i];
              final product = (mp['product'] as Map?)?.cast<String, dynamic>();
              final name = product?['name']?.toString() ?? 'Produto';
              final unit = product?['unit']?.toString() ?? 'un';
              final price = mp['price']?.toString() ?? '';

              return ListTile(
                leading: const Icon(Icons.sell),
                title: Text(name),
                subtitle: Text('Unidade: $unit'),
                trailing: Text('R\$ $price'),
              );
            },
          );
        },
      ),
    );
  }

  Future<Map<String, String>?> _openDialog(BuildContext context) async {
    final productIdCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    return showDialog<Map<String, String>>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Definir preço'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: productIdCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Product ID (ex: 1)',
              ),
            ),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Preço (ex: 12.90)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (productIdCtrl.text.trim().isEmpty) return;
              if (priceCtrl.text.trim().isEmpty) return;

              Navigator.pop(context, {
                'productId': productIdCtrl.text.trim(),
                'price': priceCtrl.text.trim(),
              });
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
