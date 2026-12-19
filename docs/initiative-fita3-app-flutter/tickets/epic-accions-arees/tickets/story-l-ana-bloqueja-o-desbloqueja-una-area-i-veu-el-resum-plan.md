---
title: "L'Ana bloqueja o desbloqueja una àrea i veu el resum"
type: feature
ticket: story-l-ana-bloqueja-o-desbloqueja-una-area-i-veu-el-resum
created: '2026-12-19'
status: built
baseline_revision: '3a0919d958f4158709f5b0fd6a4c48d182de60f2'
route: full
route_source: auto
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, docs/initiative-fita3-app-flutter/tickets/epic-accions-portes/tickets/story-l-ana-actua-sobre-una-porta-i-veu-el-resultat.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E04-REQ-01, E04-REQ-02, E04-REQ-03, E04-REQ-04, E04-REQ-05, E04-REQ-06, E04-REQ-07, E04-REQ-08, E04-REQ-09, E04-REQ-10, E04-REQ-11, E04-REQ-12, E04-REQ-13, OKR-1, OKR-3, INV-1, INV-2, INV-3, INV-5, INV-6, INV-7, INV-8

**Problem:** L'app només actua sobre portes d'una en una; l'Ana no pot bloquejar ni desbloquejar una partició o un espai sencer ni veure quines portes no han canviat i per què.

**Approach:** Botons d'icona (cadenat tancat/obert) a cada fila de `ScreenPartition` i a les barres de `ScreenPartition` i `ScreenSpace`, que envien `area` pel mateix mecanisme d'acció en curs de la 3.1; en respondre, resum «X de N» (SnackBar si tot va bé, diàleg amb les portes fallades si no) i nou `get_children`.

## Boundaries & Constraints

**Always:** `INV-1` el resultat surt només de la resposta (porta feta = `state` demanat, mai `authorized`). `INV-2` els dos botons sempre actius si no hi ha acció en curs. `INV-3` tots els textos nous (resum, títol i botó del diàleg, motius, text de porta oberta, àrea sense portes, error) als tres `.arb`; regenerar amb `flutter gen-l10n`. `INV-5` URL, `http.` i `11343` només a `lib/core/`. `INV-6` indicador al lloc dels botons i tots els botons d'acció de la pantalla desactivats (també els de portes) mentre l'acció és en curs; sense refrescos periòdics ni en tornar enrere. `INV-7` error de xarxa/500/15 s: missatge llegible, últim estat conegut, botons reactivats. `INV-8` `datetime` `yyyy-MM-ddTHH:mm` (`formatDateTime`). Reutilitzar l'acció en curs de la 3.1 (una sola per pantalla, guardada fora del `FutureBuilder`), `translateReason`, `doorStateText`/`doorClosedText`, `RequestTimer('area', ...)`. `StatefulWidget` + `setState` + `FutureBuilder`, `logger`, comentaris en català (decisions §4, §8). Fitxer nou: `features/areas/area_actions.dart`; la petició a `core/api_client.dart` (decisions §3).

**Never:** Tocar `src/` (servidor, INV-9). Canviar navegació, Home, estat de portes, refresc, accions de porta i idiomes de 1.2, 1.3, 2.1, 3.1, 1.4 (seccions Plantes/Espais). Indicador «totes bloquejades» (4.2), traduir motius nous, `unlock_shortly`. Cap gestor d'estat ni mecanisme d'acció paral·lel. No tocar els plans de `docs/` modificats d'una altra sessió.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E04-REQ-01 | Botons a files | Pantalla de `building` | Cada fila té cadenat tancat i cadenat obert, sense text | No error expected |
| E04-REQ-02 | Botons a barra | `ROOT`, `ground_floor`, `hall` | Els dos botons a la barra de les tres | No error expected |
| E04-REQ-03 | Tooltips | ca, es, en | Tooltips traduïts; cap text visible al botó | No error expected |
| E04-REQ-04 | Petició | Prémer bloquejar a `ground_floor` | `area?credential=11343&action=lock&datetime=…&areaId=ground_floor` | No error expected |
| E04-REQ-04 | Hora | Hora simulada 15:05 | `datetime` acaba en `T15:05` | No error expected |
| E04-REQ-05 | Espera | Resposta endarrerida 5 s | Indicador al lloc dels botons; cap botó actiu, de portes tampoc | No error expected |
| E04-REQ-05 | Refresc aturat | Passen 6 s amb acció en curs | Cap `get_children` periòdic nou; l'indicador continua | No error expected |
| E04-REQ-06 | Tot fet | Tres portes `locked` | SnackBar «3 de 3 bloquejades» | No error expected |
| E04-REQ-06 | `authorized` enganyós | `authorized: true`, `state` `unlocked`, `closed: false` | No compta com a bloquejada | No error expected |
| E04-REQ-08 | A mitges | Cinc portes, una `unlocked` oberta sense `reasons` | Diàleg «4 de 5 bloquejades» i la porta amb «No s'ha pogut bloquejar: la porta és oberta»; botó tanca el diàleg | No error expected |
| E04-REQ-08 | Cap feta | Cap porta `locked` | Diàleg «0 de 5 bloquejades» amb les cinc | No error expected |
| E04-REQ-09 | Sense motiu, altres casos | Fallada sense `reasons` amb `closed: true`, o amb `unlock` | Estat i obertura que torna el servidor | No error expected |
| E04-REQ-09 | Text porta oberta | ca, es, en | «No s'ha pogut bloquejar: la porta és oberta», «No se ha podido bloquear: la puerta está abierta», «Could not lock: the door is open» | No error expected |
| E04-REQ-09 | Motius | Els cinc coneguts, en ca, es i en; `Door jammed`; diversos `reasons` | Traduïts, o literal si és desconegut; tots a la seva línia | No error expected |
| E04-REQ-10 | Sense portes | `requestsDoors: []` | Missatge temporal que l'àrea no té portes | No error expected |
| E04-REQ-11 | Error | 500, sense resposta, més de 15 s | Missatge d'error, últim estat conegut, botons actius | Missatge llegible |
| E04-REQ-12 | Estat nou | Resposta correcta | Nou `get_children` de l'àrea de la pantalla | No error expected |
| E04-REQ-13 | Log | `area` amb 200 i una amb error | Una línia de log per petició: tipus, àrea, ms, codi | Línia amb «error» |
| INV-5 | URL/credencial | Cerca de URL, `http.` i `11343` a `lib/` | Només a `lib/core/` | No error expected |

</frozen-after-approval>

## Code Map

- `acs_app/lib/core/api_client.dart` -- `sendReader` és el model: afegir `sendArea(areaId, action, {now})` i una classe de resposta (`areaId`, `action`, llista de portes amb `doorId`, `state`, `closed`, `reasons`); `RequestTimer('area', '$areaId $action')`; mateix `_timeout`, 200 o excepció. Resposta del servidor: `{action, areaId, requestsDoors:[{authorized, action, doorId, closed, state, reasons}]}`.
- `acs_app/lib/features/areas/area_actions.dart` (nou) -- botons cadenat (`Icons.lock`/`Icons.lock_open`, tooltips `tooltipLock`/`tooltipUnlock` o claus noves d'àrea), indicador, i helpers de resum/diàleg; anàleg a `door_actions.dart`.
- `acs_app/lib/features/areas/screen_partition.dart` -- afegir estat d'acció en curs (`_busyAreaId`) i fer-lo servir a `_refresh`; botons a `_buildRow` (`trailing`) i a `_buildAppBar`; en acabar, `_load()` i SnackBar/diàleg com a `ScreenSpace._act`.
- `acs_app/lib/features/doors/screen_space.dart` -- `_act`/`_busyDoorId` com a patró; afegir botons d'àrea a la barra i desactivar-hi els de porta mentre l'acció d'àrea és en curs.
- `acs_app/lib/features/doors/door_actions.dart` -- `translateReason`, `busy`; `door_state_badge.dart` -- `doorStateText`/`doorClosedText`.
- `acs_app/lib/core/request_timer.dart`, `date_utils.dart` -- reutilitzar tal qual.
- `acs_app/lib/l10n/app_{ca,es,en}.arb` + `app_localizations*.dart` (generats i versionats: `flutter gen-l10n`).
- `acs_app/test/screens_test.dart` -- `FakeServer` només tracta `/reader`: afegir `/area` (registre de peticions, cos, retard, estat, caiguda) com ho fa amb `reader`; grup «Història 4.1».

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/core/api_client.dart` -- `sendArea` + resposta d'àrea; registre amb `RequestTimer` -- E04-REQ-04/13, INV-5/8
- [x] `acs_app/lib/l10n/app_{ca,es,en}.arb` + regenerar -- textos nous (tooltips d'àrea, resum bloquejades/desbloquejades «X de N», títol i botó del diàleg, text de porta oberta, àrea sense portes, error) -- INV-3
- [x] `acs_app/lib/features/areas/area_actions.dart` -- botons, indicador, càlcul d'X/N per `state` i línies de fallada -- E04-REQ-01/03/06/08/09
- [x] `acs_app/lib/features/areas/screen_partition.dart` i `acs_app/lib/features/doors/screen_space.dart` -- botons a files i barres, acció en curs compartida amb les de porta, refresc aturat, resultat i recàrrega -- E04-REQ-02/05/07/10/11/12
- [x] `acs_app/test/screens_test.dart` -- grup «Història 4.1» amb un test per fila de la matriu (incloent unitari de `datetime` i del log); `flutter analyze` i `flutter test` complet verds -- Verification

**Acceptance Criteria:**
- E04-REQ-05: Mentre una acció d'àrea espera resposta, l'app shall mostrar l'indicador, desactivar tots els botons d'acció de la pantalla i no llançar cap `get_children` (periòdic ni en tornar enrere).
- E04-REQ-06/07/08: Quan el servidor respon, l'app shall mostrar «X de N» amb X comptat pel `state`; SnackBar si X = N, diàleg amb les portes fallades si no.
- E04-REQ-11/INV-7: Si la petició falla, l'app shall mostrar un missatge d'error, mantenir l'últim estat i reactivar els botons.
- Els tests existents de 1.2, 1.3, 2.1, 3.1 i 1.4 continuen en verd.

## Implementation Notes

Implementat pel subagent: `sendArea`/`AreaResult` a `core/api_client.dart`, `area_actions.dart` (`AreaActions`, `summarizeArea`, `showAreaOutcome`), botons i acció en curs a `ScreenPartition` i `ScreenSpace`, textos als tres `.arb`, grup «Història 4.1». Decisions: tooltips d'àrea distints dels de porta; botó del diàleg «D'acord»/«Aceptar»/«OK». Desviacions: `_loadGeneration` afegit a `ScreenPartition` (evita que un refresc endarrerit tapi l'estat posterior a l'acció); finders del test 3.1 acotats per tooltip perquè la barra ja té més `IconButton`, sense canviar cap expectativa. `ROOT` el resol `DirectoryAreas.findAreaById`. `flutter analyze` net i `flutter test` amb 85 tests en verd. Pendent: comprovació manual amb servidor real.

## Plan Change Log

## Review Triage Log

Pas de revisió 1 (quick): 0 high, 1 medium, 2 low, 2 false, 1 bookkeeping.

| Verdict | Ruta | Troballa i evidència |
|---|---|---|
| medium | patch | Faltaven tests de `ScreenPartition` (refresc aturat, tornar enrere, E04-REQ-10/11/12): afegits, 85 tests en verd. |
| low | rebutjada | `_loadGeneration` a `ScreenPartition` no demanat: defensable i ara anotat a Implementation Notes. |
| low | rebutjada | Lògica duplicada `_act`/`_actArea`: unificar-la afegiria complexitat sense dany actual. |
| false | — | Finders de 3.1 editats: equivalents i necessaris; cap expectativa canviada. |
| false | — | Plan sense tasques marcades/notes: era comptabilitat, corregida. |

## Design Notes

Una sola variable d'acció en curs per pantalla: les accions de porta (`_busyDoorId`) i d'àrea comparteixen el bloqueig, de manera que el mateix `busy` desactiva tots els botons i el `_refresh` s'atura. Resum: `done = portes amb state == (lock ? 'locked' : 'unlocked')`; fallada sense `reasons`: si `action == lock` i la porta és oberta (`closed == false`) → text traduït de porta oberta; si no, estat + obertura de la resposta. Mantenir `_loadGeneration` de `ScreenSpace` perquè un refresc endarrerit no tapi l'estat posterior. Risc alt: el resultat s'ha de provar amb el servidor real i una porta oberta (un mock no mostra que `authorized` és `true` quan no es bloqueja).

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: sense errors
- `cd acs_app && flutter analyze` -- expected: sense avisos
- `cd acs_app && flutter test` -- expected: tots els tests passen
- `grep -rnE "11343|https?://|package:http" acs_app/lib` -- expected: només a `lib/core/` (i `main.dart` si ja hi era)

**Manual checks (if no CLI):**
- Servidor engegat, `D3` oberta des del simulador, l'Ana bloqueja `ground_floor`: diàleg «N−1 de N bloquejades» i `D3` amb «No s'ha pogut bloquejar: la porta és oberta»; en tancar-lo, les altres portes surten bloquejades.
