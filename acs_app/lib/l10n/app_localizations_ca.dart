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
}
