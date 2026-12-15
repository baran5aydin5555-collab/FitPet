import 'package:flutter_test/flutter_test.dart';
import 'package:fitpet/main.dart';

void main() {
  testWidgets('FitPet dashboard starts and shows its brand', (tester) async {
    await tester.pumpWidget(const FitPetApp());
    expect(find.text('FitPet'), findsOneWidget);
    expect(find.text('Günlük hedefler'), findsOneWidget);
    expect(find.text('Companion STÜDYOSU'), findsNothing);
  });
}
