
import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/models/Pet&Time/pet.dart';
import 'pet_view_model.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({
    super.key,
    required this.viewModel,
  });

  final PetViewModel viewModel;

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  PetViewModel get vm => widget.viewModel;

  // State presentasi untuk gambar aktivitas pet.
  String? _activePetId;
  String _activePetActivity = 'normal';

  @override
  void initState() {
    super.initState();
    vm.addListener(_showMessage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      vm.load();
    });
  }

  @override
  void dispose() {
    vm.removeListener(_showMessage);
    super.dispose();
  }

  void _showMessage() {
    if (!mounted) return;

    final message = vm.message ?? vm.error;
    if (message == null || message.isEmpty) return;

    vm.clearMessage();
    vm.clearError();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  // Menentukan gambar berdasarkan jenis dan aktivitas pet.
  String _petImage(
    PetType type, {
    String activity = 'normal',
  }) {
    final petType = switch (type) {
      PetType.python => 'python',
      PetType.css => 'css',
      PetType.java => 'java',
    };

    return 'assets/images/pets/$petType/$activity.webp';
  }

  // Mengatur pergantian gambar selama aksi berlangsung.
  Future<void> _runPetActivity({
    required String petId,
    required String activity,
    required Future<void> Function() action,
  }) async {
    setState(() {
      _activePetId = petId;
      _activePetActivity = activity;
    });

    try {
      await action();

      // Memberikan sedikit waktu agar gambar aktivitas terlihat.
      await Future.delayed(const Duration(milliseconds: 900));
    } finally {
      if (mounted && _activePetId == petId) {
        setState(() {
          _activePetId = null;
          _activePetActivity = 'normal';
        });
      }
    }
  }

  String _stageLabel(PetStage stage) => switch (stage) {
        PetStage.bayi => 'Bayi',
        PetStage.remaja => 'Remaja',
        PetStage.dewasa => 'Dewasa',
      };

  String _statusLabel(PetStatus status) => switch (status) {
        PetStatus.healthy => 'Sehat',
        PetStatus.hungry => 'Lapar',
        PetStatus.tired => 'Lelah',
        PetStatus.sick => 'Sakit',
      };

  Color _statusColor(PetStatus status) => switch (status) {
        PetStatus.healthy => Colors.green,
        PetStatus.hungry => Colors.orange,
        PetStatus.tired => Colors.blue,
        PetStatus.sick => Colors.red,
      };

  String _typeLabel(PetType type) => switch (type) {
        PetType.python => 'Python',
        PetType.css => 'CSS',
        PetType.java => 'Java',
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return ColoredBox(
          color: const Color(0xFFFFF9E9),
          child: SafeArea(
            child: vm.pets.isEmpty
                ? _emptyState()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _petSelector(),
                      const SizedBox(height: 18),
                      _petDisplay(),
                      const SizedBox(height: 20),
                      _petStats(),
                      const SizedBox(height: 20),
                      _actionButtons(),
                      const SizedBox(height: 12),
                      _timeAndAdoptButtons(),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _petSelector() {
    return SizedBox(
      height: 105,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final pet in vm.pets)
            GestureDetector(
              onTap: () => vm.selectPet(pet.id),
              child: Container(
                width: 112,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: vm.selectedPetId == pet.id
                      ? const Color(0xFFDDF1FA)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: vm.selectedPetId == pet.id
                        ? const Color(0xFF75B8D8)
                        : const Color(0xFFE7DCC8),
                    width: vm.selectedPetId == pet.id ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Image.asset(
                        _petImage(pet.type),
                        fit: BoxFit.contain,
                      ),
                    ),
                    Text(
                      pet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (vm.canAdopt)
            GestureDetector(
              onTap: _showAdoptDialog,
              child: Container(
                width: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DE),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFDCC9A6),
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add,
                      size: 35,
                      color: Colors.brown,
                    ),
                    Text(
                      'Adopsi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _petDisplay() {
    final pet = vm.selectedPet;
    if (pet == null) return const SizedBox.shrink();

    final onExpedition = vm.isOnExpedition(pet.id);

    final activity = _activePetId == pet.id
        ? _activePetActivity
        : 'normal';

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFE9B9),
                Color(0xFFFFF5D9),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              Wrap(
                spacing: 8,
                children: [
                  _infoChip(
                    _statusLabel(pet.status),
                    _statusColor(pet.status),
                    Icons.favorite,
                  ),
                  _infoChip(
                    onExpedition ? 'Ekspedisi' : 'Di Rumah',
                    Colors.blue,
                    onExpedition ? Icons.explore : Icons.home,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 230,
                child: Image.asset(
                  _petImage(
                    pet.type,
                    activity: activity,
                  ),
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                pet.name,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF765039),
                ),
              ),
              Text(
                '${_stageLabel(pet.stage)} • Umur: ${pet.age} Jam • ${pet.carePoints} CP',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF856D54),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _typeLabel(pet.type),
                style: const TextStyle(
                  color: Color(0xFF9B8064),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoChip(
    String label,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _petStats() {
    final pet = vm.selectedPet;
    if (pet == null) return const SizedBox.shrink();

    return Column(
      children: [
        _statBar(
          'Lapar',
          pet.hunger,
          Icons.restaurant,
          const Color(0xFFF3BD4F),
          const Color(0xFFFFE9B5),
        ),
        const SizedBox(height: 12),
        _statBar(
          'Senang',
          pet.happiness,
          Icons.favorite,
          const Color(0xFFE879A0),
          const Color(0xFFF8D1DF),
        ),
        const SizedBox(height: 12),
        _statBar(
          'Energi',
          pet.energy,
          Icons.bolt,
          const Color(0xFF50B9C9),
          const Color(0xFFD1F0F2),
        ),
      ],
    );
  }

  Widget _statBar(
    String label,
    int value,
    IconData icon,
    Color foreground,
    Color background,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 105,
          child: Row(
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 17,
              backgroundColor: background,
              color: foreground,
            ),
          ),
        ),
        SizedBox(
          width: 65,
          child: Text(
            '$value / 100',
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionButtons() {
    final pet = vm.selectedPet;
    if (pet == null) return const SizedBox.shrink();

    final unavailable = vm.isProcessing ||
        vm.isOnExpedition(pet.id);

    return Row(
      children: [
        Expanded(
          child: _actionButton(
            label: 'Makan',
            icon: Icons.restaurant,
            color: const Color(0xFFFFCF5C),
            onPressed: unavailable ? null : _showFoodOptions,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _actionButton(
            label: 'Main',
            icon: Icons.sports_basketball,
            color: const Color(0xFFF18BAF),
            onPressed: unavailable
                ? null
                : () => vm.playPet(pet.id),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _actionButton(
            label: 'Tidur',
            icon: Icons.nightlight_round,
            color: const Color(0xFFAA8CE0),
            onPressed: unavailable
                ? null
                : () => unawaited(
                      _runPetActivity(
                        petId: pet.id,
                        activity: 'sleeping',
                        action: () => vm.sleepPet(pet.id),
                      ),
                    ),
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: const Color(0xFF59452F),
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 25),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeAndAdoptButtons() {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: vm.isProcessing ? null : vm.skipTime,
            icon: const Icon(Icons.skip_next),
            label: const Text('Lompat 1 Jam'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF65C6BB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
        if (vm.canAdopt) ...[
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: _showAdoptDialog,
              icon: const Icon(Icons.pets),
              label: const Text('Adopsi'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE99A55),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.pets,
              size: 75,
              color: Color(0xFFD5B58D),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum punya peliharaan!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF765039),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ayo adopsi teman pertamamu dan mulai merawatnya.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _showAdoptDialog,
              icon: const Icon(Icons.add),
              label: const Text('Adopsi Peliharaan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFoodOptions() async {
    final pet = vm.selectedPet;
    if (pet == null) return;

    const foods = [
      ('biskuit', 'Biskuit', Icons.bakery_dining),
      ('ikan', 'Ikan', Icons.set_meal),
      ('obat', 'Obat', Icons.medical_services),
      ('vitamin', 'Vitamin', Icons.medication),
    ];

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFFF9E9),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih makanan atau kebutuhan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                for (final food in foods)
                  ListTile(
                    leading: Icon(food.$3),
                    title: Text(food.$2),
                    trailing: Text(
                      '×${vm.inventoryCount(food.$1)}',
                    ),
                    enabled: vm.inventoryCount(food.$1) > 0 &&
                        !vm.isProcessing,
                    onTap: () {
                      Navigator.pop(context);

                      unawaited(
                        _runPetActivity(
                          petId: pet.id,
                          activity: 'eating',
                          action: () => vm.feedPet(
                            petId: pet.id,
                            itemId: food.$1,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAdoptDialog() async {
    final nameController = TextEditingController();
    var selectedType = PetType.python;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Adopsi Peliharaan'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    maxLength: 12,
                    decoration: const InputDecoration(
                      labelText: 'Nama peliharaan',
                      hintText: 'Masukkan nama',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PetType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Jenis peliharaan',
                    ),
                    items: [
                      for (final type in PetType.values)
                        DropdownMenuItem(
                          value: type,
                          child: Text(_typeLabel(type)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedType = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Biaya adopsi: 150 koin',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;

                    Navigator.pop(dialogContext);
                    vm.adoptPet(
                      name: name,
                      type: selectedType,
                    );
                  },
                  child: const Text('Adopsi'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }
}