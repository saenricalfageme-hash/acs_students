# Instruccions per a l'agent (neteja d'estil i inspeccions)

## Context
Projecte Java d'una pràctica universitària (sistema de control d'accés a un edifici).
El codi és a `src/baseNoStates/`. Fa servir Logback (SLF4J) per al logging.

## Objectiu
Que el codi passi el Checkstyle amb la configuració **Google Checks** i que l'**Inspect Code**
d'IntelliJ (categoria Java) no doni avisos, **sense canviar el comportament del programa**.
Els informes amb els avisos a corregir són a la carpeta `informes/`.

## Limitacions OBLIGATÒRIES
1. **No modificar cap patró de disseny** ni la seva estructura: Composite (Area, Space,
   Partition), State (DoorState i subclasses), Observer (Clock, ClockObserver),
   Singleton (Directory*, Clock) i Visitor (Visitor i les classes *Visitor).
2. **No esborrar codi** (mètodes, atributs, classes) encara que sembli que no es fa servir.
3. **No canviar el funcionament**: ni la lògica, ni els valors, ni el text de les respostes
   JSON, ni els identificadors entre cometes (per exemple `"IT"`, `"D1"`, `"ground_floor"`).
4. **No canviar signatures públiques** (noms de mètodes, paràmetres, tipus de retorn).
5. **No tocar** `src/simulator/`, `src/logback.xml` ni la carpeta `.idea/`.
6. **No afegir comentaris Javadoc** (`/** ... */`): el professor no els vol.
7. **No esborrar els comentaris existents** ni els loggers (`private static final Logger`).

## Què sí que es pot fer
- Formatar el codi segons Google Java Style (2 espais, línies de màxim 100 caràcters,
  imports en un sol bloc i en ordre alfabètic, espais i línies en blanc).
- Partir línies llargues, reordenar imports, canviar noms de **variables locals**.
- Aplicar millores de l'Inspect Code que no canviïn el comportament
  (`final`, `isEmpty()`, simplificar condicions equivalents...).

## Quan un avís NO es pot arreglar sense trencar les limitacions
No canviïs el codi. Silencia l'avís just en aquell lloc i **justifica-ho sempre** amb un
comentari a la línia de sobre. Per exemple:
- Inspect Code: `//noinspection NomDeLaInspeccio` o `@SuppressWarnings("NomDeLaInspeccio")`
- Checkstyle: `// CHECKSTYLE.OFF: NomDeLaRegla` ... `// CHECKSTYLE.ON: NomDeLaRegla`

Excepcions ja acceptades, que **no** cal tocar:
- Regles de Javadoc de Checkstyle (`MissingJavadocType`, `MissingJavadocMethod`...).
- `PackageName` (`baseNoStates`), justificat a `Main.java`.

## Com treballar
1. Treballa **arxiu per arxiu** i fes canvis mínims.
2. Després de cada canvi, el projecte ha de **compilar**.
3. En acabar, fes una **llista dels canvis** per arxiu i dels avisos silenciats, amb el motiu.