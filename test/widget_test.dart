import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:velt/app.dart';
import 'package:velt/services/prefs_service.dart';

Future<void> initPrefs() async {
  SharedPreferences.setMockInitialValues({});
  await PrefsService.init();
}

Future<void> initPrefsOnboarded() async {
  SharedPreferences.setMockInitialValues({'onboarding_done': true});
  await PrefsService.init();
}

void main() {
  testWidgets('Onboarding welcome step renders Begin CTA',
      (tester) async {
    await initPrefs();
    await tester.pumpWidget(const VeltRoot());
    await tester.pump();
    // Velt onboarding step 0 — welcome screen with "Begin" primary CTA.
    expect(find.text('Begin'), findsWidgets);
  });

  testWidgets('Onboarding has account link is tappable on step 0',
      (tester) async {
    await initPrefs();
    await tester.pumpWidget(const VeltRoot());
    await tester.pump();
    expect(find.text('I already have an account'), findsOneWidget);
  });

  testWidgets('Onboarding step 0 → step 1 advances on Begin tap',
      (tester) async {
    await initPrefs();
    await tester.pumpWidget(const VeltRoot());
    await tester.pump();
    await tester.tap(find.text('Begin').first);
    await tester.pumpAndSettle();
    // Step 1 — Continue button replaces Begin.
    expect(find.text('Continue'), findsWidgets);
  });

  testWidgets('Onboarded user lands on Home tab', (tester) async {
    await initPrefsOnboarded();
    await tester.pumpWidget(const VeltRoot());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Velt home shows "Today's session." display.
    expect(find.textContaining("session"), findsWidgets);
  });
}
