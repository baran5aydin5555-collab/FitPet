import 'package:flutter/material.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.onComplete});
  final Future<void> Function(String userName, String petName, String pet, String goal) onComplete;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int step = 0;
  String pet = '';
  bool petLocked = false;
  String goal = 'Kas geliştirme';
  bool saving = false;
  final userName = TextEditingController();
  final petName = TextEditingController(text: 'Luna');
  static const animals = ['🦊', '🐱', '🐶', '🐼', '🐰', '🦁', '🐯', '🦌', '🐻', '🐨'];
  static const goals = ['Kas geliştirme', 'Yağ kaybı', 'Güç kazanma', 'Dayanıklılık', 'Formda kalma', 'Kilo alma'];

  @override
  void dispose() {
    userName.dispose();
    petName.dispose();
    super.dispose();
  }

  void next() {
    if (step == 1 && pet.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Önce Companion dostunu seç.')));
      return;
    }
    if (step == 2 && (userName.text.trim().isEmpty || petName.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İsim alanlarını doldurabilir misin?')));
      return;
    }
    setState(() => step++);
  }

  Future<void> finish() async {
    setState(() => saving = true);
    await widget.onComplete(userName.text.trim(), petName.text.trim(), pet, goal);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset('assets/fitpet_fox_icon.webp', width: 34, height: 34, fit: BoxFit.cover)),
            const SizedBox(width: 9),
            const Text('FitPet', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 21)),
            const Spacer(),
            if (step > 0) TextButton(onPressed: () => setState(() => step--), child: const Text('Geri')),
          ]),
          const SizedBox(height: 20),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: (step + 1) / 4, minHeight: 5)),
          const SizedBox(height: 28),
          Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: page(theme))),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: saving ? null : (step == 3 ? finish : next),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            child: saving ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(step == 3 ? 'FitPet’i oluştur' : 'Devam et'),
          ),
          const SizedBox(height: 10),
          Text(step == 1 && petLocked ? 'Dostun seçildi. Bu seçim kalıcı olacak.' : 'Companion dostunu seçtikten sonra değiştiremezsin.', textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        ]),
      )),
    );
  }

  Widget page(ThemeData theme) {
    if (step == 0) {
      return Column(key: const ValueKey(0), mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 190, height: 190, decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: [const Color(0xFFB7CFC0).withValues(alpha: .32), Colors.transparent])),
          child: Center(child: ClipOval(child: Image.asset('assets/fitpet_fox_icon.webp', width: 164, height: 164, fit: BoxFit.cover)))),
        const SizedBox(height: 22),
        Text('Antrenman yap. Görevleri tamamla. Seviye atla.', textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('Kendi karakterini geliştir, antrenman serini koru ve tilki dostunla yeni seviyelerin kilidini aç.',
          textAlign: TextAlign.center, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ]);
    }
    if (step == 1) {
      return Column(key: const ValueKey(1), crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Companion dostunu seç', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Macera arkadaşını seç. Birlikte görevleri tamamlayıp seviye atlayacaksınız.'),
        const SizedBox(height: 20),
        Expanded(child: GridView.count(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12,
          children: [for (final animal in animals) InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: petLocked ? null : () => setState(() { pet = animal; petLocked = true; }),
            child: Container(
              decoration: BoxDecoration(
                color: pet == animal ? theme.colorScheme.primary.withValues(alpha: .2) : theme.colorScheme.surfaceContainerHighest.withValues(alpha: petLocked ? .55 : 1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: pet == animal ? theme.colorScheme.primary : Colors.transparent, width: 2)),
              child: Center(child: Text(animal, style: const TextStyle(fontSize: 48))),
            ),
          )])),
      ]);
    }
    if (step == 2) {
      return SingleChildScrollView(key: const ValueKey(2), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tanışalım!', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Sana ve Companion dostuna nasıl hitap edelim?'),
        const SizedBox(height: 24),
        TextField(controller: userName, textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Adın veya takma adın', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
        const SizedBox(height: 16),
        TextField(controller: petName, textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Companion dostunun adı', prefixIcon: Icon(Icons.pets_rounded), border: OutlineInputBorder())),
        const SizedBox(height: 24),
        Center(child: Text(pet, style: const TextStyle(fontSize: 88))),
      ]));
    }
    return Column(key: const ValueKey(3), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Ana hedefin ne?', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      const Text('Başlangıç deneyimini seçtiğin hedefe göre hazırlayacağız.'),
      const SizedBox(height: 18),
      Expanded(child: ListView(children: [for (final item in goals) Card(
        color: goal == item ? theme.colorScheme.primary.withValues(alpha: .18) : null,
        child: RadioListTile<String>(value: item, groupValue: goal, title: Text(item),
          onChanged: (value) => setState(() => goal = value!)),
      )])),
    ]);
  }
}
