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
