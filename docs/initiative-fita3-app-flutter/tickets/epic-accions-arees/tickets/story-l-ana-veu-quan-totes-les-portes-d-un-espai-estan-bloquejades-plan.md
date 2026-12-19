---
title: "L'Ana veu quan totes les portes d'un espai estan bloquejades o desbloquejades"
type: feature
ticket: story-l-ana-veu-quan-totes-les-portes-d-un-espai-estan-bloquejades
created: '2026-12-19'
status: built
baseline_revision: '93751b76c700606b9866eabfbb2ca7e717cc3000'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E04-REQ-14, E04-REQ-15, E04-REQ-16, E04-REQ-17, E04-REQ-18, OKR-1, INV-3, INV-4, INV-9

**Problem:** A la pantalla de portes l'Ana ha de llegir porta per porta per saber si l'espai és bloquejat; no hi ha cap resum.

**Approach:** Un indicador a sobre de la llista de portes de `ScreenSpace`, calculat amb les portes que l'app ja rep: «X de N bloquejades», o «Totes les portes bloquejades»/«desbloquejades» amb la icona i el color de l'estat.

## Boundaries & Constraints

**Always:** `INV-3` textos nous als tres `.arb` (regenerar amb `flutter gen-l10n`). `INV-4` icona i color de `locked`/`unlocked` surten del mateix lloc que l'estat de la porta (`door_state_badge.dart`), sense duplicar-los. Només espais; sempre un resum si hi ha portes; «totes desbloquejades» només si totes són `unlocked` (una barreja amb `unlocked_shortly` o `propped` es veu «X de N bloquejades»). `StatefulWidget` + `setState` + `FutureBuilder`, `logger`, comentaris en català (decisions §4, §8).

**Never:** Tocar `src/` ni el JSON de `get_children` (INV-9). Canviar la llista de portes, l'estat, el refresc ni les accions de 1.3, 3.1, 4.1. Indicador a les particions (`ScreenPartition`), dreceres, accions. No tocar els plans de `docs/` modificats d'una altra sessió.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E04-REQ-14 | Resum | Tres portes, una `locked` | «1 de 3 bloquejades» | No error expected |
| E04-REQ-14 | Barreja | Dues `locked` i una `unlocked_shortly` | «2 de 3 bloquejades» | No error expected |
| E04-REQ-15 | Totes bloquejades | Tres `locked` | «Totes les portes bloquejades» amb cadenat tancat vermell | No error expected |
| E04-REQ-16 | Totes desbloquejades | Tres `unlocked` | «Totes les portes desbloquejades» amb cadenat obert verd | No error expected |
| E04-REQ-16 | No compta | Dues `unlocked` i una `propped` | «0 de 3 bloquejades» | No error expected |
| E04-REQ-17 | Sense portes | `exterior`, sense portes | Missatge d'espai sense portes i cap indicador | No error expected |
| E04-REQ-18 | Viu | Refresc que passa una porta d'`unlocked` a `locked` | L'indicador canvia sense reiniciar | No error expected |
| E04-REQ-18 | Idioma | ca, es, en | Text traduït | No error expected |
| E04-REQ-18 | Particions | Pantalla de `ground_floor` | Cap indicador | No error expected |
| INV-9 | Servidor | `git diff` de `src/` | Cap canvi | No error expected |

</frozen-after-approval>

## Code Map

- `acs_app/lib/features/doors/screen_space.dart` -- `build`: dins el `Column`, entre `ErrorBanner` i la llista, afegir l'indicador quan `root.children` no és buit; `root.children` són `Door` (`state`).
- `acs_app/lib/widgets/door_state_badge.dart` -- `DoorStateBadge` (icona+color+text) i `doorStateText`; `_Badge` és privat: exposar-ne la icona/color de `locked` i `unlocked` sense duplicar-los (p. ex. funció pública `doorStateIcon`/`doorStateColor` usada pel badge i per l'indicador, o un widget públic).
- `acs_app/lib/l10n/app_{ca,es,en}.arb` + `app_localizations*.dart` (generats): claus noves del resum (amb placeholders) i de «Totes les portes bloquejades/desbloquejades».
- `acs_app/test/screens_test.dart` -- `FakeServer`, `pumpApp`, `withServer`, grups per història; afegir el grup «Història 4.2» (patró de 1.3/3.1 per refresc amb temps simulat).

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/widgets/door_state_badge.dart` -- fer reutilitzable la icona i el color d'estat sense duplicar-los -- INV-4
- [x] `acs_app/lib/l10n/app_{ca,es,en}.arb` + regenerar -- textos nous -- INV-3
- [x] `acs_app/lib/features/doors/screen_space.dart` -- indicador a sobre de la llista, càlcul X/N i totes locked/unlocked; res si no hi ha portes -- E04-REQ-14..17
- [x] `acs_app/test/screens_test.dart` -- grup «Història 4.2» amb un test per fila de la matriu; `flutter analyze` i `flutter test` complet verds -- Verification

**Acceptance Criteria:**
- E04-REQ-14: Mentre la pantalla de portes mostra un espai amb portes, l'app shall mostrar «X de N bloquejades» amb X les portes `locked`.
- E04-REQ-15/16: Si totes són `locked` (o totes `unlocked`), l'app shall mostrar «Totes les portes bloquejades» (o «desbloquejades») en lloc del resum, amb la icona i el color de l'estat.
- E04-REQ-18: Quan el refresc porta estats nous, l'indicador s'actualitza; `ScreenPartition` no en mostra cap.
- Els tests existents (1.2, 1.3, 2.1, 3.1, 1.4, 4.1) continuen en verd.

## Implementation Notes

Implementat pel subagent: `doorStateIcon`/`doorStateColor` públiques a `door_state_badge.dart` (el badge les fa servir), `_buildLockSummary` a `ScreenSpace`, claus `spaceLockSummary`/`spaceAllLocked`/`spaceAllUnlocked` als tres `.arb`, grup «Història 4.2». `flutter analyze` net i `flutter test` amb 95 tests en verd; cap canvi a `src/`. Pendent: comprovació manual amb servidor i simulador.

## Plan Change Log

## Review Triage Log

Pas de revisió 1 (quick): 0 troballes de codi; 1 bookkeeping (tasques sense marcar), corregit.

## Design Notes

El càlcul és una funció pura sobre `List<Door>` (fàcil de provar). L'indicador no és tocable i no té botons. No cal refresc propi: es recalcula a cada `build` amb `_lastTree`.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: sense errors
- `cd acs_app && flutter analyze` -- expected: sense avisos
- `cd acs_app && flutter test` -- expected: tots els tests passen
- `git diff --stat -- src` -- expected: cap canvi nostre a `src/`

**Manual checks (if no CLI):**
- Servidor i simulador engegats: `room1` mostra «Totes les portes desbloquejades»; en bloquejar-la des del simulador, en menys de 5 s mostra «Totes les portes bloquejades».
