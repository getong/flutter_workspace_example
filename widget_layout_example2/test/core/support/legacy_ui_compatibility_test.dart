import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dash_chat_3/dash_chat_3.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_layout_example2/core/support/legacy_ui_compatibility.dart'
    as legacy;

void main() {
  testWidgets('Legacy dependencies follow the modern theme and localizations', (
    WidgetTester tester,
  ) async {
    const ToggleStyle toggleStyle = ToggleStyle(backgroundColor: Colors.orange);
    late BuildContext contentContext;

    Widget buildApp(Brightness brightness) {
      return MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: brightness,
          ),
        ),
        locale: const Locale('zh'),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (BuildContext context, Widget? child) {
          return legacy.LegacyUiCompatibility(
            extensions: const [toggleStyle],
            child: child!,
          );
        },
        home: Builder(
          builder: (BuildContext context) {
            contentContext = context;
            return const Scaffold(body: Text('Modern and legacy themes'));
          },
        ),
      );
    }

    for (final Brightness brightness in Brightness.values) {
      await tester.pumpWidget(buildApp(brightness));
      await tester.pumpAndSettle();

      final ThemeData modernTheme = Theme.of(contentContext);
      final legacyTheme = legacy.Theme.of(contentContext);
      expect(modernTheme.brightness, brightness);
      expect(legacyTheme.brightness, brightness);
      expect(legacyTheme.colorScheme.primary, modernTheme.colorScheme.primary);
      expect(legacyTheme.colorScheme.surface, modernTheme.colorScheme.surface);
      expect(
        legacyTheme.textTheme.bodyMedium,
        modernTheme.textTheme.bodyMedium,
      );
      expect(legacyTheme.extension<ToggleStyle>(), same(toggleStyle));
      expect(MaterialLocalizations.of(contentContext).cancelButtonLabel, '取消');
      expect(CupertinoLocalizations.of(contentContext).cancelButtonLabel, '取消');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Legacy chat accepts text inside the modern Material app', (
    WidgetTester tester,
  ) async {
    final List<ChatMessage> sentMessages = [];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (BuildContext context, Widget? child) {
          return legacy.LegacyUiCompatibility(child: child!);
        },
        home: Scaffold(
          body: legacy.LegacyMaterialSurface(
            child: DashChat3(
              currentUser: ChatUser(id: 'current-user'),
              onSend: sentMessages.add,
              messages: const [],
              inputOptions: InputOptions(
                inputDecoration: const legacy.InputDecoration(
                  hintText: 'Send a message',
                  border: legacy.OutlineInputBorder(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Send a message'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(EditableText), 'Hello from Material UI');
    await tester.pump();

    expect(find.text('Hello from Material UI'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(sentMessages.single.text, 'Hello from Material UI');
    expect(tester.takeException(), isNull);
  });
}
