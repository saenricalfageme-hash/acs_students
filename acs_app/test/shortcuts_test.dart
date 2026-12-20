import 'package:acs_app/core/api_client.dart';
import 'package:acs_app/features/shortcuts/recent_items.dart';
import 'package:acs_app/model/tree.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:acs_app/widgets/error_message.dart';

import 'screens_test.dart';

const String proppedBody =
    '{"doors":[{"id":"D3","state":"unlocked","closed":true,'
    '"fromSpace":"exterior","toSpace":"hall"},'
    '{"id":"D9","state":"propped","closed":false,'
    '"fromSpace":"stairs","toSpace":"hall"}],"timestamp":"t"}';

Future<void> openShortcutsScreen(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.history));
  await tester.pumpAndSettle();
}

void main() {
  // Estructura buida: els tests anteriors a l'indicador no demanen res més.
  setUp(() => resetBuildingIndex(BuildingIndex(<Tree>[])));

  setUp(() => RecentItems.instance.clear());

  test('SC-04: sense duplicats i màxim 10, el més antic cau', () {
    final RecentItems r = RecentItems.instance;
    for (int i = 0; i < 12; i++) {
      r.add(RecentItem(RecentKind.space, 's$i'));
    }
    expect(r.items.length, 10);
    expect(r.items.first.id, 's11');
    expect(r.items.last.id, 's2');
    r.add(const RecentItem(RecentKind.space, 's5'));
    expect(r.items.length, 10);
    expect(r.items.first.id, 's5');
    expect(r.items.where((RecentItem i) => i.id == 's5').length, 1);
  });

  testWidgets('AC-1/SC-01: el botó obre les pestanyes; Recents buit', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await openShortcutsScreen(tester);
      expect(find.text('Recents'), findsOneWidget);
      expect(find.text('Obertes massa estona'), findsOneWidget);
      expect(
        find.text('Encara no has visitat cap àrea ni cap porta.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('SC-02/SC-05: àrea visitada surt a Recents i s\'hi navega', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
      await openShortcutsScreen(tester);
      expect(find.text('hall'), findsOneWidget);
      expect(find.text('ground_floor'), findsOneWidget);
      expect(find.text('building'), findsNothing);

      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      expect(find.text('room1'), findsOneWidget);
    });
  });

  testWidgets('SC-03/SC-05: la porta actuada surt a Recents i obre el seu '
      'espai', (WidgetTester tester) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.lock).first);
      await tester.pumpAndSettle();
      expect(RecentItems.instance.items.first.kind, RecentKind.door);
      await openShortcutsScreen(tester);
      expect(find.byIcon(Icons.door_front_door), findsOneWidget);
      await tester.tap(find.byIcon(Icons.door_front_door));
      await tester.pumpAndSettle();
      expect(find.text('D3'), findsOneWidget);
      expect(find.text('D4'), findsOneWidget);
    });
  });

  testWidgets('AC-1/SC-02: el botó és també a l\'espai; icones per tipus', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
      await openShortcutsScreen(tester);
      expect(find.text('Recents'), findsOneWidget);
      expect(find.byIcon(Icons.layers), findsOneWidget);
      expect(find.byIcon(Icons.meeting_room), findsOneWidget);
    });
  });

  testWidgets('SC-06: portes propped llistades; tocar-ne una obre l\'espai', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer()..refreshBody = proppedBody;
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await openShortcutsScreen(tester);
      await tester.tap(find.text('Obertes massa estona'));
      await tester.pumpAndSettle();
      expect(find.text('D9'), findsOneWidget);
      expect(find.text('D3'), findsNothing);
      expect(badgeIcon(Icons.warning_amber), findsOneWidget);
      expect(find.text('stairs → hall'), findsOneWidget);

      await tester.tap(find.text('D9'));
      await tester.pumpAndSettle();
      expect(find.text('hall'), findsWidgets);
      expect(find.text('D4'), findsOneWidget);
    });
  });

  testWidgets('SC-07: sense portes propped surt el missatge', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await openShortcutsScreen(tester);
      await tester.tap(find.text('Obertes massa estona'));
      await tester.pumpAndSettle();
      expect(find.text('Cap porta oberta massa estona'), findsOneWidget);
    });
  });

  testWidgets('AC-2/AC-4/SC-08: un refresh per cicle; error mantenint dades', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer()..refreshBody = proppedBody;
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      // La pantalla d'àrees ja ha fet el seu refresh d'indicadors.
      final int base = server.refreshCount;
      await openShortcutsScreen(tester);
      await tester.tap(find.text('Obertes massa estona'));
      await tester.pumpAndSettle();
      expect(server.refreshCount, base + 1);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(server.refreshCount, base + 2);

      server.refreshDown = true;
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(server.refreshCount, base + 3);
      expect(find.text('D9'), findsOneWidget);
      expect(find.byType(ErrorBanner), findsOneWidget);
    });
  });

  testWidgets('SC-08: sense dades i amb error surt el missatge d\'error', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer()..refreshDown = true;
    await withServer(server, () async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await openShortcutsScreen(tester);
      await tester.tap(find.text('Obertes massa estona'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorMessage), findsOneWidget);
    });
  });

  for (final (String, String, String) c in <(String, String, String)>[
    ('es', 'Recientes', 'Abiertas demasiado tiempo'),
    ('en', 'Recent', 'Open too long'),
  ]) {
    testWidgets('AC-3: textos en ${c.$1}', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: Locale(c.$1));
        await tester.pumpAndSettle();
        await openShortcutsScreen(tester);
        expect(find.text(c.$2), findsOneWidget);
        expect(find.text(c.$3), findsOneWidget);
      });
    });
  }
}
