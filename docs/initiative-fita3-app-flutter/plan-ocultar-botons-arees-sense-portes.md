---
title: 'Ocultar els botons de bloquejar/desbloquejar d''àrees sense portes d''accés'
type: feature
ticket: ''
created: '2026-12-20'
status: built
baseline_revision: 'b25592aa4abd213ac22d0c42e4c41b7418832da0'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Els espais sense cap porta d'accés (stairs, exterior) mostren els botons de bloquejar/desbloquejar a ScreenPartition (fila i barra superior) i a ScreenSpace, però l'acció no fa res.

**Approach:** No mostrar aquests botons quan es sap que l'àrea no té portes. Els espais es continuen mostrant. Sense tocar `src/`. Tests. Revisió i commit al final. Després marcar `done` el pla `plan-indicador-estat-portes-particions.md`.

</frozen-after-approval>

## Implementation Notes

Oneshot (menys de 100 línies, 2 fitxers de `lib/` i tests). Decisions:
- ScreenSpace: sense botons si `root.children` és buit (access_doors buit).
- ScreenPartition: sense botons (fila i barra superior) quan l'índex i les portes ja són carregats i `summarizeAreaDoors(...).total == 0`. Mentre no se sap (sense índex o sense portes), els botons es mantenen, com fins ara.
- Es fa el mateix criteri per a particions sense cap porta (la barra superior d'una partició pot ser-ne una); l'acció tampoc faria res.

## Verification

**Commands:**
- `flutter test` (a `acs_app/`) -- expected: tots els tests passen
- `flutter analyze` (a `acs_app/`) -- expected: sense avisos
