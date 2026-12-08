import 'package:flutter/material.dart';

import '../../../domain/models/Expeditions&Achievements/destination_model.dart';
import '../../../domain/models/Expeditions&Achievements/expedition_model.dart';
import '../../../domain/models/Expeditions&Achievements/pending_reward_model.dart';
import '../../../domain/models/Pet&Time/pet.dart';
import 'expedition_view_model.dart';

class ExpeditionScreen extends StatefulWidget {
  const ExpeditionScreen({super.key, required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen> {
  ExpeditionViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.addListener(_showMessage);
    // FR-EKS-01: muat destinasi saat layar dibuka.
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.loadDestinations());
  }

  @override
  void dispose() {
    vm.removeListener(_showMessage);
    super.dispose();
  }

  void _showMessage() {
    final msg = vm.message;
    if (msg == null || !mounted) return;
    vm.clearMessage();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _stageLabel(PetStage s) => switch (s) {
    PetStage.bayi => 'Bayi',
    PetStage.remaja => 'Remaja',
    PetStage.dewasa => 'Dewasa',
  };

  String _petName(String petId) {
    for (final p in vm.pets) {
      if (p.id == petId) return p.name;
    }
    return petId;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _petSelector(),
            const SizedBox(height: 16),
            Text('Destinasi', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _destinationSection(),
            const SizedBox(height: 16),
            Text(
              'Sedang berekspedisi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _runningSection(),
            const SizedBox(height: 16),
            Text(
              'Hadiah menunggu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _rewardSection(),
          ],
        );
      },
    );
  }

  Widget _petSelector() {
    if (vm.pets.isEmpty) return const Text('Belum ada peliharaan');
    return DropdownButton<String>(
      isExpanded: true,
      value: vm.selectedPetId,
      items: [
        for (final p in vm.pets)
          DropdownMenuItem(value: p.id, child: Text(p.name)),
      ],
      onChanged: (id) {
        if (id != null) vm.selectPet(id);
      },
    );
  }

  Widget _destinationSection() {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null) {
      return Column(
        children: [
          Text(vm.error!),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: vm.loadDestinations,
            child: const Text('Retry'),
          ),
        ],
      );
    }
    return Column(
      children: [for (final d in vm.destinations) _destinationCard(d)],
    );
  }

  Widget _destinationCard(Destination d) {
    return Card(
      child: ListTile(
        title: Text(d.name),
        subtitle: Text(
          '${d.hours} jam • Energi min ${d.minEnergy} (−${d.energyCost}) • '
          '${_stageLabel(d.minStage)} • ${d.coinMin}–${d.coinMax} koin',
        ),
        trailing: ElevatedButton(
          onPressed: vm.isDeparting ? null : () => vm.depart(d),
          child: const Text('Depart'),
        ),
      ),
    );
  }

  Widget _runningSection() {
    if (vm.running.isEmpty) return const Text('Tidak ada ekspedisi berjalan');
    return Column(children: [for (final e in vm.running) _runningTile(e)]);
  }

  Widget _runningTile(Expedition e) {
    return ListTile(
      title: Text('${_petName(e.petId)} → ${e.destinationName}'),
      subtitle: Text('Sisa ${vm.hoursLeft(e)} jam'),
    );
  }

  Widget _rewardSection() {
    if (vm.pendingRewards.isEmpty) return const Text('Tidak ada hadiah');
    return Column(
      children: [for (final r in vm.pendingRewards) _rewardTile(r)],
    );
  }

  Widget _rewardTile(PendingReward r) {
    return ListTile(
      title: Text('Hadiah ekspedisi ${r.destinationName}'),
      subtitle: Text(_petName(r.petId)),
      trailing: ElevatedButton(
        onPressed: vm.isClaiming(r.id) ? null : () => vm.claim(r.id),
        child: const Text('Claim'),
      ),
    );
  }
}
