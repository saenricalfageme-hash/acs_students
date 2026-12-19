---
type: initiative
title: "L'administradora gestiona l'edifici des d'una app Flutter connectada al servidor ACS"
okrs: [OKR-1, OKR-2, OKR-3]
sources:
  - docs/prd.md
  - docs/decisions.md
  - docs/tutorial_acs_md.md
  - docs/explicacio_fita3.pdf
  - docs/sessio_8_practiques_acs_delay.pdf
  - CLAUDE.md
companions: []
risk: medium
---

# L'administradora gestiona l'edifici des d'una app Flutter connectada al servidor ACS

## Description

Quan s'acabi, l'Ana (credencial 11343) podrà recórrer l'edifici, veure l'estat de cada porta i actuar sobre portes i àrees contra el servidor Java real, des de Chrome i en català, castellà i anglès. És la Fita 3 de la pràctica, segons el [PRD](../prd.md) i les [decisions de disseny](../decisions.md).

## Outcome

L'administradora fa servir l'ACS sense conèixer el sistema, i l'entrega compleix tots els punts de la nota B (OKR-1 Correcte).

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Children |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 — Cobertura de l'enunciat | Punts de la graella que funcionen a la demo contra el servidor real | Només hi ha la navegació del tutorial | Tots els punts de la B, inclòs el resum del bloqueig d'àrea a mitges | B, i a més l'indicador "totes bloquejades/desbloquejades" a la pantalla d'espai | També l'indicador a les particions i les dreceres a recents i a portes obertes massa estona | Llista de comprovació a la demo final, abans de dilluns, i correcció del professor | E01, E02, E03, E04 |
| OKR-2 — Llenguatge de l'usuari | Textos visibles sense identificadors tècnics, en els 3 idiomes | Text tècnic en anglès | Cap estat es mostra com a `locked` o `closed=true`. Tots els textos fixos passen per l'i18n | Canviant l'idioma, totes les pantalles i missatges canvien sense deixar cap text sense traduir | També es tradueixen els motius de rebuig del servidor | Es recorren les 2 pantalles i els missatges en ca, es i en abans de l'entrega | E01, E02 |
| OKR-3 — Resposta durant el retard | Accions que mostren indicador de càrrega i desactiven el botó amb `Thread.sleep(5000)` | 0 (l'usuari no veu cap canvi) | 100% de les accions sobre portes | 100% de les accions sobre portes i àrees | A més, la taula d'abans i després a `docs/mesures.md` té el temps mitjà per tipus de petició | Experiment de la sessió 8 amb `request_timer.dart`, i resultats a `docs/mesures.md` | E03, E04 |

Contramètriques: per a OKR-1, cap requisit fora de `docs/decisions.md`; per a OKR-3, el `Thread.sleep(5000)` no queda al servidor que s'entrega.

## Capabilities

| ID | Capability / Workstream | Owning Children | OKRs Moved |
| --- | --- | --- | --- |
| CAP-1 | Navegar per la jerarquia | E01 | OKR-1 |
| CAP-2 | Mostrar l'estat de les portes i àrees de manera entenedora | E01, E04 | OKR-1, OKR-2 |
| CAP-3 | Interfície multilingüe | E02 | OKR-2 |
| CAP-4 | Accions sobre portes | E03 | OKR-1, OKR-3 |
| CAP-5 | Accions sobre àrees | E04 | OKR-1, OKR-3 |
| CAP-6 | Resposta visible durant l'espera, i mesura | E03, E04 | OKR-3 |

## Invariants

- **INV-1 — El servidor decideix:** l'app shall mostrar el resultat de cada acció només a partir de la resposta del servidor.
- **INV-2 — Prevenció d'errors només visual:** l'app shall desactivar els botons que no tenen sentit segons l'estat mostrat, sense deduir el resultat de l'acció.
- **INV-3 — Text traduïble:** cada text visible per a l'usuari shall passar per l'i18n (ca, es, en).
- **INV-4 — Estat coherent:** cada estat de porta shall tenir la mateixa icona, el mateix color i el mateix text a totes les pantalles, segons la taula de decisions §6.
- **INV-5 — Xarxa en un sol lloc:** només `core/` shall conèixer la URL del servidor, les peticions HTTP i la credencial 11343, que es defineix en una sola constant.
- **INV-6 — Espera visible:** IF una petició al servidor és en curs, THEN l'app shall mostrar un indicador de càrrega i desactivar l'acció que l'ha llançada.
- **INV-7 — Error llegible:** IF el servidor no respon o respon amb error, THEN l'app shall mostrar un missatge llegible i mantenir l'últim estat conegut.
- **INV-8 — Hora correcta:** l'app shall enviar la data i hora en format `yyyy-MM-ddTHH:mm`, de 24 hores.
- **INV-9 — Servidor intacte:** el canvi al servidor Java shall limitar-se als quatre punts de decisions §7, més l'excepció opcional de l'indicador de particions.

## Done when

- A la demo contra el servidor real funcionen tots els punts de la B, inclòs el resum del bloqueig d'àrea a mitges (OKR-1 Correcte).
- En ca, es i en, cap pantalla ni missatge mostra `locked`, `closed=true` ni cap altre identificador tècnic (OKR-2 Correcte, INV-3).
- Amb `Thread.sleep(5000)` al servidor, el 100% de les accions sobre portes mostren l'indicador i desactiven el botó (OKR-3 Correcte, INV-6).
- `docs/mesures.md` té la taula d'abans i després de l'experiment, i el servidor entregat ja no té el `Thread.sleep` (contramètrica d'OKR-3).
- El servidor Java només conté els canvis de decisions §7 (INV-9), i el simulador web continua funcionant igual.

## Boundaries

- Non-goal: triar l'usuari o la credencial des de l'app.
- Non-goal: decidir a l'app si una acció es permet; ho decideix el servidor (INV-1).
- Non-goal: gestors d'estat (Provider, Riverpod, Bloc...).
- Non-goal: canvis al servidor Java fora de decisions §7 (INV-9).
- Non-goal: executar l'app al mòbil o a l'emulador, o fer servir ngrok.
- Touch point: servidor Java de `src/baseNoStates/` — rep els canvis de §7; owner: epic-navegacio-estat-portes (opcionalment epic-accions-arees per al camp de l'indicador de particions).
- Touch point: simulador web de `src/simulator/` — només es fa servir per canviar portes i comprovar el refresc; no es toca.

## References

- prd — docs/prd.md, section Matriu de capacitats
- prd — docs/prd.md, section Mapa d'èpiques
- decisions — docs/decisions.md, section 7. Canvis al servidor Java
- tutorial — docs/tutorial_acs_md.md, section 3. Connexion with the Java webserver : server side

## Notes

- Source conflict: [CLAUDE.md](../../CLAUDE.md) prohibeix canviar el funcionament de `src/baseNoStates/`, i decisions §7 i INV-9 demanen afegir `get_children` al servidor.
- Decision (2026-12-19): per a la Fita 3 només es permeten els canvis de decisions §7; la resta de CLAUDE.md continua vigent. L'usuari actualitzarà CLAUDE.md abans d'implementar.
- Decision (2026-12-19): OQ-1 — l'idioma per defecte és el del sistema, i hi ha un selector d'idioma a la barra superior de l'app. Afecta E02.
- Decision (2026-12-19): OQ-3 — els motius del servidor es tradueixen si són coneguts; si n'arriba un de desconegut, es mostra tal com ve. Afecta E02 i E04.
- Decision (2026-12-19): les quatre èpiques s'adopten tal com són del mapa d'èpiques del PRD, en l'ordre E01 → E04.
- Decision (2026-12-19): a petició de l'usuari, la història de navegació d'E01 es divideix en 1.1 (servidor) i 1.2 (app base); l'estat de les portes passa a ser la 1.3.
- Decision (2026-12-19): la mesura del retard va dins de la història d'accions sobre portes (E03), no en una història a part.
- Decision (2026-12-19): l'indicador "totes bloquejades/desbloquejades" (nota A) és una història separada a E04, perquè sigui el primer que es retalla.
- Parked: dreceres a portes i àrees recents i a portes obertes massa estona (OKR-1 Excel·lent). Només entren si tota la resta està acabada.
- Decision (2026-12-19): només es detallen ara les històries 1.1 i 1.2; la resta es detallen en el moment de començar-les.
- Decision (2026-12-19, usuari): l'indicador «totes bloquejades/desbloquejades» (E04) es fa només a la pantalla d'espai; l'indicador de particions (OKR-1 Excel·lent) i el camp opcional de `get_children` queden aparcats, i INV-9 no fa servir l'excepció.
- Decision (2026-12-19, usuari): nova història 1.4 a E01 que separa en «Plantes» i «Espais» la llista de particions (decisions §6).
