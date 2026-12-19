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
refined: false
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

## Done when

- Canviant l'idioma, totes les pantalles d'E01 queden traduïdes en ca, es i en (OKR-2 Bé, INV-3).
- En obrir l'app, l'idioma és el del sistema, i el selector de la barra superior el canvia.
- Cap text fix de les pantalles queda fora dels fitxers `.arb`.

## Boundaries

- Non-goal: traduir els motius de rebuig del servidor dins d'aquesta èpica; es fa a epic-accions-arees, quan apareixen.
- Non-goal: idiomes diferents de ca, es i en.

## References

- parent — docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md, section Notes
- prd — docs/prd.md, section E02: Idiomes
- decisions — docs/decisions.md, section 6. Usabilitat

## Notes

- Decision (2026-12-19): OQ-1 resolta a la iniciativa — idioma per defecte el del sistema, més un selector d'idioma a la barra superior de l'app.
