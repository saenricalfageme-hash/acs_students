---
title: "L'Ana veu l'estat de cada porta i els canvis del simulador"
type: feature
ticket: '3'
created: '2026-12-19'
status: built
baseline_revision: '79aeb6ba6872e33239fb889269e628fc3dac25c1'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, docs/tutorial_acs_md.md, CLAUDE.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E01-REQ-09, E01-REQ-10, E01-REQ-11, E01-REQ-12, E01-REQ-14, INV-3, INV-4, INV-7, OKR-1, OKR-2

**Problem:** La pantalla de portes només mostra l'id de cada porta, i cap pantalla torna a demanar les dades: els canvis del simulador no es veuen sense reiniciar l'app.

**Approach:** Un sol component (`widgets/door_state_badge.dart`) dibuixa l'estat i si és oberta o tancada (icona, color, text de decisions §6). Cada fila de porta mostra també `fromSpace → toSpace`. Les dues pantalles es refresquen en tornar-hi (tutorial §5.3) i cada 5 s amb `Timer` mentre són la ruta visible (tutorial §5.2), mantenint l'última llista rebuda.

## Boundaries & Constraints

**Always:** INV-3 (textos nous a `lib/l10n/texts.dart`), INV-4 (un sol component per a l'estat), INV-7 (en fallar un refresc, llista anterior + missatge de connexió). `StatefulWidget` + `setState` + `FutureBuilder`, noms del tutorial, `logger`, comentaris en català.

**Never:** tocar `src/`; canviar navegació, Home, fletxa enrere, icones de tipus o el missatge "sense portes" de la història 2; accions sobre portes (3.1) o àrees (4.1); indicador "totes bloquejades" (4.2); `.arb` i traduccions (2.1); Provider/Riverpod/Bloc.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E01-REQ-09 | Quatre estats | `state` `locked`/`unlocked`/`unlocked_shortly`/`propped` | `lock` vermell "Bloquejada"; `lock_open` verd "Desbloquejada"; `lock_clock` taronja "Desbloquejada uns segons"; `warning_amber` ambre "Oberta massa estona"; cap text conté els identificadors | No error expected |
| E01-REQ-10 | Oberta/tancada | `closed: true` / `false` | Icona de porta tancada "Tancada" / porta oberta "Oberta", color neutre | No error expected |
| E01-REQ-14 | Origen i destinació | JSON real de `hall` | `D3` → `exterior → hall`, `D4` → `stairs → hall` | No error expected |
| E01-REQ-14 | Espai absent | porta sense `fromSpace` o `toSpace` | `Door.fromSpace`/`toSpace` null; la fila no mostra el text | No error expected |
| E01-REQ-11 | Tornar enrere | `hall` → enrere a `ground_floor` | Nova petició `get_children?ground_floor` | No error expected |
| E01-REQ-12 | Periòdic | `hall` visible 10 s | 2 peticions noves de `hall`, sense indicador de càrrega | No error expected |
| E01-REQ-12 | Pantalla tapada | `ground_floor` sota `hall` 10 s | Cap petició periòdica de `ground_floor` | No error expected |
| E01-REQ-12 | Resposta lenta | refresc que tarda 7 s | Cap petició nova fins que respon | Es salta el refresc |
| INV-7 | Refresc fallit | refresc periòdic amb error després de mostrar la llista | Llista anterior visible + missatge de connexió | Es registra amb `logger` (ja ho fa `getTree`) |

</frozen-after-approval>

## Code Map

- `acs_app/lib/model/tree.dart:17` -- `Door(id, state, closed)`; s'hi afegeixen `fromSpace`/`toSpace` opcionals. El servidor només els posa si no són null (`src/baseNoStates/Door.java:131`, només lectura).
- `acs_app/lib/features/doors/screen_space.dart:79` -- `_buildRow(Door)` amb el comentari "història 1.3", que se substitueix; `initState` amb `futureTree = getTree(...)`.
- `acs_app/lib/features/areas/screen_partition.dart:91-107` -- `_navigateDownPartition`/`_navigateDownSpace`: s'hi afegeix `.then((_) => _refresh())` com al tutorial §5.3.
- `acs_app/lib/widgets/error_message.dart` -- `ErrorMessage` (pantalla completa); s'hi afegeix la variant compacta per sobre de la llista.
- `acs_app/lib/core/api_client.dart` -- `getTree` ja registra els errors; `_timeout` de 15 s.
- `acs_app/lib/l10n/texts.dart` -- textos nous.
- `acs_app/test/screens_test.dart` -- `FakeServer` + `MockClient`; el test del temps d'espera (`neverAnswers`) caldrà adaptar-lo (vegeu Design Notes).
- Estats possibles al servidor: només `locked`, `unlocked`, `unlocked_shortly`, `propped` (`Locked.java`, `Unlocked.java`, `UnlockedShortly.java`, `Propped.java`).
- `material_ui` 1.14 no té cap icona `door_open`: les disponibles són `door_front_door*`, `meeting_room*`, `sensor_door*`, `door_sliding*`.

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/model/tree.dart` -- `Door` amb `final String? fromSpace, toSpace` llegits del JSON -- E01-REQ-14.
- [x] `acs_app/lib/l10n/texts.dart` -- `stateLocked`, `stateUnlocked`, `stateUnlockedShortly`, `statePropped`, `stateUnknown` ("Estat desconegut"), `doorOpen`, `doorClosed` -- INV-3.
- [x] `acs_app/lib/core/api_client.dart` -- `const Duration refreshPeriod = Duration(seconds: 5)`, amb comentari -- E01-REQ-12.
- [x] `acs_app/lib/widgets/door_state_badge.dart` -- `DoorStateBadge(state)` i `DoorClosedBadge(closed)` (icona + text en una fila); un estat desconegut mostra `help_outline` gris i `stateUnknown` -- E01-REQ-09/10, INV-4.
- [x] `acs_app/lib/widgets/error_message.dart` -- `ErrorBanner`: franja amb `cloud_off` i `connectionError`, per sobre de la llista -- INV-7.
- [x] `acs_app/lib/features/doors/screen_space.dart` -- fila: icona de tipus, títol id, subtítol amb `fromSpace → toSpace` (si hi són tots dos) i els dos badges; refresc periòdic i llista anterior (Design Notes) -- E01-REQ-09/10/12/14, INV-7.
- [x] `acs_app/lib/features/areas/screen_partition.dart` -- el mateix refresc periòdic, i `_refresh()` en tornar d'un `push` -- E01-REQ-11/12, INV-7.
- [x] `acs_app/test/tree_test.dart` -- `fromSpace`/`toSpace` de `D3`/`D4` i porta sense `fromSpace`.
- [x] `acs_app/test/screens_test.dart` -- tests de widgets de cada fila de la matriu (temps simulat amb `tester.pump(Duration)`); `FakeServer` amb respostes modificables per test i un retard opcional.

**Acceptance Criteria:**
- INV-4: l'app shall dibuixar l'estat i l'oberta/tancada de les portes només amb els widgets de `door_state_badge.dart`.
- E01-REQ-12: WHEN l'Ana prem Home, l'app shall aturar els refrescos periòdics de totes les pantalles que tanca.
- E01-REQ-12: WHILE la primera càrrega d'una pantalla no ha respost, l'app shall continuar mostrant l'indicador de càrrega (INV-6 de la història 2).
- Les 12 proves existents de la història 2 shall continuar passant.

## Implementation Notes

- `_load()` crida `futureTree.ignore()`: un refresc periòdic pot fallar abans que el `FutureBuilder` es torni a construir i s'hi subscrigui (al frame següent), i l'error sortia com a no gestionat (el test d'INV-7 fallava). `ignore()` només marca l'error com a gestionat; el `FutureBuilder` el rep igualment i `getTree` ja el registra.
- Home completa el `push` de les rutes que treu de la pila mentre encara són `mounted`, i el `.then((_) => _refresh())` del tutorial llança una petició única de les pantalles que es tanquen. No és periòdica (el `Timer` es cancel·la a `dispose`), així que es compleix el criteri; el test de Home compta les peticions a partir del moment posterior a Home.
- La fletxa de `fromSpace → toSpace` és a `texts.dart` com a `doorRoute(from, to)` (INV-3).

## Plan Change Log

## Review Triage Log

Revisió quick (1a passada): high 0, medium 1, low 4, false 0, maybe-false 0; 2 rebutjades (low).

- medium / patch — `screen_partition.dart`, `screen_space.dart`: el refresc en tornar no mirava `_loading`. Amb una petició en curs se'n llançava una altra: el `whenComplete` de la primera netejava `_loading` (el tic següent n'acumulava una tercera) i una resposta antiga podia sobreescriure `_lastTree`. Ara `_refresh()` se salta si ja hi ha una petició en curs: mai n'hi ha més d'una per pantalla.
- low / patch — `texts.dart`: `connectionError` deia que calia prémer Home per tornar-ho a provar, però ara les pantalles ho tornen a provar soles cada 5 s. Es reescriu el text.
- low / patch — `screens_test.dart`, test del temps d'espera: la neteja depenia de l'ordre en què el temps simulat dispara el temps d'espera i el tic periòdic. Ara primer es desmunta l'arbre i després s'esgoten les peticions pendents.
- low / rejected — `door_state_badge.dart`: `meeting_room_outlined` ("Oberta") s'assembla a la icona d'espai, i `door_front_door_outlined` ("Tancada") a la de tipus porta. Decisió explícita de les Design Notes, aprovada per l'usuari al checkpoint; la icona sempre porta el text al costat i a la pantalla de portes no hi surten espais.
- low / rejected — Home: cada pantalla que Home treu de la pila envia una petició (el `.then` del `push` del tutorial §5.3) i el test no ho limita. És una sola petició, invisible per a l'usuari, i els refrescos periòdics sí que s'aturen (vegeu el test). Evitar-la demanaria una guarda nova sobre l'estat de la ruta.

## Design Notes

- Refresc, a cada pantalla (es manté la repetició entre les dues pantalles, com decideix la història 2):
  ```dart
  Tree? _lastTree;          // última resposta bona
  bool _loading = false;
  late final Timer _timer;  // Timer.periodic(refreshPeriod, (_) => _refreshIfVisible()) a initState; cancel a dispose
  void _load() {
    _loading = true;
    futureTree = getTree(widget.id)
        .then((Tree t) => _lastTree = t)
        .whenComplete(() => _loading = false);
  }
  void _refresh() { if (mounted) setState(_load); }
  void _refreshIfVisible() {
    if (!_loading && (ModalRoute.of(context)?.isCurrent ?? false)) _refresh();
  }
  ```
  El `builder` mira primer `_lastTree`: si n'hi ha, llista (amb `ErrorBanner` a sobre si `snapshot.hasError`); si no, `ErrorMessage` o l'indicador, com ara. `FutureBuilder` conserva l'error mentre espera el refresc següent, i el banner desapareix en la primera resposta bona. `mounted` evita el `setState` del `.then` d'una ruta que Home ha tret de la pila.
- Fila de porta: `leading` l'icona de tipus `door_front_door` (no canvia), `title` l'id, `subtitle` una columna amb `exterior → hall` (si hi és) i un `Wrap` amb els dos badges.
- Icones: `Icons.lock` / `lock_open` / `lock_clock` / `warning_amber`; colors `Colors.red`, `green`, `orange`, `amber`, només a la icona (el text, amb el color normal, porta la informació). Tancada `Icons.door_front_door_outlined`, oberta `Icons.meeting_room_outlined` (porta entreoberta; no n'hi ha cap de "porta oberta"), sense color.
- Test del temps d'espera: després d'esgotar-se, el refresc periòdic llança una petició nova que no respon mai i deixaria un `Timer` pendent en acabar el test. Al final del test, `neverAnswers = false` i un `pump` de 15 s més, perquè aquesta petició s'esgoti i la següent respongui.

## Verification

**Commands:**
- `cd acs_app && flutter analyze` -- expected: cap problema.
- `cd acs_app && flutter test` -- expected: tots els tests passen (els 12 d'abans i els nous).
- `grep -rnE "'(locked|unlocked|unlocked_shortly|propped)'" acs_app/lib` -- expected: només a `widgets/door_state_badge.dart`.
- `cd acs_app && flutter build web` -- expected: compila.

**Manual checks (if no CLI):**
- Amb el servidor i el simulador engegats, `flutter run -d chrome`: a `hall`, `D3` "Desbloquejada", "Tancada" i `exterior → hall`; es bloqueja `D3` des del simulador i en menys de 5 s surt "Bloquejada" amb el cadenat vermell.
