class Exercise {
  const Exercise({
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.instructions,
    this.secondaryMuscles = const [],
  });

  final String name;
  final String muscleGroup;
  final String equipment;
  final String instructions;
  final List<String> secondaryMuscles;
}

const exerciseCatalog = <Exercise>[
  Exercise(name: 'Squat', muscleGroup: 'Bacak', equipment: 'Vücut ağırlığı', instructions: 'Ayakları omuz genişliğinde aç. Kalçayı geriye ve aşağı indir; dizleri ayak yönünde tut.', secondaryMuscles: ['Kalça', 'Karın']),
  Exercise(name: 'Goblet Squat', muscleGroup: 'Bacak', equipment: 'Dambıl', instructions: 'Dambılı göğüs hizasında tut. Kontrollü çömel ve topuklardan güç alarak yüksel.', secondaryMuscles: ['Kalça', 'Karın']),
  Exercise(name: 'Lunge', muscleGroup: 'Bacak', equipment: 'Vücut ağırlığı', instructions: 'Bir adım öne al. Her iki dizi kontrollü bük, gövdeyi dik tut ve başlangıca dön.', secondaryMuscles: ['Kalça']),
  Exercise(name: 'Romanian Deadlift', muscleGroup: 'Arka bacak', equipment: 'Dambıl / bar', instructions: 'Dizleri hafif bük. Kalçadan geriye katlanırken ağırlığı bacaklara yakın indir; sırtı nötr tut.', secondaryMuscles: ['Kalça', 'Sırt']),
  Exercise(name: 'Push-up', muscleGroup: 'Göğüs', equipment: 'Vücut ağırlığı', instructions: 'Gövdeyi düz hizada tut. Dirsekleri kontrollü bükerek göğsü yere yaklaştır ve it.', secondaryMuscles: ['Triceps', 'Omuz', 'Karın']),
  Exercise(name: 'Bench Press', muscleGroup: 'Göğüs', equipment: 'Bar / bench', instructions: 'Kürek kemiklerini sabitle. Barı kontrollü indir ve ayakları yere basarak yukarı it.', secondaryMuscles: ['Triceps', 'Omuz']),
  Exercise(name: 'Dumbbell Row', muscleGroup: 'Sırt', equipment: 'Dambıl', instructions: 'Gövdeyi sabitle. Dirseği kalçaya doğru çek, omzu kulağa yükseltme.', secondaryMuscles: ['Biceps']),
  Exercise(name: 'Lat Pulldown', muscleGroup: 'Sırt', equipment: 'Kablo makinesi', instructions: 'Barı üst göğse doğru çek. Gövdeyi aşırı geriye yatırmadan kontrollü bırak.', secondaryMuscles: ['Biceps']),
  Exercise(name: 'Shoulder Press', muscleGroup: 'Omuz', equipment: 'Dambıl', instructions: 'Karın kaslarını sık. Ağırlıkları omuz hizasından kontrollü yukarı it.', secondaryMuscles: ['Triceps']),
  Exercise(name: 'Lateral Raise', muscleGroup: 'Omuz', equipment: 'Dambıl', instructions: 'Dirsekleri hafif bük. Ağırlıkları omuz hizasına kadar kontrollü yana kaldır.', secondaryMuscles: ['Üst trapez']),
  Exercise(name: 'Biceps Curl', muscleGroup: 'Kol', equipment: 'Dambıl', instructions: 'Dirsekleri gövde yanında sabit tut. Ağırlığı sallanmadan kaldır ve indir.', secondaryMuscles: ['Ön kol']),
  Exercise(name: 'Triceps Extension', muscleGroup: 'Kol', equipment: 'Dambıl', instructions: 'Dirsekleri sabit tutarak ağırlığı kontrollü indir ve dirsekleri açarak yükselt.', secondaryMuscles: ['Omuz']),
  Exercise(name: 'Plank', muscleGroup: 'Karın', equipment: 'Vücut ağırlığı', instructions: 'Dirsekleri omuz altında konumlandır. Baş, kalça ve topukları aynı hizada tut.', secondaryMuscles: ['Omuz']),
  Exercise(name: 'Dead Bug', muscleGroup: 'Karın', equipment: 'Vücut ağırlığı', instructions: 'Bel boşluğunu kontrollü koru. Karşı kol ve bacağı yavaşça uzatıp başlangıca dön.', secondaryMuscles: []),
  Exercise(name: 'Calf Raise', muscleGroup: 'Baldır', equipment: 'Vücut ağırlığı / dambıl', instructions: 'Dengeyi koru. Topukları yükselt, tepede kısa bekle ve yavaşça indir.', secondaryMuscles: []),
  Exercise(name: 'Incline Dumbbell Press', muscleGroup: 'Göğüs', equipment: 'Eğimli bench / dambıl', instructions: 'Bench açısını hafif eğimli ayarla. Kürek kemiklerini sabitle; dambılları üst göğüs hizasına kontrollü indirip yukarı it.', secondaryMuscles: ['Triceps', 'Ön omuz']),
  Exercise(name: 'Chest Supported Row', muscleGroup: 'Sırt', equipment: 'Eğimli bench / dambıl', instructions: 'Göğsünü sehpaya dayalı tut. Dirsekleri geriye çekerek kürek kemiklerini yaklaştır; ağırlığı savurmadan indir.', secondaryMuscles: ['Biceps', 'Arka omuz']),
  Exercise(name: 'Seated Cable Row', muscleGroup: 'Sırt', equipment: 'Kablo makinesi', instructions: 'Omurganı nötr tut. Tutacağı gövdene doğru çek, omuzlarını kulaklarından uzak tut ve kontrollü bırak.', secondaryMuscles: ['Biceps']),
  Exercise(name: 'Leg Press', muscleGroup: 'Bacak', equipment: 'Leg press makinesi', instructions: 'Belini sırtlıktan ayırmadan platformu kontrollü indir. Dizlerini kilitlemeden topuklarınla it.', secondaryMuscles: ['Kalça']),
  Exercise(name: 'Leg Extension', muscleGroup: 'Bacak', equipment: 'Leg extension makinesi', instructions: 'Diz eklemini makinenin dönme ekseniyle hizala. Bacaklarını kontrollü uzat, üstte kısa sık ve yavaş indir.', secondaryMuscles: []),
  Exercise(name: 'Seated Leg Curl', muscleGroup: 'Arka bacak', equipment: 'Leg curl makinesi', instructions: 'Kalçanı oturağa sabitle. Topuklarını aşağı ve geriye çek, dönüşü yavaşça kontrol et.', secondaryMuscles: ['Baldır']),
  Exercise(name: 'Hip Thrust', muscleGroup: 'Kalça', equipment: 'Bench / bar veya dambıl', instructions: 'Kürek kemiklerini sehpaya yerleştir. Kalçanı kaldırırken kaburgaları aşağıda tut; belini aşırı çukurlaştırmadan tepede sık.', secondaryMuscles: ['Arka bacak']),
  Exercise(name: 'Face Pull', muscleGroup: 'Omuz', equipment: 'Kablo / ip tutacak', instructions: 'İpi yüz hizasına çek. Dirsekleri dışarı aç, omuzları aşağıda tut ve kürek kemiklerini kontrollü yaklaştır.', secondaryMuscles: ['Arka omuz', 'Üst sırt']),
  Exercise(name: 'Reverse Dumbbell Fly', muscleGroup: 'Omuz', equipment: 'Dambıl', instructions: 'Kalçadan öne eğil ve sırtını nötr tut. Kolları hafif bükülü şekilde yana aç; ağırlığı momentumla savurma.', secondaryMuscles: ['Üst sırt']),
  Exercise(name: 'Hammer Curl', muscleGroup: 'Kol', equipment: 'Dambıl', instructions: 'Avuç içleri birbirine bakacak şekilde tut. Dirsekleri gövde yanında sabit tutarak dambılları kontrollü kaldırıp indir.', secondaryMuscles: ['Ön kol']),
  Exercise(name: 'Cable Triceps Pushdown', muscleGroup: 'Kol', equipment: 'Kablo makinesi', instructions: 'Dirsekleri gövde yanında sabitle. Ön kolları aşağı uzat, üst kolları oynatmadan başlangıca dön.', secondaryMuscles: []),
  Exercise(name: 'Bulgarian Split Squat', muscleGroup: 'Bacak', equipment: 'Bench / vücut ağırlığı veya dambıl', instructions: 'Arka ayağını sehpaya yerleştir. Öndeki ayağın tamamına basarak kontrollü alçal ve yüksel; dengeyi koru.', secondaryMuscles: ['Kalça']),
  Exercise(name: 'Cable Crunch', muscleGroup: 'Karın', equipment: 'Kablo / ip tutacak', instructions: 'Kalçayı sabit tut. Kaburgaları leğen kemiğine yaklaştırarak gövdeyi bük; hareketi kollarla çekme.', secondaryMuscles: []),
];

List<Exercise> searchExercises(String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return exerciseCatalog;
  return exerciseCatalog.where((exercise) =>
    exercise.name.toLowerCase().contains(normalized) ||
    exercise.muscleGroup.toLowerCase().contains(normalized) ||
    exercise.equipment.toLowerCase().contains(normalized) ||
    exercise.secondaryMuscles.any((muscle) => muscle.toLowerCase().contains(normalized))
  ).toList();
}



List<Exercise> buildWorkoutPlan({
  required String focus,
  required int durationMinutes,
  required String experience,
}) {
  final candidates = focus == 'Tüm vücut'
      ? ['Bacak', 'Göğüs', 'Sırt', 'Omuz', 'Karın']
      : focus == 'Üst vücut'
          ? ['Göğüs', 'Sırt', 'Omuz', 'Kol']
          : ['Bacak', 'Arka bacak', 'Baldır', 'Kalça'];
  final selected = <Exercise>[];
  for (final group in candidates) {
    final match = exerciseCatalog.where((e) => e.muscleGroup == group);
    if (match.isNotEmpty) selected.add(match.first);
  }
  final limit = durationMinutes <= 20 ? 3 : durationMinutes <= 40 ? 4 : 5;
  final experienceLimit = experience == 'Başlangıç' ? 3 : limit;
  return selected.take(experienceLimit).toList();
}

class WorkoutSession {
  const WorkoutSession({
    required this.day,
    required this.title,
    required this.focus,
    required this.exercises,
    this.isRecovery = false,
  });
  final String day;
  final String title;
  final String focus;
  final List<Exercise> exercises;
  final bool isRecovery;
}

class WorkoutProgram {
  const WorkoutProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.goal,
    required this.daysPerWeek,
    required this.durationMinutes,
    required this.experience,
    required this.sessions,
    required this.sets,
    required this.reps,
    required this.restSeconds,
  });
  final String id;
  final String name;
  final String description;
  final String goal;
  final int daysPerWeek;
  final int durationMinutes;
  final String experience;
  final List<WorkoutSession> sessions;
  final int sets;
  final String reps;
  final int restSeconds;
}

List<WorkoutProgram> generateWorkoutPrograms({
  required String goal,
  required int daysPerWeek,
  required int durationMinutes,
  required String experience,
  List<String>? trainingDays,
}) {
  final orderedWeekdays = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
  final selectedDays = trainingDays == null || trainingDays.isEmpty
      ? <String>[]
      : orderedWeekdays.where((day) => trainingDays.contains(day)).toList();
  if (selectedDays.isEmpty) {
    final fallbackCount = daysPerWeek.clamp(1, 7);
    for (var index = 0; index < fallbackCount; index++) {
      selectedDays.add(orderedWeekdays[(index * 7 ~/ fallbackCount)]);
    }
  }
  final days = selectedDays.length;
  final isStrength = goal == 'Güç kazanma';
  final isEndurance = goal == 'Dayanıklılık';
  final isFatLoss = goal == 'Yağ kaybı';
  final isWeightGain = goal == 'Kilo alma';
  final reps = isStrength ? '5–8' : isEndurance ? '12–15' : isFatLoss ? '10–15' : '8–12';
  final sets = experience == 'Başlangıç' ? 2 : (isStrength ? 4 : 3);
  final rest = isStrength ? 120 : 75;
  final templates = <({String name, String description, List<String> focuses})>[
    (name: 'Dengeli tüm vücut', description: 'Her antrenmanda temel kas gruplarını çalıştıran dengeli yaklaşım.', focuses: ['Tüm vücut A', 'Tüm vücut B', 'Tüm vücut C']),
    (name: 'Üst / alt vücut', description: 'Üst ve alt vücut günlerini dönüşümlü çalıştırır; toparlanmaya alan bırakır.', focuses: ['Üst vücut', 'Alt vücut']),
    (name: 'İtme / çekme / bacak', description: 'Göğüs-omuz-triceps, sırt-biceps ve bacak günlerine ayrılır.', focuses: ['İtme', 'Çekme', 'Bacak']),
    (name: 'Temel hareketler', description: 'Az sayıda temel harekete ve kontrollü ilerlemeye odaklanır.', focuses: ['Temel A', 'Temel B', 'Temel C']),
    (name: 'Hacim ve kondisyon', description: 'Orta tekrar aralığı, dengeli kuvvet çalışması ve aktif toparlanma içerir.', focuses: ['Karma A', 'Karma B', 'Karma C']),
  ];

  List<Exercise> exercisesFor(String focus, int variant) {
    final groups = switch (focus) {
      'Üst vücut' => ['Göğüs', 'Sırt', 'Omuz', 'Kol'],
      'Alt vücut' => ['Bacak', 'Arka bacak', 'Baldır'],
      'İtme' => ['Göğüs', 'Omuz', 'Kol'],
      'Çekme' => ['Sırt', 'Kol'],
      'Bacak' => ['Bacak', 'Arka bacak', 'Baldır'],
      'Temel A' => ['Bacak', 'Göğüs', 'Sırt', 'Karın'],
      'Temel B' => ['Arka bacak', 'Omuz', 'Kol', 'Karın'],
      'Temel C' => ['Bacak', 'Göğüs', 'Sırt'],
      'Karma A' => ['Bacak', 'Göğüs', 'Sırt', 'Karın'],
      'Karma B' => ['Arka bacak', 'Omuz', 'Kol', 'Karın'],
      'Karma C' => ['Bacak', 'Sırt', 'Omuz', 'Karın'],
      'Tüm vücut A' => ['Bacak', 'Göğüs', 'Sırt', 'Karın'],
      'Tüm vücut B' => ['Arka bacak', 'Omuz', 'Kol', 'Baldır'],
      _ => ['Bacak', 'Göğüs', 'Sırt', 'Omuz', 'Karın'],
    };
    final result = <Exercise>[];
    for (var index = 0; index < groups.length; index++) {
      final matches = exerciseCatalog.where((e) => e.muscleGroup == groups[index]).toList();
      if (matches.isNotEmpty) result.add(matches[(variant + index) % matches.length]);
    }
    final limit = durationMinutes <= 20 ? 3 : durationMinutes <= 40 ? 4 : 5;
    return result.take(limit).toList();
  }

  final programs = <WorkoutProgram>[];
  for (var templateIndex = 0; templateIndex < templates.length; templateIndex++) {
    final template = templates[templateIndex];
    final sessions = <WorkoutSession>[];
    for (var dayIndex = 0; dayIndex < days; dayIndex++) {
      final selectedDay = selectedDays[dayIndex];
      // Five demanding sessions maximum; additional selected gym days become recovery sessions.
      final recovery = days >= 6 && dayIndex >= 5;
      if (recovery) {
        sessions.add(WorkoutSession(
          day: selectedDay,
          title: 'Aktif toparlanma',
          focus: 'Hafif yürüyüş ve mobilite',
          exercises: const [],
          isRecovery: true,
        ));
        continue;
      }
      final rotation = template.focuses[dayIndex % template.focuses.length];
      final focus = isEndurance && templateIndex == 4 ? 'Karma C' : rotation;
      sessions.add(WorkoutSession(
        day: selectedDay,
        title: focus,
        focus: focus,
        exercises: exercisesFor(focus, templateIndex + dayIndex),
      ));
    }
    final goalNote = isFatLoss
        ? 'Yağ kaybı hedefini desteklemek için kuvvet çalışmasını sürdürülebilir hareketlilikle birleştirir.'
        : isWeightGain
            ? 'Kas ve kilo artışı hedefinde düzenli kuvvet çalışması ve yeterli toparlanmayı destekler.'
            : isEndurance
                ? 'Dayanıklılık hedefi için kontrollü tempo ve daha yüksek tekrar aralığı kullanır.'
                : isStrength
                    ? 'Temel hareketlerde kontrollü yük artışı ve daha uzun dinlenme araları hedefler.'
                    : goal == 'Kas geliştirme'
                        ? 'Kas gelişimi için dengeli hacim ve kas grubu dağılımı sunar.'
                        : 'Genel kondisyonu ve sürdürülebilir egzersiz alışkanlığını destekler.';
    programs.add(WorkoutProgram(
      id: 'goal_${templateIndex}_${days}_${durationMinutes}',
      name: template.name,
      description: '$goalNote ${template.description}',
      goal: goal,
      daysPerWeek: days,
      durationMinutes: durationMinutes,
      experience: experience,
      sessions: sessions,
      sets: sets,
      reps: reps,
      restSeconds: rest,
    ));
  }

  return programs;
}

WorkoutProgram recommendWorkoutProgram(List<WorkoutProgram> programs) {
  if (programs.isEmpty) {
    throw ArgumentError.value(programs, 'programs', 'At least one program is required.');
  }
  int score(WorkoutProgram program) {
    var value = 0;
    final days = program.daysPerWeek;
    if (program.goal == 'Güç kazanma' && program.name == 'Temel hareketler') value += 8;
    if ((program.goal == 'Yağ kaybı' || program.goal == 'Dayanıklılık') &&
        program.name == 'Hacim ve kondisyon') value += 8;
    if ((program.goal == 'Kas geliştirme' || program.goal == 'Kilo alma') &&
        program.name == 'İtme / çekme / bacak') value += 5;
    if (days <= 3 && program.name == 'Dengeli tüm vücut') value += 7;
    if (days == 4 && program.name == 'Üst / alt vücut') value += 7;
    if (days >= 5 && program.name == 'İtme / çekme / bacak') value += 7;
    if (program.experience == 'Başlangıç' &&
        program.name == 'Dengeli tüm vücut') value += 3;
    return value;
  }

  return programs.reduce((best, candidate) =>
      score(candidate) > score(best) ? candidate : best);
}
