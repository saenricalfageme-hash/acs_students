---
id: 1
type: story
title: "L'Ana actua sobre una porta i veu el resultat"
parent: epic-accions-portes
covers: [CAP-4, CAP-6]
okrs: [OKR-1, OKR-3]
invariants: [INV-1, INV-2, INV-3, INV-5, INV-6, INV-7, INV-8]
context: [docs/decisions.md, docs/sessio_8_practiques_acs_delay.pdf, docs/prd.md]
after: ['1.3', '2.1']
refined: true
hitl: true
risk: medium
---

# L'Ana actua sobre una porta i veu el resultat

## Description

A la pantalla de portes, l'Ana bloqueja, desbloqueja, obre o tanca una porta amb els botons d'icona que tenen sentit segons l'estat. Mentre espera veu un indicador i, en acabar, l'estat nou o el motiu del rebuig. Una persona fa l'experiment del retard de 5 s, apunta les mesures a `docs/mesures.md` i treu el `Thread.sleep` del servidor.

## Requirements

Botons d'icona segons l'estat (INV-2). Cada botó té la seva icona i un tooltip traduït: desbloquejar, bloquejar, obrir o tancar.

- **E03-REQ-01 — Porta bloquejada:** WHEN una porta és `locked`, l'app shall oferir-hi només el botó de desbloquejar.
- **E03-REQ-01 — Desbloquejada i tancada:** WHEN una porta és `unlocked` i tancada, l'app shall oferir-hi els botons d'obrir i de bloquejar.
- **E03-REQ-01 — Desbloquejada i oberta:** WHEN una porta és `unlocked` i oberta, l'app shall oferir-hi només el botó de tancar.
- **E03-REQ-01 — Uns segons, tancada:** WHEN una porta és `unlocked_shortly` i tancada, l'app shall oferir-hi només el botó d'obrir.
- **E03-REQ-01 — Uns segons, oberta:** WHEN una porta és `unlocked_shortly` i oberta, l'app shall oferir-hi només el botó de tancar.
- **E03-REQ-01 — Oberta massa estona:** WHEN una porta és `propped`, l'app shall oferir-hi només el botó de tancar.
- **E03-REQ-01 — Estat desconegut:** IF una porta té un estat que l'app no coneix, THEN l'app shall mostrar-la sense cap botó d'acció.
- **E03-REQ-01 — Icones:** l'app shall dibuixar bloquejar amb cadenat tancat, desbloquejar amb cadenat obert, obrir amb porta oberta i tancar amb porta tancada.
- **E03-REQ-01 (INV-3) — Tooltip traduït:** WHEN l'Ana deixa el cursor sobre un botó d'acció, l'app shall mostrar-ne el tooltip en l'idioma triat.
- **E03-REQ-01 — Sense text:** l'app shall mostrar cada botó d'acció només amb la icona, sense etiqueta de text visible.

Petició:

- **E03-REQ-02 — Petició reader:** WHEN l'Ana prem un botó, l'app shall enviar `reader` amb la credencial 11343, l'acció (`lock`, `unlock`, `open` o `close`), la data i la porta.
- **E03-REQ-02 (INV-8) — Data de 24 hores:** WHEN l'app envia una acció a les 15:05, l'app shall posar `datetime` a `yyyy-MM-ddT15:05`.

Espera (INV-6):

- **E03-REQ-03 (OKR-3) — Indicador d'espera:** WHILE una acció espera resposta, l'app shall mostrar un indicador de càrrega a la fila de la porta.
- **E03-REQ-03 (OKR-3) — Botons desactivats:** WHILE una acció espera resposta, l'app shall desactivar tots els botons d'acció de la pantalla.
- **E03-REQ-03 — Refresc aturat:** WHILE una acció espera resposta, l'app shall deixar de llançar refrescos periòdics i refrescos en tornar enrere.
- **E03-REQ-03 — Indicador visible:** WHILE una acció espera resposta, l'app shall mantenir l'indicador visible encara que el temporitzador de refresc s'activi.

Resultat (INV-1, INV-7):

- **E03-REQ-04 — Acció autoritzada:** WHEN el servidor respon `authorized: true`, l'app shall mostrar un missatge temporal amb l'id de la porta i l'estat i l'obertura que torna la resposta.
- **E03-REQ-04 — Estat nou:** WHEN el servidor respon a una acció, l'app shall tornar a demanar `get_children` de l'espai i mostrar-ne l'estat més recent.
- **E03-REQ-05 — Acció rebutjada:** WHEN el servidor respon `authorized: false`, l'app shall mostrar un missatge temporal amb cada motiu de `reasons`.
- **E03-REQ-05 — Estat mantingut:** WHEN el servidor rebutja una acció, l'app shall mantenir l'estat que la fila mostrava abans de l'acció.
- **E03-REQ-06 — Motiu conegut:** WHEN un motiu és un dels cinc coneguts del servidor, l'app shall mostrar-lo en l'idioma triat.
- **E03-REQ-06 — Motiu desconegut:** IF un motiu no és cap dels cinc coneguts, THEN l'app shall mostrar-lo tal com arriba del servidor.
- **E03-REQ-07 — Error de xarxa:** IF el servidor no respon, triga més de 15 s o no respon 200, THEN l'app shall mostrar un missatge d'error llegible.
- **E03-REQ-07 — Estat després d'error:** IF una acció falla per error de xarxa, THEN l'app shall mantenir l'últim estat conegut i tornar a activar els botons.

Mesura (decisions §5, OKR-3):

- **E03-REQ-08 (OKR-3) — Cronometratge:** WHEN una petició `get_children` o `reader` acaba, l'app shall registrar al log el tipus, l'àrea o la porta, els ms i el codi de resposta.
- **E03-REQ-08 — Petició fallida:** IF una petició falla, THEN l'app shall registrar-ne igualment el tipus, l'àrea o la porta i els ms.
- **E03-REQ-09 (OKR-3) — Taula de mesures:** `docs/mesures.md` shall tenir el temps mitjà de `lock`, `unlock`, `open`, `close` i `get_children`, sense retard i amb retard de 5 s.
- **E03-REQ-09 — Comportament d'abans i després:** `docs/mesures.md` shall descriure què veu l'usuari sense indicador (res durant el retard) i amb indicador.
- **E03-REQ-10 — Servidor net:** el `WebServer` que s'entrega shall no contenir cap `Thread.sleep`.

## Invariants & Boundaries

- Binding invariants: `INV-1` (el servidor decideix), `INV-2` (prevenció d'errors només visual), `INV-3` (text traduïble), `INV-5` (xarxa en un sol lloc), `INV-6` (espera visible), `INV-7` (error llegible), `INV-8` (hora correcta)
- Must not change: el servidor Java, tret del `Thread.sleep(5000)` temporal de l'experiment, que ha de ser fora abans d'acabar (INV-9).
- Must not change: navegació, Home, estat de les portes, refresc en tornar i refresc periòdic de la història 1.3 quan no hi ha cap acció en curs.
- Must not change: `StatefulWidget` + `setState` + `FutureBuilder` sense gestors d'estat, `logger` en lloc de `print`, comentaris en català (decisions §4, §8).
- Textos nous: als tres `.arb` (INV-3), també els cinc motius coneguts.
- Fora d'aquesta història: accions sobre àrees i el seu resum (epic-accions-arees), l'indicador "totes bloquejades" i l'acció `unlock_shortly`.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-01 | Les sis combinacions d'estat i obertura de la llista | Només els botons indicats; cap botó si l'estat és desconegut | Test de widgets |
| E03-REQ-01 | Els quatre botons, en ca, es i en | Icones `lock`, `lock_open`, porta oberta i porta tancada, com els estats; tooltip traduït; cap text visible | Test de widgets |
| E03-REQ-02 | Prémer "Obrir" a `D3` | Una petició `reader?credential=11343&action=open&datetime=…&doorId=D3` | Test de widgets amb `MockClient` |
| E03-REQ-02 | Hora simulada 15:05 | `datetime` acaba en `T15:05`, no `T03:05` | Test unitari de `date_utils` |
| E03-REQ-03 | Resposta del servidor endarrerida 5 s | Indicador a la fila i cap botó actiu fins que respon | Test de widgets amb temps simulat |
| E03-REQ-03 | Passen 6 s amb l'acció en curs | Cap `get_children` periòdic nou; l'indicador continua visible | Test de widgets amb temps simulat |
| E03-REQ-04 | `authorized: true`, `state: unlocked`, `closed: false` | Missatge "D3: Desbloquejada, Oberta" i petició nova de `get_children` | Test de widgets amb `MockClient` |
| E03-REQ-04 | Refresc periòdic en curs quan acaba l'acció | La llista acaba mostrant l'estat posterior a l'acció | Test de widgets amb temps simulat |
| E03-REQ-05 | `authorized: false` amb un motiu | Missatge amb el motiu; la fila mostra el mateix estat | Test de widgets amb `MockClient` |
| E03-REQ-06 | Els cinc motius coneguts, en ca, es i en | Cada motiu en l'idioma triat | Test de widgets |
| E03-REQ-06 | Motiu `Door jammed` | Es mostra `Door jammed` | Test de widgets |
| E03-REQ-07 | Resposta 500, sense resposta i més de 15 s | Missatge d'error, estat anterior i botons actius | Test de widgets amb `MockClient` |
| E03-REQ-08 | `get_children` i `reader` amb 200, i una amb error | Una línia de log per petició amb tipus, àrea o porta, ms i codi | Test unitari amb `logger` capturat |
| E03-REQ-09 | Obrir `docs/mesures.md` | Taula amb cinc tipus i dues columnes de temps; descripció d'abans i després | Revisió |
| E03-REQ-10 | Cerca de `Thread.sleep` a `src/` | Cap coincidència | `grep -rn "Thread.sleep" src/` |
| INV-5 | Cerca d'URL, `http.` i `11343` a `lib/` | Només a `lib/core/` | `grep` |

Verify: amb `Thread.sleep(5000)` temporal al servidor, l'Ana obre `D3`: veu l'indicador i els botons desactivats durant 5 s i, en acabar, "D3: Desbloquejada, Oberta" i la porta oberta. Sense el `sleep`, `grep -rn "Thread.sleep" src/` no troba res.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-accions-portes/epic-accions-portes.md, section Invariants
- prd — docs/prd.md, section E03: Accions sobre portes
- decisions — docs/decisions.md, section 5. Mesures
- decisions — docs/decisions.md, section 6. Usabilitat
- decisions — docs/decisions.md, section 8. Estil del codi
- session — docs/sessio_8_practiques_acs_delay.pdf, diapositives 3 a 16
- sibling — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-l-ana-veu-l-estat-de-cada-porta-i-els-canvis-del-simulador.md

## Notes

- Decision (2026-12-19): l'`Unknown` de l'epic es resol així: la pantalla guarda l'acció en curs fora del `FutureBuilder`, i el `Timer` i el refresc en tornar enrere salten mentre hi ha una acció en curs (E03-REQ-03). El salt de la 1.3 només cobria un refresc en curs, no una acció.
- Decision (2026-12-19, usuari): el resultat i el rebuig surten en un missatge temporal; el text diu l'estat que torna la resposta, no l'acció demanada.
- Decision (2026-12-19, usuari): una sola acció alhora per pantalla; es desactiven tots els botons.
- Decision (2026-12-19, usuari): mesures amb cinc repeticions per tipus, sense retard i amb retard; l'"abans" es descriu, sense reconstruir una app antiga.
- Decision (2026-12-19, usuari): motius coneguts (`RequestReader`): `user doesn't exists`, `User <nom> has no group assigned`, `Not allowed action <acció> for group <grup>`, `Current date or time is not in Schedule for group <grup>`, `User group <grup> is not authorized for this space`. El grup, l'usuari i l'acció es mostren tal com arriben.
- Decision (2026-12-19): E03-REQ-01 segueix les transicions del servidor (`Locked`, `Unlocked`, `UnlockedShortly`, `Propped`); l'app només ho presenta (INV-2).
- Hitl: una persona posa el `Thread.sleep(5000)` després de `out.flush()` al `WebServer` (sessió 8), fa les mesures, escriu `docs/mesures.md` i treu el `sleep`.
- Decision (2026-12-19, usuari): botons d'icona amb tooltip traduït als tres idiomes, perquè la sessió 8 diu que els botons de text no són la manera de fer-ho. Icones coherents amb les dels estats (1.3): `lock` per bloquejar, `lock_open` per desbloquejar, `meeting_room_outlined` per obrir i `door_front_door_outlined` per tancar. L'indicador d'espera és un `CircularProgressIndicator` petit a la fila.
- Decision (2026-12-19, usuari): els botons van a la fila de la porta, sota els badges; el missatge és un `SnackBar`.
- Decision (2026-12-19, usuari): els ids `E03-REQ-xx` propis de la història es mantenen; l'epic no es toca.
- Fitxers que decisions §3 assigna a la història: `door_actions.dart`, `core/request_timer.dart`, `core/date_utils.dart`.
