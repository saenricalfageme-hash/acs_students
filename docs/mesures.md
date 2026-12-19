# Mesures del temps de resposta – Fita 3

Experiment de la sessió 8 (`docs/sessio_8_practiques_acs_delay.pdf`), fet el 19/12/2026 amb
l'app executant-se a Chrome i el servidor Java a `localhost:8080`.

## Com s'ha mesurat

- Cada petició de l'app es cronometra amb `Stopwatch` a `lib/core/request_timer.dart`, que
  escriu una línia al log amb el tipus de petició, la porta o àrea, el temps en ms i el codi
  de resposta (per exemple `reader D3 lock 36 ms -> 200`).
- Les dades s'han llegit a la consola del navegador (F12 → Console, filtre `ms`).
- Dues condicions:
  - **Sense retard:** el servidor tal com s'entrega.
  - **Amb retard:** `Thread.sleep(5000);` afegit temporalment al `WebServer` just després de
    `out.flush();`, tal com proposa la sessió 8. Un cop acabat l'experiment s'ha tret.

## Resultats

| Petició | Mostres | Sense retard: mitjana (mín–màx) | Amb retard: mitjana (mín–màx) |
|---|---|---|---|
| `get_children` (`hall`, `ROOT`, `exterior`) | 8 / 23 | 50 ms (18–68) | 5 041 ms (5 006–5 484) |
| `reader` lock | 1 / 2 | 36 ms | 5 014 ms (5 008–5 019) |
| `reader` unlock | 1 / 2 | 42 ms | 5 008 ms (5 007–5 008) |
| `reader` open | 1 / 4 | 69 ms | 5 012 ms (5 009–5 019) |
| `reader` close | 2 / 0 | 56 ms (33–79) | no mesurat |

*Mostres: nombre de peticions sense retard / amb retard.*

**Observació important:** cada acció sobre una porta fa **dues peticions seguides**: el
`reader` que executa l'acció i un `get_children` per tornar a llegir l'estat real de la porta
(el resultat el decideix sempre el servidor, decisions §2). Per tant, el temps que l'usuari
espera és la suma de les dues:

| | Temps percebut per una acció |
|---|---|
| Sense retard | ≈ 100 ms |
| Amb retard | ≈ 10 s |

## Abans i després

- **Abans** (codi de la sessió 8, amb botons de text i sense feedback): amb el retard,
  l'usuari prem el botó i durant uns 10 s no veu cap canvi. No sap si l'app ha rebut l'ordre,
  i és fàcil que torni a prémer el botó i enviï l'ordre dues vegades.
- **Després** (història 3.1):
  - Indicador d'espera a la fila de la porta mentre dura l'acció.
  - Tots els botons de la pantalla desactivats: només hi pot haver una acció alhora.
  - El refresc periòdic de cada 5 s s'atura mentre hi ha una acció en curs, perquè una
    resposta antiga no tapi l'estat nou.
  - Quan acaba, un SnackBar mostra l'estat real que ha tornat el servidor (per exemple
    «D3: Bloquejada, Tancada»).

## Decisions que justifiquen aquestes dades

- **Temps d'espera de 15 s** a `core/api_client.dart`: amb 5 s, totes les peticions de
  l'experiment haurien fallat per temps d'espera tot i que el servidor responia bé
  (5 006–5 484 ms).
- **Refresc periòdic cada 5 s**, que se salta si l'anterior encara no ha respost: amb peticions
  de 5 s, si no se saltés, les peticions s'acumularien.
- **Indicador d'espera i botons desactivats**: en condicions normals l'acció triga ~100 ms i
  gairebé no es veu, però amb una xarxa lenta (≈10 s) és l'única manera que l'usuari sàpiga
  que el sistema està treballant (heurística de Nielsen «visibilitat de l'estat del sistema»).

## Limitacions

- Menys mostres de les 5 per tipus previstes en alguns casos, i el `close` amb retard no
  s'ha mesurat.
- Les primeres peticions sense retard són més lentes (18 ms vs. 68 ms), segurament per
  l'escalfament de la JVM i del navegador.
- Servidor i client a la mateixa màquina: no inclou la latència d'una xarxa real.
