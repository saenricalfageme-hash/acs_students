---
id: 4
type: story
title: "L'Ana veu les plantes separades dels espais"
parent: epic-navegacio-estat-portes
covers: [E01-REQ-15, E01-REQ-16, E01-REQ-17]
okrs: [OKR-1, OKR-2]
invariants: [INV-3, INV-7]
context: [docs/decisions.md]
after: ['1.3']
refined: true
hitl: false
risk: low
---

# L'Ana veu les plantes separades dels espais

## Description

A la pantalla d'àrees, les particions surten en una secció «Plantes» i els espais en una altra «Espais», amb els títols traduïts. Així l'Ana distingeix de seguida què és una planta i què és un espai, tal com es va dissenyar a Figma.

## Requirements

- **E01-REQ-15 — Plantes:** l'app shall mostrar les particions fill sota la capçalera «Plantes».
- **E01-REQ-15 — Espais:** l'app shall mostrar els espais fill sota la capçalera «Espais».
- **E01-REQ-15 — Ordre de seccions:** l'app shall mostrar la secció «Plantes» abans que la d'«Espais».
- **E01-REQ-15 — Ordre dins la secció:** l'app shall mostrar els fills de cada secció en l'ordre en què arriben del servidor.
- **E01-REQ-16 — Dues seccions:** IF una partició té fills de tots dos tipus, THEN l'app shall mostrar les dues capçaleres.
- **E01-REQ-16 — Una sola secció:** IF una partició només té fills d'un tipus, THEN l'app shall mostrar-ne la llista sense capçalera.
- **E01-REQ-17 (OKR-2, INV-3) — Títols traduïts:** l'app shall mostrar les capçaleres en l'idioma triat: «Plantes»/«Espais», «Plantas»/«Espacios» o «Floors»/«Spaces».
- **E01-REQ-17 — Canvi d'idioma:** WHEN l'Ana canvia d'idioma, l'app shall mostrar les capçaleres en el nou idioma sense reiniciar.

## Invariants & Boundaries

- Binding invariants: `INV-3` (text traduïble), `INV-7` (error llegible)
- Must not change: el servidor Java; la classe `partition` o `space` que ja envia `get_children` decideix la secció.
- Must not change: icones de tipus, navegació, Home, refresc en tornar i periòdic, error de xarxa i selector d'idioma de les històries 1.2, 1.3 i 2.1.
- Must not change: el model `Tree` i el Composite; `StatefulWidget` + `setState` + `FutureBuilder`, `logger` en lloc de `print`, comentaris en català (decisions §4, §8).
- Textos nous: als tres `.arb` (INV-3).
- Fora d'aquesta història: botons d'acció (3.1, 4.1) i la pantalla de portes.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-15 | JSON de `get_children?ROOT` | «Plantes» amb `basement`, `ground_floor` i `floor1`, i després «Espais» amb `stairs` i `exterior` | Test de widgets |
| E01-REQ-15 | Fills mesclats al JSON | Cada secció manté l'ordre original | Test de widgets |
| E01-REQ-16 | JSON de `get_children?ground_floor` | `room1`, `room2` i `hall` sense cap capçalera | Test de widgets |
| E01-REQ-16 | Partició només amb particions | Llista sense capçalera | Test de widgets |
| E01-REQ-17 | Pantalla de `ROOT` en ca, es i en | «Plantes»/«Espais», «Plantas»/«Espacios», «Floors»/«Spaces» | Test de widgets |
| E01-REQ-17 | Canviar l'idioma a EN a la pantalla de `ROOT` | Capçaleres en anglès sense tornar a obrir l'app | Test de widgets |

Verify: amb el servidor engegat, l'Ana veu a l'arrel «Plantes» amb `basement`, `ground_floor` i `floor1`, i «Espais» amb `stairs` i `exterior`; entra a `ground_floor` i veu `room1`, `room2` i `hall` sense capçalera.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/epic-navegacio-estat-portes.md, section Requirements
- decisions — docs/decisions.md, section 6. Usabilitat
- sibling — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-l-ana-navega-des-de-l-arrel-fins-a-les-portes-d-un-espai.md

## Notes

- Decision (2026-12-19, usuari): seccions per tipus; capçalera només si hi ha les dues; la secció buida no es mostra; títols «Plantes» i «Espais» traduïts.
- Decision (2026-12-19, usuari): la separació es basa en el disseny de Figma; no hi ha cap artefacte de disseny al repositori, així que els criteris d'aquí són l'únic contracte.
- Decision (2026-12-19): els ids `E01-REQ-15` a `E01-REQ-17` són propis de la història (com a la 3.1 d'E03); l'èpica només té una nota.
- Decision (2026-12-19): la 2.1 ja està feta (hi ha `.arb`), per això no es declara a `after`: fer-ho crearia un cicle entre èpiques (E02 depèn d'E01). La història afegeix claus a `app_ca.arb`, `app_es.arb` i `app_en.arb`; la 3.1 toca els mateixos fitxers i el resultat s'ha d'integrar sense perdre claus.
