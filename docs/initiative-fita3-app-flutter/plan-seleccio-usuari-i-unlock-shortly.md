---
title: "Selecció d'usuari i acció unlock_shortly"
type: feature
ticket: ''
created: '2026-12-20'
status: done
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

**Traces:** INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, OKR-2

**Problem:** L'app actua sempre amb la credencial 11343 (Ana) i no es pot provar amb els altres grups. A les files de portes falta l'acció `unlock_shortly`.

**Approach:** Pantalla inicial "Iniciar sessió" amb els 7 usuaris del servidor (còpia de demo a `core/`); l'usuari triat es fa servir a totes les peticions `reader` i `area` i es mostra a la barra superior, des d'on es pot canviar. Botó `unlock_shortly` a les files de portes bloquejades. Tots els usuaris veuen els mateixos botons, segons l'estat de la porta. En triar un usuari, les dreceres recents es buiden.

## Boundaries & Constraints

**Always:**
- INV-5: la llista d'usuaris, l'usuari actual i la credencial viuen només a `core/` (un sol fitxer per a la llista); `api_client.dart` llegeix la credencial de l'usuari actual i la constant fixa `credential` desapareix.
- INV-1/INV-2: l'app no sap els permisos dels grups (decisions §2): no filtra botons per grup; el servidor decideix el resultat i els motius es mostren tal com arriben.
- INV-3: tots els textos nous als 3 idiomes (ca, es, en) via `.arb`; regenerar `app_localizations*.dart`.
- INV-4: la icona de `unlock_shortly` és `Icons.lock_clock`, la mateixa que l'estat `unlocked_shortly` de `door_state_badge.dart` (decisions §6).
- Estil de `docs/decisions.md` (`setState` + `FutureBuilder`, sense gestors d'estat, paquet `logger`, comentaris en català només si aporten). Cap canvi a `src/`.

**Never:**
- No tocar `src/` ni afegir cap petició al servidor per obtenir usuaris.
- No sobreescriure `docs/prd.md` ni altres documents de `docs/` (només s'actualitza `docs/decisions.md`).
- No repetir noms ni credencials d'usuari fora de `core/`.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| INV-5 | Obrir l'app | Cap usuari triat | Pantalla "Iniciar sessió" amb el text "Selecciona un usuari" i els 7 usuaris (nom, grup, credencial) | — |
| INV-5 | Triar un usuari | Toc a "Marta" | Va a la pantalla arrel; `reader` i `area` envien `credential=05827` | — |
| INV-3 | Barra superior | Usuari triat | Mostra el nom de l'usuari actual; tocar-lo torna a la pantalla d'inici de sessió i en permet triar un altre | — |
| INV-2 | Porta bloquejada, qualsevol usuari | state `locked` | Botons unlock i unlock_shortly (`Icons.lock_clock`, tooltip traduït) | — |
| INV-2 | Porta desbloquejada tancada, qualsevol usuari | state `unlocked`, closed | Botons open i lock, igual per a tots els grups | — |
| INV-2 | Botons d'àrea, qualsevol usuari | Qualsevol pantalla d'àrea/espai | Es mostren lock i unlock d'àrea per a tothom | El servidor rebutja amb el motiu |
| INV-3 | Canvi d'usuari | Dreceres recents amb elements | En triar un usuari, les dreceres queden buides | — |
| INV-1 | Acció `unlock_shortly` | Clic al botó | Petició `reader?...&action=unlock_shortly`; el missatge surt de la resposta del servidor | Rebuig o error: motiu o missatge d'error existent |
| INV-6 | Acció en curs | Petició en vol | Indicador de càrrega i botons desactivats, com la resta d'accions | — |

</frozen-after-approval>

## Code Map

- `acs_app/lib/core/api_client.dart` -- constant `credential` (l. 14) i usos a `sendReader` (l. 92) i `sendArea` (l. 148): canviar-la per la credencial de l'usuari actual.
- `acs_app/lib/core/users.dart` (nou) -- classe `AppUser` (nom, credencial, grup), llista dels 7 usuaris i usuari actual (`ValueNotifier<AppUser?>`), amb comentari que és una còpia de demo de `DirectoryUsers.java`.
- `acs_app/lib/main.dart` -- `home: ScreenPartition(id: 'ROOT')` passa a la pantalla d'inici de sessió.
- `acs_app/lib/features/login/screen_login.dart` (nou) -- pantalla "Iniciar sessió"; en triar, `pushAndRemoveUntil` a `ScreenPartition('ROOT')`; amb `LanguageSelector`.
- `acs_app/lib/widgets/user_selector.dart` (nou) -- nom de l'usuari actual a l'`AppBar`; porta a la pantalla d'inici de sessió. Afegir-lo (davant de `LanguageSelector`) a `screen_partition.dart` (l. 135-142), `screen_space.dart` (l. 143-155) i `screen_shortcuts.dart` (l. 84).
- `acs_app/lib/features/doors/door_actions.dart` -- `_actions()` afegeix `unlock_shortly` a `locked`, sense filtrar per grup; mapa `buttons` amb `Icons.lock_clock`.
- `acs_app/lib/features/areas/area_actions.dart` -- sense canvis de lògica: els botons d'àrea són iguals per a tots.
- `acs_app/lib/features/doors/screen_space.dart` (`_act`, l. 165) -- no cal canvi si `unlock_shortly` ja passa per `sendReader`.
- `acs_app/lib/l10n/app_{ca,es,en}.arb` -- textos nous: títol "Iniciar sessió", "Selecciona un usuari", tooltip unlock_shortly ("Desbloqueja uns segons"), tooltip del selector d'usuari. Regenerar amb `flutter gen-l10n`.
- `acs_app/test/screens_test.dart` -- `pumpApp` (l. 120) ha de triar l'Ana després d'obrir l'app perquè les proves existents (credencial 11343) segueixin passant; proves noves a un grup nou o a `test/users_test.dart`.
- `docs/decisions.md` -- §4 "Credencial en una sola constant" (l. 92-94): substituir per la selecció d'usuari; la llista és una còpia de demo de les dades del servidor, perquè el servidor no té cap petició per obtenir-los; unlock_shortly a §6.

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/core/users.dart` -- crear `AppUser`, els 7 usuaris, usuari actual -- una sola font (INV-5)
- [x] `acs_app/lib/core/api_client.dart` -- usar la credencial de l'usuari actual; eliminar la constant fixa -- INV-5
- [x] `acs_app/lib/l10n/*.arb` -- textos nous als 3 idiomes i regenerar -- INV-3
- [x] `acs_app/lib/features/login/screen_login.dart`, `acs_app/lib/main.dart` -- pantalla d'inici de sessió com a `home`
- [x] `acs_app/lib/widgets/user_selector.dart` + 3 `AppBar` -- usuari actual visible i canviable
- [x] `acs_app/lib/features/doors/door_actions.dart`, `acs_app/lib/features/areas/area_actions.dart` -- botó unlock_shortly (sense filtre per grup)
- [x] `acs_app/test/` -- adaptar `pumpApp` i afegir proves de la matriu (7 usuaris, credencial a la URL per usuari, canvi d'usuari, mateixos botons per a tots els usuaris, dreceres buidades en canviar d'usuari, unlock_shortly, 3 idiomes, indicador de càrrega)
- [x] `docs/decisions.md` -- actualitzar §4 i §6

**Acceptance Criteria:**
- INV-5: WHEN l'app s'obre, the app shall mostrar "Selecciona un usuari" amb 7 files amb nom, grup i credencial.
- INV-5: WHEN es tria un usuari, every `reader` and `area` request shall portar la credencial d'aquell usuari.
- INV-3: WHEN canvia l'idioma, the new texts shall canviar als 3 idiomes.
- INV-3: WHEN es tria un usuari, the app shall buidar les dreceres recents.
- INV-4: the unlock_shortly button shall fer servir la mateixa icona que l'estat `unlocked_shortly`.
- `flutter analyze` sense avisos i `flutter test` en verd.

## Implementation Notes

## Plan Change Log

## Review Triage Log

Revisió quick, 1 passada. Verdicts: 0 high, 0 medium, 6 low corregits, 3 low rebutjats.

- low, patch: notes de disseny, tasca de tests i AC desfasats respecte a les dreceres i els grups -- plan actualitzat.
- low, patch: checklist sense marcar -- marcada.
- low, patch: decisions §10 no deia que les dreceres es buiden -- afegit.
- low, patch: comentari solt a `AppUser` i ordre d'imports -- corregits.
- low, rebutjat: acció en vol de l'usuari anterior pot afegir una recent -- cas extrem de demo, arreglar-ho demana guardes noves.
- low, rebutjat: `currentUser.value!` sense usuari -- el login ho protegeix; falla fort en un estat inassolible.
- low, rebutjat: `navigate_home.dart` importa `ScreenPartition` (cicle permès per Dart) -- canvi necessari perquè `/` és el login.
- fals: el fitxer `plan-indicador-estat-portes-particions.md` al diff -- és d'una altra sessió; s'exclou del commit.

## Design Notes

- Canviar d'usuari fa `pushAndRemoveUntil` a la pantalla d'inici de sessió: així cap pantalla antiga queda amb dades d'un altre usuari i no calen gestors d'estat. Les dreceres recents (`RecentItems`) es buiden en triar un usuari (a `ScreenLogin`), perquè cada usuari només vegi les seves.
- Cap filtre per grup: els botons depenen només de l'estat de la porta i el servidor rebutja les accions no permeses amb el motiu.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: sense errors
- `cd acs_app && flutter analyze` -- expected: No issues found
- `cd acs_app && flutter test` -- expected: All tests passed
