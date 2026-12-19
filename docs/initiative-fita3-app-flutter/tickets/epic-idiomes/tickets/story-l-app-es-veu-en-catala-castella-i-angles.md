---
id: 1
type: story
title: "L'app es veu en català, castellà i anglès"
parent: epic-idiomes
covers: [E02-REQ-01, E02-REQ-02, E02-REQ-03, E02-REQ-04, E02-REQ-05, E02-REQ-06, E02-REQ-07, E02-REQ-08]
okrs: [OKR-2]
invariants: [INV-3]
context: [docs/decisions.md, docs/initiative-fita3-app-flutter/deferred-work.md]
after: ['1.3']
refined: true
hitl: false
risk: low
---

# L'app es veu en català, castellà i anglès

## Description

Tots els textos fixos de l'app, també els dels estats de porta de la història 1.3, passen del fitxer únic de textos d'E01 a fitxers `.arb` en ca, es i en. L'app s'obre en l'idioma del sistema, o en anglès si no és cap dels tres, i l'Ana el canvia amb un selector a la barra superior.

## Requirements

- **E02-REQ-01 (OKR-2) — Tres idiomes:** l'app shall llegir tots els textos fixos dels fitxers `.arb` de català, castellà i anglès de `lib/l10n/`.
- **E02-REQ-01 — Sense fitxer antic:** l'app shall deixar de fer servir el fitxer únic de textos d'E01, que els `.arb` substitueixen.
- **E02-REQ-02 — Idioma inicial:** WHEN l'app s'obre amb el sistema en català, castellà o anglès, l'app shall mostrar-se en aquell idioma.
- **E02-REQ-03 — Idioma de reserva:** IF l'idioma del sistema no és català, castellà ni anglès, THEN l'app shall mostrar-se en anglès.
- **E02-REQ-04 — Selector visible:** l'app shall mostrar a la barra superior de la pantalla d'àrees i de la de portes el codi de l'idioma actual.
- **E02-REQ-04 — Codis:** l'app shall mostrar al selector el codi CA, ES o EN, segons l'idioma actual.
- **E02-REQ-04 — Selector en càrrega i error:** l'app shall mostrar el selector també mentre una pantalla carrega i quan mostra el missatge de connexió.
- **E02-REQ-05 — Menú d'idiomes:** WHEN l'Ana prem el selector, l'app shall obrir un menú amb català, castellà i anglès.
- **E02-REQ-05 — Canvi d'idioma:** WHEN l'Ana tria un idioma al menú, l'app shall mostrar tots els textos en aquell idioma sense reiniciar.
- **E02-REQ-06 — Idioma mantingut:** WHEN l'Ana navega a una altra pantalla o prem Home, l'app shall mantenir l'idioma triat.
- **E02-REQ-07 — Textos de Material:** l'app shall mostrar el tooltip de la fletxa enrere en l'idioma triat: "Enrere", "Atrás" o "Back".
- **E02-REQ-08 (OKR-2) — Estats traduïts:** l'app shall mostrar en l'idioma triat el text de cada estat de porta i d'oberta o tancada.

## Invariants & Boundaries

- Binding invariants: `INV-3` (text traduïble)
- Must not change: el comportament de les històries 1.2 i 1.3 (navegació, Home, estat de les portes, refresc); només canvia d'on surten els textos.
- Must not change: el servidor Java; els ids que envia (`building`, `hall`, `D3`...) i el títol "ACS" es mostren igual en els tres idiomes.
- Must not change: `StatefulWidget` + `setState` sense gestors d'estat, `logger` en lloc de `print`, comentaris en català (decisions §4, §8).
- Fora d'aquesta història: traduir els motius de rebuig del servidor (epic-accions-arees) i desar l'idioma triat entre execucions.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E02-REQ-01 | Cerca a `lib/` de literals de text visible fora de `lib/l10n/` | Cap text visible fix fora dels `.arb` (excepte "ACS" i els ids del servidor) | `grep` i revisió |
| E02-REQ-01 | Claus dels tres `.arb` | Els tres fitxers tenen les mateixes claus | `flutter gen-l10n` sense avisos de claus que falten |
| E02-REQ-02 | Idioma del dispositiu `es` | Textos en castellà i selector ES | Test de widgets |
| E02-REQ-03 | Idioma del dispositiu `fr` | Textos en anglès i selector EN | Test de widgets |
| E02-REQ-05 | Triar EN al menú a la pantalla de `hall` | "Locked", "Closed"... en anglès, sense tornar a obrir l'app | Test de widgets |
| E02-REQ-06 | Triar ES, entrar a `ground_floor` i prémer Home | L'arrel i `ground_floor` en castellà | Test de widgets |
| E02-REQ-04 | Servidor aturat, idioma ca | Missatge de connexió en català i selector CA visible | Test de widgets amb `MockClient` |
| E02-REQ-07 | Tooltip de la fletxa enrere en ca, es i en | "Enrere", "Atrás", "Back" | Test de widgets |
| E02-REQ-08 | Porta `propped` i oberta en ca, es i en | Text de l'estat i "Oberta" traduïts als tres idiomes | Test de widgets |

Verify: amb el servidor engegat i Chrome en català, l'Ana obre l'app en català; tria EN al selector i l'arrel, `hall` i el tooltip de la fletxa enrere passen a l'anglès; prem Home i l'app continua en anglès.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-idiomes/epic-idiomes.md, section Requirements
- decisions — docs/decisions.md, section 3. Estructura del projecte Flutter
- decisions — docs/decisions.md, section 6. Usabilitat
- deferred — docs/initiative-fita3-app-flutter/deferred-work.md, tooltip "Back" de la història 1.2
- sibling — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-l-ana-veu-l-estat-de-cada-porta-i-els-canvis-del-simulador.md

## Notes

- Decision (2026-12-19, usuari): idioma de reserva anglès, selector amb el codi de l'idioma i menú, i el tooltip "Back" dins d'aquesta història, tal com consten a les Notes de l'èpica.
- Decision (2026-12-19, usuari): els `.arb` substitueixen `acs_app/lib/l10n/texts.dart`; els noms dels fitxers són els de decisions §3 (`app_ca.arb`, `app_es.arb`, `app_en.arb`).
- Decision (2026-12-19, confirmada per l'usuari): el menú mostra cada idioma pel seu propi nom: "Català", "Español", "English".
- Decision (2026-12-19, confirmada per l'usuari): l'idioma triat no es desa; en reiniciar, l'app torna a l'idioma del sistema.
