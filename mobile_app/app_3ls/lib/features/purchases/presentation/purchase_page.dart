import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/app_card.dart';
import '../state/purchase_controller.dart';

class PurchasePage extends ConsumerStatefulWidget {
  const PurchasePage({super.key});

  @override
  ConsumerState<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends ConsumerState<PurchasePage> {
  final marketIdCtrl = TextEditingController();
  final productIdCtrl = TextEditingController();
  final qtyCtrl = TextEditingController();
  final unitPriceCtrl = TextEditingController();

  final List<Map<String, dynamic>> _items = [];

  @override
  void dispose() {
    marketIdCtrl.dispose();
    productIdCtrl.dispose();
    qtyCtrl.dispose();
    unitPriceCtrl.dispose();
    super.dispose();
  }

  double get _total => _items.fold<double>(
    0,
    (sum, it) =>
        sum + (it['quantity'] as double) * (it['unit_price'] as double),
  );

  void _addItem() {
    final marketId = int.tryParse(marketIdCtrl.text.trim());
    final pid = int.tryParse(productIdCtrl.text.trim());
    final qty = double.tryParse(qtyCtrl.text.trim().replaceAll(',', '.'));
    final price = double.tryParse(
      unitPriceCtrl.text.trim().replaceAll(',', '.'),
    );

    if (marketId == null || pid == null || qty == null || price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha Market ID, Product ID, Quantidade e Valor.'),
        ),
      );
      return;
    }

    setState(() {
      _items.add({'product_id': pid, 'quantity': qty, 'unit_price': price});
      // limpa campos do item (como no HTML)
      productIdCtrl.clear();
      qtyCtrl.clear();
      unitPriceCtrl.clear();
    });
  }

  Future<void> _savePurchase() async {
    final marketId = int.tryParse(marketIdCtrl.text.trim());
    if (marketId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Market ID inválido')));
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos 1 item.')),
      );
      return;
    }

    final purchasedAt = DateTime.now().toIso8601String().substring(0, 10);

    await ref
        .read(purchaseControllerProvider.notifier)
        .save(marketId: marketId, purchasedAt: purchasedAt, items: _items);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(purchaseControllerProvider);

    ref.listen(purchaseControllerProvider, (prev, next) {
      next.whenOrNull(
        data: (_) {
          if (prev?.isLoading == true && mounted) {
            setState(() => _items.clear());
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Compra salva ✅')));
          }
        },
        error: (e, _) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro: $e'))),
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('🛒 Controle de Compras')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Card: Adicionar Produto
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Adicionar Produto',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: marketIdCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Market ID (ex: 1)',
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: productIdCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Product ID (ex: 3)',
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantidade',
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: unitPriceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Valor unitário (R\$)',
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addItem,
                        child: const Text('Adicionar Produto'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Card: Lista de Compras
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lista de Compras',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Nenhum item adicionado ainda.'),
                      )
                    else
                      Column(
                        children: [
                          for (int i = 0; i < _items.length; i++)
                            _LineItem(
                              index: i,
                              item: _items[i],
                              onRemove: () {
                                setState(() => _items.removeAt(i));
                              },
                            ),
                        ],
                      ),

                    const SizedBox(height: 12),

                    // Total (igual ao HTML)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'R\$ ${_total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state.isLoading ? null : _savePurchase,
                        child: state.isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Salvar Compra'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Grid de ações extras (2 colunas)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 600;
                  return GridView.count(
                    crossAxisCount: isWide ? 2 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 3.2,
                    children: const [
                      _QuickCard(icon: '🏬', label: 'Comparar Mercados'),
                      _QuickCard(icon: '📊', label: 'Relatórios Mensais'),
                      _QuickCard(icon: '📈', label: 'Resumo Anual'),
                      _QuickCard(icon: '📦', label: 'Histórico'),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineItem extends StatelessWidget {
  const _LineItem({
    required this.index,
    required this.item,
    required this.onRemove,
  });

  final int index;
  final Map<String, dynamic> item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pid = item['product_id'];
    final qty = item['quantity'] as double;
    final price = item['unit_price'] as double;
    final subtotal = qty * price;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Produto #$pid (${qty.toString()} un)',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            Text(
              'R\$ ${subtotal.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.close),
              tooltip: 'Remover',
            ),
          ],
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
