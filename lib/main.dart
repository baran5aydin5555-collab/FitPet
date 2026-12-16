import 'dart:convert';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'onboarding.dart';
import 'fitness_catalog.dart';
import 'content_library.dart';

void main() => runApp(const FitPetApp());

class FitPetApp extends StatefulWidget {
  const FitPetApp({super.key, this.enable3d = true});
  final bool enable3d;

  @override
  State<FitPetApp> createState() => _FitPetAppState();
}

class _FitPetAppState extends State<FitPetApp> {
  ThemeMode _mode = ThemeMode.dark;
  SharedPreferences? _prefs;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _mode = ThemeMode.dark;
      _loading = false;
    });
  }

  Future<void> _finishOnboarding(String userName, String petName, String pet, String goal) async {
    await _prefs?.setString('userName', userName);
    await _prefs?.setString('petName', petName);
    await _prefs?.setString('pet', pet);
    await _prefs?.setString('goal', goal);
    await _prefs?.setBool('onboardingComplete', true);
    if (mounted) setState(() {});
  }

  Future<void> _changeTheme(ThemeMode mode) async {
    setState(() => _mode = mode);
    await _prefs?.setBool('darkTheme', mode == ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFA78BFA);
    return MaterialApp(
      title: 'FitPet',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF211A38), brightness: Brightness.dark,
          primary: const Color(0xFFA78BFA), secondary: const Color(0xFFFF6BCB), surface: const Color(0xFF1C1730)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF100D1C),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF100D1C), surfaceTintColor: Colors.transparent,
          elevation: 0, titleTextStyle: TextStyle(color: Color(0xFFF5F0FF), fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.7)),
        cardTheme: CardThemeData(color: const Color(0xFF1C1730), elevation: 0, margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xFF342B50)))),
        textTheme: ThemeData.dark().textTheme.apply(bodyColor: const Color(0xFFF0EAFE), displayColor: const Color(0xFFF0EAFE)),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFA78BFA),
          foregroundColor: const Color(0xFF100D1C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), textStyle: const TextStyle(fontWeight: FontWeight.w800))),
        inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF171226),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF3A3155))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFA78BFA), width: 1.5))),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA78BFA), brightness: Brightness.dark,
          primary: const Color(0xFFA78BFA), secondary: const Color(0xFFFF6BCB), surface: const Color(0xFF1C1730)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF100D1C),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF100D1C), surfaceTintColor: Colors.transparent, elevation: 0,
          titleTextStyle: TextStyle(color: Color(0xFFF5F0FF), fontSize: 22, fontWeight: FontWeight.w900)),
        cardTheme: CardThemeData(color: const Color(0xFF1C1730), elevation: 0, margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xFF342B50)))),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFA78BFA),
          foregroundColor: const Color(0xFF100D1C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), textStyle: const TextStyle(fontWeight: FontWeight.w800))),
      ),
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (_prefs?.getBool('onboardingComplete') == true
              ? FitPetHome(prefs: _prefs!, onThemeChanged: _changeTheme, themeMode: _mode, enable3d: widget.enable3d)
              : OnboardingFlow(onComplete: _finishOnboarding)),
    );
  }
}

class FitPetHome extends StatefulWidget {
  const FitPetHome({super.key, required this.prefs, required this.onThemeChanged, required this.themeMode, this.enable3d = true});
  final bool enable3d;
  final SharedPreferences prefs;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ThemeMode themeMode;

  @override
  State<FitPetHome> createState() => _FitPetHomeState();
}

class _FitPetHomeState extends State<FitPetHome> {
  int _tab = 0;
  late int _water;
  late int _xp;
  int _bond = 0;
  late String _pet;
  late String _petName;
  late String _userName;
  late String _goal;
  List<Map<String, dynamic>> _workouts = [];
  List<Map<String, dynamic>> _meals = [];
  double _sleepHours = 0;
  bool _dailyQuestDone = false;
  late final TextEditingController _petNameController;

  @override
  void initState() {
    super.initState();
    final today = _todayKey;
    _water = widget.prefs.getString('waterDate') == today ? (widget.prefs.getInt('water') ?? 0) : 0;
    _sleepHours = widget.prefs.getString('sleepDate') == today ? (widget.prefs.getDouble('sleepHours') ?? 0) : 0;
    _dailyQuestDone = widget.prefs.getString('questDate') == today && widget.prefs.getBool('dailyQuestDone') == true;
    _xp = widget.prefs.getInt('xp') ?? 0;
    _bond = widget.prefs.getInt('bond') ?? 0;
    _pet = widget.prefs.getString('pet') ?? '🐺';
    _petName = widget.prefs.getString('petName') ?? 'Luna';
    _userName = widget.prefs.getString('userName') ?? 'Dostum';
    _goal = widget.prefs.getString('goal') ?? 'Formda kalma';
    final savedWorkouts = widget.prefs.getString('workouts');
    if (savedWorkouts != null) {
      try {
        _workouts = (jsonDecode(savedWorkouts) as List)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      } catch (_) {
        _workouts = [];
      }
    }
    final savedMeals = widget.prefs.getString('meals');
    if (savedMeals != null) {
      try {
        _meals = (jsonDecode(savedMeals) as List)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      } catch (_) {
        _meals = [];
      }
    }
    _petNameController = TextEditingController(text: _petName);
  }

  @override
  void dispose() {
    _petNameController.dispose();
    super.dispose();
  }

  Future<void> _setWater(int value) async {
    setState(() => _water = value.clamp(0, 8));
    await widget.prefs.setInt('water', _water);
    await widget.prefs.setString('waterDate', _todayKey);
  }

  Future<void> _completeDailyQuest() async {
    if (_dailyQuestDone) return;
    setState(() => _dailyQuestDone = true);
    await widget.prefs.setBool('dailyQuestDone', true);
    await widget.prefs.setString('questDate', _todayKey);
    await _addXp(50);
  }

  Future<void> _logSleep() async {
    final controller = TextEditingController(text: _sleepHours == 0 ? '8' : _sleepHours.toString());
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Uyku süren'),
        content: Form(key: formKey, child: TextFormField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Kaç saat uyudun?', suffixText: 'saat'),
          validator: (text) {
            final parsed = double.tryParse((text ?? '').replaceAll(',', '.'));
            return parsed == null || parsed <= 0 || parsed > 24 ? '1 ile 24 saat arasında gir.' : null;
          },
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Vazgeç')),
          FilledButton(onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(dialogContext, double.parse(controller.text.replaceAll(',', '.')));
          }, child: const Text('Kaydet')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    setState(() => _sleepHours = value);
    await widget.prefs.setDouble('sleepHours', value);
    await widget.prefs.setString('sleepDate', _todayKey);
  }

  Future<void> _addXp(int value) async {
    setState(() => _xp = (_xp + value).clamp(0, 999999));
    await widget.prefs.setInt('xp', _xp);
  }

  Future<void> _openPetChat() async {
    final controller = TextEditingController();
    String reply = 'Merhaba! 🐾 Bugün nasıl gidiyor? İstersen hedeflerinden, antrenmanından ya da sadece gününden konuşalım.';
    void sendMessage(StateSetter refresh) {
      final message = controller.text.trim().toLowerCase();
      if (message.isEmpty) return;
      String answer;
      if (message.contains('antrenman') || message.contains('spor')) {
        answer = 'Bugün kendine ayırdığın zaman çok değerli! 💪 Planına sadık kal, ama dinlenmeyi de unutma.';
      } else if (message.contains('yorgun') || message.contains('kötü')) {
        answer = 'O zaman biraz yavaşlayalım. Her gün rekor kırmak zorunda değilsin. Ben buradayım. 💚';
      } else if (message.contains('hedef')) {
        answer = 'Hedefini küçük adımlara bölelim. Bugün yapabileceğin tek bir şey seçelim mi? 🌱';
      } else if (message.contains('merhaba') || message.contains('selam')) {
        answer = 'Selam! Seni görmek güzel. Bugün birlikte güzel bir şeyler başarabiliriz! 🐾';
      } else {
        answer = 'Seni dinliyorum! 💚 Birlikte ilerliyoruz. Bana biraz daha anlatır mısın?';
      }
      refresh(() {
        reply = answer;
        controller.clear();
      });
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, refresh) => AlertDialog(
        title: Row(children: [
          CircleAvatar(backgroundColor: const Color(0xFFEAF1E3), child: Text(_pet, style: const TextStyle(fontSize: 23))),
          const SizedBox(width: 10),
          Expanded(child: Text('$_petName ile sohbet')),
        ]),
        content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(16)),
            child: Text(reply)),
          const SizedBox(height: 12),
          TextField(controller: controller, textInputAction: TextInputAction.send,
            onSubmitted: (_) => sendMessage(refresh),
            decoration: const InputDecoration(hintText: 'Ona bir şey söyle...', border: OutlineInputBorder(), prefixIcon: Icon(Icons.chat_bubble_outline_rounded))),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Kapat')),
          FilledButton(onPressed: () => sendMessage(refresh), child: const Text('Gönder')),
        ],
      )),
    );
    controller.dispose();
  }

  Future<void> _petInteraction() async {
    if (_bond >= 100) {
      _showMessage(context, '$_petName ile bağınız zaten çok güçlü!');
      return;
    }
    setState(() => _bond = (_bond + 1).clamp(0, 100));
    await widget.prefs.setInt('bond', _bond);
    if (mounted) _showMessage(context, '$_petName mutlu oldu • Bağ +1');
  }

  int get _level => (_xp ~/ 250) + 1;

  Future<void> _savePet() async {
    final name = _petNameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _petName = name);
    await widget.prefs.setString('petName', name);
  }

  final _pages = const [
    'Ana Sayfa', 'Companion', 'Antrenman', 'Beslenme', 'Görevler', 'İstatistikler'
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset('assets/fitpet_fox_icon.webp', width: 38, height: 38, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          const Text('fitpet', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1.1, fontSize: 23)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Tema',
            onPressed: () => widget.onThemeChanged(
              widget.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
            ),
            icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: NavigationDrawer(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          Navigator.pop(context);
          setState(() => _tab = i);
        },
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
            child: Row(children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFF34265C),
                child: Text(_pet, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_petName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('$_xp XP • $_goal', style: Theme.of(context).textTheme.bodySmall),
              ]),
            ]),
          ),
          const Divider(indent: 18, endIndent: 18),
          for (var i = 0; i < _pages.length; i++)
            NavigationDrawerDestination(
              icon: Icon(_icons[i]),
              label: Text(_pages[i]),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 20, 20, 8),
            child: Text('HESAP', style: TextStyle(fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold)),
          ),
          const NavigationDrawerDestination(
            icon: Icon(Icons.person_outline_rounded), label: Text('Profil'),
          ),
          const NavigationDrawerDestination(
            icon: Icon(Icons.settings_outlined), label: Text('Ayarlar'),
          ),
        ],
      ),
      body: SafeArea(
        child: _tab == 0 ? _dashboard(context) : _section(context, _tab),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xE61C1730),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: dark ? Colors.white.withValues(alpha: .10) : const Color(0xFF493D68).withValues(alpha: .9),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? .22 : .08),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(children: [
                  _glassNavItem(0, Icons.grid_view_rounded, 'Bugün', dark),
                  _glassNavItem(1, Icons.pets_rounded, 'Companion', dark),
                  _glassNavItem(2, Icons.fitness_center_rounded, 'Fitness', dark),
                  _glassNavItem(3, Icons.restaurant_rounded, 'Beslenme', dark),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassNavItem(int index, IconData icon, String label, bool dark) {
    final selected = (_tab > 3 ? 0 : _tab) == index;
    const accent = Color(0xFFA78BFA);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => setState(() => _tab = index),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 230),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(horizontal: selected ? 13 : 10, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? accent.withValues(alpha: dark ? .28 : .13) : Colors.transparent,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedScale(
                  scale: selected ? 1.08 : 1,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(icon, size: 22, color: selected ? accent : (dark ? const Color(0xFFB7C4BB) : const Color(0xFF829188))),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    fontSize: selected ? 10.5 : 10,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? accent : (dark ? const Color(0xFFB7C4BB) : const Color(0xFF829188)),
                  ),
                  child: Text(label, maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  String _todayLabel() {
    const days = ['PAZARTESİ', 'SALI', 'ÇARŞAMBA', 'PERŞEMBE', 'CUMA', 'CUMARTESİ', 'PAZAR'];
    const months = ['OCAK', 'ŞUBAT', 'MART', 'NİSAN', 'MAYIS', 'HAZİRAN', 'TEMMUZ', 'AĞUSTOS', 'EYLÜL', 'EKİM', 'KASIM', 'ARALIK'];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  int get _weeklyWorkoutCount => _workouts.where((item) {
    final date = DateTime.tryParse(item['dateKey'] as String? ?? '');
    return date != null && !date.isAfter(DateTime.now()) && DateTime.now().difference(date).inDays < 7;
  }).length;

  List<Map<String, dynamic>> get _weeklyActivity {
    const labels = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final count = _workouts.where((item) => item['dateKey'] == key).length;
      return {'label': labels[date.weekday - 1], 'count': count, 'date': date};
    });
  }

  List<Map<String, dynamic>> get _personalRecords {
    final records = <String, Map<String, dynamic>>{};
    for (final workout in _workouts) {
      final name = (workout['exercise'] as String? ?? '').trim();
      if (name.isEmpty) continue;
      final weight = double.tryParse('${workout['weight']}'.replaceAll(',', '.')) ?? 0;
      final reps = int.tryParse('${workout['reps']}') ?? 0;
      final current = records.putIfAbsent(name, () => {'exercise': name, 'weight': 0.0, 'reps': 0});
      if (weight > (current['weight'] as double)) current['weight'] = weight;
      if (reps > (current['reps'] as int)) current['reps'] = reps;
    }
    return records.values.toList()..sort((a, b) => (b['weight'] as double).compareTo(a['weight'] as double));
  }

  static const _icons = [
    Icons.grid_view_rounded, Icons.pets_rounded, Icons.fitness_center_rounded,
    Icons.restaurant_rounded, Icons.flag_rounded, Icons.insights_rounded,
  ];

  Widget _dashboard(BuildContext context) {
    final nextLevelXp = (_level * 250);
    final levelProgress = (nextLevelXp == 0 ? 0.0 : (_xp % 250) / 250).clamp(0.0, 1.0);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 34),
      children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('MERHABA, $_userName', style: const TextStyle(color: Color(0xFFFF6BCB), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.7)),
            const SizedBox(height: 4),
            const Text('Macera devam ediyor.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -.8)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: const Color(0xFF241D3B), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF493D68))),
            child: Row(children: [
              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF9D65), size: 19),
              const SizedBox(width: 5),
              Text('$_weeklyWorkoutCount gün', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF38245F), Color(0xFF211A38), Color(0xFF171226)]),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF8066C5).withValues(alpha: .55)),
            boxShadow: const [BoxShadow(color: Color(0x443B236B), blurRadius: 25, offset: Offset(0, 12))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFFF6BCB).withValues(alpha: .17), borderRadius: BorderRadius.circular(20)),
                child: const Text('PLAYER PROFILE', style: TextStyle(color: Color(0xFFFF9BDA), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.3))),
              const Spacer(),
              const Icon(Icons.more_horiz_rounded, color: Color(0xFFB9AED1)),
            ]),
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              SizedBox(width: 132, height: 142, child: Stack(alignment: Alignment.center, children: [
                Container(width: 118, height: 118, decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const RadialGradient(colors: [Color(0xFF8066C5), Color(0xFF38245F)]),
                  border: Border.all(color: const Color(0xFFFF6BCB).withValues(alpha: .65), width: 2))),
                Positioned(top: 3, right: 5, child: Icon(Icons.auto_awesome_rounded, color: const Color(0xFF64D9FF), size: 21)),
                _AnimatedPetAvatar(pet: _pet, enable3d: widget.enable3d),
              ])),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_petName, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -.6)),
                const SizedBox(height: 4),
                const Text('SENİN ANTRENMAN PARTNERİN', style: TextStyle(color: Color(0xFFB9AED1), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)),
                const SizedBox(height: 12),
                Row(children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFFFB45E), borderRadius: BorderRadius.circular(10)),
                    child: Text('LVL $_level', style: const TextStyle(color: Color(0xFF24152F), fontSize: 11, fontWeight: FontWeight.w900))),
                  const SizedBox(width: 7),
                  Text('$_xp XP', style: const TextStyle(color: Color(0xFF64D9FF), fontWeight: FontWeight.w900, fontSize: 12)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: levelProgress, minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: .13), valueColor: const AlwaysStoppedAnimation(Color(0xFFFF6BCB)))),
                const SizedBox(height: 5),
                Text('${(250 - (_xp % 250))} XP sonraki seviyeye', style: const TextStyle(color: Color(0xFFB9AED1), fontSize: 9, fontWeight: FontWeight.w700)),
              ])),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: _petInteraction, icon: const Icon(Icons.favorite_rounded, size: 16), label: const Text('Bağ kur'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF8066C5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
              const SizedBox(width: 9),
              Expanded(child: FilledButton.icon(onPressed: () => setState(() => _tab = 1), icon: const Icon(Icons.chat_bubble_rounded, size: 16), label: const Text('Companion'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF6BCB), foregroundColor: const Color(0xFF24152F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
            ]),
          ]),
        ),
        const SizedBox(height: 22),
        Row(children: [
          const Text('GÜNLÜK GÖREV ROTASI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const Spacer(),
          Text('ÖDÜL +50 XP', style: TextStyle(color: _dailyQuestDone ? const Color(0xFF66D9B5) : const Color(0xFFFFB45E), fontSize: 10, fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
          decoration: BoxDecoration(color: const Color(0xFF1C1730), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF342B50))),
          child: Column(children: [
            Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFF64D9FF).withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.water_drop_rounded, color: Color(0xFF64D9FF))),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Enerji deposunu doldur', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                Text('Su hedefi • $_water / 8 bardak', style: const TextStyle(color: Color(0xFFB9AED1), fontSize: 10)),
              ])),
              TextButton(onPressed: () => _setWater(_water + 1), child: const Text('+1')),
            ]),
            const Padding(padding: EdgeInsets.symmetric(vertical: 9), child: Divider(color: Color(0xFF342B50), height: 1)),
            Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFFF6BCB).withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.directions_run_rounded, color: Color(0xFFFF6BCB))),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_dailyQuestDone ? 'Hareket görevi tamamlandı' : '20 dakika hareket et', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                Text(_dailyQuestDone ? 'Ödül çantana eklendi' : 'Günlük görevini tamamla', style: const TextStyle(color: Color(0xFFB9AED1), fontSize: 10)),
              ])),
              IconButton(onPressed: _dailyQuestDone ? null : _completeDailyQuest, icon: Icon(_dailyQuestDone ? Icons.check_circle_rounded : Icons.arrow_circle_right_rounded,
                color: _dailyQuestDone ? const Color(0xFF66D9B5) : const Color(0xFFFF6BCB), size: 28)),
            ]),
          ]),
        ),
        const SizedBox(height: 22),
        Row(children: [
          const Text('KARAKTER GELİŞİMİ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const Spacer(),
          TextButton(onPressed: () => setState(() => _tab = 5), child: const Text('Detaylar')),
        ]),
        Row(children: [
          Expanded(child: _miniGoal(context, Icons.water_drop_rounded, 'Su', '$_water/8', _water / 8, const Color(0xFF64D9FF), () => _setWater(_water + 1))),
          const SizedBox(width: 9),
          Expanded(child: _miniGoal(context, Icons.restaurant_rounded, 'Kalori', '$_todayCalories', (_todayCalories / 2000).clamp(0.0, 1.0), const Color(0xFFFFB45E), () => setState(() => _tab = 3))),
          const SizedBox(width: 9),
          Expanded(child: _miniGoal(context, Icons.bedtime_rounded, 'Uyku', _sleepHours == 0 ? '—' : '${_sleepHours.toStringAsFixed(1)}s', (_sleepHours / 8).clamp(0.0, 1.0), const Color(0xFFA78BFA), _logSleep)),
        ]),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF242044), Color(0xFF172D43)]),
            borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF64D9FF).withValues(alpha: .28))),
          child: Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: Color(0xFF64D9FF), size: 27),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Yeni görevler seni bekliyor', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              SizedBox(height: 3),
              Text('Antrenmanını tamamla, XP kazan ve seviye atla.', style: TextStyle(color: Color(0xFFB9AED1), fontSize: 10)),
            ])),
            IconButton(onPressed: () => setState(() => _tab = 4), icon: const Icon(Icons.arrow_forward_rounded, color: Color(0xFF64D9FF))),
          ]),
        ),
      ],
    );
  }

  Widget _miniGoal(BuildContext context, IconData icon, String title, String value, double progress, Color color, VoidCallback onTap) {
    return InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Container(padding: const EdgeInsets.fromLTRB(11, 13, 11, 12),
      decoration: BoxDecoration(color: const Color(0xFF1C1730), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF342B50))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 21), const SizedBox(height: 10),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFFB9AED1), fontWeight: FontWeight.w700)), const SizedBox(height: 9),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 5, backgroundColor: const Color(0xFF241D3B), valueColor: AlwaysStoppedAnimation(color))),
      ])));
  }
  Widget _petCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF211A38), Color(0xFF30234F), Color(0xFF5D46A8)]),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF8B72D8).withValues(alpha: .45)),
        boxShadow: const [BoxShadow(color: Color(0x33213F30), blurRadius: 28, offset: Offset(0, 14))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.pets_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 6),
                    Text('SENİN COMPANION’IN', style: TextStyle(
                      color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    )),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF493D68),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.circle, size: 7, color: Color(0xFF66D9B5)),
                  SizedBox(width: 6),
                  Text('Keyfi yerinde', style: TextStyle(
                    color: Color(0xFF66D9B5), fontSize: 10, fontWeight: FontWeight.w800,
                  )),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 174,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 154, height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFB45E).withValues(alpha: .30),
                    border: Border.all(color: Colors.white.withValues(alpha: .35), width: 2),
                  ),
                ),
                Positioned(
                  top: 19, right: 46,
                  child: Icon(Icons.auto_awesome_rounded, color: Colors.white.withValues(alpha: .9), size: 20),
                ),
                Positioned(
                  left: 48, top: 42,
                  child: Icon(Icons.auto_awesome_rounded, color: Colors.white.withValues(alpha: .7), size: 13),
                ),
                _AnimatedPetAvatar(pet: _pet, enable3d: widget.enable3d),
                Positioned(
                  bottom: 4,
                  child: Container(
                    width: 94, height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF100D1C).withValues(alpha: .32),
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(_petName, style: const TextStyle(
            color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.6,
          )),
          const SizedBox(height: 4),
          const Text('Bugün birlikte harika şeyler başarabiliriz!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFF0EAFE), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: .16)),
            ),
            child: Column(children: [
              Row(children: [
                const Icon(Icons.favorite_rounded, color: Color(0xFFFFA6C8), size: 17),
                const SizedBox(width: 7),
                const Text('Aranızdaki bağ', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('$_bond / 100', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: _bond / 100, minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: .25),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD68A)),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.stars_rounded, color: Color(0xFFFFD68A), size: 17),
                const SizedBox(width: 6),
                Text('Seviye $_level', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('$_xp XP', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
              ]),
            ]),
          ),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _petInteraction,
                icon: const Icon(Icons.favorite_rounded, size: 17),
                label: const Text('Sev ve ilgilen'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => setState(() => _tab = 1),
                icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                label: const Text('Yanına git'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF9C86E8),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String title, String value, String subtitle, IconData icon) {
    return Card(child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        const SizedBox(height: 2),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ]),
    ));
  }

  Widget _forestHabitat(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: 286,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Color(0x223B593D), blurRadius: 22, offset: Offset(0, 10))],
        ),
        child: Stack(fit: StackFit.expand, children: [
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF493D68), Color(0xFFE5D9FF), Color(0xFFB8A0FF)],
            stops: [0, .58, 1],
          ))),
          Positioned(top: 25, right: 34, child: Container(width: 54, height: 54,
            decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFFFD68A).withValues(alpha: .88),
              boxShadow: [BoxShadow(color: const Color(0xFFFFD68A).withValues(alpha: .6), blurRadius: 30, spreadRadius: 8)]))),
          Positioned(top: 20, left: 16, child: _forestTree(76, const Color(0xFF9277DB))),
          Positioned(top: 42, right: 4, child: _forestTree(100, const Color(0xFFA78BFA))),
          Positioned(top: 94, left: -12, child: _forestTree(92, const Color(0xFF9B83E8))),
          Positioned(top: 104, right: 42, child: _forestTree(68, const Color(0xFFA78BFA))),
          Positioned(left: -35, right: -35, bottom: -82, child: Container(height: 190,
            decoration: const BoxDecoration(color: Color(0xFF8F74DA), borderRadius: BorderRadius.all(Radius.elliptical(260, 130))))),
          Positioned(left: 60, right: 36, bottom: -105, child: Container(height: 170,
            decoration: const BoxDecoration(color: Color(0xFFB49EFF), borderRadius: BorderRadius.all(Radius.elliptical(250, 120))))),
          Positioned(left: 0, right: 0, bottom: 0, child: Container(height: 48,
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [const Color(0xFFA78BFA).withValues(alpha: 0), const Color(0xFFA78BFA)])))),
          Positioned(left: 22, bottom: 27, child: _forestFlower(const Color(0xFFFFD68A))),
          Positioned(right: 25, bottom: 37, child: _forestFlower(const Color(0xFFFFE7B5))),
          Positioned(left: 72, bottom: 17, child: _forestFlower(const Color(0xFFFF9BCB))),
          Positioned(left: 12, bottom: 36, child: _cozyPetNook()),
          Positioned(right: 17, bottom: 52, child: _forestLantern()),
          Positioned(top: 8, left: 0, right: 0, child: Center(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .72), borderRadius: BorderRadius.circular(30)),
            child: const Text('ORMAN YUVASI', style: TextStyle(color: Color(0xFF7862BD), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1))))),
          Positioned(left: 0, right: 0, bottom: 38, child: Column(children: [
            GestureDetector(
              onTap: _petInteraction,
              child: _AnimatedPetAvatar(pet: _pet),
            ),
            const SizedBox(height: 2),
            Text(_petName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900,
              shadows: [Shadow(color: Color(0x88405C3C), blurRadius: 8, offset: Offset(0, 2))])),
            const Text('Seninle sohbet etmeye hazır 💬', style: TextStyle(color: Color(0xFF2B2442), fontSize: 11, fontWeight: FontWeight.w700,
              shadows: [Shadow(color: Color(0x88405C3C), blurRadius: 6)])),
          ])),
          const Positioned(left: 14, bottom: 13, child: Icon(Icons.grass_rounded, size: 32, color: Color(0xCC416B43))),
          const Positioned(right: 14, bottom: 12, child: Icon(Icons.local_florist_rounded, size: 29, color: Color(0xFFFFD68A))),
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _habitatAction(icon: Icons.chat_bubble_rounded, label: 'Sohbet et', onTap: _openPetChat)),
        const SizedBox(width: 10),
        Expanded(child: _habitatAction(icon: Icons.favorite_rounded, label: 'Sev ve ilgilen', onTap: _petInteraction)),
      ]),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFEAF1E3), borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          const Icon(Icons.eco_rounded, color: Color(0xFFA78BFA), size: 22),
          const SizedBox(width: 10),
          const Expanded(child: Text('Bu yuva seninle birlikte büyüyecek. Alışkanlıklarınla yeni orman alanları açılacak.',
            style: TextStyle(color: Color(0xFF486344), fontSize: 12, height: 1.35, fontWeight: FontWeight.w600))),
          Text('$_bond/100', style: const TextStyle(color: Color(0xFF486344), fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  Widget _cozyPetNook() {
    return SizedBox(width: 142, height: 112, child: Stack(alignment: Alignment.bottomCenter, children: [
      Positioned(bottom: 0, child: Container(width: 126, height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF352B51), Color(0xFFB9AED1)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF9B8ABF), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x33465B48), blurRadius: 10, offset: Offset(0, 5))],
        ),
      )),
      Positioned(bottom: 30, child: Container(width: 96, height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF241D3B),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF493D68), width: 2),
        ),
        child: const Center(child: Icon(Icons.favorite_rounded, color: Color(0xFFFF8FB5), size: 19)),
      )),
      Positioned(bottom: 8, left: 12, child: Icon(Icons.toys_rounded, color: const Color(0xFFB9AED1), size: 22)),
      Positioned(bottom: 7, right: 12, child: Icon(Icons.spa_rounded, color: const Color(0xFF6F9678), size: 25)),
    ]));
  }

  Widget _forestLantern() {
    return Container(width: 25, height: 36,
      decoration: BoxDecoration(color: const Color(0xFF8B72D8), borderRadius: BorderRadius.circular(7),
        boxShadow: const [BoxShadow(color: Color(0x55FFE6A1), blurRadius: 12, spreadRadius: 2)]),
      child: const Icon(Icons.lightbulb_rounded, color: Color(0xFFFFD68A), size: 19));
  }

  Widget _forestTree(double size, Color color) {
    return SizedBox(width: size, height: size * 1.25, child: Stack(alignment: Alignment.topCenter, children: [
      Positioned(bottom: 0, child: Container(width: size * .13, height: size * .55,
        decoration: BoxDecoration(color: const Color(0xFF9B8ABF), borderRadius: BorderRadius.circular(8)))),
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withValues(alpha: .2), blurRadius: 8, offset: const Offset(2, 5))])),
      Positioned(top: size * .18, left: size * .18, child: Container(width: size * .25, height: size * .18,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)))),
    ]));
  }

  Widget _forestFlower(Color color) => Icon(Icons.local_florist_rounded, size: 17, color: color);

  Widget _habitatAction({required IconData icon, required String label, required VoidCallback onTap}) {
    return Material(color: const Color(0xFF241D3B), borderRadius: BorderRadius.circular(15),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 9),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 17, color: const Color(0xFFA78BFA)),
            const SizedBox(width: 7),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF486344), fontWeight: FontWeight.w800, fontSize: 12))),
          ]))));
  }

  Widget _section(BuildContext context, int index) {
    Map<String, dynamic>? activeProgram;
    final activeProgramJson = widget.prefs.getString('activeWorkoutProgram');
    if (activeProgramJson != null) {
      try {
        activeProgram = Map<String, dynamic>.from(jsonDecode(activeProgramJson) as Map);
      } catch (_) {
        activeProgram = null;
      }
    }
    final title = index < _pages.length ? _pages[index] : 'FitPet';
    final details = <int, String>{
      1: 'Companion dostunu seç, tanı ve birlikte gelişin.',
      2: 'Antrenmanlarını planla, setlerini ve gelişimini takip et.',
      3: 'Kalori ve makro hedeflerini günlük olarak kaydet.',
      4: 'Küçük görevleri tamamla, XP ve rozetler kazan.',
      5: 'Alışkanlıklarını ve ilerlemeni tek yerde incele.',
    };
    final accent = index == 3 ? const Color(0xFF64D9FF) : index == 2 ? const Color(0xFFA78BFA) : const Color(0xFFFF6BCB);
    final icon = index == 1 ? Icons.pets_rounded : index == 2 ? Icons.fitness_center_rounded : index == 3 ? Icons.restaurant_rounded : index == 4 ? Icons.flag_rounded : Icons.insights_rounded;
    return ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF30234F), Color(0xFF1C1730), Color(0xFF171226)]),
          border: Border.all(color: accent.withValues(alpha: .35)),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: .10), blurRadius: 26, offset: const Offset(0, 10))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: accent.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: accent, size: 23)),
            const Spacer(),
            Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .07), borderRadius: BorderRadius.circular(30)),
              child: Text('LVL ${_level}  •  ${_xp} XP', style: const TextStyle(color: Color(0xFFE8DFFF), fontSize: 11, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 17),
          Text(title.toUpperCase(), style: const TextStyle(fontSize: 25, height: 1.05, letterSpacing: -.7, fontWeight: FontWeight.w900, color: Color(0xFFF5F0FF))),
          const SizedBox(height: 7),
          Text(details[index] ?? 'Karakterini ve kişisel ayarlarını yönet.', style: const TextStyle(color: Color(0xFFB9AED1), height: 1.35)),
          const SizedBox(height: 16),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
            value: (_xp % 100) / 100, minHeight: 6, backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(accent))),
          const SizedBox(height: 6),
          Text('Sonraki seviyeye ${100 - (_xp % 100)} XP', style: const TextStyle(color: Color(0xFF9D91B8), fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      ),
      const SizedBox(height: 18),
      if (index == 1) ...[
        _forestHabitat(context),
        const SizedBox(height: 18),
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
          Text(_petName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Birlikte her gün biraz daha güçleniyoruz.'),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const Icon(Icons.lock_rounded, size: 19),
              const SizedBox(width: 9),
              Expanded(child: Text('Bu dostu ilk kurulumda seçtin. Pet seçimi kalıcıdır ve sonradan değiştirilemez.',
                style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(labelText: 'Companion adı', border: OutlineInputBorder()),
            controller: _petNameController,
            onSubmitted: (_) => _savePet(),
          ),
        ]))),
      ] else if (index == 2) ...[
        // Sade antrenman ana ekranı: önce ana eylem, ayrıntılar isteğe bağlı.
        Card(
          clipBehavior: Clip.antiAlias,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF241D3B), Color(0xFF2A2242)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: const Color(0xFF493D68), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.fitness_center_rounded, color: Color(0xFFA78BFA)),
                  ),
                  const Spacer(),
                  Text('${_workouts.length} kayıt', style: const TextStyle(color: Color(0xFFB9AED1), fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 18),
                const Text('Bugün kendin için\nbir adım at.', style: TextStyle(fontSize: 23, height: 1.15, fontWeight: FontWeight.w900, color: Color(0xFFF0EAFE))),
                const SizedBox(height: 7),
                const Text('Planını oluştur, gerisini FitPet ile birlikte hallet.', style: TextStyle(color: Color(0xFFB9AED1))),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _generateWorkoutPlan,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Bana program hazırla'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFA78BFA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _simpleWorkoutAction(
            context, Icons.menu_book_rounded, 'Kütüphaneyi keşfet', _browseExercises,
          )),
          const SizedBox(width: 10),
          Expanded(child: _simpleWorkoutAction(
            context, Icons.add_circle_outline_rounded, 'Kayıt ekle', _addWorkout,
          )),
        ]),
        if (activeProgram != null) ...[
          const SizedBox(height: 18),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: const BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF30234F), Color(0xFF1C1730)])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 10), child: Row(children: [
                  const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFB45E), size: 23),
                  const SizedBox(width: 9),
                  const Expanded(child: Text('AKTİF PROGRAMIN', style: TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w900, color: Color(0xFFFFB45E)))),
                  TextButton(onPressed: _generateWorkoutPlan, child: const Text('Değiştir')),
                ])),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(
                  activeProgram['name'] as String? ?? 'Antrenman programı',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
                Padding(padding: const EdgeInsets.fromLTRB(16, 5, 16, 14), child: Text(
                  '${activeProgram['daysPerWeek'] ?? 0} gün / hafta  •  ${activeProgram['durationMinutes'] ?? 0} dk  •  ${activeProgram['experience'] ?? 'Başlangıç'}',
                  style: const TextStyle(color: Color(0xFFB9AED1), fontSize: 12))),
                ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: const Text('Haftalık antrenman planını görüntüle', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  children: [
                    for (final session in (activeProgram['sessions'] as List? ?? const []))
                      ListTile(
                        dense: true,
                        leading: Icon((session['isRecovery'] == true) ? Icons.self_improvement_rounded : Icons.fitness_center_rounded,
                          color: (session['isRecovery'] == true) ? const Color(0xFF64D9FF) : const Color(0xFFA78BFA)),
                        title: Text('${session['day']} • ${session['title']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        subtitle: Text((session['exercises'] as List? ?? const []).join('  •  '),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 22),
        Row(children: [
          Expanded(child: Text('Antrenman geçmişin', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          Text('${_workouts.length} toplam', style: Theme.of(context).textTheme.bodySmall),
        ]),
        const SizedBox(height: 8),
        if (_workouts.isEmpty)
          Card(child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              const Icon(Icons.event_note_rounded, size: 30, color: Color(0xFFA78BFA)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Henüz antrenman yok', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text('İlk kaydını eklediğinde burada görünecek.', style: Theme.of(context).textTheme.bodySmall),
              ])),
            ]),
          ))
        else
          Card(child: Column(children: [
            for (final workout in _workouts.reversed.take(3))
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.fitness_center_rounded)),
                title: Text(workout['exercise'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${workout['sets']} set × ${workout['reps']} tekrar • ${workout['weight']} kg'),
                trailing: Text(workout['date'] as String, style: Theme.of(context).textTheme.bodySmall),
              ),
            if (_workouts.length > 3)
              ExpansionTile(
                title: Text('Tüm kayıtları gör (${_workouts.length - 3} daha)'),
                children: [
                  for (final workout in _workouts.reversed.skip(3))
                    ListTile(
                      dense: true,
                      title: Text(workout['exercise'] as String),
                      subtitle: Text('${workout['sets']} set × ${workout['reps']} tekrar • ${workout['weight']} kg'),
                      trailing: Text(workout['date'] as String, style: Theme.of(context).textTheme.bodySmall),
                    ),
                ],
              ),
          ])),
        if (_personalRecords.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(child: ExpansionTile(
            leading: const Icon(Icons.emoji_events_rounded),
            title: const Text('Kişisel rekorlar', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${_personalRecords.length} hareket kaydı'),
            children: [
              for (final record in _personalRecords.take(10))
                ListTile(
                  dense: true,
                  title: Text(record['exercise'] as String),
                  subtitle: Text('En yüksek ağırlık: ${(record['weight'] as double).toStringAsFixed(1)} kg'),
                  trailing: Text('${record['reps']} tekrar'),
                ),
            ],
          )),
        ],
            ] else if (index == 3) ...[
        Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bugünün özeti', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('$_todayCalories kcal', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _nutritionMetric(context, 'Protein', '$_todayProtein g', const Color(0xFF66D9B5))),
              const SizedBox(width: 8),
              Expanded(child: _nutritionMetric(context, 'Karbonhidrat', '$_todayCarbs g', const Color(0xFFFFB45E))),
              const SizedBox(width: 8),
              Expanded(child: _nutritionMetric(context, 'Yağ', '$_todayFat g', const Color(0xFF64D9FF))),
            ]),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: _addMeal,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Öğün ekle'),
            )),
          ]),
        )),
        const SizedBox(height: 14),
        Text('Bugünkü öğünler', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_todayMeals.isEmpty)
          const Card(child: Padding(
            padding: EdgeInsets.all(22),
            child: Center(child: Text('Henüz öğün eklemedin. İlk öğününü kaydet!')),
          ))
        else
          for (final meal in _todayMeals.reversed)
            Card(child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.restaurant_rounded)),
              title: Text(meal['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('P ${meal['protein']} g • K ${meal['carbs']} g • Y ${meal['fat']} g'),
              trailing: Text('${meal['calories']} kcal', style: const TextStyle(fontWeight: FontWeight.bold)),
            )),
      ] else if (index == 4) ...[
        _actionCard(context, _dailyQuestDone ? Icons.check_circle_rounded : Icons.flag_rounded, _dailyQuestDone ? 'Günlük görev tamamlandı' : 'İlk adımı at', _dailyQuestDone ? 'Bugünkü ödülünü aldın.' : 'Görevi tamamla ve +50 XP kazan.', _completeDailyQuest),
        _actionCard(context, Icons.water_drop_rounded, 'Su ustası', '8 bardak su iç • ilerleme: $_water/8', () => _setWater(8)),
        _actionCard(context, Icons.bedtime_rounded, 'Uyku kaydı', _sleepHours == 0 ? 'Uyku süreni kaydet.' : '${_sleepHours.toStringAsFixed(1)} saat kaydedildi.', _logSleep),
      ] else if (index == 5) ...[
        _metric(context, 'Toplam XP', '$_xp', 'Companion deneyimi', Icons.bolt_rounded),
        const SizedBox(height: 12),
        _metric(context, 'Bu haftaki antrenman', '$_weeklyWorkoutCount', 'Son 7 gün', Icons.fitness_center_rounded),
        const SizedBox(height: 12),
        _metric(context, 'Bugünkü kalori', '$_todayCalories kcal', '${_todayMeals.length} öğün', Icons.restaurant_rounded),
        const SizedBox(height: 12),
        _metric(context, 'Su takibi', '$_water/8', 'Bugün', Icons.water_drop_rounded),
        const SizedBox(height: 12),
        _metric(context, 'Uyku', _sleepHours == 0 ? '—' : '${_sleepHours.toStringAsFixed(1)} saat', 'Bugün', Icons.bedtime_rounded),
      ] else if (index == 6) ...[
        _actionCard(context, Icons.person_rounded, '$_userName', 'Profil adı', () => _editUserName()),
        _actionCard(context, Icons.flag_rounded, 'Hedef: $_goal', 'İlk kurulumda seçtiğin hedef', () => _showMessage(context, 'Hedef düzenleme sonraki sürümde genişletilecek.')),
      ] else if (index == 7) ...[
        _actionCard(context, Icons.person_outline_rounded, 'Profil', 'Kişisel bilgilerin ve hedeflerin.', () => _showMessage(context, 'Profil ekranı hazırlanıyor.')),
        _actionCard(context, Icons.settings_outlined, 'Görünüm', 'Açık ve koyu tema arasında geçiş yap.', () => widget.onThemeChanged(widget.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark)),
      ],
    ]);
  }

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> get _todayMeals =>
      _meals.where((meal) => meal['date'] == _todayKey).toList();

  int _mealTotal(String key) => _todayMeals.fold<int>(
      0, (sum, meal) => sum + ((meal[key] as num?)?.round() ?? 0));

  int get _todayCalories => _mealTotal('calories');
  int get _todayProtein => _mealTotal('protein');
  int get _todayCarbs => _mealTotal('carbs');
  int get _todayFat => _mealTotal('fat');

  Widget _nutritionMetric(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 16)),
        const SizedBox(height: 3),
        Text(label, style: Theme.of(context).textTheme.labelSmall, textAlign: TextAlign.center),
      ]),
    );
  }

  Future<void> _addMeal() async {
    final name = TextEditingController();
    final calories = TextEditingController();
    final protein = TextEditingController(text: '0');
    final carbs = TextEditingController(text: '0');
    final fat = TextEditingController(text: '0');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Öğün ekle'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Yemek / öğün adı', hintText: 'Örn. Tavuklu pilav'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Öğün adını yaz.' : null,
            ),
            const SizedBox(height: 8),
            for (final field in [
              (calories, 'Kalori (kcal)', true),
              (protein, 'Protein (g)', false),
              (carbs, 'Karbonhidrat (g)', false),
              (fat, 'Yağ (g)', false),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextFormField(
                  controller: field.$1,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: field.$2),
                  validator: (value) {
                    final parsed = double.tryParse((value ?? '').replaceAll(',', '.'));
                    if (parsed == null || parsed < 0 || (field.$3 && parsed == 0)) {
                      return field.$3 ? 'Kaloriyi gir.' : 'Sıfır veya pozitif bir değer gir.';
                    }
                    return null;
                  },
                ),
              ),
          ])),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Vazgeç')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, {
                  'name': name.text.trim(),
                  'calories': calories.text.trim().replaceAll(',', '.'),
                  'protein': protein.text.trim().replaceAll(',', '.'),
                  'carbs': carbs.text.trim().replaceAll(',', '.'),
                  'fat': fat.text.trim().replaceAll(',', '.'),
                });
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    name.dispose();
    calories.dispose();
    protein.dispose();
    carbs.dispose();
    fat.dispose();

    if (result == null || !mounted) return;
    final entry = <String, dynamic>{
      ...result,
      'calories': double.parse(result['calories']!).round(),
      'protein': double.parse(result['protein']!).round(),
      'carbs': double.parse(result['carbs']!).round(),
      'fat': double.parse(result['fat']!).round(),
      'date': _todayKey,
    };
    setState(() => _meals.add(entry));
    await widget.prefs.setString('meals', jsonEncode(_meals));
    await _addXp(5);
    if (mounted) _showMessage(context, 'Öğün kaydedildi • +5 XP');
  }

  Future<void> _editUserName() async {
    final controller = TextEditingController(text: _userName);
    final value = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Profil adını düzenle'),
      content: TextField(controller: controller, autofocus: true, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Adın veya takma adın')),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Vazgeç')), FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Kaydet'))],
    ));
    controller.dispose();
    if (value == null || value.isEmpty || !mounted) return;
    setState(() => _userName = value);
    await widget.prefs.setString('userName', value);
  }

  Future<void> _browseExercises() async {
    final searchController = TextEditingController();
    const categories = ['Tümü', 'Egzersiz', 'Yemek fikri', 'Beslenme', 'Toparlanma', 'Koç mesajı'];
    String selectedCategory = 'Tümü';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, refresh) {
        final results = searchFitPetContent(searchController.text, category: selectedCategory == 'Tümü' ? null : selectedCategory);
        return SafeArea(child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, MediaQuery.of(context).viewInsets.bottom + 18),
          child: SizedBox(height: MediaQuery.of(context).size.height * .78, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: Text('FitPet içerik dünyası', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
                Text('${fitPetContentLibrary.length} içerik', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: const Color(0xFFA78BFA), fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 5),
              Text('Egzersizden beslenmeye, toparlanmadan pet koçuna kadar keşfet.', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 13),
              TextField(controller: searchController, onChanged: (_) => refresh(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'İçerik ara...', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final category in categories)
                  Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: Text(category), selected: selectedCategory == category, onSelected: (_) => refresh(() => selectedCategory = category))),
              ])),
              const SizedBox(height: 8),
              Expanded(child: results.isEmpty
                ? const Center(child: Text('Bu aramayla eşleşen içerik bulunamadı.'))
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = results[index];
                      final icon = switch (item.category) {
                        'Egzersiz' => Icons.fitness_center_rounded,
                        'Yemek fikri' => Icons.restaurant_menu_rounded,
                        'Beslenme' => Icons.spa_rounded,
                        'Toparlanma' => Icons.self_improvement_rounded,
                        _ => Icons.pets_rounded,
                      };
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                        leading: CircleAvatar(backgroundColor: const Color(0xFF241D3B), child: Icon(icon, color: const Color(0xFF9277DB))),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis)),
                        onTap: () => showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
                          title: Text(item.title),
                          content: SingleChildScrollView(child: Text(item.description)),
                          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Kapat'))],
                        )),
                      );
                    },
                  )),
            ],
          )),
        ));
      }),
    );
    searchController.dispose();
  }

  Future<void> _generateWorkoutPlan() async {
    const weekdays = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
    final savedDays = widget.prefs.getStringList('trainingDays');
    final selectedDays = <String>{
      ...((savedDays == null || savedDays.isEmpty) ? ['Pazartesi', 'Çarşamba', 'Cuma'] : savedDays),
    };
    String experience = widget.prefs.getString('trainingExperience') ?? 'Başlangıç';
    int duration = widget.prefs.getInt('sessionDuration') ?? 40;
    final settings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Pet koçun programını hazırlasın'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hedefin: $_goal', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Hangi günler spor salonuna gidebilirsin?'),
              const SizedBox(height: 8),
              Wrap(spacing: 7, runSpacing: 7, children: [
                for (final day in weekdays)
                  FilterChip(
                    label: Text(day.substring(0, 3)),
                    selected: selectedDays.contains(day),
                    onSelected: (checked) => refresh(() {
                      if (checked) {
                        selectedDays.add(day);
                      } else {
                        selectedDays.remove(day);
                      }
                    }),
                  ),
              ]),
              if (selectedDays.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Devam etmek için en az bir gün seç.', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: experience,
                decoration: const InputDecoration(labelText: 'Antrenman seviyen'),
                items: const [
                  DropdownMenuItem(value: 'Başlangıç', child: Text('Başlangıç')),
                  DropdownMenuItem(value: 'Orta', child: Text('Orta')),
                  DropdownMenuItem(value: 'İleri', child: Text('İleri')),
                ],
                onChanged: (value) => refresh(() => experience = value ?? experience),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: duration,
                decoration: const InputDecoration(labelText: 'Bir antrenmana ayıracağın süre'),
                items: const [
                  DropdownMenuItem(value: 20, child: Text('20 dakika')),
                  DropdownMenuItem(value: 40, child: Text('40 dakika')),
                  DropdownMenuItem(value: 60, child: Text('60 dakika')),
                ],
                onChanged: (value) => refresh(() => duration = value ?? duration),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Vazgeç')),
            FilledButton(
              onPressed: selectedDays.isEmpty ? null : () => Navigator.pop(dialogContext, true),
              child: const Text('Pet koçuma danış'),
            ),
          ],
        ),
      ),
    );
    if (settings != true || !mounted) return;

    final orderedDays = weekdays.where((day) => selectedDays.contains(day)).toList();
    await widget.prefs.setStringList('trainingDays', orderedDays);
    await widget.prefs.setInt('weeklyWorkoutDays', orderedDays.length);
    await widget.prefs.setString('trainingExperience', experience);
    await widget.prefs.setInt('sessionDuration', duration);

    final programs = generateWorkoutPrograms(
      goal: _goal,
      daysPerWeek: orderedDays.length,
      trainingDays: orderedDays,
      durationMinutes: duration,
      experience: experience,
    );
    final recommended = recommendWorkoutProgram(programs);
    final orderedPrograms = [recommended, ...programs.where((program) => program.id != recommended.id)];
    final selected = await showDialog<WorkoutProgram>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 520,
          height: MediaQuery.of(context).size.height * .82,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF30234F), Color(0xFFA78BFA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 25),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    const Text('Sana uygun programlar', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Text('$_goal • ${orderedDays.length} gün • $experience',
                      style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 13)),
                    const SizedBox(height: 12),
                    Text('Pet koçun seçimlerini hazırladı. Sana en uygun olanı seç, başlayalım.',
                      style: TextStyle(color: Colors.white.withValues(alpha: .92), height: 1.35)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                child: Row(children: [
                  const Expanded(child: Text('ÖNERİLEN PROGRAM', style: TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w900, color: Color(0xFFA78BFA)))),
                  Text('${orderedPrograms.length} seçenek', style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                  itemCount: orderedPrograms.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final program = orderedPrograms[index];
                    final isRecommended = program.id == recommended.id;
                    final workoutCount = program.sessions.where((session) => !session.isRecovery).length;
                    final recoveryCount = program.sessions.length - workoutCount;
                    return Material(
                      color: isRecommended ? const Color(0xFF2A2242) : Theme.of(context).colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.pop(dialogContext, program),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  color: isRecommended ? const Color(0xFFA78BFA) : Theme.of(context).colorScheme.surface,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(isRecommended ? Icons.stars_rounded : Icons.fitness_center_rounded,
                                  color: isRecommended ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant, size: 20),
                              ),
                              const SizedBox(width: 11),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(program.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                                if (isRecommended) const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text('PET KOÇUNUN TERCİHİ', style: TextStyle(color: Color(0xFFA78BFA), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7)),
                                ),
                              ])),
                              const Icon(Icons.arrow_forward_rounded, size: 19, color: Color(0xFFA78BFA)),
                            ]),
                            const SizedBox(height: 10),
                            Text(program.description, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35)),
                            const SizedBox(height: 12),
                            Wrap(spacing: 7, runSpacing: 7, children: [
                              _programMeta(Icons.calendar_today_rounded, '${program.daysPerWeek} gün'),
                              _programMeta(Icons.bolt_rounded, '$workoutCount antrenman'),
                              if (recoveryCount > 0) _programMeta(Icons.self_improvement_rounded, '$recoveryCount dinlenme'),
                              _programMeta(Icons.schedule_rounded, '${program.durationMinutes} dk'),
                            ]),
                            if (isRecommended) ...[
                              const SizedBox(height: 12),
                              const Text('Bu program hedefin, seviyen ve uygun olduğun günlere göre öne çıkarıldı.',
                                style: TextStyle(color: Color(0xFFB49EFF), fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ]),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Şimdilik geç'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;

    final savedProgram = {
      'id': selected.id,
      'name': selected.name,
      'goal': selected.goal,
      'daysPerWeek': selected.daysPerWeek,
      'trainingDays': orderedDays,
      'durationMinutes': selected.durationMinutes,
      'experience': selected.experience,
      'sets': selected.sets,
      'reps': selected.reps,
      'restSeconds': selected.restSeconds,
      'sessions': selected.sessions.map((session) => {
        'day': session.day,
        'title': session.title,
        'focus': session.focus,
        'isRecovery': session.isRecovery,
        'exercises': session.exercises.map((exercise) => exercise.name).toList(),
      }).toList(),
    };
    await widget.prefs.setString('activeWorkoutProgram', jsonEncode(savedProgram));
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(selected.name),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * .55,
          child: ListView(children: [
            Text('${selected.goal} • ${orderedDays.join(', ')} • ${selected.durationMinutes} dakika'),
            const SizedBox(height: 8),
            Text('${selected.sets} set • ${selected.reps} tekrar • ${selected.restSeconds} sn dinlenme', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final session in selected.sessions) Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${session.day} — ${session.title}', style: const TextStyle(fontWeight: FontWeight.w800))),
                    if (session.isRecovery) const Icon(Icons.self_improvement_rounded, size: 19),
                  ]),
                  const SizedBox(height: 6),
                  if (session.isRecovery)
                    const Text('Bu gün salonda hafif kardiyo, mobilite ve toparlanma çalışması yap. Zorlayıcı tempo yok.')
                  else
                    for (final exercise in session.exercises)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text('• ${exercise.name} — ${exercise.muscleGroup}'),
                      ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Pet koçun hedefini, seviyeni, süreyi ve seçtiğin günleri dikkate alır. Program öneridir; ağrı veya olağandışı rahatsızlıkta egzersizi bırak.', style: TextStyle(fontSize: 12)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Kapat')),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              final firstSession = selected.sessions.firstWhere((session) => !session.isRecovery, orElse: () => selected.sessions.first);
              if (firstSession.exercises.isNotEmpty) _addWorkout(initialExercise: firstSession.exercises.first.name);
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('İlk antrenmana başla'),
          ),
        ],
      ),
    );
    if (mounted) _showMessage(context, '${selected.name} programın kaydedildi.');
  }

  Future<void> _addWorkout({String initialExercise = ''}) async {
    final exerciseController = TextEditingController(text: initialExercise);
    final setsController = TextEditingController(text: '3');
    final repsController = TextEditingController(text: '10');
    final weightController = TextEditingController(text: '0');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Antrenman kaydı'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: exerciseController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Egzersiz adı', hintText: 'Örn. Squat'),
              validator: (value) => value == null || value.trim().isEmpty ? 'Egzersiz adını yaz.' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: setsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Set sayısı'),
              validator: (value) => (int.tryParse(value ?? '') ?? 0) < 1 ? 'En az 1 set gir.' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: repsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Tekrar sayısı'),
              validator: (value) => (int.tryParse(value ?? '') ?? 0) < 1 ? 'En az 1 tekrar gir.' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Ağırlık (kg)'),
              validator: (value) => (double.tryParse((value ?? '').replaceAll(',', '.')) ?? -1) < 0 ? 'Geçerli bir ağırlık gir.' : null,
            ),
          ])),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Vazgeç')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, {
                  'exercise': exerciseController.text.trim(),
                  'sets': setsController.text.trim(),
                  'reps': repsController.text.trim(),
                  'weight': weightController.text.trim().replaceAll(',', '.'),
                });
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    exerciseController.dispose();
    setsController.dispose();
    repsController.dispose();
    weightController.dispose();

    if (result == null || !mounted) return;
    final entry = <String, dynamic>{
      ...result,
      'dateKey': _todayKey,
      'date': '${DateTime.now().day.toString().padLeft(2, '0')}.${DateTime.now().month.toString().padLeft(2, '0')}.${DateTime.now().year}',
    };
    setState(() => _workouts.add(entry));
    await widget.prefs.setString('workouts', jsonEncode(_workouts));
    await _addXp(20);
    if (mounted) _showMessage(context, 'Antrenman kaydedildi • +20 XP');
  }

  Widget _programMeta(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: const Color(0xFFA78BFA)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _simpleWorkoutAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 25),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  Widget _actionCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Card(child: ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ));
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}


class _AnimatedPetAvatar extends StatelessWidget {
  const _AnimatedPetAvatar({required this.pet, this.enable3d = true});

  final String pet;
  final bool enable3d;

  // CC0 low-poly wolf GLB. The model is a genuine 3D mesh, not an emoji or a rendered image.
  static const Map<String, String> _models = {
    '🐺': 'https://cdn.mint.gg/owned-artifacts/daded78493d3325e059274a8e00d6f49f46e78279037d5191ab058929eaefc8f',
    '🦊': 'https://cdn.mint.gg/owned-artifacts/45d826043d99d31be8fc5d3273db714f7bf42e739fc2e9fd34281bb6268360eb',
    '🐱': 'https://cdn.mint.gg/owned-artifacts/59d0bcd2bcbb84cf26430d14743dede2d653d72da53652c809be48c95d5e380c',
    '🐶': 'https://cdn.mint.gg/owned-artifacts/a4e42337d863343e6b83960ff9fb3b8971b2a491c9c6dcea89a6dd8a8f590626',
    '🐼': 'https://cdn.mint.gg/owned-artifacts/02dd142f24e1cc9e6680eb7592af321eb5005f8b8dca4b9fb3ac9155365c60cc',
    '🐰': 'https://cdn.mint.gg/owned-artifacts/02f0e453b83afbc2ab65262709c819ec177f2066e6e59c50621564dca1c0db13',
    '🦁': 'https://cdn.mint.gg/owned-artifacts/6309397534c42b5406fb8be85824871b3be3a3d7860f88bb8a8983d95825bb3d',
    '🐯': 'https://cdn.mint.gg/owned-artifacts/663edb92a2555880a6eb590678b8e3b97e12df806d8d2aebda823c8d26c2d63c',
    '🦌': 'https://cdn.mint.gg/owned-artifacts/82a5eb742b28fff7bd6cb461f270030a3e0058be647c05aaa0c31ab3d81e9881',
    '🐻': 'https://cdn.mint.gg/owned-artifacts/d099fa686ec1f9ccada31381461704c2fd7b4376be88a2ab165204aa8a2fad30',
  };

  @override
  Widget build(BuildContext context) {
    if (!enable3d) {
      return SizedBox(width: 220, height: 220, child: Center(child: Text(pet, style: const TextStyle(fontSize: 110))));
    }
    return SizedBox(
      width: 220,
      height: 220,
      child: ModelViewer(
        src: _models[pet] ?? _models['🐺']!,
        alt: 'FitPet Companion 3D animal',
        backgroundColor: Colors.transparent,
        cameraControls: true,
        autoRotate: true,
        disableZoom: false,
        ar: false,
        shadowIntensity: 0.8,
        exposure: 1.0,
      ),
    );
  }
}
