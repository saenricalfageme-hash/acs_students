import 'dart:async';

import 'package:acs_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

  late final MockClient client = MockClient((http.Request req) async {
    requested.add(req.url.query);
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
    return http.Response(bodies[req.url.query]!, 200);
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
          expect(find.byIcon(icon), findsOneWidget);
          expect(tester.widget<Icon>(find.byIcon(icon)).color, color);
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
        expect(find.byIcon(Icons.help_outline), findsOneWidget);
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
        final Finder closedIcon = find.byIcon(Icons.door_front_door_outlined);
        final Finder openIcon = find.byIcon(Icons.meeting_room_outlined);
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
        expect(find.byIcon(Icons.lock), findsNothing);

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
        expect(find.byIcon(Icons.lock), findsOneWidget);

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
}
