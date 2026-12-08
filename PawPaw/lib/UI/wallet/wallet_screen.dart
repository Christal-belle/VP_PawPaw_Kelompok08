import 'package:flutter/material.dart';
import 'wallet_view_model.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({
    super.key,
    required this.viewModel,
  });

  final WalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final transactions = vm.transactions;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dompet'),
            actions: [
              Chip(
                avatar: const Icon(
                  Icons.monetization_on_outlined,
                ),
                label: Text('${vm.balance}'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                child: Center(
                  child: Text('Jam ${vm.hour ?? "—"}'),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 40,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Saldo koin',
                        style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${vm.balance} koin',
                        key: const ValueKey('wallet-balance'),
                        style: theme.textTheme.headlineMedium
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (vm.hourError)
                ListTile(
                  title: const Text('Jam tidak dapat dimuat'),
                  trailing: TextButton(
                    onPressed: vm.refreshHour,
                    child: const Text('Retry'),
                  ),
                ),

              const SizedBox(height: 24),

              Text(
                'Riwayat transaksi',
                style: theme.textTheme.titleLarge,
              ),

              Text('${vm.historyLimit} transaksi terakhir'),

              const SizedBox(height: 8),

              if (transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Belum ada transaksi'),
                  ),
                ),

              for (final tx in transactions)
                Card(
                  child: ListTile(
                    leading: Icon(
                      tx.amount > 0
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: tx.amount > 0
                          ? Colors.green
                          : theme.colorScheme.error,
                    ),
                    title: Text(tx.description),
                    subtitle: Text('Jam ${tx.hour}'),
                    trailing: Text(
                      '${tx.amount > 0 ? '+' : ''}${tx.amount}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: tx.amount > 0
                            ? Colors.green
                            : theme.colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}