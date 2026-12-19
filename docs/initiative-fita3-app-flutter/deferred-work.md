- source_plan: `docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-el-servidor-respon-get-children-plan.md`
  summary: Afegir RequestChildren a la llista d'implementacions del comentari de capçalera de `src/baseNoStates/requests/Request.java`.
  evidence: El comentari enumera RequestReader, RequestArea i RequestRefresh, i la història 1.1 hi afegeix una quarta implementació; tocar Request.java queda fora dels canvis permesos per decisions §7 i CLAUDE.md, i cal que l'usuari ho autoritzi.
- source_plan: `docs/initiative-fita3-app-flutter/tickets/epic-navegacio-estat-portes/tickets/story-l-ana-navega-des-de-l-arrel-fins-a-les-portes-d-un-espai-plan.md`
  summary: Afegir `flutter_localizations` i els `localizationsDelegates` a `MaterialApp` perquè els textos propis de Material (per exemple el tooltip "Back" de la fletxa enrere) surtin en ca, es i en.
  evidence: A la història 1.2, `acs_app/lib/main.dart` no declara cap delegat de localització, i el tooltip de la fletxa enrere es veu en anglès; la i18n és d'epic-idiomes (INV-3).
