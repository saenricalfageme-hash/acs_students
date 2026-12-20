// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'ACS';

  @override
  String get homeTooltip => 'Torna a l\'inici';

  @override
  String get noDoors => 'Aquest espai no té portes.';

  @override
  String get connectionError =>
      'No s\'ha pogut connectar amb el servidor. Comprova que està engegat: l\'app ho torna a provar sola cada pocs segons, o prem el botó d\'inici.';

  @override
  String get stateLocked => 'Bloquejada';

  @override
  String get stateUnlocked => 'Desbloquejada';

  @override
  String get stateUnlockedShortly => 'Desbloquejada uns segons';

  @override
  String get statePropped => 'Oberta massa estona';

  @override
  String get stateUnknown => 'Estat desconegut';

  @override
  String get doorOpen => 'Oberta';

  @override
  String get doorClosed => 'Tancada';

  @override
  String doorRoute(String fromSpace, String toSpace) {
    return '$fromSpace → $toSpace';
  }

  @override
  String get languageTooltip => 'Idioma';

  @override
  String get languageCatalan => 'Català';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get tooltipLock => 'Bloqueja';

  @override
  String get tooltipUnlock => 'Desbloqueja';

  @override
  String get tooltipOpen => 'Obre';

  @override
  String get tooltipClose => 'Tanca';

  @override
  String actionResult(String doorId, String state, String closed) {
    return '$doorId: $state, $closed';
  }

  @override
  String actionDenied(String doorId, String reasons) {
    return '$doorId: acció no permesa. $reasons';
  }

  @override
  String actionError(String doorId) {
    return '$doorId: no s\'ha pogut enviar l\'acció. Comprova la connexió amb el servidor.';
  }

  @override
  String get reasonUserNotFound => 'L\'usuari no existeix';

  @override
  String reasonNoGroup(String user) {
    return 'L\'usuari $user no té cap grup assignat';
  }

  @override
  String reasonActionNotAllowed(String action, String group) {
    return 'L\'acció $action no està permesa per al grup $group';
  }

  @override
  String reasonOutsideSchedule(String group) {
    return 'Ara no és dins l\'horari del grup $group';
  }

  @override
  String reasonSpaceNotAllowed(String group) {
    return 'El grup $group no té accés a aquest espai';
  }

  @override
  String get sectionFloors => 'Plantes';

  @override
  String get sectionSpaces => 'Espais';

  @override
  String get tooltipLockArea => 'Bloqueja l\'àrea';

  @override
  String get tooltipUnlockArea => 'Desbloqueja l\'àrea';

  @override
  String areaLockSummary(int done, int total) {
    return '$done de $total bloquejades';
  }

  @override
  String areaUnlockSummary(int done, int total) {
    return '$done de $total desbloquejades';
  }

  @override
  String areaDoorLine(String doorId, String detail) {
    return '$doorId: $detail';
  }

  @override
  String get areaCouldNotLockOpen =>
      'No s\'ha pogut bloquejar: la porta és oberta';

  @override
  String get areaDialogClose => 'D\'acord';

  @override
  String areaNoDoors(String areaId) {
    return '$areaId: aquesta àrea no té portes.';
  }

  @override
  String areaActionError(String areaId) {
    return '$areaId: no s\'ha pogut enviar l\'acció. Comprova la connexió amb el servidor.';
  }

  @override
  String spaceLockSummary(int locked, int total) {
    return '$locked de $total bloquejades';
  }

  @override
  String get spaceAllLocked => 'Totes les portes bloquejades';

  @override
  String get spaceAllUnlocked => 'Totes les portes desbloquejades';

  @override
  String get areaAllLocked => 'Totes bloquejades';

  @override
  String get areaAllUnlocked => 'Totes desbloquejades';

  @override
  String areaProppedDoors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obertes massa estona',
      one: '1 oberta massa estona',
    );
    return '$_temp0';
  }

  @override
  String get shortcutsTooltip => 'Dreceres';

  @override
  String get shortcutsTitle => 'Dreceres';

  @override
  String get tabRecent => 'Recents';

  @override
  String get tabPropped => 'Obertes massa estona';

  @override
  String get noRecents => 'Encara no has visitat cap àrea ni cap porta.';

  @override
  String get noProppedDoors => 'Cap porta oberta massa estona';

  @override
  String get loginTitle => 'Iniciar sessió';

  @override
  String get loginPrompt => 'Selecciona un usuari';

  @override
  String get tooltipUnlockShortly => 'Desbloqueja uns segons';

  @override
  String get userSelectorTooltip => 'Canvia d\'usuari';

  @override
  String get simulatedTimeLabel => 'Hora simulada';

  @override
  String get simulatedTimePickTooltip => 'Tria una hora simulada';

  @override
  String get simulatedTimeResetTooltip => 'Torna a l\'hora real';
}
