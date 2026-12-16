import 'package:flutter_test/flutter_test.dart';
import 'package:fitpet/fitness_catalog.dart';
import 'package:fitpet/content_library.dart';

void main() {
  test('content library contains curated distinct entries instead of generated duplicates', () {
    expect(fitPetContentLibrary.length, 40);
    expect(fitPetContentLibrary.map((item) => item.title).toSet().length, 40);
    expect(searchFitPetContent('Goblet squat', category: 'Egzersiz'), hasLength(1));
    expect(searchFitPetContent('', category: 'Yemek fikri').length, greaterThan(5));
  });

  test('exercise search matches names, muscle groups and equipment', () {
    expect(searchExercises('squat').map((e) => e.name), contains('Squat'));
    expect(searchExercises('Göğüs').length, greaterThan(0));
    expect(searchExercises('dambıl').length, greaterThan(0));
  });

  test('empty search returns the full catalogue', () {
    expect(searchExercises('').length, exerciseCatalog.length);
  });

  test('workout builder respects focus and duration', () {
    final short = buildWorkoutPlan(focus: 'Tüm vücut', durationMinutes: 20, experience: 'Orta');
    final long = buildWorkoutPlan(focus: 'Üst vücut', durationMinutes: 60, experience: 'İleri');
    expect(short.length, 3);
    expect(long.length, 4);
    expect(long.every((e) => ['Göğüs', 'Sırt', 'Omuz', 'Kol'].contains(e.muscleGroup)), isTrue);
  });

  test('beginner plan stays compact', () {
    final plan = buildWorkoutPlan(focus: 'Alt vücut', durationMinutes: 60, experience: 'Başlangıç');
    expect(plan.length, 3);
  });

  test('every supported goal receives five distinct program options', () {
    for (final goal in ['Kas geliştirme', 'Yağ kaybı', 'Güç kazanma', 'Dayanıklılık', 'Formda kalma', 'Kilo alma']) {
      final programs = generateWorkoutPrograms(goal: goal, daysPerWeek: 3, durationMinutes: 40, experience: 'Orta');
      expect(programs, hasLength(5), reason: goal);
      expect(programs.map((program) => program.name).toSet(), hasLength(5));
      expect(programs.every((program) => program.goal == goal), isTrue);
    }
  });

  test('weekly program follows selected training day count', () {
    for (var days = 1; days <= 7; days++) {
      final programs = generateWorkoutPrograms(goal: 'Kas geliştirme', daysPerWeek: days, durationMinutes: 40, experience: 'Başlangıç');
      expect(programs, hasLength(5));
      for (final program in programs) {
        expect(program.sessions, hasLength(days));
      }
    }
  });

  test('six and seven day schedules include active recovery', () {
    final sixDay = generateWorkoutPrograms(goal: 'Formda kalma', daysPerWeek: 6, durationMinutes: 40, experience: 'Orta').first;
    final sevenDay = generateWorkoutPrograms(goal: 'Formda kalma', daysPerWeek: 7, durationMinutes: 40, experience: 'Orta').first;
    expect(sixDay.sessions.where((session) => session.isRecovery).length, 1);
    expect(sevenDay.sessions.where((session) => session.isRecovery).length, 2);
  });

  test('goal changes training prescription', () {
    final strength = generateWorkoutPrograms(goal: 'Güç kazanma', daysPerWeek: 3, durationMinutes: 40, experience: 'İleri').first;
    final endurance = generateWorkoutPrograms(goal: 'Dayanıklılık', daysPerWeek: 3, durationMinutes: 40, experience: 'İleri').first;
    expect(strength.reps, '5–8');
    expect(endurance.reps, '12–15');
    expect(strength.restSeconds, greaterThan(endurance.restSeconds));
  });

  test('workout sessions use exactly the weekdays selected by the user', () {
    const selectedDays = ['Salı', 'Perşembe', 'Cumartesi'];
    final programs = generateWorkoutPrograms(
      goal: 'Kas geliştirme',
      daysPerWeek: selectedDays.length,
      trainingDays: selectedDays,
      durationMinutes: 40,
      experience: 'Orta',
    );
    for (final program in programs) {
      expect(program.sessions.map((session) => session.day).toList(), selectedDays);
    }
  });

  test('selected weekdays are ordered by the calendar, not tap order', () {
    final program = generateWorkoutPrograms(
      goal: 'Güç kazanma',
      daysPerWeek: 3,
      trainingDays: ['Cumartesi', 'Pazartesi', 'Perşembe'],
      durationMinutes: 40,
      experience: 'Orta',
    ).first;
    expect(program.sessions.map((session) => session.day).toList(),
        ['Pazartesi', 'Perşembe', 'Cumartesi']);
  });


  test('pet coach recommends a plan that fits the goal and weekly availability', () {
    final strength = generateWorkoutPrograms(
      goal: 'Güç kazanma',
      daysPerWeek: 3,
      trainingDays: ['Pazartesi', 'Çarşamba', 'Cuma'],
      durationMinutes: 40,
      experience: 'Orta',
    );
    expect(recommendWorkoutProgram(strength).name, 'Temel hareketler');

    final fatLoss = generateWorkoutPrograms(
      goal: 'Yağ kaybı',
      daysPerWeek: 5,
      trainingDays: ['Pazartesi', 'Salı', 'Perşembe', 'Cuma', 'Cumartesi'],
      durationMinutes: 40,
      experience: 'Orta',
    );
    expect(recommendWorkoutProgram(fatLoss).name, 'Hacim ve kondisyon');
  });

}
