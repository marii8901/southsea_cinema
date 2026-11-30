import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:southsea_cinema/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InMemorySharedPreferencesAsync preferencesStore;

  setUp(() {
    preferencesStore = InMemorySharedPreferencesAsync.empty();
    SharedPreferencesAsyncPlatform.instance = preferencesStore;
  });

  testWidgets('Basic app loading test', (WidgetTester tester) async {
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    expect(find.text('Howls Moving Castle'), findsOneWidget);
  });

  testWidgets('App restores light mode from saved preferences',
      (WidgetTester tester) async {
    preferencesStore = InMemorySharedPreferencesAsync.withData(<String, Object>{
      'isDarkMode': false,
    });
    SharedPreferencesAsyncPlatform.instance = preferencesStore;

    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pump();
    await tester.pump();

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
  });

  testWidgets('Dark mode switch saves the selected theme',
      (WidgetTester tester) async {
    preferencesStore = InMemorySharedPreferencesAsync.withData(<String, Object>{
      'isDarkMode': true,
    });
    SharedPreferencesAsyncPlatform.instance = preferencesStore;

    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pump();
    await tester.pump();

    final NavigatorState navigator =
        tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/settings');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    final bool? isDarkMode = await preferencesStore.getBool(
      'isDarkMode',
      const SharedPreferencesOptions(),
    );
    expect(isDarkMode, isFalse);
  });
}
