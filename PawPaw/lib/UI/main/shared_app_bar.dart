import 'package:flutter/material.dart';
import 'main_view_model.dart';

class SharedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SharedAppBar({super.key, required this.viewModel,
    required this.title, required this.onWalletTap});
  final MainViewModel viewModel;
  final String title;
  final VoidCallback onWalletTap;
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => AppBar(
        title: Text(title),
        actions: [
          ActionChip(
            key: const ValueKey('coin-chip'),
            avatar: const Icon(Icons.monetization_on_outlined),
            label: Text('${viewModel.balance}'),
            onPressed: onWalletTap,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: Text('Jam ${viewModel.hour}',
                key: const ValueKey('shared-hour'))),
          ),
        ],
      ),
    );
  }
}