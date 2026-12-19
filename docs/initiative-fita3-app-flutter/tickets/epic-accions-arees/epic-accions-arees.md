---
type: epic
title: "Accions sobre àrees"
parent: initiative-fita3-app-flutter
covers: [CAP-5, CAP-6, CAP-2]
okrs: [OKR-1, OKR-3]
invariants: [INV-1, INV-2, INV-3, INV-6, INV-7, INV-8, INV-9]
sources:
  - docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md
  - docs/prd.md
  - docs/decisions.md
companions: []
after: [epic-navegacio-estat-portes, epic-accions-portes]
refined: false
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

## Done when

- Si es bloqueja una àrea amb una porta oberta, el resum diu quantes s'han bloquejat i quina ha fallat i per què (OKR-1 Correcte).
- Amb un retard de 5 s, el 100% de les accions sobre àrees mostren l'indicador i desactiven el botó (OKR-3 Bé, INV-6).
- Els motius coneguts del servidor surten traduïts, i un motiu desconegut es mostra tal com arriba (OQ-3).

## Boundaries

- Non-goal: decidir a l'app quines portes es poden bloquejar (INV-1).
- Non-goal: canvis al servidor fora de l'excepció opcional de decisions §7 (INV-9).

## References

- parent — docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md, section Notes
- prd — docs/prd.md, section E04: Accions sobre àrees
- decisions — docs/decisions.md, section 6. Usabilitat

## Notes

- Decision (2026-12-19): OQ-3 resolta a la iniciativa — els motius del servidor es tradueixen si són coneguts; si n'arriba un de desconegut, es mostra tal com ve.
- Decision (2026-12-19): l'indicador "totes bloquejades/desbloquejades" (nota A) és la història 2, separada, perquè sigui el primer que es retalla si falta temps.
- Decision (2026-12-19): la història 2 depèn de la 1.3 (l'estat de les portes), no de la 1; va al final perquè és extra (nota A).
- Parked: dreceres a portes i àrees recents i a portes obertes massa estona; vegeu les notes de la iniciativa.
