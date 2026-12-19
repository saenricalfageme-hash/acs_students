// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ACS';

  @override
  String get homeTooltip => 'Back to start';

  @override
  String get noDoors => 'This space has no doors.';

  @override
  String get connectionError =>
      'Could not connect to the server. Check that it is running: the app retries on its own every few seconds, or press the home button.';

  @override
  String get stateLocked => 'Locked';

  @override
  String get stateUnlocked => 'Unlocked';

  @override
  String get stateUnlockedShortly => 'Unlocked for a few seconds';

  @override
  String get statePropped => 'Open for too long';

  @override
  String get stateUnknown => 'Unknown state';

  @override
  String get doorOpen => 'Open';

  @override
  String get doorClosed => 'Closed';

  @override
  String doorRoute(String fromSpace, String toSpace) {
    return '$fromSpace → $toSpace';
  }

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageCatalan => 'Català';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';
}
