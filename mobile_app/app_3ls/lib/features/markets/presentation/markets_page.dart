import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/markets_controller.dart';
import 'package:go_router/go_router.dart';

class MarketsPage extends ConsumerWidget {
  const MarketsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(marketsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mercados'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () => context.go('/purchase'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await _openDialog(context);
          if (result == null) return;

          await ref
              .read(marketsControllerProvider.notifier)
              .create(result['name']!, result['address']);
        },
        child: const Icon(Icons.add),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (markets) {
          if (markets.isEmpty) {
            return const Center(child: Text('Nenhum mercado cadastrado'));
          }

          return ListView.separated(
            itemCount: markets.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final market = markets[i];
              return ListTile(
                onTap: () {
                  final id = market['id'] as int;
                  final name = market['name'] as String;
                  context.go('/markets/$id/prices?name=$name');
                },
                title: Text(market['name']),
                subtitle: Text(market['address'] ?? ''),
                leading: const Icon(Icons.store),
              );
            },
          );
        },
      ),
    );
  }

  Future<Map<String, String>?> _openDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    return showDialog<Map<String, String>>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Novo mercado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Endereço'),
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
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(context, {
                'name': nameCtrl.text.trim(),
                'address': addressCtrl.text.trim(),
              });
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
