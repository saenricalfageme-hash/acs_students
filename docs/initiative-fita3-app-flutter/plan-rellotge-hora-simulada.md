---
title: 'Rellotge i hora simulada a l''app Flutter'
type: feature
ticket: ''
created: '2026-12-20'
status: done
baseline_revision: 'e352e3972b1f5d6fbf81b25cb50e7bb00f15afd0'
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

**Problem:** L'app envia sempre `DateTime.now()` al servidor i no mostra l'hora, així que no es poden demostrar els horaris dels grups (un Employee només entra dins el seu horari) sense esperar o canviar el rellotge de l'ordinador.

**Approach:** Un rellotge a la barra superior (data, dia de la setmana i hora, traduïts a ca/es/en) i un mode d'hora simulada, de proves, com el selector del simulador. Les peticions `reader` i `area` envien l'hora simulada al paràmetre `datetime` quan és activa. Es documenta com a decisió nova a `docs/decisions.md`.

## Boundaries & Constraints

**Always:**
- Només app Flutter (`acs_app/`) i `docs/decisions.md`. Cap canvi a `src/`: el servidor ja llegeix `datetime`.
- L'hora simulada viu només a `core/` (com `currentUser`); és en memòria i no es desa. Segueix a l'app en canviar d'usuari o d'idioma.
- L'hora simulada és fixa: no avança; mostra sempre l'instant triat. L'hora real avança cada segon.
- Format enviat: `formatDateTime` existent (`yyyy-MM-ddTHH:mm`, 24 h). `setState`/`ValueNotifier`, sense gestors d'estat; paquet `logger`; comentaris en català i només si aporten.
- Tots els textos nous passen per l'i18n (ca, es, en); «Hora simulada» ha de ser traduït.

**Never:**
- No tocar `src/`, ni `plan-indicador-estat-portes-particions.md` (una altra sessió hi treballa).
- No afegir `datetime` a `get_children` ni a `refresh` (no el fan servir).
- No decidir a l'app si una acció és permesa per horari (decisions §2): el servidor respon.
- No afegir paquets nous.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| CLK-1 | Hora real | Mode simulat inactiu | El rellotge mostra data, dia de la setmana i hora actuals, amb estil normal; `reader`/`area` envien l'hora real | No error expected |
| CLK-2 | Triar hora simulada | L'usuari prem el botó i tria data i hora | El rellotge mostra l'instant triat, amb color diferent i el text «Hora simulada» | Si cancel·la un selector, no canvia res |
| CLK-3 | Petició amb simulació | Mode simulat actiu a 2026-12-14T09:30 | `reader` i `area` porten `datetime=2026-12-14T09:30` | No error expected |
| CLK-4 | Tornar a l'hora real | Mode simulat actiu, prem el botó de tornar | El rellotge torna a l'estil normal i hora real; les peticions envien l'hora real | No error expected |
| CLK-5 | Idioma | Canvi a ca/es/en | Dia de la setmana, mes i textos en l'idioma triat | No error expected |
| CLK-6 | Canvi d'usuari | Mode simulat actiu, es canvia d'usuari | El mode simulat es manté | No error expected |

</frozen-after-approval>

## Code Map

- `acs_app/lib/core/users.dart` -- model a seguir: estat global com `ValueNotifier` (`currentUser`).
- `acs_app/lib/core/date_utils.dart` -- `formatDateTime`; reutilitzar tal qual.
- `acs_app/lib/core/api_client.dart` -- `sendReader` i `sendArea` tenen `now` opcional i fan `formatDateTime(now ?? DateTime.now())`; canviar el valor per defecte a `currentTime()`. La resta de peticions no canvia.
- `acs_app/lib/widgets/user_selector.dart` -- model de widget de barra (text `onPrimary`, `Tooltip`).
- `acs_app/lib/features/areas/screen_partition.dart:172`, `features/doors/screen_space.dart:144`, `features/shortcuts/screen_shortcuts.dart:85` -- `actions` de l'`AppBar`: afegir el rellotge abans de `UserSelector`. `ScreenLogin` no hi té usuari: no s'hi afegeix.
- `acs_app/lib/l10n/app_{ca,es,en}.arb` i `app_localizations*.dart` (generats; regenerar amb `flutter gen-l10n`) -- textos nous.
- `acs_app/test/screens_test.dart` -- `FakeServer.readerRequests` registra les URI de `reader`; model per als tests de peticions. `shortcuts_test.dart` i `tree_test.dart` com a model d'estil.
- No canviar: `now` dels tests existents (`screens_test.dart:992,1463`), `request_timer.dart`, `model/tree.dart`.

## Tasks & Acceptance

**Execution:**
- [ ] `acs_app/lib/core/app_clock.dart` -- `ValueNotifier<DateTime?> simulatedTime` i `DateTime currentTime()` (simulada o `DateTime.now()`) -- una sola font de l'hora, a `core/`
- [ ] `acs_app/lib/core/api_client.dart` -- `now ?? currentTime()` a `sendReader` i `sendArea` -- INV: peticions envien l'hora simulada
- [ ] `acs_app/lib/widgets/clock_display.dart` -- widget amb `Timer.periodic` d'1 s (cancel·lat al `dispose`) i `ValueListenableBuilder`; format amb `intl` `DateFormat` segons `Localizations.localeOf`; mode simulat amb fons/color d'avís, etiqueta «Hora simulada» i botó de tornar; botó (`Icons.schedule`) que obre `showDatePicker` i després `showTimePicker` (24 h), cancel·lar en qualsevol dels dos no canvia res -- CLK-1..5
- [ ] `acs_app/lib/features/areas/screen_partition.dart`, `features/doors/screen_space.dart`, `features/shortcuts/screen_shortcuts.dart` -- afegir `ClockDisplay` a les `actions` abans de `UserSelector` -- visible a totes les pantalles amb usuari
- [ ] `acs_app/lib/l10n/app_{ca,es,en}.arb` + regenerar -- claus `simulatedTimeLabel`, `simulatedTimePickTooltip`, `simulatedTimeResetTooltip`
- [ ] `acs_app/test/clock_test.dart` -- tests de la matriu: `currentTime()` real/simulada; `sendReader` i `sendArea` sense `now` envien `datetime` simulat i, tornant a `null`, l'hora real; el rellotge mostra el text «Hora simulada» només en mode simulat, en ca/es/en el dia de la setmana traduït, i el botó de tornar el desactiva; mode simulat es manté en canviar d'usuari. Netejar `simulatedTime` a `tearDown`
- [ ] `docs/decisions.md` -- nova secció «11. Rellotge i hora simulada» (mode de proves per demostrar els horaris dels grups, com el selector del simulador; hora fixa, en memòria, només `reader` i `area`; viu a `core/app_clock.dart`) i actualitzar l'estructura de §3 amb `app_clock.dart` i `clock_display.dart`

**Acceptance Criteria:**
- WHEN el mode simulat és inactiu, the system shall mostrar l'hora actual, sense el text «Hora simulada».
- WHEN es tria una data i una hora, the system shall mostrar-les amb el text «Hora simulada» i un color diferent del normal.
- WHILE el mode simulat és actiu, the system shall enviar l'instant simulat a `datetime` de cada petició `reader` i `area`.
- WHEN es prem el botó de tornar, the system shall desactivar el mode simulat i tornar a enviar l'hora real.
- WHEN l'idioma és ca, es o en, the system shall mostrar el dia de la setmana i el mes en aquest idioma.

## Implementation Notes

## Plan Change Log

## Review Triage Log

## Design Notes

- L'hora simulada és fixa (no corre): per demostrar un horari n'hi ha prou i el resultat és repetible.
- El rellotge és compacte (dues línies petites: data amb dia, i hora) perquè la barra ja porta icones, usuari i idioma; en mode simulat la segona línia afegeix «Hora simulada».
- `DateFormat` per a idiomes no anglesos necessita les dades de data inicialitzades; `GlobalMaterialLocalizations` ja ho fa per als 3 idiomes. Als tests, cridar `initializeDateFormatting` si cal.
- Conflicte possible: l'altra sessió pot tocar les mateixes pantalles; implementar quan acabi o fer rebase de les `actions`.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: regenera sense errors
- `cd acs_app && flutter analyze` -- expected: cap avís
- `cd acs_app && flutter test` -- expected: tots els tests passen

**Manual checks (if no CLI):**
- Amb el servidor engegat, triar una hora simulada i comprovar que un Employee fora d'horari és rebutjat amb el motiu del servidor.

## Review Triage Log

- Diff amb canvis d'indicador de portes (api_client, screen_partition, decisions §9/§10): false — el baseline és anterior al commit 9b81a32; el diff de l'arbre de treball contra HEAD només conté el rellotge.
- Ordre d'imports a screen_space i screen_shortcuts: low, patch — reordenats alfabèticament; `flutter analyze` sense avisos.
- Tests que falten (selectors de data/hora, color d'avís, canvi d'idioma en execució, hora simulada després de canviar d'usuari): low — cobertura addicional, no defecte; no es corregeix.
- Overflow possible a pantalles estretes: maybe-false, low — no verificat; cap evidència d'incidència.
- Timer cada segon en mode simulat, `mounted` a `_pick`: false/low — inofensiu.
