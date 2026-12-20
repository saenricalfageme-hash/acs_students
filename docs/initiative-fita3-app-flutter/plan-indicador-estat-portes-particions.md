---
title: "Indicador d'estat de les portes a les files de ScreenPartition"
type: feature
ticket: ''
created: '2026-12-20'
status: built
baseline_revision: 'fa892c9f5586627457a2703136492da7eacc7c2e'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, CLAUDE.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** A `ScreenPartition` les files de plantes i espais no diuen res de l'estat de les seves portes; només a `ScreenSpace` es veu si totes estan bloquejades. `decisions.md` §10 va descartar l'indicador perquè semblava exigir moltes peticions per partició.

**Approach:** L'app demana l'estructura de l'edifici una sola vegada en arrencar (`get_children` recursiu, fet pel client) i, cada 5 s, una sola petició `refresh` (ja existeix) amb totes les portes; amb `toSpace` de cada porta es calcula l'estat de cada àrea i es mostra amb icona + color + text a cada fila.

## Boundaries & Constraints

**Always:**
- No es toca `src/` ni cap codi Java (decisions §2: la lògica de negoci és al servidor; l'app només agrega dades que ja rep).
- Icona + color + text, mai només color (decisions §6); mateixes icones/colors que `door_state_badge.dart` (`doorStateIcon`/`doorStateColor`).
- Textos als 3 idiomes (ca, es, en) via `.arb`; comentaris en català i només si aporten; `logger`, no `print`; HTTP i URLs només a `core/`.
- `setState` + `FutureBuilder`, sense gestors d'estat (decisions §4).
- Una porta compta per a una àrea quan el seu `toSpace` és un espai de l'àrea (o d'un descendent): mateix criteri que `GetDoorsGivingAccessVisitor`. Portes sense `toSpace` s'ignoren.

**Never:**
- Una petició per àrea o per partició (és el que es va descartar).
- Canvis al servidor, nous paràmetres a `get_children` o nous camps JSON.
- Tocar la selecció d'usuari (`users.dart`, `screen_login.dart`, `user_selector.dart`) ni la lògica d'accions: hi treballa una altra sessió.
- Indicador a `ScreenSpace` (ja té el seu resum).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| IO-1 | Totes bloquejades | Totes les portes de l'àrea `locked` | Cadenat tancat vermell + text «Totes bloquejades» | — |
| IO-2 | Totes desbloquejades | Totes `unlocked` | Cadenat obert verd + text «Totes desbloquejades» | — |
| IO-3 | Barreja | Alguna `locked` i alguna altra (`unlocked`, `unlocked_shortly`) | Cadenat taronja + text petit «X de N bloquejades» | — |
| IO-4 | Alguna propped | Almenys una `propped` a l'àrea | Icona d'avís (ambre) + text «N obertes massa estona»; té prioritat sobre IO-1..3 | — |
| IO-5 | Àrea sense portes | Cap porta amb `toSpace` dins l'àrea (p. ex. `exterior`, `stairs`) | No es mostra indicador | — |
| IO-6 | Partició | Portes dels espais descendents | Mateix càlcul agregat sobre tots els descendents | — |
| IO-7 | Refresc falla | `refresh` falla o dona error | Es manté l'últim estat bo; el banner d'error existent ja avisa | No es mostra estat caducat com a nou |
| IO-8 | Abans del primer `refresh` | Estructura carregada, portes encara no | Files sense indicador (sense spinner per fila) | — |
| IO-9 | Estructura no carregada | Falla el `get_children` recursiu inicial | Sense indicadors; la navegació existent no depèn d'això | S'ignora i es reintenta al refresc següent |

</frozen-after-approval>

## Code Map

- `acs_app/lib/features/areas/screen_partition.dart` -- `_buildRow` (ListTile amb `leading`/`trailing`), `_load`/`_refresh`/Timer cada `refreshPeriod`. Aquí s'afegeix l'indicador i el refresc de portes. Cada `ScreenPartition` (arrel i fills) és una pantalla pròpia.
- `acs_app/lib/core/api_client.dart` -- `getTree(id)` (get_children, profunditat 1 fixa al servidor: `RequestChildren` fa `toJson(1)`), `getAllDoors()` (`refresh`, ja retorna `Door` amb `toSpace`). Reutilitzar; afegir-hi la funció que recorre l'arbre.
- `acs_app/lib/model/tree.dart` -- `Area/Partition/Space/Door`, `Tree`. Afegir una estructura espai→àrees ancestres (o mapa areaId→ids d'espais descendents).
- `acs_app/lib/widgets/door_state_badge.dart` -- `doorStateIcon/Color` i `_Badge`; reutilitzar per a icones i colors.
- `acs_app/lib/features/doors/screen_space.dart:236` -- `_buildLockSummary`: criteri de «tot bloquejat/desbloquejat» (`every state == 'unlocked'`); mantenir-lo coherent. Textos existents `spaceAllLocked`, `spaceAllUnlocked`, `spaceLockSummary(locked, total)`.
- `acs_app/lib/l10n/app_{ca,es,en}.arb` + `app_localizations*.dart` (generats; regenerar amb `flutter gen-l10n`).
- `acs_app/test/screens_test.dart`, `tree_test.dart` -- `FakeServer` amb `defaultBodies` per a `get_children`; cal estendre'l amb `refresh`.
- `docs/decisions.md` §10 -- última secció «Descartat».
- `src/baseNoStates/requests/RequestRefresh.java`, `Door.toJson` -- només lectura: confirmen que `refresh` envia `toSpace` i `fromSpace`.

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/model/tree.dart` -- classe `BuildingIndex` (o similar): construïda amb l'arbre complet, retorna per a cada id d'àrea el conjunt d'ids d'espais que conté (un espai conté el seu propi id) -- permet mapejar `toSpace` → àrees
- [x] `acs_app/lib/core/api_client.dart` -- `getBuildingIndex()`: crida `getTree('ROOT')` i recursivament `getTree` de cada partició; en cache al nivell del mòdul (una sola vegada per arrencada, es reintenta si va fallar) -- una sola càrrega d'estructura
- [x] `acs_app/lib/model/area_door_summary.dart` o dins `model/tree.dart` -- funció pura `summarizeAreaDoors(Set<String> spaceIds, List<Door> doors)` → `{total, locked, propped}` -- lògica testable sense widgets
- [x] `acs_app/lib/widgets/area_lock_indicator.dart` (nou) -- widget que rep el resum i mostra icona+color+text (IO-1..5), amb `Semantics`/`Tooltip` amb el text -- peça visual única
- [x] `acs_app/lib/features/areas/screen_partition.dart` -- al refresc existent, a més de `getTree`, es demana `getAllDoors()` (una sola petició, no per fila) i es guarda `_lastDoors`; `_buildRow` mostra l'indicador abans de `AreaActions` -- IO-6..9
- [x] `acs_app/lib/l10n/app_ca.arb`, `app_es.arb`, `app_en.arb` -- noves claus (`areaAllLocked`, `areaAllUnlocked`, `areaLockSummary(locked,total)`, `areaProppedDoors(count)`); si es poden reutilitzar `spaceAll*`, no duplicar -- 3 idiomes; regenerar `app_localizations*.dart`
- [x] `acs_app/test/` -- tests: unitari de `summarizeAreaDoors` i `BuildingIndex` (IO-1..6), widget de `ScreenPartition` amb `FakeServer` ampliat amb `refresh` (colors, text, propped, errors IO-7/8/9) i comprovar que a cada cicle de refresc hi ha **una sola** petició `refresh` i cap `get_children` extra a més de la de la pantalla
- [x] `docs/decisions.md` §10 -- substituir el paràgraf «Descartat»: aquesta solució (estructura una vegada + un `refresh` cada 5 s) substitueix la descartada perquè només fa una petició cada 5 s; actualitzar també la nota de §7 («A la pantalla d'un espai no cal…») i el comentari sobre el càlcul al servidor si queda contradictori

**Acceptance Criteria:**
- AC-1: WHEN `ScreenPartition` s'obre, the app shall demanar l'estructura recursiva com a màxim una vegada per arrencada, sense peticions addicionals d'estructura en els refrescos.
- AC-2: WHILE una `ScreenPartition` és visible, the app shall fer exactament una petició `refresh` per cicle de 5 s per a tots els indicadors de la pantalla.
- AC-3: WHEN totes les portes d'una àrea són `locked`, the row shall mostrar cadenat tancat vermell i el text «Totes bloquejades»; IO-2..IO-4 anàlegs (verd; taronja amb «X de N»; avís si alguna `propped`).
- AC-4: The indicators shall mostrar-se als tres idiomes i canviar en canviar d'idioma.
- AC-5: IF una àrea no té portes, THEN the row shall no mostrar indicador.
- AC-6: `flutter analyze` i `flutter test` pasen; `git diff --stat -- src/` és buit.

## Implementation Notes

## Plan Change Log

## Review Triage Log

- medium / patch — IO-7: si `refresh` falla el banner (que segueix `get_children`) no avisa i l'estat queda caducat. Arreglat: `_doorsFailed` mostra `ErrorBanner`; test IO-7 ampliat.
- low / rebutjat — fallada de `refresh` deixa `_index` null: l'`await` extra és inofensiu (cache de mòdul).
- low / rebutjat — acoblament de `_loadDoors` a `_load` i sense generació: `_loadingDoors` evita solapaments, coherent amb AC-2.
- low / rebutjat — `resetBuildingIndex`: seam de test dins `core/`, acceptat.
- low / rebutjat — buits de test (IO-8, índex amb partició absent): cobertura addicional, no defecte.
- low / rebutjat — reformat de INV-6 i ordre d'imports a `screens_test.dart`: cosmètic.
- low / rebutjat — Semantics+Tooltip amb el mateix text, i amplada 130 px: no es demostra cap dany.

## Design Notes

- **Estructura recursiva al client:** `RequestChildren` fixa profunditat 1 al servidor i `src/` no es toca; per tant el client fa N crides `get_children` (una per partició, ≈4 a l'edifici de proves) en arrencar. Es fan en seqüència/`Future.wait` i es guarden.
- **Càlcul agregat:** `Set<String> espais(area)`; resum = portes del `refresh` amb `toSpace ∈ espais(area)`. `propped > 0` → avís (prioritat); si no, `locked == total` → vermell; tot `unlocked` → verd; si no, taronja amb «locked de total». Un `unlocked_shortly` compta com a no bloquejada i fa que el resultat sigui barreja, igual que a `ScreenSpace`.
- **Timer:** reutilitzar el `Timer.periodic(refreshPeriod)` de `ScreenPartition`; un `_loadingDoors` evita sol·licituds encavalcades (patró de `screen_shortcuts.dart`). Només es refresca si la ruta és visible (patró existent).
- **Duplicació:** `ScreenSpace` i `ScreenShortcuts` ja repeteixen el patró de refresc; no consolidar ara, afegir només a `ScreenPartition`.
- **Coordinació:** una altra sessió modifica `screen_partition.dart`, els `.arb`, `screens_test.dart` i `api_client.dart` (selecció d'usuari). Implementar quan aquella s'hagi integrat, o rebasar-hi; els canvis d'aquest pla són additius.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: regenera sense errors
- `cd acs_app && flutter analyze` -- expected: sense avisos
- `cd acs_app && flutter test` -- expected: tots els tests passen
- `git diff --stat -- src/` -- expected: sense canvis

**Manual checks (if no CLI):**
- Amb el servidor engegat, bloquejar/desbloquejar portes des del simulador: en ≤5 s la fila de la planta canvia de color/text; mirar al log que hi ha una sola petició `refresh` per cicle.
