import 'package:acs_app/core/api_client.dart';
import 'package:acs_app/core/app_clock.dart';
import 'package:acs_app/core/users.dart';
import 'package:acs_app/model/tree.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'screens_test.dart';

void main() {
  setUp(() => resetBuildingIndex(BuildingIndex(<Tree>[])));
  tearDown(() {
    simulatedTime.value = null;
    currentUser.value = null;
  });

  test('CLK-1: sense simulació currentTime és l\'hora real', () {
    final DateTime before = DateTime.now();
    final DateTime t = currentTime();
    expect(t.isBefore(before), isFalse);
    expect(t.difference(before).inSeconds, lessThan(5));
  });

  test(
    'CLK-3/4: reader i area envien l\'hora simulada i després la real',
    () async {
      currentUser.value = users.first;
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        simulatedTime.value = DateTime(2026, 12, 14, 9, 30);
        await sendReader('D3', 'open');
        await sendArea('hall', 'lock');
        expect(
          server.readerRequests.single.queryParameters['datetime'],
          '2026-12-14T09:30',
        );
        expect(
          server.areaRequests.single.queryParameters['datetime'],
          '2026-12-14T09:30',
        );
        simulatedTime.value = null;
        await sendReader('D3', 'open');
        expect(
          server.readerRequests.last.queryParameters['datetime'],
          isNot('2026-12-14T09:30'),
        );
      });
    },
  );

  group('rellotge', () {
    testWidgets('CLK-1/2/4: text només en mode simulat i botó de tornar', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        expect(find.text('Hora simulada'), findsNothing);
        simulatedTime.value = DateTime(2026, 12, 14, 9, 30);
        await tester.pump();
        expect(find.textContaining('Hora simulada'), findsOneWidget);
        expect(find.textContaining('9:30'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.restore));
        await tester.pump();
        expect(simulatedTime.value, isNull);
        expect(find.textContaining('Hora simulada'), findsNothing);
      });
    });

    for (final (Locale l, String day, String label)
        in <(Locale, String, String)>[
          (const Locale('ca'), 'dl.', 'Hora simulada'),
          (const Locale('es'), 'lun', 'Hora simulada'),
          (const Locale('en'), 'Mon', 'Simulated time'),
        ]) {
      testWidgets('CLK-5: idioma ${l.languageCode}', (
        WidgetTester tester,
      ) async {
        final FakeServer server = FakeServer();
        await withServer(server, () async {
          simulatedTime.value = DateTime(2026, 12, 14, 9, 30);
          await pumpApp(tester, systemLocale: l);
          expect(find.textContaining(day), findsWidgets);
          expect(find.textContaining(label), findsOneWidget);
        });
      });
    }

    testWidgets('CLK-6: el mode simulat es manté en canviar d\'usuari', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        simulatedTime.value = DateTime(2026, 12, 14, 9, 30);
        await tester.pump();
        await tester.tap(find.text('Ana'));
        await tester.pumpAndSettle();
        await loginAs(tester, 'Ernest');
        expect(simulatedTime.value, DateTime(2026, 12, 14, 9, 30));
        expect(find.textContaining('Hora simulada'), findsOneWidget);
      });
    });
  });
}
