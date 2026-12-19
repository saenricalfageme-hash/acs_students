---
title: "L'Ana navega des de l'arrel fins a les portes d'un espai"
type: feature
ticket: '2'
created: '2026-12-19'
status: built
baseline_revision: '19b2c2ec7c8dc15ceff1869f8f65df254cfc81a6'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, docs/tutorial_acs_md.md, CLAUDE.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E01-REQ-04, E01-REQ-05, E01-REQ-06, E01-REQ-07, E01-REQ-08, E01-REQ-13, INV-3, INV-5, INV-6, INV-7, OKR-1

**Problem:** No hi ha app client: el `get_children` de la història 1 ja respon, però ningú no el fa servir per navegar per l'edifici.

**Approach:** Crear `acs_app/` (Flutter, web) amb els fitxers de decisions §3 que calen ara, seguint les seccions 2 i 4 del tutorial: `Tree` es construeix amb el JSON del servidor, `ScreenPartition` i `ScreenSpace` amb `FutureBuilder`, Home i fletxa enrere, una icona per tipus, i un missatge llegible quan el servidor no respon.

## Boundaries & Constraints

**Always:** INV-3 (textos fixos en un sol lloc, a punt per als `.arb`), INV-5 (URL, `http` i la credencial només a `lib/core/`), INV-6 (indicador de càrrega mentre s'espera), INV-7 (error llegible, sense pantalla vermella). Noms del tutorial (`ScreenPartition`, `ScreenSpace`, `Tree`, `getTree`), Composite `Area` → `Partition`/`Space`, `setState` + `FutureBuilder`, `logger` en lloc de `print`, comentaris en català i només quan aporten informació.

**Decisions (2026-12-19, usuari):** els textos fixos van a `acs_app/lib/l10n/texts.dart` (constants; epic-idiomes el substituirà pels `.arb`). Home buida la pila de navegació i obre una `ScreenPartition('ROOT')` nova, també des de l'arrel, de manera que torna a demanar les dades i permet recuperar-se d'un error de xarxa. La implementació es delega a un subagent.

**Never:** tocar `src/` (si cal un altre JSON, s'atura i es diu); estat de la porta ni oberta/tancada a la UI (història 1.3); refresc en tornar enrere ni `Timer` (història 1.3); i18n amb `.arb` (epic-idiomes); crear fitxers buits de §3 que no es facin servir; Provider/Riverpod/Bloc.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E01-REQ-04 | Arrel | JSON `get_children?ROOT` | `Tree.root` és `Partition` `building` amb 5 fills: `basement`, `ground_floor`, `floor1` (`Partition`), `stairs`, `exterior` (`Space`) | No error expected |
| E01-REQ-06 | Espai amb portes | JSON `get_children?hall` | `Tree.root` és `Space` `hall` amb `Door` `D3` i `D4` | No error expected |
| E01-REQ-06 | Espai sense portes | `access_doors: []` | `Space` amb 0 portes; la pantalla mostra el missatge "sense portes" | No error expected |
| E01-REQ-13 | Servidor aturat o codi ≠ 200 | `getTree` llança excepció o temps d'espera | Pantalla amb AppBar (Home, enrere) i missatge llegible | Es registra amb `logger`; l'app no s'atura |
| INV-6 | Petició en curs | `FutureBuilder` sense dades | AppBar amb Home i `CircularProgressIndicator` | No error expected |

</frozen-after-approval>

## Code Map

- `src/baseNoStates/Partition.java:49`, `Space.java:47`, `Door.java:131` -- forma del JSON (només lectura): `{class, id, areas:[{class,id}]}` per a particions; `{class, id, access_doors:[{id,state,closed,fromSpace?,toSpace?}]}` per a espais.
- `docs/tutorial_acs_md.md` §2.4, §4 (línies 442–501, 684–827) -- codi de referència de `Tree(Map)`, `getTree`, `FutureBuilder` i navegació; §6 "Home button".
- `acs_app/` -- no existeix; es crea amb `flutter create --platforms web --project-name acs_app acs_app` (Flutter 3.50.1 / Dart 3.14 instal·lats).
- `docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-el-servidor-respon-get-children-plan.md` -- història 1.1: `ROOT` → `building`; com engegar el servidor per a la verificació manual.

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/` -- `flutter create` (web); afegir `http` i `logger` a `pubspec.yaml`; esborrar `test/widget_test.dart` generat (prova el comptador que ja no hi és) -- base del projecte.
- [x] `acs_app/lib/model/tree.dart` -- `Area`, `Partition`, `Space`, `Door` i `Tree(Map<String, dynamic>)` del tutorial §4; `Door` guarda `state` i `closed` (els farà servir la 1.3) -- Composite del client.
- [x] `acs_app/lib/core/api_client.dart` -- `baseUrl`, constant de la credencial 11343, `Future<Tree> getTree(String id)` amb temps d'espera, `logger` per a la resposta i els errors -- INV-5.
- [x] `acs_app/lib/l10n/texts.dart` -- constants dels textos: títol, "sense portes", "error de connexió", tooltip de Home -- INV-3.
- [x] `acs_app/lib/features/areas/screen_partition.dart` -- `ScreenPartition(id)` amb `FutureBuilder`: càrrega, error, llista amb icona per tipus, navegació a `ScreenPartition`/`ScreenSpace` -- E01-REQ-04/05/08.
- [x] `acs_app/lib/features/doors/screen_space.dart` -- `ScreenSpace(id)` igual, llista de portes amb icona de porta i només l'id; missatge si no n'hi ha -- E01-REQ-06/08.
- [x] `acs_app/lib/main.dart` -- `MaterialApp` (Material 3, llavor blava, sense banner de debug), `home: ScreenPartition(id: 'ROOT')`.
- [x] `acs_app/test/tree_test.dart` -- tests de les tres primeres files de la matriu amb JSON d'exemple copiat de les respostes reals. `acs_app/test/screens_test.dart` -- tests de widgets (`MockClient` + `http.runWithClient`) de les files E01-REQ-13 i INV-6, i de navegació, enrere, Home i espai sense portes.

**Acceptance Criteria:**
- E01-REQ-07: l'app shall mostrar el botó Home a la barra superior de la pantalla d'àrees i de la de portes, també en càrrega i en error.
- E01-REQ-07: WHEN l'Ana prem Home, l'app shall mostrar la pantalla de l'arrel amb la pila de navegació buida.
- E01-REQ-07: WHEN l'Ana prem Home a la pantalla de l'arrel, l'app shall tornar a demanar `get_children` amb `ROOT`.
- E01-REQ-07: WHEN l'Ana prem la fletxa enrere, l'app shall tornar a la pantalla anterior.
- E01-REQ-08: l'app shall mostrar particions, espais i portes amb tres icones diferents.
- INV-5: una cerca de `localhost:8080`, `http.` i `11343` a `acs_app/lib/` shall trobar coincidències només a `lib/core/`.

## Implementation Notes

- Flutter 3.50 genera el projecte amb el paquet `material_ui` (`package:material_ui/material_ui.dart`) en lloc de `package:flutter/material.dart`; es manté el que genera `flutter create`.
- Home fa `Navigator.pushAndRemoveUntil(ScreenPartition('ROOT'), (route) => false)`: buida la pila i torna a demanar `ROOT` també des de l'arrel. La funció `navigateHome` i el widget `ErrorMessage` són a `screen_partition.dart` i els reutilitza `screen_space.dart` (no s'ha creat cap fitxer de `widgets/`).
- `getTree` té un temps d'espera de 15 s (ben per sobre dels 5 s de l'experiment de retard de decisions §5); registra la resposta amb `logger.d` i qualsevol error amb `logger.e`, i el torna a llançar perquè el `FutureBuilder` mostri el missatge.
- `Tree` llança `FormatException` amb una classe desconeguda (en lloc de l'`assert(false)` del tutorial, que en release deixaria `root` sense inicialitzar).
- Verificat: `flutter analyze` sense problemes, `flutter test` (3 tests), cerca d'INV-5 només a `lib/core/`, `flutter build web` compila. JSON dels tests copiat de `curl` al servidor real. A més, un test de widgets temporal (esborrat després) amb `MockClient` va comprovar: càrrega amb Home, 3 icones de partició i 2 d'espai a l'arrel, `hall` → D3/D4 amb icona de porta, fletxa enrere, Home des de `hall` sense fletxa enrere, `exterior` → missatge sense portes, Home a l'arrel torna a demanar `ROOT`, error llegible sense excepció i recuperació amb Home.
- El test de widgets s'ha recuperat com a fitxer permanent `acs_app/test/screens_test.dart` (9 tests: inclou codi 500 i temps d'espera esgotat per a E01-REQ-13), perquè cada fila de la matriu quedi coberta per un test que es manté; `flutter test` passa els 12 tests (3 de `tree_test.dart` + 9) i no ha calgut tocar `lib/`.
- Després de la revisió, a petició de l'usuari (2026-12-19): `navigateHome` passa a `lib/widgets/navigate_home.dart` (fa `pushNamedAndRemoveUntil('/')`, la `home` de `main.dart`, sense importar cap pantalla) i `ErrorMessage` a `lib/widgets/error_message.dart`. `screen_space.dart` ja no importa `screen_partition.dart`. `flutter analyze` sense avisos i 12/12 tests.

## Plan Change Log

- Revisió quick, 1a passada: el títol `ROOT` en càrrega i error venia de la Design Note. Es corregeix la nota: a l'arrel, el títol és `appTitle`. Per ser una sola expressió s'aplica com a patch, sense revertir ni tornar a derivar el codi. KEEP: tota la resta de la implementació.

## Review Triage Log

Revisió quick (1a passada): high 0, medium 1, low 3, false 2, maybe-false 0; 1 rebutjada (low).

- medium / patch — `api_client.dart`: el temps d'espera de 5 s fa fallar sempre l'experiment de decisions §5 (`Thread.sleep(5000)`), que mostraria l'error en lloc de l'indicador. Es puja a 15 s.
- low / patch — `screens_test.dart`: la fila E01-REQ-13 només provava `ClientException`; s'afegeixen tests de codi 500 i de temps d'espera.
- low / patch — títol `ROOT` (identificador intern) a la barra de l'arrel mentre carrega i en error; ara mostra `appTitle`. Venia de la Design Note (vegeu Plan Change Log).
- low / patch — textos de la plantilla visibles: pestanya i nom PWA `acs_app`, descripció "A new Flutter project." a `web/index.html`, `web/manifest.json` i `pubspec.yaml`.
- low / defer — el tooltip de la fletxa enrere surt en anglès ("Back") perquè `MaterialApp` no té `localizationsDelegates`; és part d'epic-idiomes (fora d'abast per la intenció). S'apunta a `deferred-work.md`.
- low / rejected, després corregit a petició de l'usuari (vegeu Implementation Notes) — `navigateHome` i `ErrorMessage` són a `screen_partition.dart` i les dues pantalles s'importen mútuament. A Dart el cicle d'imports és vàlid, §3 no preveu cap fitxer de `widgets/` per a l'error, i la nota de la història limita els fitxers nous; moure-ho és reorganització sense defecte observable.
- false — fitxers binaris (`web/icons/*.png`, `favicon.png`) i `pubspec.lock` absents del diff: el diff de revisió els excloïa expressament; són al disc i cap `.gitignore` no els exclou, així que entraran al commit.
- false — `ScreenSpace` petaria si el servidor retornés una partició: només s'hi arriba amb ids que el mateix servidor ha marcat com a `space`, i `get_children` (història 1.1) sempre respon la classe real; no s'ha mostrat cap camí que hi arribi.

## Design Notes

- Les dues pantalles repeteixen `initState`/`build` amb `FutureBuilder`; es manté la repetició com diu el tutorial §4.5, perquè a les històries 1.3 i 3.1 les pantalles divergiran.
- Icones proposades: partició `Icons.layers`, espai `Icons.meeting_room`, porta `Icons.door_front_door`.
- Títol de la barra: l'id que retorna el servidor (`building` per a `ROOT`); en càrrega i error, `widget.id`, excepte a l'arrel, on és `appTitle` (no es mostra `ROOT`).

## Verification

**Commands:**
- `cd acs_app && flutter analyze` -- expected: cap problema.
- `cd acs_app && flutter test` -- expected: `tree_test.dart` passa.
- `grep -rnE "localhost:8080|http\.|11343" acs_app/lib` -- expected: només fitxers de `lib/core/`.
- `cd acs_app && flutter build web` -- expected: compila.

**Manual checks (if no CLI):**
- Amb el servidor engegat, `flutter run -d chrome`: arrel amb `basement`, `ground_floor`, `floor1`, `stairs`, `exterior`; `ground_floor` → `room1`, `room2`, `hall`; `hall` → `D3`, `D4`; `exterior` → missatge sense portes; Home des de `hall` torna a l'arrel.
- Amb el servidor aturat: missatge llegible, sense pantalla vermella, Home respon.
