---
type: epic
title: "Idiomes"
parent: initiative-fita3-app-flutter
covers: [CAP-3]
okrs: [OKR-2]
invariants: [INV-3]
sources:
  - docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md
  - docs/prd.md
  - docs/decisions.md
companions: []
after: [epic-navegacio-estat-portes]
refined: true
risk: low
---

# Idiomes

## Description

L'app es veu en català, castellà i anglès amb fitxers `.arb`. És la millora preferida del professor i va just després de la base perquè els textos nous d'E03 i E04 neixin traduïbles ([PRD, E02](../../../prd.md#e02-idiomes)).

## Outcome

L'Ana fa servir l'app en el seu idioma i canvia d'idioma sense trobar cap text sense traduir (OKR-2 Bé).

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-2 — Llenguatge de l'usuari | Textos visibles sense identificadors tècnics, en els 3 idiomes | Text tècnic en anglès | Cap estat es mostra com a `locked` o `closed=true`. Tots els textos fixos passen per l'i18n | Canviant l'idioma, totes les pantalles i missatges canvien sense deixar cap text sense traduir | També es tradueixen els motius de rebuig del servidor | Es recorren les pantalles i els missatges en ca, es i en abans de l'entrega | 1 |

## Invariants

- **INV-3 — Text traduïble:** cada text visible per a l'usuari shall passar per l'i18n (ca, es, en).

## Requirements

- **E02-REQ-01 (OKR-2) — Tres idiomes:** l'app shall mostrar tots els textos fixos en català, castellà i anglès a partir dels fitxers `.arb` de `lib/l10n/`.
- **E02-REQ-02 — Idioma inicial:** WHEN l'app s'obre amb el sistema en català, castellà o anglès, l'app shall mostrar-se en aquell idioma.
- **E02-REQ-03 — Idioma de reserva:** IF l'idioma del sistema no és català, castellà ni anglès, THEN l'app shall mostrar-se en anglès.
- **E02-REQ-04 — Selector visible:** l'app shall mostrar a la barra superior de cada pantalla el codi de l'idioma actual: CA, ES o EN.
- **E02-REQ-05 — Canvi d'idioma:** WHEN l'Ana tria un idioma al menú del selector, l'app shall mostrar tots els textos en aquell idioma sense reiniciar.
- **E02-REQ-06 — Idioma mantingut:** WHEN l'Ana navega a una altra pantalla o prem Home, l'app shall mantenir l'idioma triat.
- **E02-REQ-07 — Textos de Material:** l'app shall mostrar en l'idioma triat els textos propis de Material, com el tooltip de la fletxa enrere.
- **E02-REQ-08 (OKR-2) — Estats traduïts:** l'app shall mostrar en l'idioma triat el text de cada estat de porta i d'oberta o tancada.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** | L'app es veu en català, castellà i anglès | E02-REQ-01, E02-REQ-02, E02-REQ-03, E02-REQ-04, E02-REQ-05, E02-REQ-06, E02-REQ-07, E02-REQ-08 | INV-3 | OKR-2 |

## Done when

- Canviant l'idioma, totes les pantalles d'E01 queden traduïdes en ca, es i en (OKR-2 Bé, INV-3).
- En obrir l'app, l'idioma és el del sistema, i el selector de la barra superior el canvia.
- Cap text fix de les pantalles queda fora dels fitxers `.arb`.

## Boundaries

- Non-goal: traduir els motius de rebuig del servidor dins d'aquesta èpica; es fa a epic-accions-arees, quan apareixen.
- Non-goal: idiomes diferents de ca, es i en.
- Non-goal: traduir els ids que envia el servidor (`building`, `hall`, `D3`...); es mostren tal com arriben.

## References

- parent — docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md, section Notes
- prd — docs/prd.md, section E02: Idiomes
- deferred — docs/initiative-fita3-app-flutter/deferred-work.md, tooltip "Back" de la història 1.2
- decisions — docs/decisions.md, section 6. Usabilitat

## Notes

- Decision (2026-12-19): OQ-1 resolta a la iniciativa — idioma per defecte el del sistema, més un selector d'idioma a la barra superior de l'app.
- Decision (2026-12-19): E02 es refina sense prd-epic; la iniciativa, decisions i les respostes de l'usuari ja fixen el comportament.
- Decision (2026-12-19, usuari): si l'idioma del sistema no és ca, es ni en, l'app es mostra en anglès.
- Decision (2026-12-19, usuari): el selector mostra el codi de l'idioma actual (CA, ES, EN) i, en prémer-lo, un menú amb els tres idiomes.
- Decision (2026-12-19, usuari): el tooltip "Back" pendent de deferred-work.md entra a la història 1 (E02-REQ-07).
- Decision (2026-12-19, usuari): la història 1 substitueix el fitxer únic de textos d'E01 pels `.arb`.
- Decision (2026-12-19, confirmada per l'usuari): el menú del selector mostra cada idioma pel seu propi nom: "Català", "Español", "English".
- Decision (2026-12-19, confirmada per l'usuari): l'idioma triat no es desa; en reiniciar, l'app torna a l'idioma del sistema.
