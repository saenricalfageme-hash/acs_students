# Decisions de disseny – Fita 3 (app client en Flutter)

Aquest document recull les decisions que hem pres per a l'app client i el motiu de cadascuna.
Qualsevol agent o persona que treballi en aquest projecte les ha de seguir. Si una decisió
canvia, s'actualitza aquí amb el motiu del canvi.

Documents de referència (a `docs/`):
- `explicacio_fita3.pdf`: enunciat de la fita 3 i llista de millores suggerides.
- `tutorial_acs_md.md`: tutorial oficial que construeix la base de l'app.
- `sessio_8_practiques_acs_delay.pdf`: com bloquejar/desbloquejar portes i el problema del retard.

---

## 1. Abast

**Obligatori (base del tutorial i "How to start" de l'enunciat):**
1. Navegació per la jerarquia: particions → espais → portes, amb pantalles diferents per a àrees i portes.
2. Diferenciar visualment particions, espais i portes.
3. Botó Home que torna a l'arrel.
4. Mostrar l'estat de cada porta (locked, unlocked, unlocked_shortly, propped) i si és oberta o tancada, de manera que un usuari ho entengui sense saber res del sistema.
5. Connexió real amb el servidor Java (`get_children`, `reader`, `area`).

**Millores de l'enunciat que farem, per ordre de prioritat:**
1. Internacionalització i localització a 3 idiomes: català, castellà i anglès (és la preferida del professor).
2. Accions d'obrir i tancar porta, mostrant-ne el resultat.
3. Accions de bloquejar/desbloquejar àrees, amb missatge clar quan no es pot (porta oberta, propped o unlocked_shortly).
4. Indicar quan totes les portes d'una àrea estan bloquejades o totes desbloquejades.
5. Icones i colors intuïtius per als estats i les accions.

**Dreceres (punt 5 dels suggeriments):** àrees i portes recents, i portes propped (§10).

---

## 2. Principi general: el servidor té la lògica, l'app només la mostra

Tota la lògica de negoci (estats de les portes, permisos, horaris) ja és al servidor Java
(patrons State, Composite, Visitor, Singleton, Observer de les fites 1 i 2). L'app **no
duplica** aquesta lògica: demana dades, les mostra i envia ordres.

**Per què:** una sola font de veritat. Si l'app decidís per compte propi si una porta es pot
bloquejar, podria contradir el servidor.

**Aclariment (prevenció d'errors):** l'app pot desactivar els botons que no tenen sentit segons
l'estat que mostra (per exemple, "obrir" una porta bloquejada). Això és només presentació: el
resultat de qualsevol acció i els missatges d'error surten sempre de la resposta del servidor.

---

## 3. Estructura del projecte Flutter

L'app es crea a `acs_students/acs_app/` i s'organitza per responsabilitat, no amb tots els
fitxers a `lib/`:

```
lib/
  main.dart                 → arrencada de l'app, tema i idiomes
  core/
    api_client.dart         → única peça que coneix URLs i HTTP (BASE_URL, sendRequest)
    request_timer.dart      → mesura i registra el temps de cada petició
    date_utils.dart         → format de data/hora que espera el servidor
    app_clock.dart          → hora simulada de proves i currentTime()
  model/
    tree.dart               → Area, Partition, Space, Door, Tree (Composite)
  features/
    areas/
      screen_partition.dart → llista de particions i espais fills
      area_actions.dart     → bloquejar/desbloquejar una àrea
    doors/
      screen_space.dart     → llista de portes d'un espai
      door_actions.dart     → obrir, tancar, bloquejar, desbloquejar una porta
    shortcuts/
      recent_items.dart     → àrees i portes recents, en memòria
      screen_shortcuts.dart → pantalla amb "Recents" i "Obertes massa estona"
  widgets/
    door_state_badge.dart   → icona + color + text de l'estat d'una porta
    loading_overlay.dart    → indicador de càrrega sobre la llista
    clock_display.dart      → rellotge de la barra i selector d'hora simulada
  l10n/
    app_ca.arb, app_es.arb, app_en.arb
```

**Per què:** algú que obre el projecte per primer cop troba cada cosa on l'espera. Les
pantalles no saben res d'HTTP, i si canvia el servidor (per exemple amb ngrok) només es toca
`core/api_client.dart`.

---

## 4. Patrons i decisions de codi

- **Composite al model:** `Area` (abstracta) → `Partition` / `Space`, el mateix que al
  servidor Java. Així el model del client i el del servidor es corresponen.
- **Facade per a la xarxa:** les pantalles criden funcions com `getTree(id)` o
  `lockDoor(door)`. No construeixen URLs ni llegeixen codis HTTP.
- **Selecció d'usuari:** en obrir l'app es tria un dels 7 usuaris (pantalla «Iniciar sessió») i
  la credencial de l'usuari actual es fa servir a totes les peticions `reader` i `area`. La llista
  d'usuaris, l'usuari actual i la credencial viuen només a `core/users.dart`. La llista és una
  **còpia de demo** de les dades del servidor (`DirectoryUsers.java`), perquè el servidor no té cap
  petició per obtenir-los. L'usuari actual es mostra a la barra superior i es pot canviar.
  Tots els usuaris veuen els mateixos botons, segons l'estat de la porta: l'app no sap els
  permisos de cada grup (§2) i és el servidor qui rebutja l'acció amb el motiu.
- **Gestió d'estat amb `StatefulWidget` + `setState` + `FutureBuilder`**, com al tutorial.
  No fem servir Provider, Riverpod, Bloc ni similars: per a una app d'aquesta mida no aporten
  res i farien el codi més difícil d'explicar.
- **Noms del tutorial:** mantenim `ScreenPartition`, `ScreenSpace`, `Tree`, `getTree`, etc.,
  perquè el professor reconegui l'estructura.
- **Refresc en tornar enrere** (secció 5.3 del tutorial) i **refresc periòdic** amb `Timer`
  (secció 5.2), perquè els canvis fets des del simulador es vegin a l'app.

---

## 5. Mesures (per justificar millores amb dades)

- Cada petició al servidor es cronometra amb `Stopwatch` a `core/request_timer.dart` i es
  registra al log: tipus de petició, àrea o porta, temps en ms i codi de resposta.
- Experiment de la sessió 8: afegir temporalment `Thread.sleep(5000)` al `WebServer` i
  comparar:
  - **Abans:** l'usuari prem el botó i no veu cap canvi durant el retard.
  - **Després:** indicador de càrrega i botó desactivat mentre s'espera.
- Els resultats (taula amb temps mitjans i el comportament observat) s'apunten a
  `docs/mesures.md`.

---

## 6. Usabilitat

Seguim Material Design 3 i les heurístiques de Nielsen, sobretot:

- **Visibilitat de l'estat del sistema:** indicador de càrrega durant les peticions; estat de
  cada porta sempre visible amb icona + color + text (no només color, per accessibilitat).
- **Prevenció d'errors:** els botons que no tenen sentit segons l'estat mostrat es desactiven
  (per exemple, "obrir" una porta bloquejada), però l'app no decideix el resultat: el que es
  mostra després d'una acció i els motius d'error vénen de la resposta del servidor (vegeu §2).
  Si una àrea no es pot bloquejar, es diu per què amb el motiu que dona el servidor.
- **Bloqueig d'àrea a mitges:** el servidor processa la petició `area` porta per porta, i
  pot passar que unes s'autoritzin i altres no. L'app mostra un resum del tipus "3 de 5
  bloquejades" i la llista de les portes que han fallat amb el motiu que dona el servidor.
- **Llenguatge de l'usuari:** textos com "Bloquejada" o "Oberta", no `locked` o
  `closed=false`. Tots els textos passen per l'i18n.
- **Coherència:** les mateixes icones i colors per al mateix estat a totes les pantalles.
- **Control de l'usuari:** botó Home sempre visible i fletxa enrere estàndard.
- **Llista de particions per seccions:** a la pantalla d'àrees, les particions surten sota
  «Plantes» i els espais sota «Espais» (per exemple, a `building`: `basement`, `ground_floor`,
  `floor1` / `stairs`, `exterior`), amb els títols traduïts. Només es mostren les capçaleres si
  hi ha fills dels dos tipus (a `ground_floor` no). Decisió presa a partir del disseny fet a
  Figma.

Proposta de codificació visual dels estats:

| Estat | Icona | Color |
|---|---|---|
| locked | cadenat tancat | vermell |
| unlocked | cadenat obert | verd |
| unlocked_shortly | rellotge + cadenat obert | taronja |
| propped | avís | groc/ambre |
| oberta / tancada | porta oberta / porta tancada | neutre |

El botó de l'acció `unlock_shortly` (porta bloquejada) fa servir la mateixa icona que l'estat
`unlocked_shortly` (`Icons.lock_clock`), amb tooltip traduït.

---

## 7. Canvis al servidor Java

Només els necessaris, seguint la secció 3 del tutorial:
- Classe `RequestChildren` (implementa `Request`).
- `toJson(int depth)` a `Area`, `Partition` i `Space`.
- `findAreaById("ROOT")` retorna l'àrea arrel.
- `case "get_children"` al `WebServer` (ara hi ha un `TODO` que fa `System.exit(-1)`).

No es toca la resta de la lògica de les fites 1 i 2.

**Excepció opcional (només si sobra temps, nota A):** per indicar a la pantalla d'una partició
que totes les seves portes estan bloquejades o totes desbloquejades, es pot afegir un camp al
JSON de `get_children`, calculat al servidor reutilitzant el `GetDoorsGivingAccessVisitor`
existent.

**Per què:** la resposta de `get_children` d'una partició (profunditat 1) no inclou l'estat de
les portes de les àrees filles. Calcular-ho a l'app per partició voldria dir moltes peticions;
al final es fa al client amb l'estructura (una vegada) i un únic `refresh` (§10), de manera que
aquest camp opcional no ha calgut. A la pantalla d'un espai l'indicador es calcula amb l'estat
de les portes que ja rebem.

---

## 8. Estil del codi

- Comentaris només on aporten informació que el codi no diu. Res de comentaris genèrics del
  tipus "This widget builds the UI".
- Comentaris en català, igual que al codi Java del projecte.
- Res de `print`: es fa servir el paquet `logger`, com suggereix el tutorial.
- Format de data per al servidor: `yyyy-MM-ddTHH:mm` (amb `HH` de 24 hores; la sessió 8 fa
  servir `hh`, que és de 12 hores i a la tarda enviaria una hora incorrecta).

---

## 9. Entorn

- L'app s'executa a Chrome: `flutter run -d chrome`.
- El servidor ha d'estar engegat a `http://localhost:8080` abans d'obrir l'app.
- El servidor ja envia `Access-Control-Allow-Origin: *`, així que no hi ha problemes de CORS.

---

## 10. Dreceres: recents i portes obertes massa estona

Un botó d'icona a la barra de `ScreenPartition` i `ScreenSpace` obre una pantalla amb dues
pestanyes (`features/shortcuts/`):

- **Recents:** les últimes 10 àrees visitades i portes sobre les quals s'ha actuat, només en
  memòria (no es desen) i es buiden en triar un usuari (§4). Tocar-ne una navega a la seva pantalla; una porta porta a l'espai on és.
- **Obertes massa estona:** les portes en estat `propped`, obtingudes amb la petició `refresh`
  que ja existeix (retorna totes les portes), amb el mateix refresc cada 5 s.

Una àrea o porta compta com a recent encara que l'acció o la càrrega falli, perquè l'usuari hi
ha interactuat igualment.

**Es fa sense tocar el servidor.** No cal cap petició ni camp nous.

**Indicador d'estat de les portes a les files de `ScreenPartition`:** l'app demana l'estructura
de l'edifici una sola vegada per arrencada (un `get_children` per partició, fet pel client) i,
cada 5 s, una sola petició `refresh` amb totes les portes. Amb el `toSpace` de cada porta es
calcula l'estat de cada àrea (icona + color + text; `propped` té prioritat). Això substitueix
l'alternativa descartada d'una petició per partició: només hi ha una petició cada 5 s, i el
servidor no canvia.

---

## 11. Rellotge i hora simulada

La barra superior mostra un rellotge (data, dia de la setmana i hora, traduïts a ca/es/en) i un
botó per triar una **hora simulada**. És un mode de proves, com el selector del simulador, per
demostrar els horaris dels grups (un Employee només entra dins el seu horari) sense esperar ni
canviar el rellotge de l'ordinador.

- L'hora simulada és **fixa** (no avança), només **en memòria** (no es desa) i viu a
  `core/app_clock.dart` (`simulatedTime`, `currentTime()`), com `currentUser`. Es manté en
  canviar d'usuari o d'idioma.
- Només les peticions `reader` i `area` la fan servir al paràmetre `datetime`; `get_children`
  i `refresh` no en porten.
- Si és activa, el rellotge es mostra amb un altre color i el text «Hora simulada»; un botó
  torna a l'hora real.
- L'app no decideix si una acció és permesa per l'horari (§2): el servidor respon.
