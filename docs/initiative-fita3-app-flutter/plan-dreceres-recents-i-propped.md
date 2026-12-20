---
title: 'Dreceres: àrees i portes recents, i portes obertes massa estona'
type: feature
ticket: ''
created: '2026-12-20'
status: done
baseline_revision: '785216f28d9f7b6ac582ca3516991420967ea9e2'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: ['docs/decisions.md']
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** L'app no té dreceres: per tornar a una àrea o porta ja vista cal navegar des de l'arrel, i les portes propped només es veuen entrant a cada espai. Punt 5 dels suggeriments de `docs/explicacio_fita3.pdf`.

**Approach:** Botó d'icona a la barra de `ScreenPartition` i `ScreenSpace` que obre una pantalla amb dues pestanyes. «Recents» (memòria, màx. 10) i «Obertes massa estona» (portes `propped` de la petició `refresh` existent, refresc cada 5 s). Sense tocar `src/`.

**Success signal:** `flutter test` passa i, amb una porta propped al simulador, surt a la pestanya i en tocar-la s'obre el seu espai.

## Boundaries & Constraints

**Always:**
- No es toca `src/` (ni el servidor Java).
- HTTP i URL només a `core/api_client.dart`; paquet `logger`, mai `print`; `setState` + `FutureBuilder`, sense gestors d'estat; comentaris en català i només si aporten.
- Textos als 3 `.arb` (ca, es, en) i `flutter gen-l10n`; icones i colors de l'estat via `door_state_badge.dart` (decisions §6: `propped` = `warning_amber` ambre).
- Refresc amb `refreshPeriod`, només si la pantalla és visible i sense peticions solapades (com a `ScreenSpace`).
- Recents només en memòria, mai desats.

**Never:**
- No es fa l'indicador «totes bloquejades» a particions (es descarta per no sobrecarregar el servidor amb peticions).
- No es creen camps ni peticions noves al servidor.
- No es canvia la lògica d'accions ni de navegació existent.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| SC-01 | Recents buit | Cap àrea visitada ni porta actuada | Missatge de llista buida a «Recents» | — |
| SC-02 | Àrea visitada | Es carrega una `ScreenPartition`/`ScreenSpace` (no `ROOT`) | Surt a dalt de «Recents» amb la icona de partició o espai | — |
| SC-03 | Acció sobre porta | L'usuari prem una acció d'una porta | La porta surt a dalt de «Recents» | — |
| SC-04 | Repetició i límit | Un element ja hi és / hi ha 10 elements | Passa a dalt sense duplicar; mai més de 10 (cau el més antic) | — |
| SC-05 | Tocar un recent | Àrea o porta | Àrea: obre la seva pantalla; porta: obre l'espai de la porta (`toSpace`, o `fromSpace` si no n'hi ha) | — |
| SC-06 | Propped | `refresh` conté portes amb `state == 'propped'` | Llistades amb `DoorStateBadge` i ruta; tocar-ne una obre el seu espai | — |
| SC-07 | Cap propped | Cap porta propped | Missatge «Cap porta oberta massa estona» | — |
| SC-08 | Error de xarxa | `refresh` falla | Sense dades: `ErrorMessage`; amb dades: es mantenen i surt `ErrorBanner` | Es reintenta al refresc següent |

</frozen-after-approval>

## Code Map

- `acs_app/lib/core/api_client.dart` -- afegir `getAllDoors()`: `GET $baseUrl/refresh`, resposta `{"doors":[{id,state,closed,fromSpace?,toSpace?}]}`; segueix el patró de `getTree` (timeout, `RequestTimer('refresh', ...)`, log). No fer servir el timestamp.
- `acs_app/lib/model/tree.dart` -- `Door` ja té `id/state/closed/fromSpace/toSpace`; reutilitzar (cal un `Door.fromJson` o equivalent per no duplicar el parsing de `Tree`).
- `acs_app/lib/features/shortcuts/recent_items.dart` (nou) -- llista global en memòria, màx. 10, més recent primer, sense duplicats; element = àrea (`id`, partició o espai) o porta (`id`, espai destí).
- `acs_app/lib/features/shortcuts/screen_shortcuts.dart` (nou) -- `DefaultTabController` amb 2 pestanyes; pestanya propped amb Timer/`FutureBuilder` com `screen_space.dart`.
- `acs_app/lib/features/areas/screen_partition.dart`, `acs_app/lib/features/doors/screen_space.dart` -- botó d'icona a `_buildAppBar` (abans del `LanguageSelector`); registrar l'àrea en carregar-se (no `ROOT`); a `ScreenSpace._act` registrar la porta.
- `acs_app/lib/widgets/door_state_badge.dart` -- reutilitzar `DoorStateBadge`, `doorStateIcon/Color`.
- `acs_app/lib/l10n/app_{ca,es,en}.arb` -- textos nous; regenerar amb `flutter gen-l10n`.
- `acs_app/test/screens_test.dart` -- `FakeServer`: gestionar `/refresh`; nou `acs_app/test/shortcuts_test.dart` amb els tests.
- `docs/decisions.md` -- nova decisió (secció nova, p. ex. §10) i actualitzar «Fora d'abast» de §1.

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/core/api_client.dart`, `acs_app/lib/model/tree.dart` -- `getAllDoors()` i parsing reutilitzable de `Door`
- [x] `acs_app/lib/features/shortcuts/recent_items.dart` -- llista en memòria (SC-01, SC-04)
- [x] `acs_app/lib/features/shortcuts/screen_shortcuts.dart` -- pantalla amb pestanyes, navegació i refresc (SC-05..SC-08)
- [x] `acs_app/lib/features/areas/screen_partition.dart`, `acs_app/lib/features/doors/screen_space.dart` -- botó a la barra i registre a recents (SC-02, SC-03)
- [x] `acs_app/lib/l10n/app_*.arb` -- textos ca/es/en i regenerar
- [x] `acs_app/test/screens_test.dart`, `acs_app/test/shortcuts_test.dart` -- tests de la matriu
- [x] `docs/decisions.md` -- decisió: sense tocar el servidor; indicador «totes bloquejades» a particions descartat per no sobrecarregar-lo amb peticions

**Acceptance Criteria:**
- AC-1: WHEN es prem el botó de dreceres a qualsevol de les dues pantalles, the app shall obrir una pantalla amb les pestanyes «Recents» i «Obertes massa estona».
- AC-2: WHILE la pantalla de dreceres és visible, the app shall demanar `refresh` cada `refreshPeriod` sense solapar peticions.
- AC-3: WHEN canvia l'idioma, the app shall mostrar tots els textos nous en ca, es i en.
- AC-4: The app shall no fer cap petició nova al servidor més enllà d'un `refresh` per cicle de refresc.

## Implementation Notes

Implementat amb subagent. Decisió de l'usuari: una àrea o porta compta com a recent encara que l'acció falli.

## Plan Change Log

## Review Triage Log

- low, patch: botó de `ScreenSpace` i icones de recents sense test -- afegit test AC-1/SC-02.
- low, patch: §10 no deia que un recent compta encara que falli -- afegit a decisions.md.
- false: icones fixes a `_buildRecentRow` -- són les mateixes que a les pantalles existents.
- false: Recents només es llegeix en construir -- el Timer de 5 s i `_open` el refresquen.
- false: ordre d'imports al test -- `flutter analyze` no avisa.
- low, rebutjat: tasques sense marcar -- fet com a bookkeeping.

## Design Notes

- Una porta no té pantalla pròpia: tocar-la porta a l'espai on és. Les portes d'`access_doors` d'un espai tenen `toSpace` = aquest espai, així que s'usa `toSpace` i, si és null, `fromSpace`.
- `ROOT` no es registra com a recent (Home ja hi porta); `recent_items.dart` pot ser un singleton simple, com els del servidor.
- La pantalla de dreceres navega amb `Navigator.push` cap a `ScreenPartition`/`ScreenSpace`; no calen imports circulars si la pantalla de dreceres importa les altres i aquestes només importen `screen_shortcuts.dart`... si hi ha cicle d'imports de Dart, és permès.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n && flutter analyze` -- expected: sense avisos
- `cd acs_app && flutter test` -- expected: tots els tests passen
- `git diff --stat -- src` -- expected: buit
