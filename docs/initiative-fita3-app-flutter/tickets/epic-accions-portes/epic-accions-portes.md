---
type: epic
title: "Accions sobre portes"
parent: initiative-fita3-app-flutter
covers: [CAP-4, CAP-6]
okrs: [OKR-1, OKR-3]
invariants: [INV-1, INV-2, INV-3, INV-5, INV-6, INV-7, INV-8]
sources:
  - docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md
  - docs/prd.md
  - docs/decisions.md
  - docs/sessio_8_practiques_acs_delay.pdf
companions: []
after: [epic-navegacio-estat-portes, epic-idiomes]
refined: false
risk: medium
---

# Accions sobre portes

## Description

L'Ana bloqueja, desbloqueja, obre i tanca una porta des de la pantalla d'espai, amb indicador de càrrega i el resultat o el motiu del rebuig. Inclou l'experiment del retard de la sessió 8 i la seva mesura ([PRD, E03](../../../prd.md#e03-accions-sobre-portes)).

## Outcome

L'Ana actua sobre una porta i sempre sap què passa, fins i tot quan el servidor triga 5 segons (OKR-3 Correcte).

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 — Cobertura de l'enunciat | Punts de la graella que funcionen a la demo contra el servidor real | Només hi ha la navegació del tutorial | Tots els punts de la B | B, i a més l'indicador a la pantalla d'espai | També l'indicador a les particions i les dreceres | Llista de comprovació a la demo final | 1 |
| OKR-3 — Resposta durant el retard | Accions que mostren indicador de càrrega i desactiven el botó amb `Thread.sleep(5000)` | 0 (l'usuari no veu cap canvi) | 100% de les accions sobre portes | 100% de les accions sobre portes i àrees | A més, la taula d'abans i després a `docs/mesures.md` té el temps mitjà per tipus de petició | Experiment de la sessió 8 amb `request_timer.dart`, i resultats a `docs/mesures.md` | 1 |

## Invariants

- **INV-1 — El servidor decideix:** l'app shall mostrar el resultat de cada acció només a partir de la resposta del servidor.
- **INV-2 — Prevenció d'errors només visual:** l'app shall desactivar els botons que no tenen sentit segons l'estat mostrat, sense deduir el resultat de l'acció.
- **INV-3 — Text traduïble:** cada text visible per a l'usuari shall passar per l'i18n (ca, es, en).
- **INV-5 — Xarxa en un sol lloc:** només `core/` shall conèixer la URL del servidor, les peticions HTTP i la credencial 11343, que es defineix en una sola constant.
- **INV-6 — Espera visible:** IF una petició al servidor és en curs, THEN l'app shall mostrar un indicador de càrrega i desactivar l'acció que l'ha llançada.
- **INV-7 — Error llegible:** IF el servidor no respon o respon amb error, THEN l'app shall mostrar un missatge llegible i mantenir l'últim estat conegut.
- **INV-8 — Hora correcta:** l'app shall enviar la data i hora en format `yyyy-MM-ddTHH:mm`, de 24 hores.

## Done when

- Amb un retard de 5 s, l'Ana veu l'indicador i, en acabar, l'estat nou de la porta (OKR-3 Correcte, INV-6).
- Una acció rebutjada mostra el motiu que dona el servidor, i la porta manté l'últim estat conegut (INV-1, INV-7).
- `docs/mesures.md` té la taula d'abans i després de l'experiment, amb el temps mitjà per tipus de petició (OKR-3 Excel·lent).
- El servidor que s'entrega ja no té el `Thread.sleep(5000)` (contramètrica d'OKR-3).

## Boundaries

- Non-goal: accions sobre àrees; són d'epic-accions-arees.
- Non-goal: decidir a l'app si una acció es permet (INV-1).

## References

- parent — docs/initiative-fita3-app-flutter/initiative-fita3-app-flutter.md, section Invariants
- prd — docs/prd.md, section E03: Accions sobre portes
- decisions — docs/decisions.md, section 5. Mesures (per justificar millores amb dades)

## Notes

- Decision (2026-12-19): la mesura del retard va dins de la història d'accions, no en una història a part.
- Unknown: com evitar que el `Timer` del refresc periòdic redibuixi la llista i amagui l'indicador d'una acció en curs (risc del PRD); es resol en detallar la història.
