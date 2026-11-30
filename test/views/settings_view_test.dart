import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SettingsView displays the current dark mode state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(
          themeMode: ThemeMode.dark,
          onThemeModeChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Dark mode'), findsOneWidget);

    final SwitchListTile switchTile =
        tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(switchTile.value, isTrue);
  });

  testWidgets('SettingsView dark mode switch changes the theme mode',
      (WidgetTester tester) async {
    ThemeMode? changedThemeMode;

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(
          themeMode: ThemeMode.dark,
          onThemeModeChanged: (ThemeMode mode) {
            changedThemeMode = mode;
          },
        ),
      ),
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(changedThemeMode, ThemeMode.light);

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(
          themeMode: ThemeMode.light,
          onThemeModeChanged: (ThemeMode mode) {
            changedThemeMode = mode;
          },
        ),
      ),
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(changedThemeMode, ThemeMode.dark);
  });
}
