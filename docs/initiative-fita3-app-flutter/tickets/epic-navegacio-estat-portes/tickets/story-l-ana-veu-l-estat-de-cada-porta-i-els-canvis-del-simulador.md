---
id: 3
type: story
title: "L'Ana veu l'estat de cada porta i els canvis del simulador"
parent: epic-navegacio-estat-portes
covers: [E01-REQ-09, E01-REQ-10, E01-REQ-11, E01-REQ-12, E01-REQ-14]
okrs: [OKR-1, OKR-2]
invariants: [INV-3, INV-4, INV-7]
context: [docs/decisions.md, docs/tutorial_acs_md.md]
after: [2]
refined: true
hitl: false
risk: low
---

# L'Ana veu l'estat de cada porta i els canvis del simulador

## Description

A la pantalla de portes, cada porta mostra el seu estat, si és oberta o tancada i d'on a on porta, amb icona, color i text. Les dues pantalles tornen a demanar les dades en tornar-hi i cada 5 s, perquè els canvis fets al simulador es vegin sense reiniciar l'app.

## Requirements

- **E01-REQ-09 (OKR-2) — Estat amb icona:** l'app shall mostrar a cada porta la icona de la taula de decisions §6 corresponent al seu estat.
- **E01-REQ-09 (OKR-2) — Estat amb color:** l'app shall mostrar la icona de l'estat de cada porta amb el color de la taula de decisions §6.
- **E01-REQ-09 (OKR-2) — Estat amb text:** l'app shall mostrar a cada porta el text del seu estat: "Bloquejada", "Desbloquejada", "Desbloquejada uns segons" o "Oberta massa estona".
- **E01-REQ-09 — Sense identificadors:** l'app shall mostrar l'estat de cada porta sense els identificadors `locked`, `unlocked`, `unlocked_shortly` ni `propped`.
- **E01-REQ-10 — Oberta o tancada:** l'app shall mostrar a cada porta una icona de porta oberta o de porta tancada segons el camp `closed`.
- **E01-REQ-10 — Text d'oberta o tancada:** l'app shall mostrar a cada porta el text "Oberta" o "Tancada" segons el camp `closed`.
- **E01-REQ-14 — D'on a on:** l'app shall mostrar a cada porta el text `fromSpace → toSpace` amb els ids dels espais que envia el servidor.
- **E01-REQ-14 — Espai absent:** IF el servidor no envia `fromSpace` o `toSpace` d'una porta, THEN l'app shall mostrar la porta sense el text d'origen i destinació.
- **E01-REQ-11 — Refresc en tornar:** WHEN l'Ana torna enrere a una pantalla d'àrees o de portes, l'app shall tornar a demanar `get_children` d'aquella àrea.
- **E01-REQ-12 — Refresc periòdic:** WHILE una pantalla d'àrees o de portes és la pantalla visible, l'app shall demanar `get_children` d'aquella àrea cada 5 s.
- **E01-REQ-12 — Només la visible:** WHILE una pantalla queda tapada per una altra o tancada, l'app shall deixar de demanar-ne les dades periòdicament.
- **E01-REQ-12 — Sense parpelleig:** WHILE un refresc periòdic és en curs, l'app shall continuar mostrant la llista anterior en lloc de l'indicador de càrrega.
- **E01-REQ-12 — Sense peticions acumulades:** IF arriba el moment d'un refresc periòdic i l'anterior encara no ha respost, THEN l'app shall saltar-se aquest refresc.
- **INV-7 — Error en refrescar:** IF un refresc falla després d'haver mostrat la llista, THEN l'app shall mantenir la llista anterior i mostrar el missatge de connexió.

## Invariants & Boundaries

- Binding invariants: `INV-3` (text traduïble), `INV-4` (estat coherent), `INV-7` (error llegible)
- Must not change: el servidor Java; `fromSpace` i `toSpace` ja arriben al JSON de `get_children` d'un espai.
- Must not change: navegació, Home, fletxa enrere, icones de tipus i missatge d'espai sense portes de la història 2.
- Must not change: noms del tutorial, `StatefulWidget` + `setState` + `FutureBuilder` sense gestors d'estat, `logger` en lloc de `print`, comentaris en català (decisions §4, §8).
- Textos: els nous van al mateix lloc únic de textos de la història 2, perquè la història 2.1 els passi als `.arb` (INV-3).
- Fora d'aquesta història: accions sobre portes (epic-accions-portes), indicador "totes bloquejades/desbloquejades" (epic-accions-arees) i traduccions (epic-idiomes).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-09 | Porta amb `state` `locked`, `unlocked`, `unlocked_shortly` i `propped` | Cadenat tancat vermell "Bloquejada"; cadenat obert verd "Desbloquejada"; rellotge taronja "Desbloquejada uns segons"; avís ambre "Oberta massa estona" | Test de widgets |
| E01-REQ-09 | Les quatre files anteriors | Cap text visible conté `locked`, `unlocked`, `unlocked_shortly` ni `propped` | Test de widgets |
| E01-REQ-10 | `closed: true` i `closed: false` | Porta tancada "Tancada"; porta oberta "Oberta" | Test de widgets |
| E01-REQ-14 | JSON real de `get_children?hall` | `D3` mostra `exterior → hall` i `D4` mostra `stairs → hall` | Test unitari de `tree.dart` i test de widgets |
| E01-REQ-14 | Porta sense `fromSpace` | La porta es mostra sense text d'origen i destinació, sense error | Test unitari de `tree.dart` |
| E01-REQ-11 | Entrar a `hall` i tornar enrere a `ground_floor` | Es fa una petició nova de `get_children?ground_floor` | Test de widgets amb `MockClient` |
| E01-REQ-12 | Pantalla de `hall` oberta 10 s | Dues peticions noves de `get_children?hall`, sense indicador de càrrega entre elles | Test de widgets amb temps simulat |
| E01-REQ-12 | `ground_floor` tapada per `hall` durant 10 s | Cap petició periòdica de `ground_floor` | Test de widgets amb temps simulat |
| E01-REQ-12 | El refresc tarda més de 5 s | No s'envia cap altra petició fins que respon | Test de widgets amb temps simulat |
| INV-7 | El refresc periòdic retorna error | La llista anterior continua visible amb el missatge de connexió | Test de widgets amb `MockClient` |
| INV-4 | Mateix estat a dues portes de pantalles diferents | Mateixa icona, color i text | Revisió: un sol component dibuixa l'estat |

Verify: amb el servidor i el simulador engegats, l'Ana obre `hall` i veu `D3` "Desbloquejada", "Tancada" i `exterior → hall`; es bloqueja `D3` des del simulador i, en menys de 5 s, l'app la mostra "Bloquejada" amb el cadenat vermell, sense reiniciar.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/epic-navegacio-estat-portes.md, section Requirements
- decisions — docs/decisions.md, section 6. Usabilitat
- decisions — docs/decisions.md, section 3. Estructura del projecte Flutter
- decisions — docs/decisions.md, section 4. Patrons i decisions de codi
- tutorial — docs/tutorial_acs_md.md, section 5.2 Automatic refresh
- tutorial — docs/tutorial_acs_md.md, section 5.3 Redraw versus re-create

## Notes

- Decision (2026-12-19, usuari): textos dels estats i refresc cada 5 s, tal com consten a les Notes de l'èpica.
- Decision (2026-12-19, usuari): la història mostra també `fromSpace → toSpace` (E01-REQ-14).
- Decision (2026-12-19): sense disseny d'UX propi, la disposició de la fila de porta segueix el tutorial i decisions §6; el component de l'estat és el `door_state_badge.dart` de decisions §3.
