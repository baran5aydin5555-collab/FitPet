import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitpet/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('new user can complete onboarding and reach dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitPetApp(enable3d: false));
    await tester.pumpAndSettle();

    expect(find.text('Antrenman yap. Görevleri tamamla. Seviye atla.'), findsOneWidget);
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();

    expect(find.text('Companion dostunu seç'), findsOneWidget);
    await tester.tap(find.text('🦊'));
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Deniz');
    await tester.enterText(find.byType(TextField).at(1), 'Misket');
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();

    final createButton = find.text('FitPet’i oluştur');
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    // Saving onboarding writes several preferences asynchronously before the
    // root widget switches to the dashboard. Allow that future to complete.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // The dashboard is a lazy ListView, so verify its visible header first.
    expect(find.textContaining('MERHABA'), findsOneWidget);
    expect(find.text('Misket'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('GÜNLÜK GÖREV ROTASI'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('GÜNLÜK GÖREV ROTASI'), findsOneWidget);
  });
}
