import 'package:flutter/material.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.userName,
    required this.petName,
    required this.pet,
    required this.goal,
    required this.onEditUserName,
    required this.onEditGoal,
    required this.onPetName,
    required this.onPet,
    required this.onReset,
  });

  final String userName, petName, pet, goal;
  final VoidCallback onEditUserName, onEditGoal, onReset;
  final ValueChanged<String> onPetName, onPet;

  static const _animals = ['🦊', '🐱', '🐶', '🐼', '🐰', '🦁', '🐯', '🦌', '🐻', '🐨'];

  Widget _tile(IconData icon, String title, String value, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(value),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onTap,
          ),
        ),
      );

  Future<void> _renamePet(BuildContext context) async {
    var name = petName;
    final value = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Dostunun adı'),
        content: TextFormField(initialValue: petName, maxLength: 20, onChanged: (v) => name = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(dialog, name.trim()), child: const Text('Kaydet')),
        ],
      ),
    );
    if (value != null && value.isNotEmpty) onPetName(value);
  }

  Future<void> _choosePet(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Dostunu seç'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final animal in _animals)
              ChoiceChip(
                label: Text(animal, style: const TextStyle(fontSize: 25)),
                selected: pet == animal,
                onSelected: (_) => Navigator.pop(dialog, animal),
              ),
          ],
        ),
      ),
    );
    if (selected != null) onPet(selected);
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Tüm veriler silinsin mi?'),
        content: const Text('Profil, antrenman, öğün, XP, jeton ve kıyafetlerin kalıcı olarak silinir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) onReset();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Text('HESAP', style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        )),
        const SizedBox(height: 12),
        _tile(Icons.person_outline_rounded, 'Profil adı', userName, onEditUserName),
        _tile(Icons.flag_outlined, 'Fitness hedefi', goal, onEditGoal),
        const SizedBox(height: 12),
        Text('DOSTUN', style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        )),
        const SizedBox(height: 12),
        _tile(Icons.pets_rounded, 'Hayvanını seç', '$pet  •  $petName', () => _choosePet(context)),
        _tile(Icons.edit_rounded, 'Dostunun adı', petName, () => _renamePet(context)),
        const SizedBox(height: 12),
        Text('VERİLER', style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        )),
        const SizedBox(height: 12),
        _tile(Icons.delete_outline_rounded, 'Tüm verileri sıfırla', 'Profil ve uygulama verilerini sil', () => _confirmReset(context)),
      ],
    );
  }
}
