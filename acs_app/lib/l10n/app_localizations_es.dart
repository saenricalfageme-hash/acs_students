// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'ACS';

  @override
  String get homeTooltip => 'Volver al inicio';

  @override
  String get noDoors => 'Este espacio no tiene puertas.';

  @override
  String get connectionError =>
      'No se ha podido conectar con el servidor. Comprueba que está en marcha: la app lo vuelve a intentar sola cada pocos segundos, o pulsa el botón de inicio.';

  @override
  String get stateLocked => 'Bloqueada';

  @override
  String get stateUnlocked => 'Desbloqueada';

  @override
  String get stateUnlockedShortly => 'Desbloqueada unos segundos';

  @override
  String get statePropped => 'Abierta demasiado rato';

  @override
  String get stateUnknown => 'Estado desconocido';

  @override
  String get doorOpen => 'Abierta';

  @override
  String get doorClosed => 'Cerrada';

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
  String get tooltipLock => 'Bloquear';

  @override
  String get tooltipUnlock => 'Desbloquear';

  @override
  String get tooltipOpen => 'Abrir';

  @override
  String get tooltipClose => 'Cerrar';

  @override
  String actionResult(String doorId, String state, String closed) {
    return '$doorId: $state, $closed';
  }

  @override
  String actionDenied(String doorId, String reasons) {
    return '$doorId: acción no permitida. $reasons';
  }

  @override
  String actionError(String doorId) {
    return '$doorId: no se ha podido enviar la acción. Comprueba la conexión con el servidor.';
  }

  @override
  String get reasonUserNotFound => 'El usuario no existe';

  @override
  String reasonNoGroup(String user) {
    return 'El usuario $user no tiene ningún grupo asignado';
  }

  @override
  String reasonActionNotAllowed(String action, String group) {
    return 'La acción $action no está permitida para el grupo $group';
  }

  @override
  String reasonOutsideSchedule(String group) {
    return 'Ahora no está dentro del horario del grupo $group';
  }

  @override
  String reasonSpaceNotAllowed(String group) {
    return 'El grupo $group no tiene acceso a este espacio';
  }

  @override
  String get sectionFloors => 'Plantas';

  @override
  String get sectionSpaces => 'Espacios';

  @override
  String get tooltipLockArea => 'Bloquear el área';

  @override
  String get tooltipUnlockArea => 'Desbloquear el área';

  @override
  String areaLockSummary(int done, int total) {
    return '$done de $total bloqueadas';
  }

  @override
  String areaUnlockSummary(int done, int total) {
    return '$done de $total desbloqueadas';
  }

  @override
  String areaDoorLine(String doorId, String detail) {
    return '$doorId: $detail';
  }

  @override
  String get areaCouldNotLockOpen =>
      'No se ha podido bloquear: la puerta está abierta';

  @override
  String get areaDialogClose => 'Aceptar';

  @override
  String areaNoDoors(String areaId) {
    return '$areaId: esta área no tiene puertas.';
  }

  @override
  String areaActionError(String areaId) {
    return '$areaId: no se ha podido enviar la acción. Comprueba la conexión con el servidor.';
  }

  @override
  String spaceLockSummary(int locked, int total) {
    return '$locked de $total bloqueadas';
  }

  @override
  String get spaceAllLocked => 'Todas las puertas bloqueadas';

  @override
  String get spaceAllUnlocked => 'Todas las puertas desbloqueadas';

  @override
  String get areaAllLocked => 'Todas bloqueadas';

  @override
  String get areaAllUnlocked => 'Todas desbloqueadas';

  @override
  String areaProppedDoors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abiertas demasiado rato',
      one: '1 abierta demasiado rato',
    );
    return '$_temp0';
  }

  @override
  String get shortcutsTooltip => 'Atajos';

  @override
  String get shortcutsTitle => 'Atajos';

  @override
  String get tabRecent => 'Recientes';

  @override
  String get tabPropped => 'Abiertas demasiado tiempo';

  @override
  String get noRecents => 'Todavía no has visitado ninguna área ni puerta.';

  @override
  String get noProppedDoors => 'Ninguna puerta abierta demasiado tiempo';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginPrompt => 'Selecciona un usuario';

  @override
  String get tooltipUnlockShortly => 'Desbloquea unos segundos';

  @override
  String get userSelectorTooltip => 'Cambia de usuario';

  @override
  String get simulatedTimeLabel => 'Hora simulada';

  @override
  String get simulatedTimePickTooltip => 'Elegir una hora simulada';

  @override
  String get simulatedTimeResetTooltip => 'Volver a la hora real';
}
