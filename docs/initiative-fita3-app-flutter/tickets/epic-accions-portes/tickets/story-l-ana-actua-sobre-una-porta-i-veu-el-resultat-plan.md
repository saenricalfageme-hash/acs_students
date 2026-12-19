---
title: "L'Ana actua sobre una porta i veu el resultat"
type: feature
ticket: '1'
created: '2026-12-19'
status: in-review
baseline_revision: '8d6dd58b21006a13039589ea5686a69825031cbf'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, docs/sessio_8_practiques_acs_delay.pdf, docs/prd.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E03-REQ-01, E03-REQ-02, E03-REQ-03, E03-REQ-04, E03-REQ-05, E03-REQ-06, E03-REQ-07, E03-REQ-08, INV-1, INV-2, INV-3, INV-5, INV-6, INV-7, INV-8, OKR-1, OKR-3. (E03-REQ-09 i E03-REQ-10 són de la persona: vegeu Never.)

**Problem:** la pantalla d'espai només mostra l'estat de les portes; l'Ana no hi pot actuar, i amb un servidor lent no sabria si la seva acció s'ha enviat.

**Approach:** botons d'icona a la fila de cada porta segons l'estat; la petició `reader` es fa a `core/`; l'acció en curs es guarda a la pantalla, fora del `FutureBuilder`, amb indicador i botons desactivats; el resultat o el motiu surt en un `SnackBar`, i després es torna a demanar `get_children`.

## Boundaries & Constraints

**Always:** INV-1 (el resultat surt només de la resposta); INV-2 (els botons segueixen les transicions del servidor: només presentació); INV-3 (tots els textos nous als tres `.arb`: tooltips i els cinc motius coneguts); INV-5 (URL, `http.` i la credencial `11343` només a `lib/core/`); INV-6 (indicador a la fila i tots els botons desactivats mentre hi ha una acció); INV-7 (error llegible, últim estat mantingut); INV-8 (`datetime` `yyyy-MM-ddTHH:mm`, 24 h). `StatefulWidget` + `setState` + `FutureBuilder`, paquet `logger` (mai `print`), comentaris en català només quan aporten informació, res de Javadoc. Icones: `lock` bloquejar, `lock_open` desbloquejar, `meeting_room_outlined` obrir, `door_front_door_outlined` tancar. Botons només amb icona, tooltip traduït, sota els badges de la fila. Una sola acció alhora per pantalla.

**Never:** tocar el servidor Java (ni afegir `Thread.sleep`); escriure `docs/mesures.md` ni fer mesures (E03-REQ-09: ho fa una persona); canviar navegació, Home, badges, refresc en tornar enrere ni refresc periòdic quan no hi ha cap acció en curs; accions sobre àrees, indicador "totes bloquejades" i `unlock_shortly` (epic-accions-arees); gestors d'estat; decidir a l'app si una acció es permet.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E03-REQ-01 | Botons per estat | `locked` / `unlocked` tancada / `unlocked` oberta / `unlocked_shortly` tancada / `unlocked_shortly` oberta / `propped` | Només: desbloquejar / obrir+bloquejar / tancar / obrir / tancar / tancar | Estat desconegut: cap botó |
| E03-REQ-01 | Icones i tooltips | Els quatre botons en ca, es, en | Icones indicades, tooltip traduït, cap text visible | — |
| E03-REQ-02 | Petició | Prémer "Obrir" a `D3` | `reader?credential=11343&action=open&datetime=…&doorId=D3` | — |
| E03-REQ-02 / INV-8 | Hora | 15:05 | `datetime` acaba en `T15:05` | — |
| E03-REQ-03 / INV-6 | Espera | Resposta endarrerida 5 s | Indicador a la fila, tots els botons desactivats | — |
| E03-REQ-03 | Refresc durant l'acció | Passen 6 s amb l'acció en curs | Cap `get_children` nou; indicador visible | — |
| E03-REQ-04 | Autoritzada | `authorized:true`, `state:unlocked`, `closed:false` | Missatge "D3: Desbloquejada, Oberta" i nou `get_children` | — |
| E03-REQ-05 | Rebutjada | `authorized:false` + motius | Missatge amb cada motiu; la fila no canvia | — |
| E03-REQ-06 | Motius | Els cinc coneguts / `Door jammed` | Traduïts (grup, usuari i acció tal com arriben) / literal | — |
| E03-REQ-07 / INV-7 | Xarxa | 500, caiguda o >15 s | Missatge d'error, estat anterior, botons actius | Missatge llegible |
| E03-REQ-08 | Log | `get_children` i `reader`, amb 200 i amb error | Una línia per petició: tipus, àrea o porta, ms, codi | També si falla |

</frozen-after-approval>

## Code Map

- `acs_app/lib/core/api_client.dart` -- `baseUrl`, `credential` (ja existeix), `_timeout` 15 s, `getTree`. Afegir-hi `sendReader(door, action)` que torna un resultat tipat (`authorized`, `state`, `closed`, `reasons`); les pantalles no veuen URLs.
- `acs_app/lib/core/request_timer.dart` -- NOU: `Stopwatch` + una línia de `logger` per petició (tipus, àrea o porta, ms, codi o error). `getTree` i `sendReader` el fan servir.
- `acs_app/lib/core/date_utils.dart` -- NOU: format `yyyy-MM-ddTHH:mm` (24 h) d'un `DateTime` rebut per paràmetre (provable); sense paquet nou si n'hi ha prou amb `padLeft`.
- `acs_app/lib/features/doors/door_actions.dart` -- NOU: botons d'icona d'una porta (quins mostrar segons estat i obertura, tooltip, desactivats si `busy`) i traducció dels motius.
- `acs_app/lib/features/doors/screen_space.dart` -- `_ScreenSpaceState`: guardar l'acció en curs fora del `FutureBuilder`; `_refresh`/`_refreshIfVisible` i el refresc en tornar enrere salten si n'hi ha una; a `_buildRow` afegir botons o indicador; `SnackBar` del resultat; en acabar, `_load()` de l'espai. No tocar la resta.
- `acs_app/lib/model/tree.dart` -- `Door` (`id`, `state`, `closed`): només es llegeix.
- `acs_app/lib/widgets/door_state_badge.dart` -- reutilitzar la traducció d'estat i obertura ("Desbloquejada, Oberta") sense duplicar-la.
- `acs_app/lib/l10n/app_{ca,es,en}.arb` -- textos nous (tooltips, missatge de resultat, cinc motius, error d'acció) i regenerar `app_localizations*.dart`.
- `acs_app/test/screens_test.dart` -- `FakeServer` registra `req.url.query` i busca `bodies[query]!`: cal ampliar-lo per a `reader` (resposta per porta/acció, retard, error). Nou grup "Història 3.1". `acs_app/test/` -- tests unitaris de `date_utils` i de `request_timer` (log capturat).
- `src/baseNoStates/requests/RequestReader.java:84` -- format de la resposta (`authorized`, `action`, `doorId`, `closed`, `state`, `reasons`) i motius (línies 120-150). Només lectura.

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/core/date_utils.dart` -- format de 24 h amb paràmetre -- INV-8
- [x] `acs_app/lib/core/request_timer.dart` + `api_client.dart` -- cronometratge i log de `get_children` i `reader`, també en error; `sendReader` -- E03-REQ-02, E03-REQ-08
- [x] `acs_app/lib/l10n/*.arb` -- textos nous als tres idiomes i regenerar -- INV-3
- [x] `acs_app/lib/features/doors/door_actions.dart` -- botons per estat i motius traduïts -- E03-REQ-01, E03-REQ-06
- [x] `acs_app/lib/features/doors/screen_space.dart` -- acció en curs, indicador, refrescos aturats, `SnackBar`, `get_children` en acabar, error de xarxa -- E03-REQ-03/04/05/07
- [x] `acs_app/test/` -- tests de totes les files de la matriu, amb `MockClient` i temps simulat

**Acceptance Criteria:**
- E03-REQ-04: WHEN una acció acaba, l'app shall mostrar la llista amb l'estat posterior, també si un refresc periòdic estava en curs.
- E03-REQ-07: IF una acció falla per xarxa, THEN l'app shall mantenir l'últim estat conegut i tornar a activar els botons.
- INV-5: la cerca d'URL, `http.` i `11343` a `lib/` només troba `lib/core/`.
- Tots els tests existents (1.1–2.1) continuen passant.

## Implementation Notes

Tasks fetes pel subagent; E03-REQ-09 i E03-REQ-10 queden per a una persona (experiment del retard, `docs/mesures.md`).

## Plan Change Log

## Review Triage Log

Passada 1 (quick): 1 medium, 1 low corregits, 4 rebutjats o descartats.

- medium, patch -- test E03-REQ-04 `skip: true`: l'AC del refresc endarrerit no estava provat. Evidència: en treure el `skip` passava igualment amb la guàrdia `_loadGeneration` desactivada (el `FakeServer` llegia el cos després del retard i un refresc periòdic tapava l'efecte). Corregit: el `FakeServer` fixa la resposta en rebre la petició, el test comprova l'estat en reconstruir la pantalla i falla sense la guàrdia (mutant comprovat).
- low, patch -- test E03-REQ-03 / INV-6: el bucle de botons desactivats podia ser buit. Corregit: compta 2 botons desactivats.
- low, descartat -- `_loadGeneration` / `_loading` ("forat d'estat"): `maybe-false` resolt; la càrrega nova canvia la generació i la seva pròpia `whenComplete` restableix `_loading`, també si falla.
- low, descartat -- E03-REQ-08 "una línia": les línies `_logger.d/e` existents són de depuració i error d'abans; la línia de `RequestTimer` és una per petició. Sense defecte.
- low, descartat -- falta de tests unitaris de `RequestTimer` i del log d'error: els tests de log de 200 i 500 hi són; arreglar-ho afegeix estructura sense risc real.
- low, descartat -- `SnackBar` en l'idioma d'abans si es canvia mentre l'acció és en curs: acceptat; el text es resol en prémer.
- false -- tests de la 1.3 (`badgeIcon`): no debiliten res; el filtre per mida 20 només aïlla els badges, i les asserts de color i recompte no han canviat.
- false -- "canvi al test de la 2.1": el diff no toca cap test de la 2.1; l'informe de l'implementador era inexacte. L'assert del "cap text 'Open'" és dins un test nou de la 3.1.

## Design Notes

Acció en curs: un camp de l'estat de la pantalla (p. ex. `String? _busyDoorId`), no part del `Future` de `get_children`, perquè el `FutureBuilder` es reconstrueix a cada refresc i perdria l'indicador. Quan l'acció acaba: neteja el camp, mostra el `SnackBar` i fa `_load()`. Si hi havia un refresc en curs, la seva resposta pot ser anterior a l'acció: el `_load()` posterior ha de guanyar (el `_lastTree` final ha de ser el de després de l'acció).

Missatge d'èxit: l'estat i l'obertura que torna la resposta, amb el mateix text dels badges: `D3: Desbloquejada, Oberta`.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n && flutter analyze` -- expected: sense avisos
- `cd acs_app && flutter test` -- expected: tots els tests passen
- `grep -rnE "localhost|http\.|11343" acs_app/lib --include=*.dart` -- expected: només `lib/core/`
- `grep -rn "Thread.sleep" src/` -- expected: cap coincidència

**Manual checks (persona, hitl):**
- Posar `Thread.sleep(5000)` després de `out.flush()` al `WebServer`, obrir `D3`: indicador i botons desactivats 5 s, després "D3: Desbloquejada, Oberta"; fer 5 mesures per tipus, escriure `docs/mesures.md` i treure el `sleep`.
