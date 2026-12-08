import 'package:flutter/material.dart';

import '../../../domain/models/Expeditions&Achievements/achievement_model.dart';
import 'achievement_view_model.dart';

class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key, required this.viewModel});

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final items = viewModel.achievements;
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) => _AchievementTile(item: items[i]),
        );
      },
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.item});

  final Achievement item;

  @override
  Widget build(BuildContext context) {
    final unlocked = item.isUnlocked;
    return Card(
      child: ListTile(
        leading: Icon(
          unlocked ? Icons.emoji_events : Icons.lock_outline,
          color: unlocked ? Colors.amber : Colors.grey,
        ),
        title: Text(item.name),
        subtitle: Text(
          unlocked ? 'Terbuka pada Hour ${item.unlockedAtHour}' : 'Terkunci',
        ),
        trailing: Text('+${item.reward} koin'),
      ),
    );
  }
}
