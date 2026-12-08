import 'package:flutter/material.dart';
import 'main_view_model.dart';

class AchievementBanner extends StatelessWidget {
  const AchievementBanner({super.key, required this.viewModel, required this.child});
  final MainViewModel viewModel;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final achievement = viewModel.banner;
        return Column(children: [
          if (achievement != null)
            Material(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: SafeArea(bottom: false, child: ListTile(
                leading: const Icon(Icons.emoji_events),
                title: Text('Pencapaian: ${achievement.name}'),
                subtitle: Text('+${achievement.reward} koin'),
                trailing: IconButton(onPressed: viewModel.dismissBanner,
                    icon: const Icon(Icons.close), tooltip: 'Tutup'),
              )),
            ),
          Expanded(child: child),
        ]);
      },
    );
  }
}