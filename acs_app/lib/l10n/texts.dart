// Textos fixos de la interfície, tots en un sol lloc perquè l'èpica d'idiomes
// els passi als fitxers .arb.
const String appTitle = 'ACS';
const String homeTooltip = "Torna a l'inici";
const String noDoors = 'Aquest espai no té portes.';
const String connectionError =
    "No s'ha pogut connectar amb el servidor. Comprova que està engegat: "
    "l'app ho torna a provar sola cada pocs segons, o prem el botó d'inici.";

const String stateLocked = 'Bloquejada';
const String stateUnlocked = 'Desbloquejada';
const String stateUnlockedShortly = 'Desbloquejada uns segons';
const String statePropped = 'Oberta massa estona';
const String stateUnknown = 'Estat desconegut';
const String doorOpen = 'Oberta';
const String doorClosed = 'Tancada';

String doorRoute(String fromSpace, String toSpace) => '$fromSpace → $toSpace';
