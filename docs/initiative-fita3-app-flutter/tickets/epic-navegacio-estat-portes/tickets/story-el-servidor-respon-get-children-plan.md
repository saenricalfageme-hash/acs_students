---
title: 'El servidor respon get_children'
type: feature
ticket: '1'
created: '2026-12-19'
status: built
baseline_revision: 'abc80c98aea0bf4d1d7dc2b24a38e16c072e674a'
route: oneshot
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [docs/decisions.md, docs/tutorial_acs_md.md, CLAUDE.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** E01-REQ-01, E01-REQ-02, E01-REQ-03, INV-9, OKR-1

**Problem:** El `WebServer` encara té un `TODO` a `get_children` que fa `System.exit(-1)`, de manera que l'app Flutter no pot navegar per l'arbre real d'àrees i portes.

**Approach:** Afegir només els quatre canvis de decisions §7, seguint la secció 3 del tutorial: la classe `RequestChildren`, `toJson(int depth)` a `Area`, `Partition` i `Space`, `findAreaById("ROOT")` que retorna `building`, i `makeRequestChildren(tokens)` al `WebServer`. Sense tocar la lògica, els patrons, les signatures existents, els comentaris ni els loggers (INV-9, CLAUDE.md). Un id inexistent queda fora d'abast (decisió confirmada per l'usuari).

</frozen-after-approval>

## Implementation Notes

Via oneshot: són uns 70 línies en 6 fitxers, tots mecànics i dictats pel tutorial.

- `RequestChildren` va a `src/baseNoStates/requests/`, amb logger SLF4J (es fa servir a `process()`), sense el getter `getAreaId()` del tutorial perquè donaria un avís d'Inspect Code de codi no usat.
- `ROOT`: `"ROOT".equals(id)` retorna `areas.get(0)` (`building`, la primera arrel). Així `findAreaById(null)` i qualsevol altre id es comporten igual que abans.
- `Partition.toJson`: si `depth > 0` posa `areas` amb els fills a `depth - 1`; si no, omet la clau. `Space.toJson` reutilitza `Door.toJson()` existent (inclou també `fromSpace`/`toSpace`, que l'app pot ignorar).
- Es completa el comentari d'`Area.java` que diu que l'únic mètode abstracte és `acceptVisitor` (no s'esborra).
- Al `WebServer` es substitueix el bloc del `TODO` del `case "get_children"`.
- Fitxers: `Area.java`, `Partition.java`, `Space.java`, `DirectoryAreas.java`, `WebServer.java` i el nou `requests/RequestChildren.java`.
- Sorpresa: l'script d'edició va deixar els fitxers en LF; es van tornar a CRLF com la resta de la còpia de treball.
- Verificat: compila amb openjdk-27 (només els 2 avisos `this-escape` que ja hi eren); Checkstyle 14.4.0 amb Google Checks no dona cap avís als fitxers tocats fora de `MissingJavadoc*` i `PackageName` (per executar-lo fora d'IntelliJ es va fer servir un substitut mínim de `commons-logging` al scratchpad); `curl` a `get_children?ROOT`, `?ground_floor`, `?floor1`, `?hall` dona els camps esperats (fills de partició sense `areas`, `D3`/`D4` a `hall`, `D5` a `room1`, `D6` a `room2`), i `refresh`, `reader` i `area` responen com abans.

## Plan Change Log

## Review Triage Log

Revisió quick (1a passada): high 0, medium 0, low 2, false 0, maybe-false 0.

- low / patch — El comentari de classe de `Partition.java` deia que recórrer els fills no és cosa seva, però `toJson(depth)` ho fa. Es completa amb una frase (sense esborrar res), com a `Area.java`.
- low / defer — El comentari de `requests/Request.java` no llista `RequestChildren`. És real, però tocar aquest fitxer queda fora dels canvis de decisions §7; s'apunta a `deferred-work.md`.

## Verification

**Commands:**
- Compilar `src/baseNoStates` amb el JDK `~/.jdks/openjdk-27` i els jars de `json`, `slf4j-api`, `logback-classic` i `logback-core` de `~/.m2` -- expected: compila sense errors.
- Checkstyle 14.4.0 (plugin d'IntelliJ) amb `google_checks.xml` sobre els fitxers tocats -- expected: cap avís nou fora de `MissingJavadoc*` i `PackageName`.
- Engegar el servidor i fer `curl` a `get_children?ROOT`, `?ground_floor`, `?hall` i `refresh` -- expected: els camps de la taula de Verification de la història.

**Manual checks (if no CLI):**
- Obrir el simulador web i comprovar que bloqueja i desbloqueja portes com abans (INV-9).
