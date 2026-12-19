---
title: "L'Ana veu les plantes separades dels espais"
type: feature
ticket: story-l-ana-veu-les-plantes-separades-dels-espais
created: '2026-12-19'
status: built
baseline_revision: '5d01182205c0e6f183fd9e0991e0e7fda26cabb6'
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

**Traces:** E01-REQ-15, E01-REQ-16, E01-REQ-17, OKR-1, OKR-2, INV-3, INV-7

**Problem:** La pantalla d'àrees barreja particions i espais en una sola llista, en l'ordre del servidor; l'Ana no distingeix de seguida plantes d'espais.

**Approach:** A `ScreenPartition`, agrupar els fills per tipus en seccions «Plantes» (particions) i «Espais», amb capçalera traduïda només quan hi ha les dues seccions.

## Boundaries & Constraints

**Always:** `INV-3`: textos nous als tres `.arb` (ca, es, en). `INV-7`: l'error de xarxa continua llegible. `StatefulWidget` + `setState` + `FutureBuilder`, `logger` en lloc de `print`, comentaris en català (decisions §4, §8). Plantes abans que Espais; ordre del servidor dins de cada secció; secció buida no es mostra.

**Never:** Tocar `src/` (servidor Java) ni el model `Tree`/Composite. Canviar icones de tipus, navegació, Home, refresc en tornar i periòdic, error de xarxa ni selector d'idioma (1.2, 1.3, 2.1). Botons d'acció i pantalla de portes (3.1, 4.1). No tocar els plans modificats de `docs/` d'una altra sessió.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| E01-REQ-15 | Arrel amb dos tipus | `get_children?ROOT`: `basement`, `ground_floor`, `floor1` (partition), `stairs`, `exterior` (space) | Capçalera «Plantes» amb les tres particions, i després «Espais» amb les dues | No error expected |
| E01-REQ-15 | Fills mesclats | Partition i space intercalats al JSON | Cada secció manté l'ordre original | No error expected |
| E01-REQ-16 | Només espais | `get_children?ground_floor`: `room1`, `room2`, `hall` | Llista sense cap capçalera | No error expected |
| E01-REQ-16 | Només particions | Partició amb només particions | Llista sense capçalera | No error expected |
| E01-REQ-17 | Idioma | Arrel en ca, es, en | «Plantes»/«Espais», «Plantas»/«Espacios», «Floors»/«Spaces» | No error expected |
| E01-REQ-17 | Canvi d'idioma | Canviar a EN a la pantalla de `ROOT` | Capçaleres en anglès sense reiniciar | No error expected |
| INV-7 | Servidor caigut | Error de xarxa | Es manté el comportament actual (`ErrorMessage` / `ErrorBanner`) | Sense canvis |

</frozen-after-approval>

## Code Map

- `acs_app/lib/features/areas/screen_partition.dart` -- `build` fa `ListView.separated` sobre `root.children`; `_buildRow` ja distingeix `Partition`/`Space` (icones `layers`/`meeting_room`). Aquí s'agrupa per seccions.
- `acs_app/lib/model/tree.dart` -- `Partition`/`Space` (no es toca).
- `acs_app/lib/l10n/app_{ca,es,en}.arb` -- afegir `sectionFloors` i `sectionSpaces` amb `@descripció` al ca (els altres, com la resta de claus, sense metadades).
- `acs_app/lib/l10n/app_localizations*.dart` -- fitxers generats i versionats: regenerar amb `flutter gen-l10n` (no editar a mà).
- `acs_app/test/screens_test.dart` -- `FakeServer`, `pumpApp`, `withServer`, grups per història (1.3, 2.1, 3.1); afegir el grup «Història 1.4».

## Tasks & Acceptance

**Execution:**
- [x] `acs_app/lib/l10n/app_ca.arb`, `app_es.arb`, `app_en.arb` -- claus `sectionFloors` («Plantes»/«Plantas»/«Floors») i `sectionSpaces` («Espais»/«Espacios»/«Spaces») -- INV-3, E01-REQ-17
- [x] `acs_app/lib/l10n/app_localizations*.dart` -- regenerar amb `flutter gen-l10n` -- fitxers generats versionats
- [x] `acs_app/lib/features/areas/screen_partition.dart` -- separar `root.children` en particions i espais; llista amb capçalera (només si les dues no són buides) seguida de les seves files; mantenir `_buildRow`, navegació, refresc i errors -- E01-REQ-15/16
- [x] `acs_app/test/screens_test.dart` -- grup «Història 1.4» amb un test per fila de la matriu, més `flutter test` complet verd -- Verification

**Acceptance Criteria:**
- E01-REQ-15: Quan una partició té particions i espais, l'app shall mostrar «Plantes» abans d'«Espais», cadascuna amb els fills en ordre del servidor.
- E01-REQ-16: Si una partició només té fills d'un tipus, l'app shall mostrar-ne la llista sense capçalera.
- E01-REQ-17: Quan l'Ana canvia d'idioma, l'app shall mostrar les capçaleres en el nou idioma sense reiniciar.
- Els tests existents de les històries 1.2, 1.3, 2.1 i 3.1 continuen en verd.

## Implementation Notes

Implementat pel subagent: `screen_partition.dart` (`_buildItems` agrupa per tipus), claus `sectionFloors`/`sectionSpaces` als tres `.arb`, localitzacions regenerades, grup «Història 1.4» amb 7 tests. `flutter analyze` net i `flutter test` amb 59 tests en verd (també verificat per l'orquestrador).

## Plan Change Log

## Review Triage Log

Pas de revisió 1 (quick): 0 high, 0 medium, 0 low, 3 false, 1 bookkeeping.

| Verdict | Ruta | Troballa i evidència |
|---|---|---|
| false | — | `whereType` descarta classes desconegudes: `Tree` ja llança `FormatException` per a qualsevol classe que no sigui `partition`/`space`, així que mai arriba cap altre tipus a `_buildItems`. |
| false | — | Llista de tasques sense marcar / notes buides: era comptabilitat, corregida (tasques marcades, Implementation Notes omplertes). |
| false | — | Test d'es+en al mateix test podria ser inestable: `flutter test` complet passa (59), i els tests de 2.1 ja segueixen el mateix patró. |
| false | — | «No s'han pogut executar els tests»: l'orquestrador ha executat `flutter analyze` i `flutter test` (59 en verd), inclosos els de 1.2, 1.3, 2.1 i 3.1. |

## Design Notes

Capçalera = fila no tocable (text amb estil `titleMedium`/`Theme`), sense `Divider` entre capçalera i la seva primera fila; es mantenen els `Divider` entre files. Es pot construir la llista com a `ListView` amb un vector d'elements (capçalera | àrea). Com que només hi ha dues seccions fixes, no cal cap abstracció genèrica.

## Verification

**Commands:**
- `cd acs_app && flutter gen-l10n` -- expected: sense errors, `.dart` generats actualitzats
- `cd acs_app && flutter analyze` -- expected: sense avisos
- `cd acs_app && flutter test` -- expected: tots els tests passen

**Manual checks (if no CLI):**
- Amb el servidor engegat: l'arrel mostra «Plantes» (`basement`, `ground_floor`, `floor1`) i «Espais» (`stairs`, `exterior`); `ground_floor` mostra `room1`, `room2`, `hall` sense capçalera.
