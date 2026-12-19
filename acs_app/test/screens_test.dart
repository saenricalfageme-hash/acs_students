import 'dart:async';

import 'package:acs_app/core/api_client.dart';
import 'package:acs_app/core/date_utils.dart';
import 'package:acs_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';

// Respostes de get_children indexades per l'id que es demana.
const Map<String, String> defaultBodies = <String, String>{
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
// respon mai, per provar el temps d'espera. Cada test pot canviar les
// respostes (bodies) i fer que tardin delay a arribar.
class FakeServer {
  final List<String> requested = <String>[];
  final Map<String, String> bodies = Map<String, String>.of(defaultBodies);
  bool serverDown = false;
  int statusCode = 200;
  bool neverAnswers = false;
  Duration delay = Duration.zero;
  // Peticions reader: es registren a part, i la resposta és la de readerBody
  // (un cop acabat readerDelay) o, si readerStatus no és 200, aquest codi.
  final List<Uri> readerRequests = <Uri>[];
  String readerBody =
      '{"authorized":true,"action":"open","doorId":"D3","closed":false,'
      '"state":"unlocked","reasons":[]}';
  Duration readerDelay = Duration.zero;
  int readerStatus = 200;
  bool readerDown = false;

  late final MockClient client = MockClient((http.Request req) async {
    if (req.url.path == '/reader') {
      readerRequests.add(req.url);
      if (readerDelay > Duration.zero) {
        await Future<void>.delayed(readerDelay);
      }
      if (readerDown) throw http.ClientException('caiguda', req.url);
      if (readerStatus != 200) return http.Response('', readerStatus);
      return http.Response(readerBody, 200);
    }
    requested.add(req.url.query);
    // El servidor real decideix la resposta en rebre la petició, no quan
    // l'acaba d'enviar: així un refresc endarrerit porta dades velles.
    final String? body = bodies[req.url.query];
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (serverDown) {
      throw http.ClientException('connexió refusada', req.url);
    }
    if (neverAnswers) {
      return Completer<http.Response>().future;
    }
    if (statusCode != 200) {
      return http.Response('', statusCode);
    }
    return http.Response(body!, 200);
  });
}

Future<void> withServer(FakeServer server, Future<void> Function() body) async {
  await http.runWithClient(body, () => server.client);
}

// flutter_test arrenca en en_US: les proves fixen l'idioma del sistema (per
// defecte el català, com abans de la història 2.1) i l'eliminen en acabar.
void setSystemLocale(WidgetTester tester, Locale locale) {
  tester.platformDispatcher.localesTestValue = <Locale>[locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

Future<void> pumpApp(
  WidgetTester tester, {
  Locale systemLocale = const Locale('ca'),
}) async {
  setSystemLocale(tester, systemLocale);
  await tester.pumpWidget(const MyApp());
}

// Icona d'un badge d'estat (mida 20): les files també tenen botons d'icona
// amb les mateixes icones (història 3.1).
Finder badgeIcon(IconData icon) => find.byWidgetPredicate(
  (Widget w) => w is Icon && w.icon == icon && w.size == 20,
);

void main() {
  testWidgets('INV-6: mentre es carrega es veu l\'indicador i el botó Home', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer();
    await withServer(server, () async {
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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
      await pumpApp(tester);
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

      // Es treu la pantalla perquè no quedi cap refresc periòdic, i es deixa
      // esgotar el temps d'espera de qualsevol petició que no respon, perquè
      // no quedi cap Timer pendent en acabar el test.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 16));
    });
  });

  group('Història 1.3: estat de les portes i refresc', () {
    String door(
      String id,
      String state, {
      bool closed = true,
      String? fromSpace = 'exterior',
      String? toSpace = 'hall',
    }) {
      final String from = fromSpace == null ? '' : '"fromSpace":"$fromSpace",';
      final String to = toSpace == null ? '' : '"toSpace":"$toSpace",';
      return '{$from$to"closed":$closed,"id":"$id","state":"$state"}';
    }

    String hallWith(List<String> doors) =>
        '{"access_doors":[${doors.join(',')}],"id":"hall","class":"space"}';

    Future<void> openHall(WidgetTester tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
    }

    int count(FakeServer server, String id) =>
        server.requested.where((String q) => q == id).length;

    testWidgets('E01-REQ-09: els quatre estats amb icona, color i text', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallWith(<String>[
        door('D1', 'locked'),
        door('D2', 'unlocked'),
        door('D3', 'unlocked_shortly'),
        door('D4', 'propped'),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        final Map<IconData, Color> expected = <IconData, Color>{
          Icons.lock: Colors.red,
          Icons.lock_open: Colors.green,
          Icons.lock_clock: Colors.orange,
          Icons.warning_amber: Colors.amber,
        };
        expected.forEach((IconData icon, Color color) {
          expect(badgeIcon(icon), findsOneWidget);
          expect(tester.widget<Icon>(badgeIcon(icon)).color, color);
        });
        for (final String text in <String>[
          'Bloquejada',
          'Desbloquejada',
          'Desbloquejada uns segons',
          'Oberta massa estona',
        ]) {
          expect(find.text(text), findsOneWidget);
        }
        for (final String id in <String>[
          'locked',
          'unlocked',
          'unlocked_shortly',
          'propped',
        ]) {
          expect(find.textContaining(id), findsNothing);
        }
      });
    });

    testWidgets('E01-REQ-09: un estat desconegut no trenca la pantalla', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallWith(<String>[door('D1', 'broken')]);
      await withServer(server, () async {
        await openHall(tester);
        expect(tester.takeException(), isNull);
        expect(badgeIcon(Icons.help_outline), findsOneWidget);
        expect(find.text('Estat desconegut'), findsOneWidget);
      });
    });

    testWidgets('E01-REQ-10: oberta i tancada amb color neutre', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallWith(<String>[
        door('D1', 'unlocked', closed: true),
        door('D2', 'unlocked', closed: false),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        expect(find.text('Tancada'), findsOneWidget);
        expect(find.text('Oberta'), findsOneWidget);
        final Finder closedIcon = badgeIcon(Icons.door_front_door_outlined);
        final Finder openIcon = badgeIcon(Icons.meeting_room_outlined);
        expect(closedIcon, findsOneWidget);
        expect(openIcon, findsOneWidget);
        expect(tester.widget<Icon>(closedIcon).color, isNull);
        expect(tester.widget<Icon>(openIcon).color, isNull);
      });
    });

    testWidgets('E01-REQ-14: cada porta mostra origen i destinació', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        expect(find.text('exterior → hall'), findsOneWidget);
        expect(find.text('stairs → hall'), findsOneWidget);
        expect(find.text('Desbloquejada'), findsNWidgets(2));
        expect(find.text('Tancada'), findsNWidgets(2));
      });
    });

    testWidgets('E01-REQ-14: sense fromSpace la fila no mostra el trajecte', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallWith(<String>[
        door('D1', 'locked', fromSpace: null),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        expect(tester.takeException(), isNull);
        expect(find.text('D1'), findsOneWidget);
        expect(find.textContaining('→'), findsNothing);
        expect(find.text('Bloquejada'), findsOneWidget);
      });
    });

    testWidgets('E01-REQ-11: en tornar enrere es torna a demanar la partició', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        expect(count(server, 'ground_floor'), 1);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(count(server, 'ground_floor'), 2);
        expect(server.requested.last, 'ground_floor');
        expect(find.text('room1'), findsOneWidget);
      });
    });

    testWidgets('E01-REQ-12: la pantalla visible es refresca cada 5 s, sense '
        'indicador de càrrega i amb els canvis del simulador', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        expect(count(server, 'hall'), 1);
        expect(badgeIcon(Icons.lock), findsNothing);

        // El simulador bloqueja D3.
        server.bodies['hall'] = hallWith(<String>[
          door('D3', 'locked'),
          door('D4', 'unlocked', fromSpace: 'stairs'),
        ]);
        await tester.pump(const Duration(seconds: 5));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.pump();
        expect(count(server, 'hall'), 2);
        expect(find.text('Bloquejada'), findsOneWidget);
        expect(badgeIcon(Icons.lock), findsOneWidget);

        await tester.pump(const Duration(seconds: 5));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(count(server, 'hall'), 3);
      });
    });

    testWidgets('E01-REQ-12: les pantalles tapades no es refresquen', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        await tester.pump(const Duration(seconds: 10));
        expect(count(server, 'ROOT'), 1);
        expect(count(server, 'ground_floor'), 1);
        expect(count(server, 'hall'), 3);
      });
    });

    testWidgets("E01-REQ-12: si un refresc tarda, no se'n llança cap altre "
        'fins que respon', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        server.delay = const Duration(seconds: 7);
        // t = 5 s: surt el refresc, que respon a t = 12 s.
        await tester.pump(const Duration(seconds: 5));
        expect(count(server, 'hall'), 2);
        // t = 10 s: el refresc anterior encara no ha respost i se salta.
        await tester.pump(const Duration(seconds: 5));
        expect(count(server, 'hall'), 2);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('D3'), findsOneWidget);
        // t = 15 s: ja ha respost i surt el següent.
        await tester.pump(const Duration(seconds: 5));
        expect(count(server, 'hall'), 3);
        // Es deixa respondre l'últim perquè no quedi cap Timer pendent.
        await tester.pump(const Duration(seconds: 7));
      });
    });

    testWidgets(
      'INV-7: si un refresc falla es manté la llista amb un avís, que '
      'desapareix quan el servidor torna',
      (WidgetTester tester) async {
        final FakeServer server = FakeServer();
        await withServer(server, () async {
          await openHall(tester);
          server.serverDown = true;
          await tester.pump(const Duration(seconds: 5));
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(find.text('D3'), findsOneWidget);
          expect(find.text('exterior → hall'), findsOneWidget);
          expect(find.byIcon(Icons.cloud_off), findsOneWidget);
          expect(
            find.textContaining("No s'ha pogut connectar amb el servidor"),
            findsOneWidget,
          );

          server.serverDown = false;
          await tester.pump(const Duration(seconds: 5));
          await tester.pump();
          expect(find.byIcon(Icons.cloud_off), findsNothing);
          expect(find.text('D3'), findsOneWidget);
        });
      },
    );

    testWidgets('E01-REQ-12: Home atura els refrescos de les pantalles que '
        'tanca', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byIcon(Icons.home));
        await tester.pumpAndSettle();
        final int hallBefore = count(server, 'hall');
        final int groundBefore = count(server, 'ground_floor');
        final int rootBefore = count(server, 'ROOT');
        await tester.pump(const Duration(seconds: 10));
        expect(count(server, 'hall'), hallBefore);
        expect(count(server, 'ground_floor'), groundBefore);
        // L'arrel nova, que és la visible, sí que es refresca.
        expect(count(server, 'ROOT'), rootBefore + 2);
      });
    });

    testWidgets('E01-REQ-12: mentre la primera càrrega no respon es veu '
        "l'indicador", (WidgetTester tester) async {
      final FakeServer server = FakeServer()
        ..delay = const Duration(seconds: 7);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pump(const Duration(seconds: 6));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(count(server, 'ROOT'), 1);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('building'), findsOneWidget);
        // Es deixa respondre el refresc de t = 10 s.
        await tester.pump(const Duration(seconds: 10));
      });
    });
  });

  group('Història 2.1: idiomes', () {
    Future<void> openHall(WidgetTester tester) async {
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
    }

    Future<void> chooseLanguage(
      WidgetTester tester,
      String current,
      String name,
    ) async {
      await tester.tap(find.text(current));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    testWidgets('E02-REQ-02: amb el sistema en castellà l\'app surt en '
        'castellà', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('es'));
        await tester.pumpAndSettle();
        expect(find.text('ES'), findsOneWidget);
        expect(find.byTooltip('Volver al inicio'), findsOneWidget);
        await openHall(tester);
        expect(find.text('ES'), findsOneWidget);
        expect(find.text('Desbloqueada'), findsNWidgets(2));
        expect(find.text('Cerrada'), findsNWidgets(2));
      });
    });

    testWidgets('E02-REQ-02: un idioma amb país (ca_ES) surt en català', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('ca', 'ES'));
        await tester.pumpAndSettle();
        expect(find.text('CA'), findsOneWidget);
        expect(find.byTooltip("Torna a l'inici"), findsOneWidget);
      });
    });

    testWidgets('E02-REQ-03: amb un idioma no suportat l\'app surt en anglès', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('fr'));
        await tester.pumpAndSettle();
        expect(find.text('EN'), findsOneWidget);
        expect(find.byTooltip('Back to start'), findsOneWidget);
        await openHall(tester);
        expect(find.text('Unlocked'), findsNWidgets(2));
      });
    });

    testWidgets('E02-REQ-05: el menú mostra els tres idiomes i canviar-lo '
        'manté la pantalla i la pila', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        await openHall(tester);
        expect(find.text('Desbloquejada'), findsNWidgets(2));

        await tester.tap(find.text('CA'));
        await tester.pumpAndSettle();
        expect(find.text('Català'), findsOneWidget);
        expect(find.text('Español'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
        await tester.tap(find.text('English'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('EN'), findsOneWidget);
        expect(find.text('hall'), findsOneWidget);
        expect(find.text('Unlocked'), findsNWidgets(2));
        expect(find.text('Closed'), findsNWidgets(2));
        expect(find.text('Desbloquejada'), findsNothing);
        // No s'ha reiniciat: l'arrel i la planta no s'han tornat a demanar.
        expect(server.requested.where((String q) => q == 'ROOT').length, 1);
        expect(
          server.requested.where((String q) => q == 'ground_floor').length,
          1,
        );

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('room1'), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('building'), findsOneWidget);
        expect(find.byType(BackButton), findsNothing);
      });
    });

    testWidgets("E02-REQ-06: l'idioma triat es manté en navegar i amb Home", (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        await chooseLanguage(tester, 'CA', 'Español');
        expect(find.text('ES'), findsOneWidget);

        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        expect(find.text('ES'), findsOneWidget);
        expect(find.byTooltip('Volver al inicio'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.home));
        await tester.pumpAndSettle();
        expect(find.text('building'), findsOneWidget);
        expect(find.text('ES'), findsOneWidget);
        expect(find.byTooltip('Volver al inicio'), findsOneWidget);
      });
    });

    testWidgets('E02-REQ-04: el selector surt durant la càrrega i amb el '
        'missatge d\'error, que segueix l\'idioma', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer()
        ..serverDown = true
        ..delay = const Duration(seconds: 1);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('CA'), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('CA'), findsOneWidget);
        expect(
          find.textContaining("No s'ha pogut connectar amb el servidor"),
          findsOneWidget,
        );

        await chooseLanguage(tester, 'CA', 'English');
        expect(find.text('EN'), findsOneWidget);
        expect(
          find.textContaining('Could not connect to the server'),
          findsOneWidget,
        );
        // Es treu la pantalla i es deixa respondre qualsevol petició pendent.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    });

    testWidgets('E02-REQ-04: el selector també surt a la pantalla de portes', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('exterior'));
        await tester.pumpAndSettle();
        expect(find.text('CA'), findsOneWidget);
        await chooseLanguage(tester, 'CA', 'Español');
        expect(find.text('Este espacio no tiene puertas.'), findsOneWidget);
      });
    });

    for (final (Locale, String) row in <(Locale, String)>[
      (const Locale('ca'), 'Enrere'),
      (const Locale('es'), 'Atrás'),
      (const Locale('en'), 'Back'),
    ]) {
      testWidgets('E02-REQ-07: el tooltip de la fletxa enrere en '
          '${row.$1.languageCode}', (WidgetTester tester) async {
        final FakeServer server = FakeServer();
        await withServer(server, () async {
          await pumpApp(tester, systemLocale: row.$1);
          await tester.pumpAndSettle();
          await tester.tap(find.text('exterior'));
          await tester.pumpAndSettle();
          expect(find.byTooltip(row.$2), findsOneWidget);
        });
      });
    }

    for (final (Locale, String, String) row in <(Locale, String, String)>[
      (const Locale('ca'), 'Oberta massa estona', 'Oberta'),
      (const Locale('es'), 'Abierta demasiado rato', 'Abierta'),
      (const Locale('en'), 'Open for too long', 'Open'),
    ]) {
      testWidgets('E02-REQ-08: una porta propped i oberta en '
          '${row.$1.languageCode}', (WidgetTester tester) async {
        final FakeServer server = FakeServer();
        server.bodies['hall'] =
            '{"access_doors":[{"fromSpace":"exterior","closed":false,'
            '"toSpace":"hall","id":"D3","state":"propped"}],'
            '"id":"hall","class":"space"}';
        await withServer(server, () async {
          await pumpApp(tester, systemLocale: row.$1);
          await tester.pumpAndSettle();
          await openHall(tester);
          expect(find.text(row.$2), findsOneWidget);
          expect(find.text(row.$3), findsOneWidget);
          expect(find.textContaining('propped'), findsNothing);
        });
      });
    }
  });

  group('Història 3.1: accions sobre portes', () {
    String door(String id, String state, {bool closed = true}) =>
        '{"fromSpace":"exterior","toSpace":"hall","closed":$closed,'
        '"id":"$id","state":"$state"}';

    String hallWith(List<String> doors) =>
        '{"access_doors":[${doors.join(',')}],"id":"hall","class":"space"}';

    String reply(
      bool authorized,
      String state,
      bool closed, [
      List<String> reasons = const <String>[],
    ]) =>
        '{"authorized":$authorized,"action":"x","doorId":"D3",'
        '"closed":$closed,"state":"$state","reasons":'
        '[${reasons.map((String r) => '"$r"').join(',')}]}';

    Future<void> openHall(WidgetTester tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 16));
    }

    testWidgets('E03-REQ-01: botons segons l\'estat i l\'obertura', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      final Map<String, List<String>> cases = <String, List<String>>{
        'locked,true': <String>['Desbloqueja'],
        'unlocked,true': <String>['Obre', 'Bloqueja'],
        'unlocked,false': <String>['Tanca'],
        'unlocked_shortly,true': <String>['Obre'],
        'unlocked_shortly,false': <String>['Tanca'],
        'propped,false': <String>['Tanca'],
        'broken,true': <String>[],
      };
      const List<String> all = <String>[
        'Desbloqueja',
        'Obre',
        'Bloqueja',
        'Tanca',
      ];
      await withServer(server, () async {
        for (final MapEntry<String, List<String>> c in cases.entries) {
          final List<String> p = c.key.split(',');
          server.bodies['hall'] = hallWith(<String>[
            door('D3', p[0], closed: p[1] == 'true'),
          ]);
          await openHall(tester);
          for (final String t in all) {
            expect(
              find.byTooltip(t),
              c.value.contains(t) ? findsOneWidget : findsNothing,
              reason: '${c.key} $t',
            );
          }
          await leave(tester);
        }
      });
    });

    testWidgets('E03-REQ-01: icones, tooltips traduïts i cap text', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallWith(<String>[
        door('D1', 'locked'),
        door('D2', 'unlocked'),
        door('D3', 'unlocked', closed: false),
      ]);
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('en'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('hall'));
        await tester.pumpAndSettle();
        for (final String t in <String>['Unlock', 'Open', 'Lock', 'Close']) {
          expect(find.byTooltip(t), findsWidgets);
        }
        expect(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byType(Text),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byIcon(Icons.lock),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byIcon(Icons.lock_open),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byIcon(Icons.meeting_room_outlined),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byIcon(Icons.door_front_door_outlined),
          ),
          findsOneWidget,
        );
        await leave(tester);
        setSystemLocale(tester, const Locale('es'));
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('hall'));
        await tester.pumpAndSettle();
        for (final String t in <String>[
          'Desbloquear',
          'Abrir',
          'Bloquear',
          'Cerrar',
        ]) {
          expect(find.byTooltip(t), findsWidgets);
        }
        await leave(tester);
      });
    });

    testWidgets('E03-REQ-02 / E03-REQ-04: petició reader i resultat', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        final int before = server.requested.length;
        server.bodies['hall'] = hallWith(<String>[
          door('D3', 'unlocked', closed: false),
          door('D4', 'unlocked'),
        ]);
        server.readerBody = reply(true, 'unlocked', false);
        await tester.tap(find.byTooltip('Obre').first);
        await tester.pumpAndSettle();
        expect(server.readerRequests, hasLength(1));
        final Uri u = server.readerRequests.single;
        expect(u.queryParameters['credential'], '11343');
        expect(u.queryParameters['action'], 'open');
        expect(u.queryParameters['doorId'], 'D3');
        expect(
          u.queryParameters['datetime'],
          matches(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$'),
        );
        expect(find.text('D3: Desbloquejada, Oberta'), findsOneWidget);
        expect(server.requested.length, before + 1);
        // La llista té l'estat posterior: D3 ara només es pot tancar.
        expect(find.byTooltip('Tanca'), findsOneWidget);
        await leave(tester);
      });
    });

    test('INV-8: format de la data i l\'hora', () {
      expect(formatDateTime(DateTime(2026, 12, 9, 15, 5)), '2026-12-09T15:05');
      expect(formatDateTime(DateTime(2026, 1, 2, 0, 0)), '2026-01-02T00:00');
      expect(formatDateTime(DateTime(2026, 1, 2, 23, 59)), '2026-01-02T23:59');
    });

    test('E03-REQ-02: sendReader envia l\'hora rebuda', () async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await sendReader('D3', 'open', now: DateTime(2026, 12, 9, 15, 5));
        expect(
          server.readerRequests.single.toString(),
          'http://localhost:8080/reader?credential=11343&action=open'
          '&datetime=2026-12-09T15:05&doorId=D3',
        );
      });
    });

    testWidgets('E03-REQ-03 / INV-6: indicador, botons desactivats i cap '
        'refresc durant l\'acció', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        final int before = server.requested.length;
        server.readerDelay = const Duration(seconds: 8);
        server.readerBody = reply(true, 'unlocked', false);
        await tester.tap(find.byTooltip('Obre').first);
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        int disabled = 0;
        for (final Element e in find.byType(IconButton).evaluate()) {
          final IconButton b = e.widget as IconButton;
          if (<String>['Obre', 'Bloqueja'].contains(b.tooltip)) {
            expect(b.onPressed, isNull);
            disabled++;
          }
        }
        // D4 conserva els seus botons, desactivats: el bucle no és buit.
        expect(disabled, 2);
        await tester.pump(const Duration(seconds: 6));
        expect(server.requested.length, before);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(server.requested.length, before + 1);
        await leave(tester);
      });
    });

    testWidgets(
      'E03-REQ-04: la càrrega posterior guanya un refresc endarrerit',
      (WidgetTester tester) async {
        final FakeServer server = FakeServer();
        await withServer(server, () async {
          await openHall(tester);
          // El refresc de t = 5 s queda en curs amb l'estat vell.
          server.delay = const Duration(seconds: 3);
          await tester.pump(const Duration(seconds: 5));
          await tester.pump();
          server.delay = Duration.zero;
          server.bodies['hall'] = hallWith(<String>[door('D3', 'locked')]);
          server.readerBody = reply(true, 'locked', true);
          await tester.tap(find.byTooltip('Obre').first);
          // El refresc vell acaba a t = 8 s; el periòdic següent és a 10 s i
          // taparia l'efecte, així que no s'hi arriba.
          await tester.pump(const Duration(seconds: 3, milliseconds: 100));
          await tester.pumpAndSettle();
          expect(find.text('D3: Bloquejada, Tancada'), findsOneWidget);
          expect(find.byTooltip('Desbloqueja'), findsOneWidget);
          // Canviar d'idioma reconstrueix la pantalla amb el que té guardat:
          // si el refresc endarrerit hi hagués escrit l'estat vell, D3 ja no
          // tindria el botó de desbloquejar.
          await tester.tap(find.text('CA'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('English'));
          await tester.pumpAndSettle();
          expect(find.byTooltip('Unlock'), findsOneWidget);
          await leave(tester);
        });
      },
    );

    testWidgets('E03-REQ-05/06: rebutjada, amb els motius traduïts', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        server.readerBody = reply(false, 'unlocked', true, <String>[
          'Not allowed action open for group employees',
          'Door jammed',
        ]);
        await tester.tap(find.byTooltip('Obre').first);
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            "L'acció open no està permesa per al grup employees",
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Door jammed'), findsOneWidget);
        expect(find.byTooltip('Obre'), findsNWidgets(2));
        await leave(tester);
      });
    });

    testWidgets('E03-REQ-06: els cinc motius coneguts', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        server.readerBody = reply(false, 'unlocked', true, <String>[
          "user doesn't exists",
          'User Ana has no group assigned',
          'Not allowed action lock for group blank',
          'Current date or time is not in Schedule for group employees',
          'User group employees is not authorized for this space',
        ]);
        await tester.tap(find.byTooltip('Obre').first);
        await tester.pumpAndSettle();
        for (final String t in <String>[
          "L'usuari no existeix",
          "L'usuari Ana no té cap grup assignat",
          "L'acció lock no està permesa per al grup blank",
          "Ara no és dins l'horari del grup employees",
          'El grup employees no té accés a aquest espai',
        ]) {
          expect(find.textContaining(t), findsOneWidget, reason: t);
        }
        await leave(tester);
      });
    });

    for (final String kind in <String>['500', 'caiguda', 'timeout']) {
      testWidgets('E03-REQ-07 / INV-7: error de xarxa ($kind)', (
        WidgetTester tester,
      ) async {
        final FakeServer server = FakeServer();
        await withServer(server, () async {
          await openHall(tester);
          if (kind == '500') server.readerStatus = 500;
          if (kind == 'caiguda') server.readerDown = true;
          if (kind == 'timeout') {
            server.readerDelay = const Duration(seconds: 20);
          }
          await tester.tap(find.byTooltip('Obre').first);
          await tester.pump();
          await tester.pump(const Duration(seconds: 16));
          await tester.pumpAndSettle();
          expect(find.textContaining('no s\'ha pogut enviar'), findsOneWidget);
          expect(find.text('D3'), findsOneWidget);
          expect(find.byTooltip('Obre'), findsNWidgets(2));
          expect(find.byType(CircularProgressIndicator), findsNothing);
          await tester.pump(const Duration(seconds: 6));
          await leave(tester);
        });
      });
    }

    testWidgets('E03-REQ-08: una línia de log per petició, també en error', (
      WidgetTester tester,
    ) async {
      final List<String> lines = <String>[];
      void listener(LogEvent e) => lines.add(e.message.toString());
      Logger.addLogListener(listener);
      addTearDown(() => Logger.removeLogListener(listener));
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip('Obre').first);
        await tester.pumpAndSettle();
        server.readerStatus = 500;
        await tester.tap(find.byTooltip('Obre').first);
        await tester.pumpAndSettle();
        final RegExp re = RegExp(r'^(get_children|reader) .+ \d+ ms -> ');
        final List<String> timed = lines
            .where((String l) => re.hasMatch(l))
            .toList();
        expect(
          timed.where((String l) => l.startsWith('get_children hall')),
          isNotEmpty,
        );
        expect(
          timed.where((String l) => l.startsWith('reader D3 open')),
          hasLength(2),
        );
        expect(timed.any((String l) => l.endsWith('-> 200')), isTrue);
        expect(timed.any((String l) => l.endsWith('-> 500')), isTrue);
        await leave(tester);
      });
    });
  });

  group('Història 1.4: plantes separades dels espais', () {
    Future<void> chooseLanguage(WidgetTester tester, String name) async {
      await tester.tap(find.text('CA'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    testWidgets('E01-REQ-15: l\'arrel mostra Plantes abans d\'Espais', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        final double floors = tester.getTopLeft(find.text('Plantes')).dy;
        final double spaces = tester.getTopLeft(find.text('Espais')).dy;
        expect(floors, lessThan(spaces));
        double y(String id) => tester.getTopLeft(find.text(id)).dy;
        expect(y('basement'), greaterThan(floors));
        expect(y('basement'), lessThan(y('ground_floor')));
        expect(y('ground_floor'), lessThan(y('floor1')));
        expect(y('floor1'), lessThan(spaces));
        expect(y('stairs'), greaterThan(spaces));
        expect(y('stairs'), lessThan(y('exterior')));
      });
    });

    testWidgets('E01-REQ-15: fills mesclats mantenen l\'ordre dins de cada '
        'secció', (WidgetTester tester) async {
      final FakeServer server = FakeServer();
      server.bodies['ROOT'] =
          '{"areas":[{"access_doors":[],"id":"s1","class":"space"},'
          '{"id":"p1","class":"partition"},'
          '{"access_doors":[],"id":"s2","class":"space"},'
          '{"id":"p2","class":"partition"}],'
          '"id":"building","class":"partition"}';
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        double y(String id) => tester.getTopLeft(find.text(id)).dy;
        expect(y('Plantes'), lessThan(y('p1')));
        expect(y('p1'), lessThan(y('p2')));
        expect(y('p2'), lessThan(y('Espais')));
        expect(y('Espais'), lessThan(y('s1')));
        expect(y('s1'), lessThan(y('s2')));
      });
    });

    testWidgets('E01-REQ-16: només espais, sense capçalera', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        expect(find.text('room1'), findsOneWidget);
        expect(find.text('hall'), findsOneWidget);
        expect(find.text('Plantes'), findsNothing);
        expect(find.text('Espais'), findsNothing);
      });
    });

    testWidgets('E01-REQ-16: només particions, sense capçalera', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      server.bodies['ROOT'] =
          '{"areas":[{"id":"p1","class":"partition"},'
          '{"id":"p2","class":"partition"}],'
          '"id":"building","class":"partition"}';
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('p1'), findsOneWidget);
        expect(find.text('p2'), findsOneWidget);
        expect(find.text('Plantes'), findsNothing);
        expect(find.text('Espais'), findsNothing);
      });
    });

    testWidgets('E01-REQ-17: capçaleres en castellà i anglès', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('es'));
        await tester.pumpAndSettle();
        expect(find.text('Plantas'), findsOneWidget);
        expect(find.text('Espacios'), findsOneWidget);
      });
      await withServer(server, () async {
        await pumpApp(tester, systemLocale: const Locale('en'));
        await tester.pumpAndSettle();
        expect(find.text('Floors'), findsOneWidget);
        expect(find.text('Spaces'), findsOneWidget);
      });
    });

    testWidgets('E01-REQ-17: canviar d\'idioma tradueix les capçaleres', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.text('Plantes'), findsOneWidget);
        await chooseLanguage(tester, 'English');
        expect(find.text('Floors'), findsOneWidget);
        expect(find.text('Spaces'), findsOneWidget);
        expect(find.text('Plantes'), findsNothing);
      });
    });

    testWidgets('INV-7: servidor caigut, error llegible', (
      WidgetTester tester,
    ) async {
      final FakeServer server = FakeServer()..serverDown = true;
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Plantes'), findsNothing);
        expect(find.textContaining('No s\'ha pogut connectar'), findsOneWidget);
      });
    });
  });
}
