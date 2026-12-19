---
type: epic
title: "Accions sobre àrees"
parent: initiative-fita3-app-flutter
covers: [CAP-5, CAP-6, CAP-2]
okrs: [OKR-1, OKR-3]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7, INV-8, INV-9]
sources:
  - docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md
  - docs/prd.md
  - docs/decisions.md
companions: []
after: [epic-navegacio-estat-portes, epic-accions-portes]
refined: true
risk: high
---

# Accions sobre àrees

## Description

L'Ana bloqueja o desbloqueja una partició o un espai sencer i veu un resum ("3 de 5 bloquejades") i les portes que han fallat, amb el motiu. És l'èpica més incerta pel bloqueig a mitges ([PRD, E04](../../../prd.md#e04-accions-sobre-àrees)).

## Outcome

L'Ana bloqueja una planta sencera i sap exactament quines portes no s'han bloquejat i per què (OKR-1 Correcte).

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 — Cobertura de l'enunciat | Punts de la graella que funcionen a la demo contra el servidor real | Només hi ha la navegació del tutorial | Tots els punts de la B, inclòs el resum del bloqueig d'àrea a mitges | B, i a més l'indicador "totes bloquejades/desbloquejades" a la pantalla d'espai | També l'indicador a les particions i les dreceres a recents i a portes obertes massa estona | Llista de comprovació a la demo final | 1, 2 |
| OKR-3 — Resposta durant el retard | Accions que mostren indicador de càrrega i desactiven el botó amb `Thread.sleep(5000)` | 0 (l'usuari no veu cap canvi) | 100% de les accions sobre portes | 100% de les accions sobre portes i àrees | Taula d'abans i després a `docs/mesures.md` amb el temps mitjà per tipus de petició | Experiment de la sessió 8 | 1 |

## Invariants

- **INV-1 — El servidor decideix:** l'app shall mostrar el resultat de cada acció només a partir de la resposta del servidor.
- **INV-2 — Prevenció d'errors només visual:** l'app shall desactivar els botons que no tenen sentit segons l'estat mostrat, sense deduir el resultat de l'acció.
- **INV-3 — Text traduïble:** cada text visible per a l'usuari shall passar per l'i18n (ca, es, en).
- **INV-6 — Espera visible:** IF una petició al servidor és en curs, THEN l'app shall mostrar un indicador de càrrega i desactivar l'acció que l'ha llançada.
- **INV-7 — Error llegible:** IF el servidor no respon o respon amb error, THEN l'app shall mostrar un missatge llegible i mantenir l'últim estat conegut.
- **INV-8 — Hora correcta:** l'app shall enviar la data i hora en format `yyyy-MM-ddTHH:mm`, de 24 hores.
- **INV-9 — Servidor intacte:** el canvi al servidor Java shall limitar-se als quatre punts de decisions §7, més l'excepció opcional de l'indicador de particions.

## Requirements

Botons (mateix patró que les portes d'epic-accions-portes: botons d'icona amb tooltip, una sola acció alhora):

- **E04-REQ-01 — Botons a la fila:** l'app shall mostrar a cada fila de partició i d'espai de la pantalla d'àrees un botó de bloquejar i un de desbloquejar.
- **E04-REQ-02 — Botons a la barra:** l'app shall mostrar els mateixos dos botons a la barra superior de la pantalla d'àrees i de la de portes, per a l'àrea que s'hi veu.
- **E04-REQ-03 (INV-3) — Icona i tooltip:** l'app shall dibuixar els botons només amb icona (cadenat tancat i cadenat obert) i tooltip traduït, sense text visible.

Petició i espera (INV-6, INV-8):

- **E04-REQ-04 — Petició area:** WHEN l'Ana prem un botó d'àrea, l'app shall enviar `area` amb la credencial 11343, l'acció (`lock` o `unlock`), la data i l'id de l'àrea.
- **E04-REQ-05 (OKR-3) — Indicador d'espera:** WHILE una acció d'àrea espera resposta, l'app shall mostrar un indicador de càrrega al lloc dels botons que l'han llançada.
- **E04-REQ-05 (OKR-3) — Botons desactivats:** WHILE una acció d'àrea espera resposta, l'app shall desactivar tots els botons d'acció de la pantalla, també els de portes.
- **E04-REQ-05 — Refresc aturat:** WHILE una acció d'àrea espera resposta, l'app shall deixar de llançar refrescos periòdics i refrescos en tornar enrere.

Resultat (INV-1):

- **E04-REQ-06 (OKR-1) — Resum:** WHEN el servidor respon, l'app shall mostrar «X de N», amb N les portes de `requestsDoors` i X les que tornen l'estat demanat (`locked` o `unlocked`).
- **E04-REQ-06 — Per l'estat, no per `authorized`:** l'app shall comptar una porta com a feta només pel `state` de la resposta, encara que `authorized` sigui `true`.
- **E04-REQ-07 — Tot fet:** IF X és igual a N, THEN l'app shall mostrar el resum en un missatge temporal.
- **E04-REQ-08 (OKR-1) — A mitges:** IF X és menor que N, THEN l'app shall mostrar un diàleg amb el resum i la llista de les portes que han fallat.
- **E04-REQ-08 — Diàleg tancable:** WHEN l'Ana prem el botó del diàleg, l'app shall tancar-lo.
- **E04-REQ-09 (OKR-2) — Motiu del servidor:** WHEN una porta fallada té `reasons`, l'app shall mostrar-ne cada motiu, traduït si és un dels cinc coneguts i tal com arriba si no.
- **E04-REQ-09 — Bloqueig d'una porta oberta:** IF una porta oberta no queda bloquejada i no té `reasons`, THEN l'app shall mostrar el text traduït «No s'ha pogut bloquejar: la porta és oberta».
- **E04-REQ-09 — Sense motiu, altres casos:** IF una porta fallada té `reasons` buit i no és el cas anterior, THEN l'app shall mostrar l'estat i l'obertura que el servidor n'ha tornat.
- **E04-REQ-10 — Àrea sense portes:** IF `requestsDoors` és buit, THEN l'app shall mostrar un missatge temporal que l'àrea no té portes.
- **E04-REQ-11 (INV-7) — Error de xarxa:** IF el servidor no respon, triga més de 15 s o no respon 200, THEN l'app shall mostrar un missatge d'error, mantenir l'últim estat i reactivar els botons.
- **E04-REQ-12 — Estat nou:** WHEN el servidor respon a una acció d'àrea, l'app shall tornar a demanar `get_children` de l'àrea de la pantalla.
- **E04-REQ-13 (OKR-3) — Cronometratge:** WHEN una petició `area` acaba o falla, l'app shall registrar al log el tipus, l'àrea, els ms i el codi de resposta.

Indicador a la pantalla d'espai (extra, nota A; sense canvis al servidor, INV-9):

- **E04-REQ-14 (OKR-1) — Resum d'espai:** WHILE la pantalla de portes mostra un espai amb portes, l'app shall mostrar «X de N bloquejades», amb X les portes `locked`.
- **E04-REQ-15 (OKR-1) — Totes bloquejades:** IF X és igual a N, THEN l'app shall mostrar «Totes les portes bloquejades» amb la icona i el color de l'estat `locked`.
- **E04-REQ-16 (OKR-1) — Totes desbloquejades:** IF totes les portes són `unlocked`, THEN l'app shall mostrar «Totes les portes desbloquejades» amb la icona i el color de l'estat `unlocked`.
- **E04-REQ-17 — Espai sense portes:** IF un espai no té portes, THEN l'app shall mostrar el missatge d'espai sense portes i cap indicador.
- **E04-REQ-18 — Indicador viu:** WHEN el refresc de l'espai porta estats nous, l'app shall actualitzar l'indicador amb la llista nova.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** | L'Ana bloqueja o desbloqueja una àrea i veu el resum | E04-REQ-01 a E04-REQ-13 | INV-1, INV-2, INV-3, INV-5, INV-6, INV-7, INV-8 | OKR-1, OKR-3 |
| **2** | L'Ana veu quan totes les portes d'una espai estan bloquejades o desbloquejades | E04-REQ-14 a E04-REQ-18 | INV-3, INV-4, INV-9 | OKR-1 |

## Done when

- Si es bloqueja una àrea amb una porta oberta, el resum diu quantes s'han bloquejat i quina ha fallat i per què (OKR-1 Correcte).
- Amb un retard de 5 s, el 100% de les accions sobre àrees mostren l'indicador i desactiven el botó (OKR-3 Bé, INV-6).
- Els motius coneguts del servidor surten traduïts, i un motiu desconegut es mostra tal com arriba (OQ-3).

## Boundaries

- Non-goal: decidir a l'app quines portes es poden bloquejar (INV-1).
- Non-goal: canvis al servidor, també l'excepció opcional de decisions §7 (INV-9); l'indicador de particions queda aparcat.
- Non-goal: indicador "totes bloquejades" a la pantalla de particions.

## References

- parent — docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md, section Notes
- prd — docs/prd.md, section E04: Accions sobre àrees
- decisions — docs/decisions.md, section 6. Usabilitat

## Notes

- Decision (2026-12-19): OQ-3 resolta a la iniciativa — els motius del servidor es tradueixen si són coneguts; si n'arriba un de desconegut, es mostra tal com ve.
- Decision (2026-12-19): l'indicador "totes bloquejades/desbloquejades" (nota A) és la història 2, separada, perquè sigui el primer que es retalla si falta temps.
- Decision (2026-12-19): la història 2 depèn de la 1.3 (l'estat de les portes), no de la 1; va al final perquè és extra (nota A).
- Decision (2026-12-19, usuari): E04 es refina sense PRD d'èpica; el PRD, les decisions i el codi del servidor ja fixen el comportament. Els ids `E04-REQ-xx` són d'aquesta èpica.
- Decision (2026-12-19, usuari): botons d'àrea a cada fila de partició i d'espai i a la barra superior (també a la de ROOT); icones i tooltips com a les portes; una sola acció alhora per pantalla.
- Decision (2026-12-19, usuari): resultat tot fet en SnackBar; a mitges, diàleg amb el resum i la llista de portes fallides amb el motiu.
- Decision (2026-12-19, usuari): l'indicador a la pantalla d'espai mostra sempre un resum; diu «totes» quan X és igual a N. Només per a espais: l'indicador de particions i el camp nou al servidor queden aparcats (INV-9 no es fa servir).
- Decision (2026-12-19): sense estat d'àrea al client, els dos botons d'àrea sempre són actius; decideix el servidor (INV-1, INV-2).
- Decision (2026-12-19, usuari): el servidor respon `authorized: true` encara que no pugui executar l'acció (bloquejar una porta oberta no la bloqueja i `reasons` queda buit). Una porta compta com a feta pel `state` que torna el servidor, no per `authorized` (E04-REQ-06).
- Decision (2026-12-19, usuari): si una porta no ha quedat bloquejada, és oberta i no té motiu, el diàleg diu «No s'ha pogut bloquejar: la porta és oberta», traduït (E04-REQ-09). És el punt 3 dels suggeriments de l'enunciat. Qualsevol altre cas sense motiu mostra l'estat i l'obertura del servidor.
- Parked: ampliar `docs/mesures.md` amb el temps de la petició `area` (OKR-3 Excel·lent); el log de E04-REQ-13 ja en deixa les dades.
- Parked: dreceres a portes i àrees recents i a portes obertes massa estona; vegeu les notes de la iniciativa.
