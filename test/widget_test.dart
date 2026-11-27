import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neurolearn/main.dart';
import 'package:neurolearn/screens/quiz.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('onboarding then student shell and a quiz', (t) async {
    t.view.physicalSize = const Size(1080, 3200);
    addTearDown(t.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    await app.load();
    await t.pumpWidget(const NeuroLearnApp());
    expect(find.text('NEUROLEARN'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('Learning that adapts to you'), findsWidgets);
    for (var i = 0; i < 3; i++) {
      await t.tap(find.text('Next'));
      await t.pumpAndSettle();
    }
    // consent page: next without consent is blocked
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('Please accept to continue.'), findsOneWidget);
    await t.tap(find.textContaining('I understand the AI limits'));
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Sara');
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(find.textContaining('Sara'), findsWidgets);
    expect(app.profile.onboarded, true);
    for (final tab in ['Learn', 'Review', 'Tutor', 'Progress', 'Home']) {
      await t.tap(find.text(tab).last);
      await t.pumpAndSettle();
    }
    // run a quiz
    await t.pumpWidget(MaterialApp(home: QuizScreen(mode: QuizMode.practice, topicIds: const ['math_lin'], count: 2)));
    await t.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    final before = app.history.length;
    if (find.byType(ListTile).evaluate().isNotEmpty) {
      await t.tap(find.byType(ListTile).first);
    } else {
      await t.enterText(find.byType(TextField), '3');
      await t.tap(find.text('Check'));
    }
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(app.history.length, before + 1);
  });

  for (final role in ['student', 'teacher', 'admin']) {
    for (final ar in [false, true]) {
      testWidgets('no overflow: $role ar=$ar small big text', (t) async {
        t.view.physicalSize = const Size(720, 1280);
        t.view.devicePixelRatio = 2.0;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        await app.resetAll();
        app.profile
          ..name = 'Sara'
          ..role = role
          ..ar = ar
          ..bigText = true
          ..onboarded = true;
        await t.pumpWidget(const NeuroLearnApp());
        await t.pump(const Duration(seconds: 3));
        await t.pumpAndSettle();
        final tabs = find.byType(NavigationDestination);
        final n = tabs.evaluate().length;
        for (var i = 0; i < n; i++) {
          await t.tap(find.byType(NavigationDestination).at(i));
          await t.pumpAndSettle();
        }
        expect(t.takeException(), isNull);
      });
    }
  }
}
