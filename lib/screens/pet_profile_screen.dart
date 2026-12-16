import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/pet_models.dart';
import '../state/pet_store.dart';

class PetProfileScreen extends StatefulWidget {
  final PetStore store;

  const PetProfileScreen({super.key, required this.store});

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  static const _speciesOptions = <({String label, IconData icon})>[
    (label: 'Anjing', icon: Icons.pets_rounded),
    (label: 'Kucing', icon: Icons.pets_outlined),
    (label: 'Kelinci', icon: Icons.cruelty_free_rounded),
    (label: 'Burung', icon: Icons.flutter_dash_rounded),
    (label: 'Hamster', icon: Icons.pest_control_rodent_rounded),
    (label: 'Lainnya', icon: Icons.category_rounded),
  ];

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int totalMonths =
        (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
    if (now.day < birthDate.day) totalMonths--;
    if (totalMonths <= 0) return 'Baru lahir';
    if (totalMonths < 12) return '$totalMonths Bln';
    final years = totalMonths ~/ 12;
    final remMonths = totalMonths % 12;
    return remMonths == 0 ? '$years Thn' : '$years Thn $remMonths Bln';
  }

  void _openPetForm({int? editIndex}) {
    final existing = editIndex != null ? widget.store.pets[editIndex] : null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _PetFormSheet(
        initialPet: existing,
        speciesOptions: _speciesOptions,
        formatDate: _formatDate,
        onSave: ({
          required name,
          required species,
          required icon,
          required breed,
          required birthDate,
          required careDate,
          required isSterilized,
        }) {
          if (editIndex != null) {
            widget.store.updatePet(
              editIndex,
              name: name,
              species: species,
              icon: icon,
              breed: breed,
              birthDate: birthDate,
              careDate: careDate,
              isSterilized: isSterilized,
            );
          } else {
            widget.store.addPet(
              name: name,
              species: species,
              icon: icon,
              breed: breed,
              birthDate: birthDate,
              careDate: careDate,
              isSterilized: isSterilized,
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final pets = widget.store.pets;
        final selectedIndex = widget.store.activeIndex;
        final selectedPet = pets.isEmpty ? null : widget.store.currentPet;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text(
              'Profil Hewan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () => _openPetForm(),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primarySoft,
                    foregroundColor: AppColors.ink,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text(
                    'Tambah',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
          body: selectedPet == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(Icons.pets_rounded,
                              size: 36, color: AppColors.ink),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada hewan peliharaan',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tambahkan profil hewan pertamamu untuk mulai mencatat perawatan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.muted),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => _openPetForm(),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.ink,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Hewan Pertama',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'Pilih Hewan Peliharaan (${pets.length})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 10),

              // Horizontal Pet Switcher List
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: pets.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    if (index == pets.length) {
                      return InkWell(
                        onTap: () => _openPetForm(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 100,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tambah',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final pet = pets[index];
                    final isSelected = index == selectedIndex;

                    return InkWell(
                      onTap: () => widget.store.selectPet(index),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 132,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primarySoft
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color:
                                isSelected ? AppColors.primary : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.background
                                        : AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    pet.icon,
                                    size: 20,
                                    color: AppColors.ink,
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 11,
                                          color: AppColors.ink,
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Aktif',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pet.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  pet.species,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Hero Card Hewan Terpilih
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD859), AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            selectedPet.icon,
                            size: 36,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedPet.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${selectedPet.species} • ${selectedPet.breed}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF5C4300),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: selectedPet.isSterilized
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFFFE4E6),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      selectedPet.isSterilized
                                          ? Icons.check_circle_rounded
                                          : Icons.info_outline_rounded,
                                      size: 14,
                                      color: selectedPet.isSterilized
                                          ? const Color(0xFF166534)
                                          : const Color(0xFF9F1239),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      selectedPet.isSterilized
                                          ? 'Sudah Steril'
                                          : 'Belum Steril',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: selectedPet.isSterilized
                                            ? const Color(0xFF166534)
                                            : const Color(0xFF9F1239),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () =>
                            _openPetForm(editIndex: selectedIndex),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.background,
                          foregroundColor: AppColors.ink,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text(
                          'Edit Profil Hewan',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Detail Informasi Hewan
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Lengkap',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.pets_rounded,
                      iconColor: AppColors.ink,
                      label: 'Nama Hewan',
                      value: selectedPet.name,
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    _DetailRow(
                      icon: Icons.category_rounded,
                      iconColor: const Color(0xFF0284C7),
                      label: 'Jenis Hewan Peliharaan',
                      value: selectedPet.species,
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    _DetailRow(
                      icon: Icons.workspace_premium_rounded,
                      iconColor: const Color(0xFFD97706),
                      label: 'Ras',
                      value: selectedPet.breed,
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    _DetailRow(
                      icon: Icons.cake_rounded,
                      iconColor: const Color(0xFFE11D48),
                      label: 'Tanggal Lahir',
                      value:
                          '${_formatDate(selectedPet.birthDate)} (${_calculateAge(selectedPet.birthDate)})',
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    _DetailRow(
                      icon: Icons.favorite_rounded,
                      iconColor: const Color(0xFF16A34A),
                      label: 'Tanggal Mulai Rawat',
                      value: _formatDate(selectedPet.careDate),
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    _DetailRow(
                      icon: Icons.verified_user_rounded,
                      iconColor: selectedPet.isSterilized
                          ? const Color(0xFF166534)
                          : const Color(0xFF9F1239),
                      label: 'Status Steril',
                      value: selectedPet.isSterilized
                          ? 'Sudah Steril'
                          : 'Belum Steril',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 26,
          child: Center(
            child: Icon(icon, size: 21, color: iconColor),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PetFormSheet extends StatefulWidget {
  final PetProfile? initialPet;
  final List<({String label, IconData icon})> speciesOptions;
  final String Function(DateTime) formatDate;
  final void Function({
    required String name,
    required String species,
    required IconData icon,
    required String breed,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) onSave;

  const _PetFormSheet({
    required this.initialPet,
    required this.speciesOptions,
    required this.formatDate,
    required this.onSave,
  });

  @override
  State<_PetFormSheet> createState() => _PetFormSheetState();
}

class _PetFormSheetState extends State<_PetFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late String _species;
  late IconData _icon;
  late DateTime _birthDate;
  late DateTime _careDate;
  late bool _isSterilized;

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;
    _nameController = TextEditingController(text: pet?.name ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');
    _species = pet?.species ?? widget.speciesOptions.first.label;
    _icon = pet?.icon ?? widget.speciesOptions.first.icon;
    _birthDate = pet?.birthDate ?? DateTime(2024, 1, 1);
    _careDate = pet?.careDate ?? DateTime.now();
    _isSterilized = pet?.isSterilized ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isBirthDate}) async {
    final initial = isBirthDate ? _birthDate : _careDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isBirthDate) {
          _birthDate = picked;
        } else {
          _careDate = picked;
        }
      });
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    final breed = _breedController.text.trim();
    if (name.isEmpty) return;

    widget.onSave(
      name: name,
      species: _species,
      icon: _icon,
      breed: breed.isEmpty ? '-' : breed,
      birthDate: _birthDate,
      careDate: _careDate,
      isSterilized: _isSterilized,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialPet != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEdit ? 'Edit Profil Hewan' : 'Tambah Hewan Baru',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Nama Hewan
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Nama Hewan',
                hintText: 'Contoh: Mochi',
                prefixIcon: const Icon(Icons.pets_rounded, size: 20),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Jenis Hewan Peliharaan
            const Text(
              'Jenis Hewan Peliharaan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.speciesOptions.map((opt) {
                final selected = _species == opt.label;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(opt.icon, size: 16, color: AppColors.ink),
                      const SizedBox(width: 6),
                      Text(opt.label),
                    ],
                  ),
                  selected: selected,
                  selectedColor: AppColors.primarySoft,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _species = opt.label;
                      _icon = opt.icon;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Ras
            TextField(
              controller: _breedController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Ras',
                hintText: 'Contoh: Golden Retriever / Scottish Fold',
                prefixIcon:
                    const Icon(Icons.workspace_premium_rounded, size: 20),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Tanggal Lahir & Tanggal Rawat
            Row(
              children: [
                Expanded(
                  child: _DatePickerTile(
                    label: 'Tanggal Lahir',
                    value: widget.formatDate(_birthDate),
                    onTap: () => _pickDate(isBirthDate: true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DatePickerTile(
                    label: 'Tanggal Rawat',
                    value: widget.formatDate(_careDate),
                    onTap: () => _pickDate(isBirthDate: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Status Steril
            const Text(
              'Status Steril',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _SterilOptionTile(
                    icon: Icons.check_circle_rounded,
                    label: 'Sudah Steril',
                    selected: _isSterilized,
                    activeColor: const Color(0xFFDCFCE7),
                    activeTextColor: const Color(0xFF166534),
                    onTap: () => setState(() => _isSterilized = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SterilOptionTile(
                    icon: Icons.info_outline_rounded,
                    label: 'Belum Steril',
                    selected: !_isSterilized,
                    activeColor: const Color(0xFFFFE4E6),
                    activeTextColor: const Color(0xFF9F1239),
                    onTap: () => setState(() => _isSterilized = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(
                isEdit ? Icons.save_rounded : Icons.add_rounded,
                size: 18,
              ),
              label: Text(
                isEdit ? 'Simpan Perubahan' : 'Tambah Hewan',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SterilOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final Color activeTextColor;
  final VoidCallback onTap;

  const _SterilOptionTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.activeTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fgColor = selected ? activeTextColor : AppColors.muted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? activeTextColor.withValues(alpha: 0.4)
                : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: fgColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? activeTextColor : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
