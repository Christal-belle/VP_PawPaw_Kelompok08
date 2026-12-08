import 'package:flutter/material.dart';
import '../../domain/models/Shop&Wallet/item.dart';
import '../../domain/models/Shop&Wallet/shop_rules.dart';
import 'shop_view_model.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.viewModel});

  final ShopViewModel viewModel;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ShopViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load(vm.open);
    });
  }

  Future<void> _load(Future<void> Function() action) async {
    await action();

    if (!mounted || vm.catalogError == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(vm.catalogError!)),
    );
  }

  Future<void> _showResult(Future<String?> action) async {
    final message = await action;

    if (!mounted || message == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  IconData _icon(ItemType type) => switch (type) {
    ItemType.food => Icons.restaurant,
    ItemType.medicine => Icons.medical_services_outlined,
    ItemType.supplement => Icons.bolt,
    ItemType.toy => Icons.sports_soccer,
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Toko peliharaan',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const Text(
              'Pilih kebutuhan untuk merawat peliharaanmu.',
            ),

            const Text(
              'Harga berubah ±10% setiap katalog dimuat.',
            ),

            if (vm.catalog.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: vm.busy
                      ? null
                      : () => _load(vm.loadCatalog),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Muat ulang harga'),
                ),
              ),

            const SizedBox(height: 12),

            if (vm.loading || vm.buying) ...[
              const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  vm.loading
                      ? 'Memuat katalog...'
                      : 'Memproses pembelian...',
                ),
              ),
            ],

            if (vm.catalogError != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vm.catalogError!),
                      TextButton(
                        onPressed: vm.busy
                            ? null
                            : () => _load(vm.loadCatalog),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),

            if (vm.canRetryPurchase)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Toko sedang sibuk, coba lagi'),
                      TextButton(
                        onPressed: vm.busy
                            ? null
                            : () => _showResult(vm.retryPurchase()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),

            for (final item in vm.catalog)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(_icon(item.type)),
                        title: Text(item.name),
                        subtitle: Text(
                          '${item.price} koin · ${item.effect}',
                        ),
                      ),

                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          DropdownButton<int>(
                            key: ValueKey('quantity-${item.id}'),
                            value: vm.quantity(item.id),
                            onChanged: vm.busy
                                ? null
                                : (value) {
                              if (value != null) {
                                vm.setQuantity(item.id, value);
                              }
                            },
                            items: [
                              for (
                              var i = ShopRules.minQuantity;
                              i <= ShopRules.maxQuantity;
                              i++
                              )
                                DropdownMenuItem(
                                  value: i,
                                  child: Text('×$i'),
                                ),
                            ],
                          ),

                          Text(
                            'Total ${item.price * vm.quantity(item.id)} koin',
                          ),

                          FilledButton(
                            key: ValueKey('buy-${item.id}'),
                            onPressed: vm.busy
                                ? null
                                : () => _showResult(vm.buy(item)),
                            child: const Text('Beli'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: Text(
                    'Inventory',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${vm.totalItems}/${vm.capacity}',
                  key: const ValueKey('inventory-capacity'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            LinearProgressIndicator(
              value: vm.totalItems / vm.capacity,
            ),

            if (vm.inventory.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tas kosong'),
              ),

            for (final entry in vm.inventory)
              Card(
                child: ListTile(
                  leading: Icon(_icon(entry.item.type)),
                  title: Text(
                    '${entry.item.name} ×${entry.quantity}',
                  ),
                  subtitle: Text(
                    'Harga jual barang berikutnya: '
                        '${entry.item.sellPrice} koin',
                  ),

                  trailing: OutlinedButton(
                    key: ValueKey('sell-${entry.item.id}'),
                    onPressed: vm.busy
                        ? null
                        : () => _showResult(
                      vm.sell(entry.item.id),
                    ),
                    child: const Text('Jual'),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}