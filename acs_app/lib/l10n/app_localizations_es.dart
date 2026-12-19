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
}
