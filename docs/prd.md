---
title: "PRD – Fita 3: app client ACS en Flutter"
template: prd
status: final
created: "2026-12-19"
updated: "2026-12-19"
sources:
  - docs/explicacio_fita3.pdf
  - docs/tutorial_acs_md.md
  - docs/sessio_8_practiques_acs_delay.pdf
  - docs/decisions.md
  - src/baseNoStates/requests/RequestArea.java
  - src/baseNoStates/requests/RequestReader.java
---

# PRD – Fita 3: app client ACS en Flutter

## Índex

- [Problema i usuaris](#problema-i-usuaris): per a qui és l'app i per què
- [Abast i fora d'abast](#abast-i-fora-dabast): què entra (nota B), què és extra (A) i què no es fa
- [OKRs](#okrs): com es valora l'entrega, amb els nivells Correcte, Bé i Excel·lent
- [Invariants](#invariants): les regles que cap èpica pot trencar
- [Conceptes compartits i fronteres](#conceptes-compartits-i-fronteres): àrees, portes, peticions i servidor Java
- [Recorreguts](#recorreguts): consultar, actuar sobre una porta i bloquejar una planta
- [Matriu de capacitats](#matriu-de-capacitats): quina capacitat va a cada èpica
- [Mapa d'èpiques](#mapa-dèpiques): E01–E04, en ordre
- [Decisions ajornades i riscos](#decisions-ajornades-i-riscos): preguntes obertes, riscos i data d'entrega

## Problema i usuaris

**Qui el llegeix:** l'equip i els agents que construiran l'app. Es basa en l'[enunciat](explicacio_fita3.pdf), el [tutorial](tutorial_acs_md.md), la [sessió 8](sessio_8_practiques_acs_delay.pdf) i les [decisions de disseny](decisions.md), que són obligatòries.

**Problema:** el sistema de control d'accés (ACS) de les fites 1 i 2 ja funciona en un servidor Java. Ara només es pot fer servir des del simulador web, que mostra JSON i identificadors interns. L'app del tutorial només permet navegar i ensenya els estats com a text tècnic (`unlocked, closed=true`). No deixa fer cap acció ni distingeix particions, espais i portes.

**Què és:** una app client en Flutter que s'executa a Chrome. Permet recórrer l'edifici (particions → espais → portes), veure l'estat de cada porta d'una manera que s'entén sense conèixer el sistema, i bloquejar, desbloquejar, obrir i tancar portes i àrees contra el servidor real. Està en català, castellà i anglès.

**Per a qui:** l'administradora de l'edifici (credencial fixa 11343, Ana). La valora el professor de l'assignatura, segons la graella de l'enunciat (E–A).

**Qui no l'utilitza:** altres usuaris o grups. No es tria l'usuari.

## Abast i fora d'abast

**Dins (obligatori, nota B):**
- Navegació per la jerarquia amb pantalles diferents per a àrees i portes, i botó Home.
- Particions, espais i portes diferenciats visualment.
- Estat de cada porta (bloquejada, desbloquejada, desbloquejada uns moments, oberta massa estona) i si és oberta o tancada, amb icona, color i text.
- Connexió real amb el servidor: `get_children`, `reader` i `area`.
- Bloquejar i desbloquejar portes una a una, i també àrees senceres, mostrant el resultat.
- Obrir i tancar portes, mostrant el resultat.
- Interfície en català, castellà i anglès.
- Indicador de càrrega i botó desactivat mentre s'espera el servidor, amb la mesura del retard a `docs/mesures.md`.

**Extra (nota A, si queda temps):**
- Indicar, a la pantalla d'un espai, quan totes les seves portes estan bloquejades o totes desbloquejades. Es calcula amb l'estat de les portes que ja rebem, sense tocar el servidor.
- Opcional, només si sobra temps: el mateix indicador per a les particions. Requereix afegir un camp al JSON de `get_children`, calculat al servidor amb el `GetDoorsGivingAccessVisitor` que ja existeix. És l'excepció opcional de [decisions §7](decisions.md#7-canvis-al-servidor-java).
- Dreceres a portes i àrees recents i a portes que s'han quedat obertes massa estona. Entren només si tota la resta està acabada.

**Mai, en aquesta fita:**
- Triar l'usuari o la credencial des de l'app.
- Decidir a l'app si una acció es permet. Ho decideix el servidor.
- Gestors d'estat (Provider, Riverpod, Bloc...).
- Canvis al servidor Java fora dels de [decisions §7](decisions.md#7-canvis-al-servidor-java): els quatre obligatoris i l'excepció opcional de l'indicador de particions.
- Executar l'app al mòbil o a l'emulador, o fer servir ngrok. El tutorial ho presenta com a opcional.

**Canvis al producte que ja tenim:**

| Peça | Es manté | Canvia o s'afegeix |
|---|---|---|
| Servidor Java (fites 1–2) | Tota la lògica: estats, permisos, horaris i patrons | `RequestChildren`, `toJson(depth)`, `findAreaById("ROOT")`, `case "get_children"`. Opcional (A): un camp a `get_children` que indica si totes les portes d'una partició estan bloquejades o desbloquejades |
| Peticions `reader` i `area` | Format i resposta JSON | Res. Ara les fa l'app i no només el simulador. |
| Simulador web | Funciona igual | Res. Els canvis que s'hi fan s'han de veure a l'app (refresc). |
| App del tutorial | Noms (`ScreenPartition`, `ScreenSpace`, `Tree`, `getTree`) i el Composite | Estructura de carpetes de [decisions §3](decisions.md#3-estructura-del-projecte-flutter), accions, i18n i icones |

## OKRs

**Objectiu 1:** entregar una app que l'administradora pugui fer servir sense conèixer el sistema, que compleixi la nota B.

**Objectiu 2:** demostrar amb dades que l'app respon bé quan el servidor triga.

| ID | Mesura | Ara | Correcte (mínim per entregar) | Bé (objectiu) | Excel·lent | Com i quan es mesura | Èpiques |
|---|---|---|---|---|---|---|---|
| **OKR-1 — Cobertura de l'enunciat** | Punts de la graella que funcionen a la demo contra el servidor real | Només hi ha la navegació del tutorial | Tots els punts de la B, inclòs el resum del bloqueig d'àrea a mitges (vegeu [Abast](#abast-i-fora-dabast)) | B, i a més l'indicador "totes bloquejades/desbloquejades" a la pantalla d'espai | També l'indicador a les particions i les dreceres a recents i a portes obertes massa estona | Llista de comprovació a la demo final, abans de dilluns, i correcció del professor | E01–E04 |
| **OKR-2 — Llenguatge de l'usuari** | Textos visibles sense identificadors tècnics, en els 3 idiomes | Text tècnic en anglès | Cap estat es mostra com a `locked` o `closed=true`. Tots els textos fixos passen per l'i18n | Canviant l'idioma, totes les pantalles i missatges canvien sense deixar cap text sense traduir | També es tradueixen els motius de rebuig del servidor (vegeu OQ-3) | Es recorren les 2 pantalles i els missatges en ca, es i en abans de l'entrega | E01, E02 |
| **OKR-3 — Resposta durant el retard** | Accions que mostren indicador de càrrega i desactiven el botó amb `Thread.sleep(5000)` | 0 (l'usuari no veu cap canvi) | 100% de les accions sobre portes | 100% de les accions sobre portes i àrees | A més, la taula d'abans i després a `docs/mesures.md` té el temps mitjà per tipus de petició | Experiment de la sessió 8 amb `request_timer.dart`, i resultats a `docs/mesures.md` | E03, E04 |

**Contramètriques:**
- Per a OKR-1: cap requisit fora de [decisions.md](decisions.md). Una funcionalitat extra que posa en risc la B no compta.
- Per a OKR-3: el `Thread.sleep(5000)` no pot quedar al servidor que s'entrega.

## Invariants

- **INV-1 — El servidor decideix:** l'app shall mostrar el resultat de cada acció només a partir de la resposta del servidor.
- **INV-2 — Prevenció d'errors només visual:** l'app shall desactivar els botons que no tenen sentit segons l'estat mostrat, sense deduir el resultat de l'acció.
- **INV-3 — Text traduïble:** cada text visible per a l'usuari shall passar per l'i18n (ca, es, en).
- **INV-4 — Estat coherent:** cada estat de porta shall tenir la mateixa icona, el mateix color i el mateix text a totes les pantalles, segons la taula de [decisions §6](decisions.md#6-usabilitat).
- **INV-5 — Xarxa en un sol lloc:** només `core/` shall conèixer la URL del servidor, les peticions HTTP i la credencial 11343, que es defineix en una sola constant.
- **INV-6 — Espera visible:** IF una petició al servidor és en curs, THEN l'app shall mostrar un indicador de càrrega i desactivar l'acció que l'ha llançada.
- **INV-7 — Error llegible:** IF el servidor no respon o respon amb error, THEN l'app shall mostrar un missatge llegible i mantenir l'últim estat conegut.
- **INV-8 — Hora correcta:** l'app shall enviar la data i hora en format `yyyy-MM-ddTHH:mm`, de 24 hores.
- **INV-9 — Servidor intacte:** el canvi al servidor Java shall limitar-se als quatre punts de [decisions §7](decisions.md#7-canvis-al-servidor-java), més l'excepció opcional de l'indicador de particions que s'hi descriu.

## Conceptes compartits i fronteres

| Concepte | Què és | Estats principals | On viu el registre |
|---|---|---|---|
| Àrea | Partició o espai de l'edifici (Composite) | — | Servidor Java |
| Partició | Àrea que conté altres àrees | — | Servidor Java |
| Espai | Àrea amb les portes que hi donen accés | — | Servidor Java |
| Porta | Punt d'accés a un espai | `locked`, `unlocked`, `unlocked_shortly`, `propped`, i oberta o tancada | Servidor Java |
| Arbre | Resposta de `get_children`: un node i els seus fills (profunditat 1) | — | Servidor Java, i còpia a l'app |
| Resultat d'una porta | Resposta de `reader`: `authorized`, `state`, `closed`, `reasons` | autoritzada o rebutjada | Servidor Java (resposta) |
| Resultat d'una àrea | Resposta de `area`: un resultat per cada porta (`requestsDoors`) | totes, algunes o cap autoritzada | Servidor Java (resposta) |
| Credencial | Identitat amb què l'app actua (11343, Ana) | — | Constant a `core/` de l'app |
| Idioma | Llengua de la interfície | ca, es, en | App |

```mermaid
flowchart LR
  App["App Flutter (Chrome)"] -- "get_children?id" --> WS["WebServer Java :8080"]
  App -- "reader?credential&action&datetime&doorId" --> WS
  App -- "area?credential&action&datetime&areaId" --> WS
  WS -- "JSON: arbre / resultats" --> App
  Sim["Simulador web"] -- "reader, area, refresh" --> WS
```

**Fronteres:**
- **Servidor Java:** és d'aquest mateix repositori. Rep peticions HTTP GET i respon amb JSON i `Access-Control-Allow-Origin: *`.
- **Simulador web:** pot canviar portes sense passar per l'app. Per això l'app refresca quan es torna enrere i també periòdicament.

## Recorreguts

**UJ-1 — L'Ana consulta l'estat d'una porta.** Obre l'app, que comença a l'arrel (`ROOT`). Entra a una partició i després a un espai, i veu les seves portes amb l'estat i si són obertes o tancades (E01). Tot el text surt en el seu idioma (E02). Amb Home torna a l'arrel.

**UJ-2 — L'Ana actua sobre una porta.** A la pantalla de l'espai prem bloquejar, desbloquejar, obrir o tancar. Només hi té actius els botons que tenen sentit. Mentre espera veu l'indicador de càrrega, i després veu l'estat nou o el motiu del rebuig (E03).

**UJ-3 — L'Ana bloqueja una planta sencera.** Des d'una partició o un espai demana bloquejar-la. El servidor ho prova porta per porta, i l'app en mostra un resum i les portes que han fallat amb el motiu (E04).

```mermaid
flowchart TD
  A["Ana prem 'Bloquejar' a una àrea"] --> B["Indicador de càrrega, botó desactivat"]
  B --> C{"Resposta del servidor"}
  C -- "totes autoritzades" --> D["Missatge: àrea bloquejada"]
  C -- "algunes" --> E["Resum 'X de N bloquejades' + portes que han fallat i motiu"]
  C -- "cap / error" --> F["Missatge d'error llegible, estat anterior"]
  D & E & F --> G["Refresc de l'arbre"]
```

## Matriu de capacitats

| ID | Capacitat | Èpiques | OKRs |
|---|---|---|---|
| **CAP-1** | Navegar per la jerarquia | E01 | OKR-1 |
| **CAP-2** | Mostrar l'estat de les portes i àrees de manera entenedora | E01, E04 | OKR-1, OKR-2 |
| **CAP-3** | Interfície multilingüe | E02 | OKR-2 |
| **CAP-4** | Accions sobre portes | E03 | OKR-1, OKR-3 |
| **CAP-5** | Accions sobre àrees | E04 | OKR-1, OKR-3 |
| **CAP-6** | Resposta visible durant l'espera, i mesura | E03, E04 | OKR-3 |

## Mapa d'èpiques

Ordre: E01 → E02 → E03 → E04. Els idiomes van just després de la base perquè tots els textos nous neixin traduïbles i no calgui reescriure'ls al final.

### E01: Navegació i estat de les portes
- **Capacitats:** CAP-1 i CAP-2. **Mou:** OKR-1 i OKR-2.
- **Què lliura:** la base del tutorial connectada al servidor real (`get_children` al servidor i a l'app), el botó Home, particions, espais i portes diferenciats, i l'estat de cada porta amb icona, color i text.
- **Com es comprova:** des de l'arrel s'arriba a les portes de qualsevol espai, i un canvi fet al simulador es veu a l'app sense reiniciar-la.
- **Depèn de:** res. És la primera.
- **Desat per a aquesta èpica:** refresc quan es torna enrere (tutorial 5.3) i refresc periòdic amb `Timer` (5.2). `findAreaById("ROOT")` retorna l'arrel. El component de l'estat és `door_state_badge.dart`.

### E02: Idiomes
- **Capacitats:** CAP-3. **Mou:** OKR-2.
- **Què lliura:** l'app en català, castellà i anglès, amb fitxers `.arb`.
- **Com es comprova:** canviant l'idioma, totes les pantalles d'E01 queden traduïdes.
- **Depèn de:** les pantalles d'E01.
- **Desat per a aquesta èpica:** és la millora preferida del professor. Textos com "Bloquejada" o "Oberta", mai `locked` ni `closed=false`.

### E03: Accions sobre portes
- **Capacitats:** CAP-4 i CAP-6. **Mou:** OKR-1 i OKR-3.
- **Què lliura:** bloquejar, desbloquejar, obrir i tancar una porta, amb indicador de càrrega i el resultat o el motiu del rebuig.
- **Com es comprova:** amb un retard de 5 s, l'Ana veu l'indicador i, en acabar, l'estat nou de la porta.
- **Depèn de:** E01 (pantalla d'espai) i E02 (textos).
- **Desat per a aquesta èpica:** `door_actions.dart`. Mesura de cada petició amb `Stopwatch` a `request_timer.dart` i experiment d'abans i després a `docs/mesures.md`. S'ha de treure el `Thread.sleep` després de l'experiment.

### E04: Accions sobre àrees
- **Capacitats:** CAP-5, CAP-6 i la part d'àrea de CAP-2. **Mou:** OKR-1 i OKR-3.
- **Què lliura:** bloquejar i desbloquejar una partició o un espai sencer, amb un resum ("3 de 5 bloquejades") i la llista de portes que han fallat, amb el motiu que dona el servidor.
- **Com es comprova:** si es bloqueja una àrea amb una porta oberta, el resum diu quantes s'han bloquejat i quina ha fallat i per què.
- **Depèn de:** E03 (mateix patró d'acció, espera i resultat).
- **Desat per a aquesta èpica:** `area_actions.dart`. És la més incerta, pel bloqueig a mitges. L'indicador "totes bloquejades/desbloquejades" és extra (nota A): a l'espai, amb l'estat de les portes que ja rebem; a les particions, només amb el camp opcional del servidor.

**Primera èpica:** E01, perquè totes les altres en depenen.

**La més incerta:** E04. Si falta temps, se'n retalla l'indicador "totes bloquejades/desbloquejades". Bloquejar i desbloquejar àrees, amb el resum, es manté perquè la B ho exigeix.

## Decisions ajornades i riscos

| ID | Decisió o pregunta | Qui la resol | Quan |
|---|---|---|---|
| **OQ-1 — Com es tria l'idioma** | Segueix l'idioma del navegador o hi ha un selector a l'app? | E02 | En començar E02 |
| **OQ-3 — Motius del servidor** | El servidor torna els motius (`reasons`) com a text en anglès. Es mostren tal com arriben o es tradueixen a l'app? | E02 / E04 | En començar E04 |

**Riscos:**
- **Temps:** l'entrega és dilluns 21/12/2026. Es mitiga treballant en l'ordre E01 → E04 i deixant el que és extra (A) per al final.
- **Refresc periòdic durant una acció:** el `Timer` pot redibuixar la llista mentre hi ha una acció en curs i amagar-ne l'indicador. Es resol a E03.
- **`Thread.sleep(5000)` oblidat al servidor:** forma part de la contramètrica d'OKR-3 i es comprova a la llista de la demo.

**Entrega:**

| Fita | Data |
|---|---|
| E01, E02 i E03 acabades, amb les mesures | dissabte 19/12 |
| E04 acabada | diumenge 20/12, matí |
| Proves de punta a punta i repàs del codi | diumenge 20/12, tarda |
| Demo amb llista de comprovació i entrega | dilluns 21/12 |
