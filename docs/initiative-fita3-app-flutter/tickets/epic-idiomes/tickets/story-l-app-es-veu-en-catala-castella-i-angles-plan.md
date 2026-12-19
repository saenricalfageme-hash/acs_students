---
title: "L'app es veu en català, castellà i anglès"
type: feature
ticket: '1'
created: '2026-12-19'
status: built
baseline_revision: 'e21ee572a78dc48e95bad53a64c183b91ca10458'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, docs/initiative-fita3-app-flutter/deferred-work.md, CLAUDE.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E02-REQ-01, E02-REQ-02, E02-REQ-03, E02-REQ-04, E02-REQ-05, E02-REQ-06, E02-REQ-07, E02-REQ-08, INV-3, OKR-2

**Problem:** Tots els textos de l'app són constants en català a `lib/l10n/texts.dart`, i els textos propis de Material (el tooltip de la fletxa enrere) surten sempre en anglès.

**Approach:** Els textos passen a `app_ca.arb`, `app_es.arb` i `app_en.arb` (generats amb `flutter gen-l10n`), i `texts.dart` desapareix. `MaterialApp` declara els delegats de `flutter_localizations` i els tres idiomes; l'idioma inicial és el del sistema, o anglès si no és cap dels tres. Un selector a la barra superior de les dues pantalles mostra CA/ES/EN i obre un menú ("Català", "Español", "English") que canvia l'idioma amb `setState` a `MyApp`, sense desar-lo.

## Boundaries & Constraints

**Always:** INV-3 (cada text visible passa per l'i18n, ca/es/en). Els ids del servidor i el títol "ACS" es mostren igual en els tres idiomes. `StatefulWidget` + `setState`, `logger`, comentaris en català (decisions §4, §8). Es manté el comportament de les històries 1.2 i 1.3.

**Never:** tocar `src/`; desar l'idioma entre execucions; traduir motius de rebuig del servidor (epic-accions-arees, 4.1); accions de portes (3.1) o àrees (4.1); indicador "totes bloquejades" (4.2); Provider/Riverpod/Bloc o paquets de preferències; canviar les asserts dels tests existents més enllà de fixar l'idioma del sistema.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E02-REQ-02 | Sistema en castellà | locale del dispositiu `es` | Textos en castellà, selector ES | No error expected |
| E02-REQ-02 | Sistema amb país | locale `ca_ES` | App en català, selector CA | No error expected |
| E02-REQ-03 | Sistema no suportat | locale `fr` | Textos en anglès, selector EN | No error expected |
| E02-REQ-05 | Canvi al menú | a `hall`, ca → tria "English" | "Unlocked", "Closed"... sense reiniciar; la pila de navegació es manté | No error expected |
| E02-REQ-06 | Navegar i Home | tria ES, entra a `ground_floor`, prem Home | Arrel i `ground_floor` en castellà, selector ES | No error expected |
| E02-REQ-04 | Càrrega i error | servidor aturat, idioma ca | Missatge de connexió en català + selector CA; durant la càrrega també hi ha selector | No error expected |
| E02-REQ-07 | Fletxa enrere | tooltip a ca, es, en | "Enrere", "Atrás", "Back" | No error expected |
| E02-REQ-08 | Estats traduïts | porta `propped` i oberta a ca, es, en | Text de l'estat i d'"Oberta" en cada idioma | No error expected |

</frozen-after-approval>

## Code Map

- `acs_app/lib/l10n/texts.dart` -- 12 constants i `doorRoute(from, to)`; s'esborra quan tot fa servir els `.arb`.
- `acs_app/lib/main.dart` -- `MyApp` `StatelessWidget` amb `title: appTitle` i `home: ScreenPartition(id: 'ROOT')`.
- `acs_app/lib/features/areas/screen_partition.dart` -- `_buildAppBar` (únic per als tres estats: dades, error, càrrega), `_loadingTitle` fa servir `appTitle`.
- `acs_app/lib/features/doors/screen_space.dart` -- `_buildAppBar`, `noDoors`, `doorRoute`.
- `acs_app/lib/widgets/door_state_badge.dart` -- `_Badge` amb textos `const`; deixaran de ser `const`.
- `acs_app/lib/widgets/error_message.dart` -- `ErrorMessage` i `ErrorBanner` amb `connectionError`.
- `acs_app/lib/widgets/navigate_home.dart` -- `pushNamedAndRemoveUntil('/')`: la ruta nova queda sota el mateix `Localizations`, i així l'idioma es manté sense tocar-lo.
- `acs_app/test/screens_test.dart` -- unes 25 proves que busquen textos en català; `flutter_test` arrenca en `en_US`.
- Imports: el projecte fa servir `package:material_ui/material_ui.dart` en lloc de `flutter/material.dart`.
- Flutter 3.50.1: `gen-l10n` genera dins de l'arbre de fonts (no hi ha paquet sintètic).

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/pubspec.yaml` -- `flutter_localizations: sdk: flutter`, `intl: any`, `flutter: generate: true` -- E02-REQ-01/07.
- [x] `acs_app/l10n.yaml` -- `arb-dir: lib/l10n`, `template-arb-file: app_ca.arb`, `output-localization-file: app_localizations.dart`, `nullable-getter: false` -- E02-REQ-01.
- [x] `acs_app/lib/l10n/app_ca.arb`, `app_es.arb`, `app_en.arb` -- mateixes claus: `appTitle` ("ACS" als tres), `homeTooltip`, `noDoors`, `connectionError`, els 5 estats, `doorOpen`, `doorClosed`, `doorRoute` amb `{fromSpace}`/`{toSpace}`, `languageTooltip`, `languageCatalan`/`languageSpanish`/`languageEnglish` (endònims iguals als tres) -- E02-REQ-01/08, INV-3. Es generen i es versionen `app_localizations*.dart`.
- [x] `acs_app/lib/main.dart` -- `MyApp` `StatefulWidget` amb `Locale? _locale` (null = sistema), `static void setLocale(BuildContext, Locale)` via `findAncestorStateOfType`; `locale`, `supportedLocales`, `localizationsDelegates`, `localeResolutionCallback` (Design Notes), `onGenerateTitle` -- E02-REQ-02/03/05/07.
- [x] `acs_app/lib/widgets/language_selector.dart` -- `LanguageSelector`: `PopupMenuButton<Locale>` amb el codi de l'idioma actual en majúscules i els tres endònims; en triar, `MyApp.setLocale` -- E02-REQ-04/05.
- [x] `acs_app/lib/features/areas/screen_partition.dart`, `acs_app/lib/features/doors/screen_space.dart` -- `LanguageSelector` a `actions` abans de Home; textos amb `AppLocalizations.of(context)` -- E02-REQ-04/08.
- [x] `acs_app/lib/widgets/door_state_badge.dart`, `acs_app/lib/widgets/error_message.dart` -- textos de `AppLocalizations` -- E02-REQ-08, INV-3.
- [x] `acs_app/lib/l10n/texts.dart` -- esborrar -- E02-REQ-01.
- [x] `acs_app/test/screens_test.dart` -- un helper fixa l'idioma del sistema a `ca` a les proves existents (`tester.platformDispatcher.localesTestValue` + `addTearDown(clearLocalesTestValue)`); proves noves per a cada fila de la matriu.

**Acceptance Criteria:**
- E02-REQ-01: l'app shall llegir tots els textos visibles fixos dels `.arb`, i a `lib/` no hi ha cap literal visible fora de `lib/l10n/` (excepte els ids del servidor).
- E02-REQ-05: WHEN l'Ana canvia l'idioma, l'app shall mantenir la pantalla i la pila de navegació on era.
- Totes les proves existents de les històries 1.2 i 1.3 shall continuar passant.

## Implementation Notes

- `material_ui` té els seus propis `GlobalMaterialLocalizations` i `MaterialLocalizations`, i el `AppLocalizations.localizationsDelegates` generat porta els de `package:flutter/material` (obsolets des de 3.47 i d'un altre tipus, que els widgets de `material_ui` no llegeixen). Per això `main.dart` declara `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` (els de `material_ui`, que inclouen Widgets i Cupertino).
- El codi generat fa servir aquests delegats obsolets i `flutter analyze` donava 2 avisos `deprecated_member_use`; `l10n.yaml` hi afegeix `header: "// ignore_for_file: deprecated_member_use"` perquè es mantingui en regenerar.
- Proves: el helper `pumpApp(tester, systemLocale: ...)` (per defecte `ca`) substitueix els `pumpWidget(const MyApp())` existents; les asserts no canvien. 13 proves noves al grup "Història 2.1: idiomes" (39 en total).
- Traduccions es/en escrites per l'agent (sense revisió humana): "Volver al inicio" / "Back to start", "Abierta demasiado rato" / "Open for too long", etc.

## Plan Change Log

## Review Triage Log

Revisió quick (1a passada): high 0, medium 0, low 4, false 1, maybe-false 0; 2 patch, 2 rebutjades (low), 1 rebutjada (false).

- low / rejected — `main.dart`, `localeResolutionCallback`: només mira el primer idioma de la llista del sistema (Flutter només passa `preferredLocales.first` a aquest callback). Amb `['fr', 'es']` l'app surt en anglès. És la lectura literal d'E02-REQ-03 ("l'idioma del sistema" és el preferit); recórrer la llista demanaria un `localeListResolutionCallback` nou per a un cas poc habitual.
- low / rejected — `language_selector.dart` importa `main.dart` i fa un cicle d'imports. Dart l'accepta i no canvia cap comportament; ho prescriu el pla (`MyApp.setLocale` amb `findAncestorStateOfType`), i treure'l demanaria una estructura nova.
- false / rejected — `deferred-work.md` encara llista el tooltip "Back" com a pendent. No és cap defecte del codi: el registre només admet afegir entrades, i aquesta història el resol (E02-REQ-07, test del tooltip en ca/es/en).
- low / patch — `l10n.yaml`: el comentari atribuïa l'obsolescència dels delegats a `material_ui`, però és de `package:flutter/material` (des de 3.47). Es reescriu el comentari.
- low / patch — `screens_test.dart`, test d'E02-REQ-05: la llista exacta de peticions fallaria si un refresc periòdic caigués durant els `pump`. Ara es compta que `ROOT` i `ground_floor` s'han demanat un sol cop.

## Design Notes

- Resolució de l'idioma (la per defecte de Flutter retorna el primer de `supportedLocales`, i podria casar pel país):
  ```dart
  localeResolutionCallback: (Locale? device, Iterable<Locale> supported) =>
      supported.firstWhere(
        (Locale l) => l.languageCode == device?.languageCode,
        orElse: () => const Locale('en'),
      ),
  ```
  Amb `locale: _locale` no nul, Flutter també passa per aquí, i el triat sempre hi és.
- Canvi d'idioma: `MyApp.setLocale(context, locale)` fa `setState` a `_MyAppState`. El `MaterialApp` és el mateix i el `Navigator` conserva la pila; les pantalles es tornen a construir perquè depenen de `Localizations`. Sense gestors d'estat (decisions §4).
- Codi del selector: `Localizations.localeOf(context).languageCode.toUpperCase()`, que no és cap literal.
- La repetició de `_buildAppBar` a les dues pantalles es manté (decisió de la història 1.2); només s'hi afegeix el selector.
- `languageTooltip`: "Idioma" / "Idioma" / "Language".

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: sense avisos de missatges no traduïts.
- `cd acs_app && flutter analyze` -- expected: cap problema.
- `cd acs_app && flutter test` -- expected: totes les proves passen, les antigues i les noves.
- `grep -rnE "Text\('|tooltip: '|\"[A-Z][a-z]" acs_app/lib --include=*.dart | grep -v "lib/l10n/"` -- expected: cap text visible fix.
- `cd acs_app && flutter build web` -- expected: compila.

**Manual checks (if no CLI):**
- Amb el servidor engegat i Chrome en català: l'app s'obre en català; es tria EN i l'arrel, `hall` i el tooltip de la fletxa enrere passen a l'anglès; es prem Home i continua en anglès.
