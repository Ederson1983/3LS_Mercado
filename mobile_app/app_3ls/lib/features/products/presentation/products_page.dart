import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/products_controller.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final name = await _openDialog(context);
          if (name == null) return;

          await ref
              .read(productsControllerProvider.notifier)
              .create(name);
        },
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('Nenhum produto cadastrado'));
          }

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (_, i) => ListTile(
              leading: const Icon(Icons.inventory_2),
              title: Text(products[i]['name']),
              subtitle: Text(products[i]['unit'] ?? 'un'),
            ),
          );
        },
      ),
    );
  }

  Future<String?> _openDialog(BuildContext context) async {
    final ctrl = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Novo produto'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Nome do produto'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(context, ctrl.text.trim());
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
