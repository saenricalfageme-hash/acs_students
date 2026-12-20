import 'dart:convert';

import 'package:acs_app/core/api_client.dart';
import 'package:acs_app/model/area_door_summary.dart';
import 'package:acs_app/model/tree.dart';
import 'package:acs_app/widgets/error_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'screens_test.dart';

Tree partition(
  String id,
  List<String> spaces, [
  List<String> floors = const [],
]) {
  final String areas = <String>[
    for (final String f in floors) '{"id":"$f","class":"partition"}',
    for (final String s in spaces)
      '{"access_doors":[],"id":"$s","class":"space"}',
  ].join(',');
  return Tree(_decode('{"areas":[$areas],"id":"$id","class":"partition"}'));
}

Map<String, dynamic> _decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

Door d(String id, String state, String? to) =>
    Door(id: id, state: state, closed: true, toSpace: to);

String doorJson(String id, String state, String? to) {
  final String t = to == null ? '' : '"toSpace":"$to",';
  return '{"fromSpace":"exterior",$t"closed":true,"id":"$id","state":"$state"}';
}

String doorsBody(List<String> doors) =>
    '{"doors":[${doors.join(',')}],"timestamp":"2026-01-01T00:00"}';

FakeServer buildServer() {
  final FakeServer server = FakeServer();
  server.bodies['basement'] =
      '{"areas":[{"access_doors":[],"id":"parking","class":"space"}],'
      '"id":"basement","class":"partition"}';
  server.bodies['floor1'] =
      '{"areas":[{"access_doors":[],"id":"room3","class":"space"}],'
      '"id":"floor1","class":"partition"}';
  return server;
}

void main() {
  setUp(resetBuildingIndex);

  group('BuildingIndex i summarizeAreaDoors', () {
    final BuildingIndex index = BuildingIndex(<Tree>[
      partition(
        'building',
        <String>['stairs', 'exterior'],
        <String>['ground_floor', 'floor1'],
      ),
      partition('ground_floor', <String>['room1', 'hall']),
      partition('floor1', <String>['room3']),
    ]);

    test('IO-6: una partició agrega els espais descendents', () {
      expect(index.spacesOf('ground_floor'), <String>{'room1', 'hall'});
      expect(index.spacesOf('building'), <String>{
        'stairs',
        'exterior',
        'room1',
        'hall',
        'room3',
      });
      expect(index.spacesOf('hall'), <String>{'hall'});
    });

    test('IO-1..4: comptadors', () {
      final Set<String> spaces = index.spacesOf('ground_floor');
      final AreaDoorSummary s = summarizeAreaDoors(spaces, <Door>[
        d('D1', 'locked', 'room1'),
        d('D2', 'unlocked', 'hall'),
        d('D3', 'propped', 'hall'),
        d('D4', 'locked', 'stairs'),
        d('D5', 'locked', null),
      ]);
      expect(s.total, 3);
      expect(s.locked, 1);
      expect(s.unlocked, 1);
      expect(s.propped, 1);
    });

    test('IO-5: sense portes dins l\'àrea, total 0', () {
      final AreaDoorSummary s = summarizeAreaDoors(
        index.spacesOf('floor1'),
        <Door>[d('D1', 'locked', 'hall')],
      );
      expect(s.total, 0);
    });
  });

  group('Indicador a ScreenPartition', () {
    testWidgets('IO-1/IO-5: totes bloquejades en vermell, sense portes res', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[
          doorJson('D1', 'locked', 'room1'),
          doorJson('D2', 'locked', 'hall'),
        ]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('Totes bloquejades'), findsOneWidget);
        final Icon icon = tester.widget<Icon>(badgeIcon(Icons.lock));
        expect(icon.color, Colors.red);
        expect(find.byTooltip('Totes bloquejades'), findsOneWidget);
      });
    });

    testWidgets('IO-2: totes desbloquejades en verd', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[
          doorJson('D1', 'unlocked', 'room1'),
        ]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('Totes desbloquejades'), findsOneWidget);
        expect(
          tester.widget<Icon>(badgeIcon(Icons.lock_open)).color,
          Colors.green,
        );
      });
    });

    testWidgets('IO-3: barreja en taronja amb X de N', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[
          doorJson('D1', 'locked', 'room1'),
          doorJson('D2', 'unlocked_shortly', 'hall'),
          doorJson('D3', 'unlocked', 'room2'),
        ]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('1 de 3 bloquejades'), findsOneWidget);
        expect(
          tester.widget<Icon>(badgeIcon(Icons.lock_open)).color,
          Colors.orange,
        );
      });
    });

    testWidgets('IO-4: propped té prioritat', (WidgetTester tester) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[
          doorJson('D1', 'locked', 'room1'),
          doorJson('D2', 'propped', 'hall'),
        ]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('1 oberta massa estona'), findsOneWidget);
        expect(
          tester.widget<Icon>(badgeIcon(Icons.warning_amber)).color,
          Colors.amber,
        );
      });
    });

    testWidgets('IO-5: àrees sense portes no tenen indicador', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[doorJson('D1', 'locked', 'hall')]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        // Només ground_floor té portes: un sol indicador.
        expect(find.text('Totes bloquejades'), findsOneWidget);
        expect(badgeIcon(Icons.lock), findsOneWidget);
      });
    });

    testWidgets('AC-4: en castellà i en anglès', (WidgetTester tester) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[doorJson('D1', 'locked', 'hall')]);
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('es'));
        await tester.pumpAndSettle();
        expect(find.text('Todas bloqueadas'), findsOneWidget);
        await pumpApp(tester, systemLocale: const Locale('en'));
        await tester.pumpAndSettle();
        expect(find.text('All locked'), findsOneWidget);
      });
    });

    testWidgets('AC-1/AC-2: estructura una vegada, un refresh per cicle', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[doorJson('D1', 'locked', 'hall')]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(server.refreshCount, 1);
        int count(String id) => server.requested.where((q) => q == id).length;
        expect(count('basement'), 1);
        expect(count('ground_floor'), 1);
        expect(count('floor1'), 1);
        expect(count('ROOT'), 2);

        server.refreshBody = doorsBody(<String>[
          doorJson('D1', 'unlocked', 'hall'),
        ]);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(server.refreshCount, 2);
        expect(count('basement'), 1);
        expect(count('ground_floor'), 1);
        expect(count('ROOT'), 3);
        expect(find.text('Totes desbloquejades'), findsOneWidget);
      });
    });

    testWidgets('IO-7: si refresh falla es manté l\'últim estat', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[doorJson('D1', 'locked', 'hall')]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        server.refreshDown = true;
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(server.refreshCount, 2);
        expect(find.text('Totes bloquejades'), findsOneWidget);
        expect(find.byType(ErrorBanner), findsOneWidget);
      });
    });

    testWidgets('IO-9: sense estructura no hi ha indicadors, es reintenta', (
      WidgetTester tester,
    ) async {
      final FakeServer server = buildServer()
        ..refreshBody = doorsBody(<String>[doorJson('D1', 'locked', 'hall')]);
      server.bodies.remove('floor1');
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('building'), findsOneWidget);
        expect(find.text('Totes bloquejades'), findsNothing);

        server.bodies['floor1'] =
            '{"areas":[],"id":"floor1","class":"partition"}';
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Totes bloquejades'), findsOneWidget);
      });
    });
  });
}
