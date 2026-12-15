import 'package:flutter_test/flutter_test.dart';
import 'package:fitpet/fitness_catalog.dart';

void main() {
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
}
