---
id: 1
type: story
title: "El servidor respon get_children"
parent: epic-navegacio-estat-portes
covers: [E01-REQ-01, E01-REQ-02, E01-REQ-03]
okrs: [OKR-1]
invariants: [INV-9]
context: [docs/decisions.md, docs/tutorial_acs_md.md, CLAUDE.md]
after: []
refined: true
hitl: false
risk: medium
---

# El servidor respon get_children

## Description

El servidor Java respon `get_children` amb una àrea i els seus fills directes, i amb `ROOT` retorna l'arrel. Es fa amb els quatre canvis de decisions §7, i és el que necessita l'app per navegar per l'arbre real.

## Requirements

- **E01-REQ-01 — Arrel:** WHEN el servidor rep `get_children?ROOT`, el servidor shall respondre amb la partició `building`.
- **E01-REQ-01 — Fills de l'arrel:** WHEN el servidor rep `get_children?ROOT`, el servidor shall incloure a `areas` els cinc fills directes de `building`, en l'ordre en què s'hi afegeixen.
- **E01-REQ-02 — Partició:** WHEN el servidor rep `get_children` d'una partició, el servidor shall respondre amb `class` igual a `partition`, el seu `id` i la llista `areas`.
- **E01-REQ-02 — Fills d'una partició:** WHEN el servidor respon una partició, el servidor shall incloure a `areas` cada fill directe amb el seu `class` i el seu `id`.
- **E01-REQ-02 — Profunditat 1:** WHEN un fill directe és una partició, el servidor shall ometre la llista `areas` d'aquell fill.
- **E01-REQ-03 — Espai:** WHEN el servidor respon un espai, el servidor shall incloure `class` igual a `space`, el seu `id` i la llista `access_doors`.
- **E01-REQ-03 — Portes:** WHEN el servidor respon un espai, el servidor shall incloure a `access_doors` cada porta que hi dona accés, amb `id`, `state` i `closed`.

## Invariants & Boundaries

- Binding invariants: `INV-9` (servidor intacte)
- Must not change: les respostes de `refresh`, `reader` i `area`, ni el comportament del simulador web.
- Must not change: el resultat de `findAreaById` per a qualsevol id que no sigui `ROOT`.
- Must not change: els patrons Composite, Visitor i Singleton, les signatures públiques existents, els comentaris existents ni els loggers (CLAUDE.md).
- Must not change: el codi nou passa Checkstyle amb Google Checks sense avisos nous i no afegeix Javadoc (CLAUDE.md).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-01 | `GET /get_children?ROOT` | `class` = `partition`, `id` = `building`, `areas` amb `basement`, `ground_floor`, `floor1` (partició) i `stairs`, `exterior` (espai) | Navegador o `curl` |
| E01-REQ-02 | `GET /get_children?ROOT` | Els fills `basement`, `ground_floor` i `floor1` no tenen la clau `areas` | Navegador o `curl` |
| E01-REQ-02 | `GET /get_children?ground_floor` | `areas` amb els espais `room1`, `room2` i `hall` | Navegador o `curl` |
| E01-REQ-03 | `GET /get_children?hall` | `class` = `space`, `id` = `hall`, `access_doors` amb `D3` i `D4`, cadascuna amb `state` = `unlocked` i `closed` = `true` en arrencar | Navegador o `curl` |
| E01-REQ-03 | `GET /get_children?ground_floor` | `room1` té `D5` a `access_doors`, i `room2` té `D6` | Navegador o `curl` |
| INV-9 | Simulador web obert | `refresh`, i un `reader` i un `area` qualssevol, responen igual que abans del canvi | Ús manual del simulador |
| CLAUDE.md | Projecte compilat | Compila, i Checkstyle no dona avisos nous fora de les excepcions acceptades | Build i Checkstyle |

Compareu els camps del JSON, no el text exacte: l'ordre de les claus d'un `JSONObject` no està garantit.

Verify: amb el servidor engegat, http://localhost:8080/get_children?ROOT mostra al navegador el JSON de `building` amb els seus cinc fills, i el simulador continua bloquejant i desbloquejant portes com abans.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/epic-navegacio-estat-portes.md, section Requirements
- decisions — docs/decisions.md, section 7. Canvis al servidor Java
- tutorial — docs/tutorial_acs_md.md, section 3. Connexion with the Java webserver : server side
- project — CLAUDE.md, section Limitacions OBLIGATÒRIES

## Notes

- Decision (2026-12-19): l'usuari demana aquesta història només de servidor, separada de l'app base, amb el criteri `get_children?ROOT` al navegador.
- Decision (2026-12-19, confirmada per l'usuari): `ROOT` retorna `building`. `DirectoryAreas` té dues arrels (`building` i `employeeArea`); el tutorial diu substituir `"building"` per `"ROOT"`, i `employeeArea` és una agrupació de permisos, no una zona física.
- Decision (2026-12-19, confirmada per l'usuari): un id que no existeix queda fora d'abast. L'app només demana ids que li ha donat el servidor, i afegir-hi gestió d'errors aniria més enllà de decisions §7 (INV-9).
- Waits on l'actualització de CLAUDE.md because: l'usuari ha decidit actualitzar-lo abans d'implementar, perquè hi consti que a la Fita 3 es permeten els canvis de decisions §7.
- El comentari de `Area.java` diu que l'únic mètode abstracte és `acceptVisitor`. Amb `toJson(int depth)` deixa de ser cert; CLAUDE.md no deixa esborrar-lo, així que cal completar-lo, no treure'l.
