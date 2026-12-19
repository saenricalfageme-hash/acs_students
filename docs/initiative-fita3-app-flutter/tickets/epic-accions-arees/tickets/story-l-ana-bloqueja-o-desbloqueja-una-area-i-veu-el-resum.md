---
id: 1
type: story
title: "L'Ana bloqueja o desbloqueja una àrea i veu el resum"
parent: epic-accions-arees
covers: [E04-REQ-01, E04-REQ-02, E04-REQ-03, E04-REQ-04, E04-REQ-05, E04-REQ-06, E04-REQ-07, E04-REQ-08, E04-REQ-09, E04-REQ-10, E04-REQ-11, E04-REQ-12, E04-REQ-13]
okrs: [OKR-1, OKR-3]
invariants: [INV-1, INV-2, INV-3, INV-5, INV-6, INV-7, INV-8]
context: [docs/decisions.md, docs/initiative-fita3-app-flutter/tickets/epic-accions-portes/tickets/story-l-ana-actua-sobre-una-porta-i-veu-el-resultat.md]
after: ['3.1', '1.4']
refined: true
hitl: false
risk: high
---

# L'Ana bloqueja o desbloqueja una àrea i veu el resum

## Description

L'Ana bloqueja o desbloqueja una partició o un espai amb botons d'icona, i veu un indicador mentre espera. En acabar veu el resum «X de N» i, si alguna porta no ha canviat, quines són i per què.

## Requirements

Botons (INV-2, INV-3):

- **E04-REQ-01 — Botons a la fila:** l'app shall mostrar a cada fila de partició i d'espai de la pantalla d'àrees un botó de bloquejar i un de desbloquejar.
- **E04-REQ-02 — Botons a la barra:** l'app shall mostrar els mateixos dos botons a la barra superior de les pantalles d'àrees i de portes, per a l'àrea que s'hi veu.
- **E04-REQ-02 — Arrel:** l'app shall oferir els dos botons també a la barra de la pantalla de `ROOT`.
- **E04-REQ-03 — Icones:** l'app shall dibuixar bloquejar amb cadenat tancat i desbloquejar amb cadenat obert, com als botons de porta.
- **E04-REQ-03 (INV-3) — Tooltip traduït:** WHEN l'Ana deixa el cursor sobre un botó d'àrea, l'app shall mostrar-ne el tooltip en l'idioma triat.
- **E04-REQ-03 — Sense text:** l'app shall mostrar cada botó d'àrea només amb la icona, sense etiqueta de text visible.
- **E04-REQ-03 — Sempre actius:** WHILE no hi ha cap acció en curs, l'app shall mantenir actius els dos botons de cada àrea.

Petició (INV-5, INV-8):

- **E04-REQ-04 — Petició area:** WHEN l'Ana prem un botó d'àrea, l'app shall enviar `area` amb la credencial 11343, l'acció (`lock` o `unlock`), la data i l'id de l'àrea.
- **E04-REQ-04 (INV-8) — Data de 24 hores:** WHEN l'app envia una acció d'àrea a les 15:05, l'app shall posar `datetime` a `yyyy-MM-ddT15:05`.

Espera (INV-6):

- **E04-REQ-05 (OKR-3) — Indicador d'espera:** WHILE una acció d'àrea espera resposta, l'app shall mostrar un indicador de càrrega al lloc dels botons que l'han llançada.
- **E04-REQ-05 (OKR-3) — Botons desactivats:** WHILE una acció d'àrea espera resposta, l'app shall desactivar tots els botons d'acció de la pantalla, també els de portes.
- **E04-REQ-05 — Refresc aturat:** WHILE una acció d'àrea espera resposta, l'app shall deixar de llançar refrescos periòdics i refrescos en tornar enrere.
- **E04-REQ-05 — Indicador visible:** WHILE una acció d'àrea espera resposta, l'app shall mantenir l'indicador visible encara que el temporitzador de refresc s'activi.

Resultat (INV-1):

- **E04-REQ-06 (OKR-1) — Resum:** WHEN el servidor respon, l'app shall mostrar «X de N», amb N les portes de `requestsDoors` i X les que tornen l'estat demanat.
- **E04-REQ-06 — Estat demanat:** l'app shall comptar una porta com a feta quan el seu `state` és `locked` per a `lock` o `unlocked` per a `unlock`.
- **E04-REQ-06 — Per l'estat, no per `authorized`:** l'app shall comptar una porta com a feta només pel `state` de la resposta, encara que `authorized` sigui `true`.
- **E04-REQ-07 — Tot fet:** IF X és igual a N, THEN l'app shall mostrar el resum en un missatge temporal.
- **E04-REQ-08 (OKR-1) — A mitges:** IF X és menor que N, THEN l'app shall mostrar un diàleg amb el resum i la llista de les portes que han fallat.
- **E04-REQ-08 — Cap feta:** IF X és 0 i N és més gran que 0, THEN l'app shall mostrar el mateix diàleg amb totes les portes a la llista.
- **E04-REQ-08 — Diàleg tancable:** WHEN l'Ana prem el botó del diàleg, l'app shall tancar-lo.
- **E04-REQ-09 (OKR-2) — Motiu conegut:** WHEN una porta fallada té un motiu dels cinc coneguts del servidor, l'app shall mostrar-lo en l'idioma triat.
- **E04-REQ-09 — Motiu desconegut:** IF un motiu no és cap dels cinc coneguts, THEN l'app shall mostrar-lo tal com arriba del servidor.
- **E04-REQ-09 — Diversos motius:** WHEN una porta fallada té diversos `reasons`, l'app shall mostrar-los tots a la seva línia.
- **E04-REQ-09 — Bloqueig d'una porta oberta:** IF una porta oberta no queda bloquejada i no té `reasons`, THEN l'app shall mostrar el text traduït «No s'ha pogut bloquejar: la porta és oberta».
- **E04-REQ-09 — Sense motiu, altres casos:** IF una porta fallada té `reasons` buit i no és el cas anterior, THEN l'app shall mostrar l'estat i l'obertura que el servidor n'ha tornat.
- **E04-REQ-10 — Àrea sense portes:** IF `requestsDoors` és buit, THEN l'app shall mostrar un missatge temporal que l'àrea no té portes.
- **E04-REQ-11 (INV-7) — Error de xarxa:** IF el servidor no respon, triga més de 15 s o no respon 200, THEN l'app shall mostrar un missatge d'error llegible.
- **E04-REQ-11 — Després d'error:** IF una acció d'àrea falla per error de xarxa, THEN l'app shall mantenir l'últim estat conegut i reactivar els botons.
- **E04-REQ-12 — Estat nou:** WHEN el servidor respon a una acció d'àrea, l'app shall tornar a demanar `get_children` de l'àrea de la pantalla.

Mesura (decisions §5):

- **E04-REQ-13 (OKR-3) — Cronometratge:** WHEN una petició `area` acaba, l'app shall registrar al log el tipus, l'àrea, els ms i el codi de resposta.
- **E04-REQ-13 — Petició fallida:** IF una petició `area` falla, THEN l'app shall registrar-ne igualment el tipus, l'àrea i els ms.

## Invariants & Boundaries

- Binding invariants: `INV-1` (el servidor decideix), `INV-2` (prevenció d'errors només visual), `INV-3` (text traduïble), `INV-5` (xarxa en un sol lloc), `INV-6` (espera visible), `INV-7` (error llegible), `INV-8` (hora correcta)
- Must not change: el servidor Java (INV-9); la petició `area` ja existeix.
- Must not change: navegació, Home, estat de les portes, refresc, accions de porta i idiomes de les històries 1.2, 1.3, 2.1 i 3.1.
- Must not change: `StatefulWidget` + `setState` + `FutureBuilder` sense gestors d'estat, `logger` en lloc de `print`, comentaris en català (decisions §4, §8).
- Reutilitza el mecanisme d'acció en curs de la 3.1 (una sola acció per pantalla, guardada fora del `FutureBuilder`); no se'n fa un de paral·lel.
- Textos nous, també el resum i els títols del diàleg: als tres `.arb` (INV-3).
- Fora d'aquesta història: l'indicador «totes bloquejades» (història 2), traduir motius nous i `unlock_shortly`.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-01 | Pantalla de `building` | Cada fila té cadenat tancat i cadenat obert; sense text | Test de widgets |
| E04-REQ-02 | Pantalles de `ROOT`, `ground_floor` i `hall` | Els dos botons a la barra de les tres | Test de widgets |
| E04-REQ-03 | Tooltips en ca, es i en | Textos traduïts; cap text visible al botó | Test de widgets |
| E04-REQ-04 | Prémer bloquejar a `ground_floor` | Una petició `area?credential=11343&action=lock&datetime=…&areaId=ground_floor` | Test de widgets amb `MockClient` |
| E04-REQ-04 | Hora simulada 15:05 | `datetime` acaba en `T15:05` | Test unitari de `date_utils` |
| E04-REQ-05 | Resposta endarrerida 5 s | Indicador al lloc dels botons i cap botó actiu, de portes tampoc | Test de widgets amb temps simulat |
| E04-REQ-05 | Passen 6 s amb l'acció en curs | Cap `get_children` periòdic nou; l'indicador continua | Test de widgets amb temps simulat |
| E04-REQ-06 | Tres portes tornen `locked` | Missatge «3 de 3 bloquejades» | Test de widgets amb `MockClient` |
| E04-REQ-06 | Porta `authorized: true` amb `state` `unlocked` i `closed: false` | No compta com a bloquejada | Test unitari |
| E04-REQ-08 | Cinc portes, una `unlocked` oberta sense `reasons` | Diàleg «4 de 5 bloquejades» i la porta amb «No s'ha pogut bloquejar: la porta és oberta» | Test de widgets amb `MockClient` |
| E04-REQ-09 | Porta fallada sense `reasons` i `closed: true`, o amb `unlock` | L'estat i l'obertura que torna el servidor, no el text de porta oberta | Test de widgets |
| E04-REQ-09 | El text de porta oberta, en ca, es i en | «No s'ha pogut bloquejar: la porta és oberta», «No se ha podido bloquear: la puerta está abierta», «Could not lock: the door is open» | Test de widgets |
| E04-REQ-08 | Cap porta `locked` | Diàleg «0 de 5 bloquejades» amb cinc portes | Test de widgets amb `MockClient` |
| E04-REQ-09 | Porta amb els cinc motius coneguts, en ca, es i en | Cada motiu en l'idioma triat | Test de widgets |
| E04-REQ-09 | Motiu `Door jammed` | Es mostra `Door jammed` | Test de widgets |
| E04-REQ-10 | `requestsDoors: []` | Missatge que l'àrea no té portes | Test de widgets amb `MockClient` |
| E04-REQ-11 | Resposta 500, sense resposta i més de 15 s | Missatge d'error, estat anterior i botons actius | Test de widgets amb `MockClient` |
| E04-REQ-12 | Resposta correcta | Petició nova de `get_children` de l'àrea de la pantalla | Test de widgets amb `MockClient` |
| E04-REQ-13 | `area` amb 200 i una amb error | Una línia de log per petició amb tipus, àrea, ms i codi | Test unitari amb `logger` capturat |
| INV-5 | Cerca d'URL, `http.` i `11343` a `lib/` | Només a `lib/core/` | `grep` |

Verify: amb el servidor engegat, `D3` oberta des del simulador i l'Ana bloqueja `ground_floor`: veu el diàleg «N−1 de N bloquejades» i `D3` amb «No s'ha pogut bloquejar: la porta és oberta»; en tancar-lo, les altres portes surten bloquejades.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-accions-arees/epic-accions-arees.md, section Requirements
- prd — docs/prd.md, section E04: Accions sobre àrees
- decisions — docs/decisions.md, section 6. Usabilitat
- decisions — docs/decisions.md, section 5. Mesures
- sibling — docs/initiative-fita3-app-flutter/tickets/epic-accions-portes/tickets/story-l-ana-actua-sobre-una-porta-i-veu-el-resultat.md
- server — src/baseNoStates/requests/RequestArea.java, `answerToJson`

## Notes

- Decision (2026-12-19, usuari): el servidor respon `authorized: true` encara que no pugui executar l'acció (una porta oberta no es bloqueja i `reasons` queda buit). Es compta pel `state` de la resposta i no per `authorized` (E04-REQ-06).
- Decision (2026-12-19, usuari): una porta no bloquejada, oberta i sense motiu mostra el text traduït «No s'ha pogut bloquejar: la porta és oberta» (E04-REQ-09), tal com suggereix l'enunciat.
- Decision (2026-12-19, usuari): botons a cada fila d'àrea i a la barra, SnackBar si tot va bé i diàleg si falla alguna porta; criteris de botons, espera i errors com a la 3.1.
- Decision (2026-12-19): sense estat d'àrea al client, els dos botons sempre són actius; el servidor decideix (INV-1, INV-2).
- Decision (2026-12-19): la història depèn de la 3.1 (patró d'acció, espera i `ReaderResult`) i de la 1.4 (les files de `ScreenPartition` ja separades en seccions, per no tocar-les dues vegades).
- Risc alt, comprovació addicional: provar-ho amb el servidor real i una porta oberta; un mock no mostra que `authorized` és `true` quan la porta no es bloqueja.
- Fitxers que decisions §3 assigna a la història: `features/areas/area_actions.dart`; la petició va a `core/api_client.dart`.
