---
id: 2
type: story
title: "L'Ana veu quan totes les portes d'un espai estan bloquejades o desbloquejades"
parent: epic-accions-arees
covers: [E04-REQ-14, E04-REQ-15, E04-REQ-16, E04-REQ-17, E04-REQ-18]
okrs: [OKR-1]
invariants: [INV-3, INV-4, INV-9]
context: [docs/decisions.md]
after: ['1.3']
refined: true
hitl: false
risk: low
---

# L'Ana veu quan totes les portes d'un espai estan bloquejades o desbloquejades

## Description

A la pantalla de portes, l'Ana veu sempre un resum de quantes portes de l'espai estan bloquejades, i quan ho són totes o cap està bloquejada (totes desbloquejades) ho llegeix directament. Es calcula amb les portes que l'app ja rep, sense tocar el servidor; les particions queden fora.

## Requirements

- **E04-REQ-14 (OKR-1) — Resum d'espai:** WHILE la pantalla de portes mostra un espai amb portes, l'app shall mostrar «X de N bloquejades», amb X les portes `locked`.
- **E04-REQ-15 (OKR-1) — Totes bloquejades:** IF X és igual a N, THEN l'app shall mostrar «Totes les portes bloquejades» en lloc del resum.
- **E04-REQ-15 (INV-4) — Aspecte de bloquejada:** WHILE l'app mostra «Totes les portes bloquejades», l'app shall dibuixar-ho amb la icona i el color de l'estat `locked`.
- **E04-REQ-16 (OKR-1) — Totes desbloquejades:** IF totes les portes són `unlocked`, THEN l'app shall mostrar «Totes les portes desbloquejades» en lloc del resum.
- **E04-REQ-16 (INV-4) — Aspecte de desbloquejada:** WHILE l'app mostra «Totes les portes desbloquejades», l'app shall dibuixar-ho amb la icona i el color de l'estat `unlocked`.
- **E04-REQ-17 — Espai sense portes:** IF un espai no té portes, THEN l'app shall mostrar el missatge d'espai sense portes i cap indicador.
- **E04-REQ-18 — Indicador viu:** WHEN el refresc de l'espai porta estats nous, l'app shall actualitzar l'indicador amb la llista nova.
- **E04-REQ-18 (INV-3) — Traduït:** l'app shall mostrar l'indicador en l'idioma triat.
- **E04-REQ-18 — Només espais:** l'app shall deixar la pantalla de particions sense cap indicador d'estat de portes.

## Invariants & Boundaries

- Binding invariants: `INV-3` (text traduïble), `INV-4` (estat coherent), `INV-9` (servidor intacte)
- Must not change: el servidor Java ni el JSON de `get_children`; l'excepció opcional de decisions §7 no es fa servir.
- Must not change: la llista de portes, el seu estat, el refresc i les accions de les històries 1.3 i 3.1.
- Must not change: `StatefulWidget` + `setState` + `FutureBuilder` sense gestors d'estat, `logger` en lloc de `print`, comentaris en català (decisions §4, §8).
- Textos nous: als tres `.arb`; la icona i el color vénen del mateix lloc que l'estat de la porta, sense duplicar-los.
- Fora d'aquesta història: indicador a les particions, dreceres i qualsevol acció.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-14 | Espai amb tres portes, una `locked` | «1 de 3 bloquejades» | Test de widgets |
| E04-REQ-14 | Dues `locked` i una `unlocked_shortly` | «2 de 3 bloquejades» | Test de widgets |
| E04-REQ-15 | Tres portes `locked` | «Totes les portes bloquejades» amb cadenat tancat vermell | Test de widgets |
| E04-REQ-16 | Tres portes `unlocked` | «Totes les portes desbloquejades» amb cadenat obert verd | Test de widgets |
| E04-REQ-16 | Dues `unlocked` i una `propped` | «0 de 3 bloquejades» | Test de widgets |
| E04-REQ-17 | `exterior`, sense portes | Missatge d'espai sense portes i cap indicador | Test de widgets |
| E04-REQ-18 | Refresc que passa una porta de `unlocked` a `locked` | L'indicador canvia sense reiniciar | Test de widgets amb `MockClient` |
| E04-REQ-18 | Indicador en ca, es i en | Text traduït | Test de widgets |
| E04-REQ-18 | Pantalla de `ground_floor` | Cap indicador | Test de widgets |
| INV-9 | `git diff` de `src/` | Cap canvi | Revisió |

Verify: amb el servidor i el simulador engegats, l'Ana veu `room1` amb «Totes les portes desbloquejades»; bloqueja `room1` des del simulador i, en menys de 5 s, l'app mostra «Totes les portes bloquejades».

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-accions-arees/epic-accions-arees.md, section Requirements
- prd — docs/prd.md, section Abast i fora d'abast (extra, nota A)
- decisions — docs/decisions.md, section 6. Usabilitat
- decisions — docs/decisions.md, section 7. Canvis al servidor Java
- sibling — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-l-ana-veu-l-estat-de-cada-porta-i-els-canvis-del-simulador.md

## Notes

- Decision (2026-12-19, usuari): només per a la pantalla d'espais; l'indicador de les particions i el camp nou del servidor queden aparcats.
- Decision (2026-12-19, usuari): sempre es mostra un resum; «totes» és el cas X igual a N, i «totes desbloquejades» el cas de totes `unlocked`.
- Decision (2026-12-19): una barreja amb `unlocked_shortly` o `propped` no compta com a desbloquejada; es veu com «X de N bloquejades».
- Decision (2026-12-19): sense UX propi, l'indicador va a sobre de la llista de portes de `ScreenSpace`; la 4.1 i la 3.1 toquen el mateix fitxer, per això s'ordena després d'elles (carril compartit).
