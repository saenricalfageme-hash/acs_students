---
type: epic
title: "Navegació i estat de les portes"
parent: initiative-fita3-app-flutter
covers: [CAP-1, CAP-2]
okrs: [OKR-1, OKR-2]
invariants: [INV-3, INV-4, INV-5, INV-6, INV-7, INV-9]
sources:
  - docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md
  - docs/prd.md
  - docs/decisions.md
  - docs/tutorial_acs_md.md
companions: []
after: []
refined: true
risk: medium
---

# Navegació i estat de les portes

## Description

És la base de l'app: el servidor respon `get_children` i l'app del tutorial passa a navegar per l'arbre real, amb Home, particions, espais i portes diferenciats i l'estat de cada porta entenedor. És la primera èpica perquè totes les altres en depenen ([PRD, E01](../../../prd.md#e01-navegació-i-estat-de-les-portes)).

## Outcome

L'Ana arriba des de l'arrel a les portes de qualsevol espai i en veu l'estat real, també quan es canvia des del simulador.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 — Cobertura de l'enunciat | Punts de la graella que funcionen a la demo contra el servidor real | Només hi ha la navegació del tutorial | Tots els punts de la B, inclòs el resum del bloqueig d'àrea a mitges | B, i a més l'indicador "totes bloquejades/desbloquejades" a la pantalla d'espai | També l'indicador a les particions i les dreceres | Llista de comprovació a la demo final | 1, 2, 3 |
| OKR-2 — Llenguatge de l'usuari | Textos visibles sense identificadors tècnics, en els 3 idiomes | Text tècnic en anglès | Cap estat es mostra com a `locked` o `closed=true`. Tots els textos fixos passen per l'i18n | Totes les pantalles i missatges canvien amb l'idioma | També es tradueixen els motius del servidor | Es recorren les pantalles en ca, es i en | 3 |

## Invariants

- **INV-3 — Text traduïble:** cada text visible per a l'usuari shall passar per l'i18n (ca, es, en).
- **INV-4 — Estat coherent:** cada estat de porta shall tenir la mateixa icona, el mateix color i el mateix text a totes les pantalles, segons la taula de decisions §6.
- **INV-5 — Xarxa en un sol lloc:** només `core/` shall conèixer la URL del servidor, les peticions HTTP i la credencial 11343, que es defineix en una sola constant.
- **INV-6 — Espera visible:** IF una petició al servidor és en curs, THEN l'app shall mostrar un indicador de càrrega i desactivar l'acció que l'ha llançada.
- **INV-7 — Error llegible:** IF el servidor no respon o respon amb error, THEN l'app shall mostrar un missatge llegible i mantenir l'últim estat conegut.
- **INV-9 — Servidor intacte:** el canvi al servidor Java shall limitar-se als quatre punts de decisions §7, més l'excepció opcional de l'indicador de particions.

## Requirements

- **E01-REQ-01 — Arrel:** WHEN el servidor rep `get_children` amb l'id `ROOT`, el servidor shall respondre amb l'àrea arrel i els seus fills directes.
- **E01-REQ-02 — Fills d'una partició:** WHEN el servidor rep `get_children` d'una partició, el servidor shall respondre amb el seu id, la classe `partition` i els fills directes.
- **E01-REQ-03 — Portes d'un espai:** WHEN el servidor rep `get_children` d'un espai, el servidor shall respondre amb el seu id, la classe `space` i les seves portes.
- **E01-REQ-04 — Inici a l'arrel:** WHEN l'app s'obre, l'app shall mostrar els fills de l'àrea arrel que retorna el servidor.
- **E01-REQ-05 — Entrar a una partició:** WHEN l'Ana tria una partició, l'app shall mostrar una pantalla d'àrees amb els fills d'aquella partició.
- **E01-REQ-06 (OKR-1) — Entrar a un espai:** WHEN l'Ana tria un espai, l'app shall mostrar una pantalla de portes amb les portes d'aquell espai.
- **E01-REQ-07 — Home:** WHEN l'Ana prem Home, l'app shall tornar a la pantalla de l'arrel.
- **E01-REQ-08 — Tipus diferenciats:** l'app shall mostrar cada partició, espai i porta amb una icona pròpia del seu tipus.
- **E01-REQ-09 (OKR-2) — Estat de la porta:** l'app shall mostrar l'estat de cada porta amb la icona, el color i el text de decisions §6.
- **E01-REQ-10 — Oberta o tancada:** l'app shall mostrar si cada porta és oberta o tancada amb una icona i un text.
- **E01-REQ-11 — Refresc en tornar:** WHEN l'Ana torna enrere a una pantalla, l'app shall tornar a demanar al servidor les dades d'aquella àrea.
- **E01-REQ-12 — Refresc periòdic:** WHILE una pantalla és visible, l'app shall tornar a demanar al servidor les dades de la seva àrea a intervals fixos.
- **E01-REQ-13 — Error de xarxa:** IF el servidor no respon a `get_children`, THEN l'app shall mostrar un missatge llegible en lloc de la llista.
- **E01-REQ-14 — Espais de la porta:** l'app shall mostrar a cada porta l'espai d'origen i l'espai de destinació que envia el servidor.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** | El servidor respon `get_children` per a `ROOT`, particions i espais | E01-REQ-01, E01-REQ-02, E01-REQ-03 | INV-9 | OKR-1 |
| **2** | L'Ana navega des de l'arrel fins a les portes d'un espai | E01-REQ-04, E01-REQ-05, E01-REQ-06, E01-REQ-07, E01-REQ-08, E01-REQ-13 | INV-3, INV-5, INV-6, INV-7 | OKR-1 |
| **3** | L'Ana veu l'estat de cada porta i els canvis del simulador | E01-REQ-09, E01-REQ-10, E01-REQ-11, E01-REQ-12, E01-REQ-14 | INV-3, INV-4, INV-7 | OKR-1, OKR-2 |

## Done when

- Des de l'arrel, l'Ana arriba a les portes de qualsevol dels 9 espais de `building` (OKR-1).
- Un canvi fet al simulador es veu a l'app sense reiniciar-la (E01-REQ-11, E01-REQ-12).
- Cap estat de porta es mostra com a `locked` o `closed=true` (OKR-2 Correcte, INV-4).
- El simulador continua funcionant igual, i el servidor només té els canvis de decisions §7 (INV-9).

## Boundaries

- Non-goal: accions sobre portes o àrees; són d'epic-accions-portes i epic-accions-arees.
- Non-goal: traduccions a ca, es i en; són d'epic-idiomes.
- Non-goal: el camp opcional de l'indicador de particions al JSON de `get_children`; és d'epic-accions-arees.
- Touch point: servidor Java de `src/baseNoStates/` — rep els quatre canvis de decisions §7; owner: epic-navegacio-estat-portes.

## References

- parent — docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md, section Capabilities
- prd — docs/prd.md, section E01: Navegació i estat de les portes
- decisions — docs/decisions.md, section 6. Usabilitat
- tutorial — docs/tutorial_acs_md.md, section 3. Connexion with the Java webserver : server side

## Notes

- Decision (2026-12-19): E01 es refina sense un PRD d'èpica; el PRD, les decisions i el tutorial ja fixen el comportament.
- Decision (2026-12-19, confirmada per l'usuari): `ROOT` correspon a `building`. `DirectoryAreas` té dues arrels (`building` i `employeeArea`); el tutorial diu substituir `"building"` per `"ROOT"`, i `employeeArea` és una agrupació de permisos, no una zona física.
- Decision (2026-12-19, confirmada per l'usuari): fins a epic-idiomes, els textos d'E01 es defineixen en un sol lloc, perquè E02 els passi als `.arb` sense buscar-los per les pantalles (INV-3).
- Decision (2026-12-19): a petició de l'usuari, la història 1 només fa el servidor (`get_children`), encara que sigui una capa sola, perquè té un criteri propi que es pot comprovar al navegador.
- Decision (2026-12-19): ordre 1 → 2 → 3. La 2 necessita el `get_children` de la 1, i la 3 necessita les pantalles de la 2.
- Decision (2026-12-19, usuari): E01-REQ-14 s'afegeix a la història 3: cada porta mostra `fromSpace → toSpace`, que el servidor ja envia, sense tocar-lo.
- Decision (2026-12-19, usuari): textos dels estats en català, que E02 traduirà: `locked` "Bloquejada", `unlocked` "Desbloquejada", `unlocked_shortly` "Desbloquejada uns segons", `propped` "Oberta massa estona"; "Oberta" i "Tancada". Icones i colors, els de la taula de decisions §6.
- Decision (2026-12-19, usuari): el refresc periòdic (E01-REQ-12) és cada 5 s.
- Decision (2026-12-19, usuari): s'afegeix la història 4, «L'Ana veu les plantes separades dels espais» (E01-REQ-15 a E01-REQ-17, ids propis de la història). Va després de la 3 i abans de la 1 d'epic-accions-arees, que toca les mateixes files.
