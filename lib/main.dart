import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding.dart';
import 'fitness_catalog.dart';

void main() => runApp(const FitPetApp());

class FitPetApp extends StatefulWidget {
  const FitPetApp({super.key});

  @override
  State<FitPetApp> createState() => _FitPetAppState();
}

class _FitPetAppState extends State<FitPetApp> {
  ThemeMode _mode = ThemeMode.light;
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
      _mode = prefs.getBool('darkTheme') == false ? ThemeMode.light : ThemeMode.dark;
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
    const seed = Color(0xFFEF6258);
    return MaterialApp(
      title: 'FitPet',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F5),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFFF8F5), surfaceTintColor: Colors.transparent, elevation: 0),
        cardTheme: const CardThemeData(color: Colors.white, elevation: 0, margin: EdgeInsets.zero),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
          surface: const Color(0xFF211D1C),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF171414),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF171414), surfaceTintColor: Colors.transparent, elevation: 0),
        cardTheme: const CardThemeData(
          color: Color(0xFF1B1927),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (_prefs?.getBool('onboardingComplete') == true
              ? FitPetHome(prefs: _prefs!, onThemeChanged: _changeTheme, themeMode: _mode)
              : OnboardingFlow(onComplete: _finishOnboarding)),
    );
  }
}

class FitPetHome extends StatefulWidget {
  const FitPetHome({super.key, required this.prefs, required this.onThemeChanged, required this.themeMode});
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
    void sendMessage(StateSetter refresh, BuildContext dialogContext) {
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

  int get _level => (_xp ~/ 100) + 1;

  Future<void> _savePet() async {
    final name = _petNameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _petName = name);
    await widget.prefs.setString('petName', name);
    await widget.prefs.setString('pet', _pet);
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
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFB8C3A9), Color(0xFF68785C)]),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.pets_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          const Text('FitPet', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.5)),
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
                backgroundColor: const Color(0xFF30264B),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab > 3 ? 0 : _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Bugün'),
          NavigationDestination(icon: Icon(Icons.pets_rounded), label: 'Pet'),
          NavigationDestination(icon: Icon(Icons.fitness_center_rounded), label: 'Fitness'),
          NavigationDestination(icon: Icon(Icons.restaurant_rounded), label: 'Beslenme'),
        ],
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
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_todayLabel(), style: const TextStyle(color: Color(0xFFEA6258), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
          const SizedBox(height: 4),
          Text('Merhaba, $_userName 👋', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.7)),
        ])),
        Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFF1E5E0))),
          child: IconButton(padding: EdgeInsets.zero, onPressed: () => setState(() => _tab = 5), icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF39302D)))),
      ]),
      const SizedBox(height: 18),
      _petCard(context),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFF1E6E1))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.local_fire_department_rounded, color: Color(0xFFEF6258), size: 23), const SizedBox(width: 7), const Expanded(child: Text('Hareket serin', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16))), Text('$_weeklyWorkoutCount / 3 gün', style: const TextStyle(color: Color(0xFFEA6258), fontWeight: FontWeight.w800, fontSize: 12))]),
          const SizedBox(height: 12),
          Row(
            children: _weeklyActivity.map((day) {
              final active = (day['count'] as int) > 0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(children: [
                    Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFFEF6258) : const Color(0xFFF5EFEC),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(child: Icon(
                        active ? Icons.check_rounded : Icons.circle_outlined,
                        color: active ? Colors.white : const Color(0xFFD7C9C3),
                        size: 17,
                      )),
                    ),
                    const SizedBox(height: 6),
                    Text(day['label'] as String, style: const TextStyle(
                      fontSize: 10, color: Color(0xFF8E817B), fontWeight: FontWeight.w700,
                    )),
                  ]),
                ),
              );
            }).toList(),
          ),
        ])),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Bugünkü hedeflerin', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.4)), TextButton(onPressed: () => setState(() => _tab = 4), child: const Text('Tümünü gör'))]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: _miniGoal(context, Icons.water_drop_rounded, 'Su', '$_water/8', _water / 8, const Color(0xFF58A9E8), () => _setWater(_water + 1))),
        const SizedBox(width: 9),
        Expanded(child: _miniGoal(context, Icons.restaurant_rounded, 'Kalori', '$_todayCalories', (_todayCalories / 2000).clamp(0.0, 1.0), const Color(0xFFF0A34E), () => setState(() => _tab = 3))),
        const SizedBox(width: 9),
        Expanded(child: _miniGoal(context, Icons.bedtime_rounded, 'Uyku', _sleepHours == 0 ? '—' : _sleepHours.toStringAsFixed(1) + 's', (_sleepHours / 8).clamp(0.0, 1.0), const Color(0xFF9A82D9), _logSleep)),
      ]),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Bugünün görevi', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.4)), TextButton(onPressed: () => setState(() => _tab = 4), child: const Text('Görevler'))]),
      Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFFFE9E4), borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.directions_walk_rounded, color: Color(0xFFEA6258), size: 25)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_dailyQuestDone ? 'Görev tamamlandı!' : '20 dakika hareket et', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4C3430))), const SizedBox(height: 3), Text(_dailyQuestDone ? '+50 XP ödülünü aldın' : 'Tamamla ve +50 XP kazan', style: const TextStyle(fontSize: 12, color: Color(0xFF92736D)))])),
          IconButton(onPressed: _dailyQuestDone ? null : _completeDailyQuest, icon: Icon(_dailyQuestDone ? Icons.check_circle_rounded : Icons.arrow_forward_rounded, color: const Color(0xFFEA6258))),
        ])),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Gelişim özeti', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.4)), TextButton(onPressed: () => setState(() => _tab = 5), child: const Text('İstatistikler'))]),
      Row(children: [Expanded(child: _metric(context, 'Antrenman', '$_weeklyWorkoutCount', 'Son 7 gün', Icons.fitness_center_rounded)), const SizedBox(width: 10), Expanded(child: _metric(context, 'Deneyim puanı', '$_xp', 'Seviye $_level', Icons.bolt_rounded))]),
    ]);
  }

  Widget _miniGoal(BuildContext context, IconData icon, String title, String value, double progress, Color color, VoidCallback onTap) {
    return InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Container(padding: const EdgeInsets.fromLTRB(11, 13, 11, 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFF1E6E1))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 21), const SizedBox(height: 10),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF8E817B), fontWeight: FontWeight.w700)), const SizedBox(height: 9),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 5, backgroundColor: const Color(0xFFF3ECE8), valueColor: AlwaysStoppedAnimation(color))),
      ])));
  }
  Widget _petCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF786B), Color(0xFFEF6258), Color(0xFFE84F58)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF6258).withValues(alpha: .22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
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
                  color: const Color(0xFFBDE8C8),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.circle, size: 7, color: Color(0xFF25834A)),
                  SizedBox(width: 6),
                  Text('Keyfi yerinde', style: TextStyle(
                    color: Color(0xFF246B40), fontSize: 10, fontWeight: FontWeight.w800,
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
                    color: const Color(0xFFFFD9C9).withValues(alpha: .65),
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
                _AnimatedPetAvatar(pet: _pet),
                Positioned(
                  bottom: 4,
                  child: Container(
                    width: 94, height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF9F3540).withValues(alpha: .22),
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
            style: TextStyle(color: Color(0xFFFFEAE4), fontSize: 12, fontWeight: FontWeight.w600)),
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
                const Icon(Icons.favorite_rounded, color: Color(0xFFFFD8D5), size: 17),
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
                  valueColor: const AlwaysStoppedAnimation(Color(0xFFFFE4A8)),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.stars_rounded, color: Color(0xFFFFE4A8), size: 17),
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
                  foregroundColor: const Color(0xFFE65355),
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
            colors: [Color(0xFFB8D9C0), Color(0xFFE4E9B8), Color(0xFF8FAF78)],
            stops: [0, .58, 1],
          ))),
          Positioned(top: 25, right: 34, child: Container(width: 54, height: 54,
            decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFFFF1BD).withValues(alpha: .88),
              boxShadow: [BoxShadow(color: const Color(0xFFFFE9A3).withValues(alpha: .6), blurRadius: 30, spreadRadius: 8)]))),
          Positioned(top: 20, left: 16, child: _forestTree(76, const Color(0xFF527D58))),
          Positioned(top: 42, right: 4, child: _forestTree(100, const Color(0xFF426C4C))),
          Positioned(top: 94, left: -12, child: _forestTree(92, const Color(0xFF6F9560))),
          Positioned(top: 104, right: 42, child: _forestTree(68, const Color(0xFF789A61))),
          Positioned(left: -35, right: -35, bottom: -82, child: Container(height: 190,
            decoration: const BoxDecoration(color: Color(0xFF668D59), borderRadius: BorderRadius.all(Radius.elliptical(260, 130))))),
          Positioned(left: 60, right: 36, bottom: -105, child: Container(height: 170,
            decoration: const BoxDecoration(color: Color(0xFF89A96A), borderRadius: BorderRadius.all(Radius.elliptical(250, 120))))),
          Positioned(left: 0, right: 0, bottom: 0, child: Container(height: 48,
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [const Color(0xFF799C61).withValues(alpha: 0), const Color(0xFF557C4B)])))),
          Positioned(left: 22, bottom: 27, child: _forestFlower(const Color(0xFFFFE4A6))),
          Positioned(right: 25, bottom: 37, child: _forestFlower(const Color(0xFFFFF0D1))),
          Positioned(left: 72, bottom: 17, child: _forestFlower(const Color(0xFFF3B5A4))),
          Positioned(left: 12, bottom: 43, child: _forestGym()),
          Positioned(right: 17, bottom: 52, child: _forestLantern()),
          Positioned(top: 8, left: 0, right: 0, child: Center(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .72), borderRadius: BorderRadius.circular(30)),
            child: const Text('ORMAN YUVASI', style: TextStyle(color: Color(0xFF466447), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1))))),
          Positioned(left: 0, right: 0, bottom: 38, child: Column(children: [
            GestureDetector(
              onTap: _petInteraction,
              child: _AnimatedPetAvatar(pet: _pet),
            ),
            const SizedBox(height: 2),
            Text(_petName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900,
              shadows: [Shadow(color: Color(0x88405C3C), blurRadius: 8, offset: Offset(0, 2))])),
            const Text('Seninle sohbet etmeye hazır 💬', style: TextStyle(color: Color(0xFFF4F6DF), fontSize: 11, fontWeight: FontWeight.w700,
              shadows: [Shadow(color: Color(0x88405C3C), blurRadius: 6)])),
          ])),
          const Positioned(left: 14, bottom: 13, child: Icon(Icons.grass_rounded, size: 32, color: Color(0xCC416B43))),
          const Positioned(right: 14, bottom: 12, child: Icon(Icons.local_florist_rounded, size: 29, color: Color(0xFFFFE3A4))),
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
          const Icon(Icons.eco_rounded, color: Color(0xFF557B4D), size: 22),
          const SizedBox(width: 10),
          const Expanded(child: Text('Bu yuva seninle birlikte büyüyecek. Alışkanlıklarınla yeni orman alanları açılacak.',
            style: TextStyle(color: Color(0xFF486344), fontSize: 12, height: 1.35, fontWeight: FontWeight.w600))),
          Text('$_bond/100', style: const TextStyle(color: Color(0xFF486344), fontWeight: FontWeight.w900)),
        ]),
      ),
    ]);
  }

  Widget _forestGym() {
    return SizedBox(width: 142, height: 112, child: Stack(alignment: Alignment.bottomCenter, children: [
      Positioned(bottom: 0, child: Container(width: 132, height: 66,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFB98252), Color(0xFF805236)]),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: const Color(0xFF69452F), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x553C4B31), blurRadius: 8, offset: Offset(2, 5))],
        ),
      )),
      Positioned(bottom: 61, child: Transform.rotate(angle: -.42, child: Container(
        width: 77, height: 22, decoration: BoxDecoration(color: const Color(0xFF694334),
          borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF4F362D), width: 2))))),
      Positioned(bottom: 61, child: Transform.rotate(angle: .42, child: Container(
        width: 77, height: 22, decoration: BoxDecoration(color: const Color(0xFF8D573B),
          borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF4F362D), width: 2))))),
      Positioned(bottom: 0, left: 27, child: Container(width: 24, height: 42,
        decoration: BoxDecoration(color: const Color(0xFF563C2D), borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          border: Border.all(color: const Color(0xFF3F3027), width: 2)))),
      Positioned(bottom: 0, right: 27, child: Container(width: 24, height: 42,
        decoration: BoxDecoration(color: const Color(0xFF563C2D), borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          border: Border.all(color: const Color(0xFF3F3027), width: 2)))),
      Positioned(bottom: 14, left: 12, child: _woodDumbbell()),
      Positioned(bottom: 14, right: 12, child: _woodDumbbell()),
      Positioned(bottom: 16, left: 57, child: Container(width: 29, height: 30,
        decoration: BoxDecoration(color: const Color(0xFFFFE6A1), borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF68452E), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x99FFE6A1), blurRadius: 9)]),
        child: const Icon(Icons.fitness_center_rounded, color: Color(0xFF795333), size: 19))),
      Positioned(bottom: 75, right: 4, child: Container(width: 5, height: 24, color: const Color(0xFF6D4934))),
      Positioned(bottom: 92, right: 0, child: const Icon(Icons.flag_rounded, color: Color(0xFFFFE3A4), size: 18)),
    ]));
  }

  Widget _woodDumbbell() {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 17, decoration: BoxDecoration(color: const Color(0xFF6D452D), borderRadius: BorderRadius.circular(3))),
      Container(width: 15, height: 5, decoration: BoxDecoration(color: const Color(0xFFD3A06B), borderRadius: BorderRadius.circular(3))),
      Container(width: 8, height: 17, decoration: BoxDecoration(color: const Color(0xFF6D452D), borderRadius: BorderRadius.circular(3))),
    ]);
  }

  Widget _forestLantern() {
    return Container(width: 25, height: 36,
      decoration: BoxDecoration(color: const Color(0xFF78583B), borderRadius: BorderRadius.circular(7),
        boxShadow: const [BoxShadow(color: Color(0x55FFE6A1), blurRadius: 12, spreadRadius: 2)]),
      child: const Icon(Icons.lightbulb_rounded, color: Color(0xFFFFE6A1), size: 19));
  }

  Widget _forestTree(double size, Color color) {
    return SizedBox(width: size, height: size * 1.25, child: Stack(alignment: Alignment.topCenter, children: [
      Positioned(bottom: 0, child: Container(width: size * .13, height: size * .55,
        decoration: BoxDecoration(color: const Color(0xFF795B42), borderRadius: BorderRadius.circular(8)))),
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withValues(alpha: .2), blurRadius: 8, offset: const Offset(2, 5))])),
      Positioned(top: size * .18, left: size * .18, child: Container(width: size * .25, height: size * .18,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)))),
    ]));
  }

  Widget _forestFlower(Color color) => Icon(Icons.local_florist_rounded, size: 17, color: color);

  Widget _habitatAction({required IconData icon, required String label, required VoidCallback onTap}) {
    return Material(color: const Color(0xFFF0F4EA), borderRadius: BorderRadius.circular(15),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 9),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 17, color: const Color(0xFF56764E)),
            const SizedBox(width: 7),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF486344), fontWeight: FontWeight.w800, fontSize: 12))),
          ]))));
  }

  Widget _section(BuildContext context, int index) {
    final title = index < _pages.length ? _pages[index] : 'FitPet';
    final details = <int, String>{
      1: 'Companion dostunu seç, tanı ve birlikte gelişin.',
      2: 'Antrenmanlarını planla, setlerini ve gelişimini takip et.',
      3: 'Kalori ve makro hedeflerini günlük olarak kaydet.',
      4: 'Küçük görevleri tamamla, XP ve rozetler kazan.',
      5: 'Alışkanlıklarını ve ilerlemeni tek yerde incele.',
    };
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text(details[index] ?? 'FitPet hesabın ve kişisel ayarların.'),
      const SizedBox(height: 22),
      if (index == 1) ...[
        _forestHabitat(context),
        const SizedBox(height: 18),
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
          Text(_pet, style: const TextStyle(fontSize: 88)),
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
        Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Antrenman günlüğün', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
              CircleAvatar(child: Text('${_workouts.length}')),
            ]),
            const SizedBox(height: 6),
            Text('Yaptığın egzersizleri, setleri, tekrarları ve ağırlıkları kaydet.'),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: _generateWorkoutPlan,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Akıllı program oluştur'),
            )),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(
              onPressed: _browseExercises,
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('Egzersiz kütüphanesi'),
            )),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: TextButton.icon(
              onPressed: _addWorkout,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Serbest antrenman kaydet'),
            )),
          ]),
        )),
        const SizedBox(height: 14),
        if (_personalRecords.isNotEmpty) ...[
          Text('Kişisel rekorların', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(child: Column(children: [
            for (final record in _personalRecords.take(5))
              ListTile(
                dense: true,
                leading: const Icon(Icons.emoji_events_rounded),
                title: Text(record['exercise'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('En yüksek ağırlık: ${(record['weight'] as double).toStringAsFixed(1)} kg'),
                trailing: Text('${record['reps']} tekrar'),
              ),
          ])),
          const SizedBox(height: 14),
        ],
        if (_workouts.isEmpty)
          const Card(child: Padding(
            padding: EdgeInsets.all(22),
            child: Column(children: [
              Icon(Icons.fitness_center_rounded, size: 38),
              SizedBox(height: 10),
              Text('Henüz kayıt yok', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('İlk antrenmanını kaydettiğinde burada görünecek.'),
            ]),
          ))
        else ...[
          Text('Son kayıtların', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (final workout in _workouts.reversed)
            Card(child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.fitness_center_rounded)),
              title: Text(workout['exercise'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${workout['sets']} set × ${workout['reps']} tekrar • ${workout['weight']} kg'),
              trailing: Text(workout['date'] as String, style: Theme.of(context).textTheme.bodySmall),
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
              Expanded(child: _nutritionMetric(context, 'Protein', '$_todayProtein g', const Color(0xFF70C8A0))),
              const SizedBox(width: 8),
              Expanded(child: _nutritionMetric(context, 'Karbonhidrat', '$_todayCarbs g', const Color(0xFFFFB45E))),
              const SizedBox(width: 8),
              Expanded(child: _nutritionMetric(context, 'Yağ', '$_todayFat g', const Color(0xFF8FAEFF))),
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, refresh) {
        final results = searchExercises(searchController.text);
        return SafeArea(child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: SizedBox(height: MediaQuery.of(context).size.height * .72, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Egzersiz kütüphanesi', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: searchController, onChanged: (_) => refresh(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Hareket, kas grubu veya ekipman ara', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Expanded(child: ListView.builder(itemCount: results.length, itemBuilder: (context, index) {
                final exercise = results[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Icon(Icons.fitness_center_rounded)),
                  title: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${exercise.muscleGroup} • ${exercise.equipment}'),
                  onTap: () { Navigator.pop(sheetContext); _addWorkout(initialExercise: exercise.name); },
                );
              })),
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
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pet koçunun en iyi program önerisi'),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * .62,
          child: ListView.separated(
            itemCount: orderedPrograms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final program = orderedPrograms[index];
              final isRecommended = program.id == recommended.id;
              final workoutCount = program.sessions.where((session) => !session.isRecovery).length;
              final recoveryCount = program.sessions.length - workoutCount;
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(dialogContext, program),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        CircleAvatar(child: Text('${index + 1}')),
                        const SizedBox(width: 10),
                        Expanded(child: Text(program.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                        if (isRecommended) const Chip(label: Text('Pet koçunun seçimi')),
                        const Icon(Icons.chevron_right_rounded),
                      ]),
                      const SizedBox(height: 8),
                      Text(program.description, style: Theme.of(context).textTheme.bodySmall),
                      if (isRecommended) const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text('Hedefin, seviyen ve seçtiğin gün dağılımına göre en uygun seçenek.', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      Text('Günlerin: ${program.sessions.map((session) => session.day).join(' • ')}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        Chip(label: Text('${program.daysPerWeek} seçili gün')),
                        Chip(label: Text('$workoutCount antrenman')),
                        if (recoveryCount > 0) Chip(label: Text('$recoveryCount toparlanma')),
                        Chip(label: Text('${program.durationMinutes} dk')),
                      ]),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Daha sonra'))],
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


class _AnimatedPetAvatar extends StatefulWidget {
  const _AnimatedPetAvatar({required this.pet});

  final String pet;

  @override
  State<_AnimatedPetAvatar> createState() => _AnimatedPetAvatarState();
}

class _AnimatedPetAvatarState extends State<_AnimatedPetAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _float;
  late final Animation<double> _scale;
  late final Animation<double> _tilt;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    )..repeat(reverse: true);
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    _float = Tween<double>(begin: 4, end: -5).animate(curve);
    _scale = Tween<double>(begin: .965, end: 1.025).animate(curve);
    _tilt = Tween<double>(begin: -.025, end: .025).animate(curve);
  }

  @override
  void didUpdateWidget(covariant _AnimatedPetAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pet != widget.pet) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _float.value),
        child: Transform.rotate(
          angle: _tilt.value,
          child: Transform.scale(scale: _scale.value, child: child),
        ),
      ),
      child: SizedBox(
        width: 154,
        height: 154,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  center: Alignment(-.35, -.42),
                  radius: .9,
                  colors: [Color(0xFFFFF2E8), Color(0xFFFFC4AD), Color(0xFFE99A8B)],
                  stops: [0, .62, 1],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7E3033).withValues(alpha: .18),
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                  ),
                  const BoxShadow(
                    color: Color(0x55FFFFFF),
                    blurRadius: 8,
                    offset: Offset(-5, -5),
                  ),
                ],
                border: Border.all(color: Colors.white.withValues(alpha: .75), width: 2),
              ),
            ),
            Positioned(
              top: 17,
              left: 28,
              child: Container(
                width: 35,
                height: 13,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .38),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            Text(
              widget.pet,
              style: const TextStyle(
                fontSize: 103,
                height: 1,
                shadows: [
                  Shadow(color: Color(0x663B1B1B), blurRadius: 17, offset: Offset(0, 11)),
                  Shadow(color: Color(0x44FFFFFF), blurRadius: 3, offset: Offset(-2, -2)),
                ],
              ),
            ),
            Positioned(
              bottom: 11,
              right: 17,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE7B1),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [BoxShadow(color: Color(0x443B1B1B), blurRadius: 7, offset: Offset(0, 3))],
                ),
                child: const Icon(Icons.auto_awesome_rounded, size: 13, color: Color(0xFFB46A38)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
