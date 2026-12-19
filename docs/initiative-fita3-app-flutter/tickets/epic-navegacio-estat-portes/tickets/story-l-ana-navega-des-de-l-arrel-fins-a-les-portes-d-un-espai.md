---
id: 2
type: story
title: "L'Ana navega des de l'arrel fins a les portes d'un espai"
parent: epic-navegacio-estat-portes
covers: [E01-REQ-04, E01-REQ-05, E01-REQ-06, E01-REQ-07, E01-REQ-08, E01-REQ-13]
okrs: [OKR-1]
invariants: [INV-3, INV-5, INV-6, INV-7]
context: [docs/decisions.md, docs/tutorial_acs_md.md]
after: [1]
refined: true
hitl: false
risk: medium
---

# L'Ana navega des de l'arrel fins a les portes d'un espai

## Description

Es crea l'app `acs_app/` amb l'estructura de decisions §3, i l'Ana navega per l'arbre real que serveix la història 1, des de `ROOT` fins a les portes d'un espai, amb Home i amb particions, espais i portes diferenciats. És la base que fan servir totes les altres històries.

## Requirements

- **E01-REQ-04 — Inici a l'arrel:** WHEN l'app s'obre, l'app shall demanar al servidor `get_children` amb l'id `ROOT`.
- **E01-REQ-04 — Fills de l'arrel:** WHEN el servidor respon `ROOT`, l'app shall mostrar en una llista els fills de l'àrea arrel.
- **E01-REQ-05 — Entrar a una partició:** WHEN l'Ana tria una partició, l'app shall obrir una pantalla d'àrees amb els fills d'aquella partició.
- **E01-REQ-06 (OKR-1) — Entrar a un espai:** WHEN l'Ana tria un espai, l'app shall obrir una pantalla de portes amb les portes d'aquell espai.
- **E01-REQ-06 — Espai sense portes:** IF un espai no té cap porta, THEN l'app shall mostrar un missatge que ho diu en lloc d'una llista buida.
- **E01-REQ-07 — Home visible:** l'app shall mostrar el botó Home a la barra superior de la pantalla d'àrees i de la de portes.
- **E01-REQ-07 — Home:** WHEN l'Ana prem Home, l'app shall tornar a la pantalla de l'arrel.
- **E01-REQ-07 — Enrere:** WHEN l'Ana prem la fletxa enrere, l'app shall tornar a la pantalla anterior.
- **E01-REQ-08 — Tipus diferenciats:** l'app shall mostrar cada partició, espai i porta de la llista amb una icona pròpia del seu tipus.
- **E01-REQ-13 — Error de xarxa:** IF el servidor no respon a `get_children`, THEN l'app shall mostrar un missatge llegible en lloc de la llista.
- **E01-REQ-13 — Sense aturar-se:** IF el servidor no respon a `get_children`, THEN l'app shall continuar oberta i deixar prémer Home.

## Invariants & Boundaries

- Binding invariants: `INV-3` (text traduïble), `INV-5` (xarxa en un sol lloc), `INV-6` (espera visible), `INV-7` (error llegible)
- Must not change: el servidor Java; si l'app necessita un altre JSON, s'atura i es diu.
- Must not change: noms del tutorial (`ScreenPartition`, `ScreenSpace`, `Tree`, `getTree`) i el Composite del model, `Area` → `Partition` / `Space` (decisions §4).
- Must not change: gestió d'estat amb `StatefulWidget`, `setState` i `FutureBuilder`, sense Provider, Riverpod ni Bloc (decisions §4).
- Must not change: res de `print`; es fa servir el paquet `logger`, i els comentaris van en català (decisions §8).
- Fora d'aquesta història: l'estat de la porta i si és oberta o tancada (història 3). Aquí cada porta mostra només el seu id.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-04 | Servidor engegat, `flutter run -d chrome` | La primera pantalla llista `basement`, `ground_floor`, `floor1`, `stairs` i `exterior` | Manual a Chrome |
| E01-REQ-04 | JSON d'exemple de `get_children?ROOT` | `Tree` té com a arrel una `Partition` `building` amb 5 fills del tipus correcte | Test unitari de `tree.dart` |
| E01-REQ-05 | Prémer `ground_floor` | Pantalla d'àrees amb `room1`, `room2` i `hall` | Manual a Chrome |
| E01-REQ-06 | Prémer `hall` | Pantalla de portes amb `D3` i `D4` | Manual a Chrome |
| E01-REQ-06 | JSON d'exemple de `get_children?hall` | `Tree` té com a arrel un `Space` `hall` amb 2 portes | Test unitari de `tree.dart` |
| E01-REQ-06 | Prémer `exterior` | Missatge que l'espai no té portes | Manual a Chrome |
| E01-REQ-07 | A la pantalla de `hall`, prémer Home | Torna a la pantalla de l'arrel | Manual a Chrome |
| E01-REQ-08 | Pantalla de l'arrel | `basement` i `stairs` tenen icones diferents, i les portes en tenen una altra | Manual a Chrome |
| INV-6 | Mentre el servidor respon | Es veu un indicador de càrrega | Manual a Chrome |
| E01-REQ-13 | Servidor aturat, obrir l'app | Missatge llegible, sense pantalla vermella, i Home funciona | Manual a Chrome |
| INV-5 | Cerca de `localhost:8080`, `http.` i `11343` a `lib/` | Només apareixen a `lib/core/` | `grep` |

Verify: amb el servidor engegat, `flutter run -d chrome` obre l'arrel; l'Ana entra a `ground_floor`, després a `hall`, hi veu `D3` i `D4`, i Home la torna a l'arrel.

## References

- parent — docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/epic-navegacio-estat-portes.md, section Requirements
- decisions — docs/decisions.md, section 3. Estructura del projecte Flutter
- decisions — docs/decisions.md, section 4. Patrons i decisions de codi
- decisions — docs/decisions.md, section 6. Usabilitat
- decisions — docs/decisions.md, section 9. Entorn
- tutorial — docs/tutorial_acs_md.md, section 2. First two screens
- tutorial — docs/tutorial_acs_md.md, section 4. Connexion with the Java webserver : client side

## Notes

- Decision (2026-12-19, confirmada per l'usuari): aquesta història crea només els fitxers de decisions §3 que necessita (`main.dart`, `core/api_client.dart`, `model/tree.dart`, `screen_partition.dart`, `screen_space.dart`). La resta es creen a la història que els fa servir, sense fitxers buits.
- Decision (2026-12-19, confirmada per l'usuari): fins a epic-idiomes, els textos fixos es defineixen en un sol lloc perquè E02 els passi als `.arb` (INV-3).
- Decision (2026-12-19, confirmada per l'usuari): sense disseny d'UX propi, la disposició de les pantalles segueix el tutorial i decisions §6.
- Decision (2026-12-19, confirmada per l'usuari): un espai sense portes (`stairs`, `exterior`) mostra un missatge que ho diu, en lloc d'una llista buida.
