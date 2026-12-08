import 'package:flutter/material.dart';
import 'main_view_model.dart';
import 'shared_app_bar.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key, required this.viewModel,
    required this.pages, required this.walletBuilder});
  final MainViewModel viewModel;
  final List<Widget> pages;
  final WidgetBuilder walletBuilder;
  static const titles = ['Pets', 'Shop', 'Expeditions', 'Achievements'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Scaffold(
        appBar: SharedAppBar(
          viewModel: viewModel, title: titles[viewModel.index],
          onWalletTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: walletBuilder),
          ),
        ),
        body: pages[viewModel.index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: viewModel.index,
          onDestinationSelected: viewModel.selectTab,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.pets), label: 'Pets'),
            NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Shop'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Expeditions'),
            NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Achievements'),
          ],
        ),
      ),
    );
  }
}