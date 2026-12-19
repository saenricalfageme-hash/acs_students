import 'dart:async';

import 'package:acs_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

// Respostes de get_children indexades per l'id que es demana.
const Map<String, String> bodies = <String, String>{
  'ROOT':
      '{"areas":[{"id":"basement","class":"partition"},'
      '{"id":"ground_floor","class":"partition"},'
      '{"id":"floor1","class":"partition"},'
      '{"access_doors":[],"id":"stairs","class":"space"},'
      '{"access_doors":[],"id":"exterior","class":"space"}],'
      '"id":"building","class":"partition"}',
  'ground_floor':
      '{"areas":[{"access_doors":[],"id":"room1","class":"space"},'
      '{"access_doors":[],"id":"room2","class":"space"},'
      '{"access_doors":[],"id":"hall","class":"space"}],'
      '"id":"ground_floor","class":"partition"}',
  'hall':
      '{"access_doors":[{"fromSpace":"exterior","closed":true,'
      '"toSpace":"hall","id":"D3","state":"unlocked"},'
      '{"fromSpace":"stairs","closed":true,"toSpace":"hall","id":"D4",'
      '"state":"unlocked"}],"id":"hall","class":"space"}',
  'exterior': '{"access_doors":[],"id":"exterior","class":"space"}',
};

// Servidor fals: registra cada id demanat. Amb serverDown falla com quan el
// servidor està aturat, amb statusCode respon aquest codi i amb neverAnswers no
// respon mai, per provar el temps d'espera.
class FakeServer {
  final List<String> requested = <String>[];
  bool serverDown = false;
  int statusCode = 200;
  bool neverAnswers = false;

  late final MockClient client = MockClient((http.Request req) async {
    requested.add(req.url.query);
    if (serverDown) {
      throw http.ClientException('connexió refusada', req.url);
    }
    if (neverAnswers) {
      return Completer<http.Response>().future;
    }
    if (statusCode != 200) {
      return http.Response('', statusCode);
    }
    return http.Response(bodies[req.url.query]!, 200);
  });
}

Future<void> withServer(FakeServer server, Future<void> Function() body) async {
  await http.runWithClient(body, () => server.client);
}

void main() {
  testWidgets('INV-6: mentre es carrega es veu l\'indicador i el botó Home', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.home), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  testWidgets('E01-REQ-04/08: l\'arrel mostra particions i espais amb icones '
      'diferents', (WidgetTester tester) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(server.requested, <String>['ROOT']);
      expect(find.text('building'), findsOneWidget);
      expect(find.byIcon(Icons.layers), findsNWidgets(3));
      expect(find.byIcon(Icons.meeting_room), findsNWidgets(2));
      expect(find.byType(BackButton), findsNothing);
    });
  });

  testWidgets('E01-REQ-06/07: navega fins a les portes, enrere i Home', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
      expect(find.text('D3'), findsOneWidget);
      expect(find.text('D4'), findsOneWidget);
      expect(find.byIcon(Icons.door_front_door), findsNWidgets(2));

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('room1'), findsOneWidget);

      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      expect(find.text('building'), findsOneWidget);
      // Pila buida: a l'arrel no hi ha fletxa enrere.
      expect(find.byType(BackButton), findsNothing);
    });
  });

  testWidgets('E01-REQ-06: un espai sense portes mostra el missatge', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('exterior'));
      await tester.pumpAndSettle();
      expect(find.text('Aquest espai no té portes.'), findsOneWidget);
      expect(find.byIcon(Icons.door_front_door), findsNothing);
    });
  });

  testWidgets('E01-REQ-07: Home a l\'arrel torna a demanar ROOT', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      expect(server.requested, <String>['ROOT', 'ROOT']);
      expect(find.text('building'), findsOneWidget);
    });
  });

  testWidgets('E01-REQ-13: si el servidor falla es veu un missatge llegible '
      'amb Home, i Home permet recuperar-se', (WidgetTester tester) async {
    final FakeServer server = FakeServer()..serverDown = true;
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(
        find.textContaining("No s'ha pogut connectar amb el servidor"),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.text('ACS'), findsOneWidget);

      server.serverDown = false;
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.cloud_off), findsNothing);
      expect(find.text('building'), findsOneWidget);
    });
  });

  testWidgets('E01-REQ-13: un error a la pantalla de portes també mostra el '
      'missatge i Home', (WidgetTester tester) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      server.serverDown = true;
      await tester.tap(find.text('exterior'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });
  });

  testWidgets('E01-REQ-13: si el servidor respon 500 es veu el missatge amb '
      'Home', (WidgetTester tester) async {
    final FakeServer server = FakeServer()..statusCode = 500;
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(
        find.textContaining("No s'ha pogut connectar amb el servidor"),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.home), findsOneWidget);
    });
  });

  testWidgets('E01-REQ-13: si el servidor no respon, en esgotar-se el temps '
      "d'espera es veu el missatge amb Home", (WidgetTester tester) async {
    final FakeServer server = FakeServer()..neverAnswers = true;
    await withServer(server, () async {
      await tester.pumpWidget(const MyApp());
      // Abans del temps d'espera encara s'ha de veure la càrrega.
      await tester.pump(const Duration(seconds: 10));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(
        find.textContaining("No s'ha pogut connectar amb el servidor"),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.home), findsOneWidget);
    });
  });
}
