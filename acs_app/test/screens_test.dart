import 'dart:async';
import 'dart:convert';

import 'package:acs_app/core/api_client.dart';
import 'package:acs_app/core/date_utils.dart';
import 'package:acs_app/core/users.dart';
import 'package:acs_app/features/shortcuts/recent_items.dart';
import 'package:acs_app/model/tree.dart';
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
  // Peticions area, amb els mateixos controls que reader.
  final List<Uri> areaRequests = <Uri>[];
  String areaBody = '{"action":"lock","areaId":"hall","requestsDoors":[]}';
  Duration areaDelay = Duration.zero;
  int areaStatus = 200;
  bool areaDown = false;
  // Peticions refresh (totes les portes), amb els mateixos controls.
  int refreshCount = 0;
  String refreshBody = '{"doors":[],"timestamp":"2026-01-01T00:00"}';
  bool refreshDown = false;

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
    if (req.url.path == '/area') {
      areaRequests.add(req.url);
      if (areaDelay > Duration.zero) {
        await Future<void>.delayed(areaDelay);
      }
      if (areaDown) throw http.ClientException('caiguda', req.url);
      if (areaStatus != 200) return http.Response('', areaStatus);
      return http.Response(areaBody, 200);
    }
    if (req.url.path == '/refresh') {
      refreshCount++;
      if (refreshDown) throw http.ClientException('caiguda', req.url);
      return http.Response(refreshBody, 200);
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

// Edifici amb les portes que té de debò: stairs i exterior no en tenen, i
// per això no mostren els botons d'àrea. Les portes són propped perquè la icona
// de l'indicador no es confongui amb els cadenats dels botons.
FakeServer areaServer() {
  final FakeServer server = FakeServer();
  server.bodies['basement'] =
      '{"areas":[{"access_doors":[],"id":"parking","class":"space"}],'
      '"id":"basement","class":"partition"}';
  server.bodies['floor1'] =
      '{"areas":[{"access_doors":[],"id":"room3","class":"space"}],'
      '"id":"floor1","class":"partition"}';
  server.refreshBody =
      '{"doors":[${<String>['hall', 'room1', 'room2', 'parking', 'room3'].map((String s) => '{"fromSpace":"stairs","closed":true,"toSpace":"$s","id":"X$s","state":"propped"}').join(',')}],'
      '"timestamp":"2026-01-01T00:00"}';
  return server;
}

BuildingIndex areaIndex() => BuildingIndex(<Tree>[
  for (final String id in <String>[
    'ROOT',
    'ground_floor',
    'basement',
    'floor1',
  ])
    Tree(
      jsonDecode(
        (id == 'ROOT' ? defaultBodies['ROOT'] : areaServer().bodies[id])!,
      ) as Map<String, dynamic>,
    ),
]);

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
  String user = 'Ana',
}) async {
  setSystemLocale(tester, systemLocale);
  // Una app nova cada vegada: si no, es reutilitzaria la pila de pantalles.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(const MyApp());
  await loginAs(tester, user);
}

// Tria l'usuari a la pantalla d'inici de sessió i deixa que arrenqui la
// càrrega de l'arrel.
Future<void> loginAs(WidgetTester tester, String user) async {
  await tester.tap(find.text(user));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

// Icona d'un badge d'estat (mida 20): les files també tenen botons d'icona
// amb les mateixes icones (història 3.1).
Finder badgeIcon(IconData icon) => find.byWidgetPredicate(
  (Widget w) => w is Icon && w.icon == icon && w.size == 20,
);

void main() {
  // Estructura buida: els tests anteriors a l'indicador no demanen res més.
  setUp(() => resetBuildingIndex(BuildingIndex(<Tree>[])));

  testWidgets('INV-6: mentre es carrega es veu l\'indicador i el botó Home', (
    WidgetTester tester,
  ) async {
    final FakeServer server = FakeServer()..delay = const Duration(seconds: 1);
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
            of: find.byTooltip('Lock'),
            matching: find.byIcon(Icons.lock),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byTooltip('Unlock'),
            matching: find.byIcon(Icons.lock_open),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byTooltip('Open'),
            matching: find.byIcon(Icons.meeting_room_outlined),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byTooltip('Close'),
            matching: find.byIcon(Icons.door_front_door_outlined),
          ),
          findsOneWidget,
        );
        await leave(tester);
        setSystemLocale(tester, const Locale('es'));
        await tester.pumpWidget(const MyApp());
        await loginAs(tester, 'Ana');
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

  group('Història 4.1: bloquejar o desbloquejar una àrea', () {
    setUp(() => resetBuildingIndex(areaIndex()));

    String doorReply(
      String id,
      String state,
      bool closed, {
      bool authorized = true,
      List<String> reasons = const <String>[],
    }) =>
        '{"authorized":$authorized,"action":"lock","doorId":"$id",'
        '"closed":$closed,"state":"$state","reasons":'
        '[${reasons.map((String r) => '"$r"').join(',')}]}';

    String areaReply(String action, String areaId, List<String> doors) =>
        '{"action":"$action","areaId":"$areaId",'
        '"requestsDoors":[${doors.join(',')}]}';

    String doorsOf(int n, String state) => List<String>.generate(
      n,
      (int i) => doorReply('D${i + 1}', state, true),
    ).join(',');

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 16));
    }

    Future<void> openGroundFloor(WidgetTester tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
    }

    Future<void> openHall(WidgetTester tester) async {
      await openGroundFloor(tester);
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
    }

    testWidgets('E04-REQ-01: cada fila té els dos cadenats, sense text', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        // Tres plantes amb portes i la barra: quatre parelles. Stairs i
        // exterior no tenen portes d'accés i no en porten.
        expect(find.byTooltip("Bloqueja l'àrea"), findsNWidgets(4));
        expect(find.byTooltip("Desbloqueja l'àrea"), findsNWidgets(4));
        final Finder row = find.ancestor(
          of: find.text('ground_floor'),
          matching: find.byType(ListTile),
        );
        expect(
          find.descendant(of: row, matching: find.byIcon(Icons.lock)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row, matching: find.byIcon(Icons.lock_open)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byType(Text),
          ),
          findsNothing,
        );
        await leave(tester);
      });
    });

    testWidgets('espais sense portes: es veuen però sense cadenats', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        for (final String id in <String>['stairs', 'exterior']) {
          final Finder row = find.ancestor(
            of: find.text(id),
            matching: find.byType(ListTile),
          );
          expect(row, findsOneWidget);
          expect(
            find.descendant(of: row, matching: find.byType(IconButton)),
            findsNothing,
          );
        }
        // A ScreenSpace, la barra tampoc en porta.
        await tester.tap(find.text('exterior'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byTooltip("Bloqueja l'àrea"),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byTooltip("Desbloqueja l'àrea"),
          ),
          findsNothing,
        );
        expect(find.text('Aquest espai no té portes.'), findsOneWidget);
        await leave(tester);
      });
    });

    testWidgets('sense portes carregades encara, els cadenats es mantenen', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer()..refreshDown = true;
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        // 3 plantes, stairs, exterior i la barra.
        expect(find.byTooltip("Bloqueja l'àrea"), findsNWidgets(6));
        await leave(tester);
      });
    });

    testWidgets('una partició sense portes no porta cadenats ni a la barra', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer()
        ..refreshBody =
            '{"doors":[{"fromSpace":"exterior","closed":true,'
            '"toSpace":"hall","id":"D3","state":"propped"}],'
            '"timestamp":"2026-01-01T00:00"}';
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        // Només ground_floor i la barra de l'edifici.
        expect(find.byTooltip("Bloqueja l'àrea"), findsNWidgets(2));
        expect(find.text('basement'), findsOneWidget);
        await tester.tap(find.text('basement'));
        await tester.pumpAndSettle();
        expect(find.text('parking'), findsOneWidget);
        expect(find.byTooltip("Bloqueja l'àrea"), findsNothing);
        expect(find.byTooltip("Desbloqueja l'àrea"), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-02: botons a la barra de ROOT, partició i espai', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        Finder inBar(String t) => find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip(t),
        );
        expect(inBar("Bloqueja l'àrea"), findsOneWidget);
        expect(inBar("Desbloqueja l'àrea"), findsOneWidget);
        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        expect(inBar("Bloqueja l'àrea"), findsOneWidget);
        expect(inBar("Desbloqueja l'àrea"), findsOneWidget);
        await tester.tap(find.text('hall'));
        await tester.pumpAndSettle();
        expect(inBar("Bloqueja l'àrea"), findsOneWidget);
        expect(inBar("Desbloqueja l'àrea"), findsOneWidget);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-03: tooltips en ca, es i en', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        for (final (Locale l, String lock, String unlock)
            in <(Locale, String, String)>[
              (const Locale('ca'), "Bloqueja l'àrea", "Desbloqueja l'àrea"),
              (const Locale('es'), 'Bloquear el área', 'Desbloquear el área'),
              (const Locale('en'), 'Lock the area', 'Unlock the area'),
            ]) {
          await pumpApp(tester, systemLocale: l);
          await tester.pumpAndSettle();
          expect(find.byTooltip(lock), findsWidgets);
          expect(find.byTooltip(unlock), findsWidgets);
          await leave(tester);
        }
      });
    });

    testWidgets('E04-REQ-04: petició area des d\'una fila', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'ground_floor', <String>[
        doorsOf(3, 'locked'),
      ]);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        final Finder row = find.ancestor(
          of: find.text('ground_floor'),
          matching: find.byType(ListTile),
        );
        await tester.tap(
          find.descendant(of: row, matching: find.byTooltip("Bloqueja l'àrea")),
        );
        await tester.pumpAndSettle();
        expect(server.areaRequests, hasLength(1));
        final Uri u = server.areaRequests.single;
        expect(u.path, '/area');
        expect(u.queryParameters['credential'], '11343');
        expect(u.queryParameters['action'], 'lock');
        expect(u.queryParameters['areaId'], 'ground_floor');
        expect(
          u.queryParameters['datetime'],
          matches(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$'),
        );
        await leave(tester);
      });
    });

    test('E04-REQ-04: sendArea envia l\'hora rebuda', () async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await sendArea(
          'ground_floor',
          'lock',
          now: DateTime(2026, 12, 9, 15, 5),
        );
        expect(
          server.areaRequests.single.toString(),
          'http://localhost:8080/area?credential=11343&action=lock'
          '&datetime=2026-12-09T15:05&areaId=ground_floor',
        );
      });
    });

    testWidgets('E04-REQ-05: indicador, botons desactivats i refresc aturat', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaDelay = const Duration(seconds: 8);
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorsOf(2, 'locked'),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        final int before = server.requested.length;
        await tester.tap(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byTooltip("Bloqueja l'àrea"),
          ),
        );
        await tester.pump();
        // L'indicador ocupa el lloc dels botons d'àrea.
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byTooltip("Bloqueja l'àrea"), findsNothing);
        // Les portes D3 i D4 conserven els botons, desactivats.
        int disabled = 0;
        for (final Element e in find.byType(IconButton).evaluate()) {
          final IconButton b = e.widget as IconButton;
          if (<String>['Obre', 'Bloqueja'].contains(b.tooltip)) {
            expect(b.onPressed, isNull);
            disabled++;
          }
        }
        expect(disabled, 4);
        await tester.pump(const Duration(seconds: 6));
        expect(server.requested.length, before);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        // E04-REQ-12: nou get_children en acabar.
        expect(server.requested.length, before + 1);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-05: a una partició els botons de les files es '
        'desactiven', (WidgetTester tester) async {
      final FakeServer server = areaServer();
      server.areaDelay = const Duration(seconds: 3);
      server.areaBody = areaReply('unlock', 'ground_floor', <String>[
        doorsOf(1, 'unlocked'),
      ]);
      await withServer(server, () async {
        await openGroundFloor(tester);
        await tester.tap(find.byTooltip("Desbloqueja l'àrea").first);
        await tester.pump();
        for (final Element e in find.byType(IconButton).evaluate()) {
          final IconButton b = e.widget as IconButton;
          if (b.tooltip == "Bloqueja l'àrea" ||
              b.tooltip == "Desbloqueja l'àrea") {
            expect(b.onPressed, isNull);
          }
        }
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-06: tot fet, SnackBar «3 de 3 bloquejades»', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorsOf(3, 'locked'),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('3 de 3 bloquejades'), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-06: unlock tot fet', (WidgetTester tester) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('unlock', 'hall', <String>[
        doorsOf(2, 'unlocked'),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Desbloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('2 de 2 desbloquejades'), findsOneWidget);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-06: authorized enganyós no compta', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorReply('D3', 'unlocked', false),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('0 de 1 bloquejades'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-08: a mitges, diàleg amb la porta oberta', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'ground_floor', <String>[
        doorReply('D1', 'locked', true),
        doorReply('D2', 'locked', true),
        doorReply('D3', 'unlocked', false),
        doorReply('D4', 'locked', true),
        doorReply('D5', 'locked', true),
      ]);
      await withServer(server, () async {
        await openGroundFloor(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('4 de 5 bloquejades'), findsOneWidget);
        expect(
          find.text("D3: No s'ha pogut bloquejar: la porta és oberta"),
          findsOneWidget,
        );
        expect(find.text('D1: Bloquejada, Tancada'), findsNothing);
        await tester.tap(find.text("D'acord"));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-08: cap feta, les cinc al diàleg', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'ground_floor', <String>[
        for (int i = 1; i <= 5; i++) doorReply('D$i', 'unlocked', false),
      ]);
      await withServer(server, () async {
        await openGroundFloor(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('0 de 5 bloquejades'), findsOneWidget);
        for (int i = 1; i <= 5; i++) {
          expect(find.textContaining('D$i: No s'), findsOneWidget);
        }
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-09: sense motiu, tancada o unlock: estat i obertura', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorReply('D3', 'unlocked_shortly', true),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(
          find.text('D3: Desbloquejada uns segons, Tancada'),
          findsOneWidget,
        );
        await tester.tap(find.text("D'acord"));
        await tester.pumpAndSettle();
        server.areaBody = areaReply('unlock', 'hall', <String>[
          doorReply('D3', 'locked', false),
        ]);
        await tester.tap(find.byTooltip("Desbloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('0 de 1 desbloquejades'), findsOneWidget);
        expect(find.text('D3: Bloquejada, Oberta'), findsOneWidget);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-09: text de porta oberta en es i en', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorReply('D3', 'unlocked', false),
      ]);
      await withServer(server, () async {
        for (final (Locale l, String tip, String text)
            in <(Locale, String, String)>[
              (
                const Locale('es'),
                'Bloquear el área',
                'No se ha podido bloquear: la puerta está abierta',
              ),
              (
                const Locale('en'),
                'Lock the area',
                'Could not lock: the door is open',
              ),
            ]) {
          await pumpApp(tester, systemLocale: l);
          await tester.pumpAndSettle();
          await tester.tap(find.text('ground_floor'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('hall'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(tip).first);
          await tester.pumpAndSettle();
          expect(find.text('D3: $text'), findsOneWidget);
          await leave(tester);
        }
      });
    });

    testWidgets('E04-REQ-09: motius coneguts i desconeguts, un per línia', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorReply(
          'D3',
          'unlocked',
          true,
          authorized: false,
          reasons: <String>[
            "user doesn't exists",
            'User Ana has no group assigned',
            'Not allowed action lock for group blank',
            'Current date or time is not in Schedule for group employees',
            'User group employees is not authorized for this space',
            'Door jammed',
          ],
        ),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        for (final String t in <String>[
          "D3: L'usuari no existeix",
          "D3: L'usuari Ana no té cap grup assignat",
          "D3: L'acció lock no està permesa per al grup blank",
          "D3: Ara no és dins l'horari del grup employees",
          'D3: El grup employees no té accés a aquest espai',
          'D3: Door jammed',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-10: àrea sense portes', (WidgetTester tester) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('hall: aquesta àrea no té portes.'), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        await leave(tester);
      });
    });

    for (final String kind in <String>['500', 'caiguda', 'timeout']) {
      testWidgets('E04-REQ-11 / INV-7: error de xarxa ($kind)', (
        WidgetTester tester,
      ) async {
        final FakeServer server = areaServer();
        await withServer(server, () async {
          await openHall(tester);
          if (kind == '500') server.areaStatus = 500;
          if (kind == 'caiguda') server.areaDown = true;
          if (kind == 'timeout') {
            server.areaDelay = const Duration(seconds: 20);
          }
          await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
          await tester.pump();
          await tester.pump(const Duration(seconds: 16));
          await tester.pumpAndSettle();
          expect(find.textContaining("no s'ha pogut enviar"), findsOneWidget);
          expect(find.text('D3'), findsOneWidget);
          expect(find.byTooltip("Bloqueja l'àrea"), findsWidgets);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          await tester.pump(const Duration(seconds: 6));
          await leave(tester);
        });
      });
    }

    testWidgets('E04-REQ-13: una línia de log per petició area', (
      WidgetTester tester,
    ) async {
      final List<String> lines = <String>[];
      void listener(LogEvent e) => lines.add(e.message.toString());
      Logger.addLogListener(listener);
      addTearDown(() => Logger.removeLogListener(listener));
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'hall', <String>[
        doorsOf(1, 'locked'),
      ]);
      await withServer(server, () async {
        await openHall(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        server.areaStatus = 500;
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        final List<String> timed = lines
            .where(
              (String l) => RegExp(r'^area hall lock \d+ ms -> ').hasMatch(l),
            )
            .toList();
        expect(timed, hasLength(2));
        expect(timed.any((String l) => l.endsWith('-> 200')), isTrue);
        expect(timed.any((String l) => l.endsWith('-> 500')), isTrue);
        await leave(tester);
      });
    });

    int gfRequests(FakeServer server) =>
        server.requested.where((String q) => q == 'ground_floor').length;

    testWidgets('E04-REQ-05: partició, cap refresc periòdic durant l\'acció', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaDelay = const Duration(seconds: 8);
      server.areaBody = areaReply('lock', 'ground_floor', <String>[
        doorsOf(2, 'locked'),
      ]);
      await withServer(server, () async {
        await openGroundFloor(tester);
        final int before = gfRequests(server);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 6));
        expect(gfRequests(server), before);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-05: partició, tornar enrere no refresca durant '
        'l\'acció', (WidgetTester tester) async {
      final FakeServer server = areaServer();
      server.areaDelay = const Duration(seconds: 3);
      server.areaBody = areaReply('lock', 'ground_floor', <String>[
        doorsOf(2, 'locked'),
      ]);
      await withServer(server, () async {
        await openGroundFloor(tester);
        final int before = gfRequests(server);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pump();
        await tester.tap(find.text('room1'));
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
        await tester.tap(find.byType(BackButton));
        await tester.pump(const Duration(milliseconds: 500));
        expect(gfRequests(server), before);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-12: partició, nou get_children en respondre', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      server.areaBody = areaReply('lock', 'ground_floor', <String>[
        doorsOf(2, 'locked'),
      ]);
      await withServer(server, () async {
        await openGroundFloor(tester);
        final int before = gfRequests(server);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(gfRequests(server), before + 1);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-10: partició, àrea sense portes', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await openGroundFloor(tester);
        await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
        await tester.pumpAndSettle();
        expect(find.text('room1: aquesta àrea no té portes.'), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        await leave(tester);
      });
    });

    for (final String kind in <String>['500', 'caiguda']) {
      testWidgets('E04-REQ-11: partició, error de xarxa ($kind)', (
        WidgetTester tester,
      ) async {
        final FakeServer server = areaServer();
        await withServer(server, () async {
          await openGroundFloor(tester);
          if (kind == '500') server.areaStatus = 500;
          if (kind == 'caiguda') server.areaDown = true;
          await tester.tap(find.byTooltip("Bloqueja l'àrea").first);
          await tester.pumpAndSettle();
          expect(find.textContaining("no s'ha pogut enviar"), findsOneWidget);
          expect(find.text('room1'), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          final IconButton b = tester.widget<IconButton>(
            find
                .byType(IconButton)
                .evaluate()
                .map((Element e) => find.byWidget(e.widget))
                .firstWhere(
                  (Finder f) =>
                      (tester.widget<IconButton>(f)).tooltip ==
                      "Bloqueja l'àrea",
                ),
          );
          expect(b.onPressed, isNotNull);
          await leave(tester);
        });
      });
    }
  });

  group('Història 4.2: resum de portes bloquejades', () {
    String hallOf(List<String> states) {
      final String doors = List<String>.generate(
        states.length,
        (int i) =>
            '{"fromSpace":"exterior","closed":true,"toSpace":"hall",'
            '"id":"D${i + 1}","state":"${states[i]}"}',
      ).join(',');
      return '{"access_doors":[$doors],"id":"hall","class":"space"}';
    }

    Future<void> openSpace(WidgetTester tester, String id) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      if (id == 'exterior') {
        await tester.tap(find.text('exterior'));
      } else {
        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(id));
      }
      await tester.pumpAndSettle();
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 16));
    }

    Future<void> expectSummary(
      WidgetTester tester,
      List<String> states,
      String text, {
      IconData? icon,
      Color? color,
    }) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallOf(states);
      await withServer(server, () async {
        await openSpace(tester, 'hall');
        expect(find.text(text), findsOneWidget);
        final Finder summaryIcon = find.descendant(
          of: find
              .ancestor(of: find.text(text), matching: find.byType(Row))
              .first,
          matching: find.byType(Icon),
        );
        if (icon == null) {
          expect(summaryIcon, findsNothing);
        } else {
          expect(tester.widget<Icon>(summaryIcon).icon, icon);
          expect(tester.widget<Icon>(summaryIcon).color, color);
        }
        await leave(tester);
      });
    }

    testWidgets('E04-REQ-14: una de tres bloquejades', (tester) async {
      await expectSummary(tester, <String>[
        'locked',
        'unlocked',
        'unlocked',
      ], '1 de 3 bloquejades');
    });

    testWidgets('E04-REQ-14: barreja amb unlocked_shortly', (tester) async {
      await expectSummary(tester, <String>[
        'locked',
        'locked',
        'unlocked_shortly',
      ], '2 de 3 bloquejades');
    });

    testWidgets('E04-REQ-15: totes bloquejades', (tester) async {
      await expectSummary(
        tester,
        <String>['locked', 'locked', 'locked'],
        'Totes les portes bloquejades',
        icon: Icons.lock,
        color: Colors.red,
      );
    });

    testWidgets('E04-REQ-16: totes desbloquejades', (tester) async {
      await expectSummary(
        tester,
        <String>['unlocked', 'unlocked', 'unlocked'],
        'Totes les portes desbloquejades',
        icon: Icons.lock_open,
        color: Colors.green,
      );
    });

    testWidgets('E04-REQ-16: propped no compta com a desbloquejada', (
      tester,
    ) async {
      await expectSummary(tester, <String>[
        'unlocked',
        'unlocked',
        'propped',
      ], '0 de 3 bloquejades');
    });

    testWidgets('E04-REQ-17: espai sense portes, cap indicador', (
      tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await openSpace(tester, 'exterior');
        expect(find.text("Aquest espai no té portes."), findsOneWidget);
        expect(find.textContaining('bloquejades'), findsNothing);
        expect(find.textContaining('Totes'), findsNothing);
        await leave(tester);
      });
    });

    testWidgets('E04-REQ-18: el refresc canvia l\'indicador', (tester) async {
      final FakeServer server = FakeServer();
      server.bodies['hall'] = hallOf(<String>['unlocked', 'unlocked']);
      await withServer(server, () async {
        await openSpace(tester, 'hall');
        expect(find.text('Totes les portes desbloquejades'), findsOneWidget);
        server.bodies['hall'] = hallOf(<String>['locked', 'locked']);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Totes les portes bloquejades'), findsOneWidget);
        await leave(tester);
      });
    });

    for (final MapEntry<Locale, String> e in <Locale, String>{
      const Locale('es'): '1 de 2 bloqueadas',
      const Locale('en'): '1 of 2 locked',
    }.entries) {
      testWidgets('E04-REQ-18: idioma ${e.key.languageCode}', (tester) async {
        final FakeServer server = FakeServer();
        server.bodies['hall'] = hallOf(<String>['locked', 'unlocked']);
        await withServer(server, () async {
          await pumpApp(tester, systemLocale: e.key);
          await tester.pumpAndSettle();
          await tester.tap(find.text('ground_floor'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('hall'));
          await tester.pumpAndSettle();
          expect(find.text(e.value), findsOneWidget);
          await leave(tester);
        });
      });
    }

    testWidgets('E04-REQ-18: les particions no tenen indicador', (
      tester,
    ) async {
      final FakeServer server = FakeServer();
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('ground_floor'));
        await tester.pumpAndSettle();
        expect(find.textContaining('bloquejades'), findsNothing);
        await leave(tester);
      });
    });
  });
  group('Selecció d\'usuari i unlock_shortly', () {
    setUp(() => resetBuildingIndex(areaIndex()));

    const Map<String, String> credentials = <String, String>{
      'Ana': '11343',
      'Manel': '95783',
      'Marta': '05827',
      'Ernest': '74984',
      'Eulalia': '43295',
      'Bernat': '12345',
      'Blai': '77532',
    };

    FakeServer lockedServer() {
      final FakeServer server = areaServer();
      server.bodies['hall'] =
          '{"access_doors":[{"fromSpace":"exterior","closed":true,'
          '"toSpace":"hall","id":"D3","state":"locked"},'
          '{"fromSpace":"stairs","closed":true,"toSpace":"hall","id":"D4",'
          '"state":"unlocked"}],"id":"hall","class":"space"}';
      return server;
    }

    Future<void> goToHall(WidgetTester tester) async {
      await tester.tap(find.text('ground_floor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hall'));
      await tester.pumpAndSettle();
    }

    testWidgets('INV-5: l\'app s\'obre amb els 7 usuaris', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        setSystemLocale(tester, const Locale('ca'));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(const MyApp());
        expect(find.text('Iniciar sessió'), findsOneWidget);
        expect(find.text('Selecciona un usuari'), findsOneWidget);
        expect(users.length, 7);
        for (final AppUser u in users) {
          expect(find.text(u.name), findsOneWidget);
          expect(find.text('${u.group} · ${u.credential}'), findsOneWidget);
        }
        expect(server.requested, isEmpty);
      });
    });

    for (final MapEntry<String, String> e in credentials.entries) {
      testWidgets('INV-5: ${e.key} envia credential=${e.value}', (
        WidgetTester tester,
      ) async {
        final FakeServer server = lockedServer();
        await withServer(server, () async {
          await pumpApp(tester, user: e.key);
          await tester.pumpAndSettle();
          expect(find.text(e.key), findsOneWidget);
          await tester.tap(find.byTooltip('Desbloqueja l\'àrea').first);
          await tester.pumpAndSettle();
          expect(
            server.areaRequests.single.queryParameters['credential'],
            e.value,
          );
          await goToHall(tester);
          await tester.tap(find.byIcon(Icons.meeting_room_outlined).first);
          await tester.pumpAndSettle();
          expect(
            server.readerRequests.single.queryParameters['credential'],
            e.value,
          );
        });
      });
    }

    testWidgets('INV-3: tocar l\'usuari permet triar-ne un altre', (
      WidgetTester tester,
    ) async {
      final FakeServer server = areaServer();
      await withServer(server, () async {
        await pumpApp(tester, user: 'Marta');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Marta'));
        await tester.pumpAndSettle();
        expect(find.text('Selecciona un usuari'), findsOneWidget);
        await loginAs(tester, 'Blai');
        await tester.pumpAndSettle();
        expect(find.text('Blai'), findsOneWidget);
        expect(find.text('Marta'), findsNothing);
        expect(currentUser.value!.credential, '77532');
      });
    });

    testWidgets('INV-2: tots els usuaris veuen els mateixos botons', (
      WidgetTester tester,
    ) async {
      final FakeServer server = lockedServer();
      await withServer(server, () async {
        for (final AppUser u in users) {
          final String name = u.name;
          await pumpApp(tester, user: name);
          await tester.pumpAndSettle();
          await goToHall(tester);
          expect(find.byTooltip('Desbloqueja'), findsOneWidget);
          expect(find.byTooltip('Desbloqueja uns segons'), findsOneWidget);
          // D4 desbloquejada i tancada: open i lock per a tothom.
          expect(find.byTooltip('Obre'), findsOneWidget);
          expect(find.byTooltip('Bloqueja'), findsOneWidget);
        }
      });
    });

    testWidgets('INV-3: canviar d\'usuari buida les dreceres recents', (
      WidgetTester tester,
    ) async {
      final FakeServer server = lockedServer();
      await withServer(server, () async {
        await pumpApp(tester, user: 'Marta');
        await tester.pumpAndSettle();
        await goToHall(tester);
        expect(
          RecentItems.instance.items.map((RecentItem i) => i.id),
          contains('hall'),
        );
        await tester.tap(find.text('Marta'));
        await tester.pumpAndSettle();
        await loginAs(tester, 'Blai');
        await tester.pumpAndSettle();
        expect(
          RecentItems.instance.items.map((RecentItem i) => i.id),
          isNot(contains('hall')),
        );
      });
    });

    testWidgets('INV-2: Employee veu també els botons d\'àrea', (
      WidgetTester tester,
    ) async {
      final FakeServer server = lockedServer();
      await withServer(server, () async {
        await pumpApp(tester, user: 'Eulalia');
        await tester.pumpAndSettle();
        expect(find.byTooltip('Bloqueja l\'àrea'), findsWidgets);
        expect(find.byTooltip('Desbloqueja l\'àrea'), findsWidgets);
        await goToHall(tester);
        expect(find.byTooltip('Bloqueja l\'àrea'), findsWidgets);
        expect(find.byTooltip('Desbloqueja l\'àrea'), findsWidgets);
      });
    });

    testWidgets('INV-1/INV-4: unlock_shortly usa lock_clock i la petició '
        'reader', (WidgetTester tester) async {
      final FakeServer server = lockedServer();
      server.readerBody =
          '{"authorized":true,"action":"unlock_shortly","doorId":"D3",'
          '"closed":true,"state":"unlocked_shortly","reasons":[]}';
      server.readerDelay = const Duration(seconds: 1);
      await withServer(server, () async {
        await pumpApp(tester);
        await tester.pumpAndSettle();
        await goToHall(tester);
        expect(
          find.descendant(
            of: find.byTooltip('Desbloqueja uns segons'),
            matching: find.byIcon(Icons.lock_clock),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Desbloqueja uns segons'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsWidgets);
        await tester.pumpAndSettle();
        expect(
          server.readerRequests.single.queryParameters['action'],
          'unlock_shortly',
        );
        expect(server.readerRequests.single.queryParameters['doorId'], 'D3');
      });
    });

    testWidgets('INV-3: textos nous en castellà i anglès', (
      WidgetTester tester,
    ) async {
      final FakeServer server = lockedServer();
      await withServer(server, () async {
        setSystemLocale(tester, const Locale('es'));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(const MyApp());
        expect(find.text('Iniciar sesión'), findsOneWidget);
        expect(find.text('Selecciona un usuario'), findsOneWidget);
        await loginAs(tester, 'Ana');
        await tester.pumpAndSettle();
        await goToHall(tester);
        expect(find.byTooltip('Desbloquea unos segundos'), findsOneWidget);
        await pumpApp(tester, systemLocale: const Locale('en'));
        await tester.pumpAndSettle();
        await goToHall(tester);
        expect(find.byTooltip('Unlock for a few seconds'), findsOneWidget);
        expect(find.byTooltip('Switch user'), findsOneWidget);
      });
    });
  });
}
