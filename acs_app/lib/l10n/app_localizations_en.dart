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

  @override
  String get tooltipLock => 'Lock';

  @override
  String get tooltipUnlock => 'Unlock';

  @override
  String get tooltipOpen => 'Open';

  @override
  String get tooltipClose => 'Close';

  @override
  String actionResult(String doorId, String state, String closed) {
    return '$doorId: $state, $closed';
  }

  @override
  String actionDenied(String doorId, String reasons) {
    return '$doorId: action not allowed. $reasons';
  }

  @override
  String actionError(String doorId) {
    return '$doorId: the action could not be sent. Check the connection to the server.';
  }

  @override
  String get reasonUserNotFound => 'The user does not exist';

  @override
  String reasonNoGroup(String user) {
    return 'User $user has no group assigned';
  }

  @override
  String reasonActionNotAllowed(String action, String group) {
    return 'Action $action is not allowed for group $group';
  }

  @override
  String reasonOutsideSchedule(String group) {
    return 'It is currently outside the schedule of group $group';
  }

  @override
  String reasonSpaceNotAllowed(String group) {
    return 'Group $group has no access to this space';
  }

  @override
  String get sectionFloors => 'Floors';

  @override
  String get sectionSpaces => 'Spaces';

  @override
  String get tooltipLockArea => 'Lock the area';

  @override
  String get tooltipUnlockArea => 'Unlock the area';

  @override
  String areaLockSummary(int done, int total) {
    return '$done of $total locked';
  }

  @override
  String areaUnlockSummary(int done, int total) {
    return '$done of $total unlocked';
  }

  @override
  String areaDoorLine(String doorId, String detail) {
    return '$doorId: $detail';
  }

  @override
  String get areaCouldNotLockOpen => 'Could not lock: the door is open';

  @override
  String get areaDialogClose => 'OK';

  @override
  String areaNoDoors(String areaId) {
    return '$areaId: this area has no doors.';
  }

  @override
  String areaActionError(String areaId) {
    return '$areaId: the action could not be sent. Check the connection to the server.';
  }

  @override
  String spaceLockSummary(int locked, int total) {
    return '$locked of $total locked';
  }

  @override
  String get spaceAllLocked => 'All doors locked';

  @override
  String get spaceAllUnlocked => 'All doors unlocked';

  @override
  String get areaAllLocked => 'All locked';

  @override
  String get areaAllUnlocked => 'All unlocked';

  @override
  String areaProppedDoors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open too long',
      one: '1 open too long',
    );
    return '$_temp0';
  }

  @override
  String get shortcutsTooltip => 'Shortcuts';

  @override
  String get shortcutsTitle => 'Shortcuts';

  @override
  String get tabRecent => 'Recent';

  @override
  String get tabPropped => 'Open too long';

  @override
  String get noRecents => 'You haven\'t visited any area or door yet.';

  @override
  String get noProppedDoors => 'No doors open too long';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginPrompt => 'Select a user';

  @override
  String get tooltipUnlockShortly => 'Unlock for a few seconds';

  @override
  String get userSelectorTooltip => 'Switch user';

  @override
  String get simulatedTimeLabel => 'Simulated time';

  @override
  String get simulatedTimePickTooltip => 'Pick a simulated time';

  @override
  String get simulatedTimeResetTooltip => 'Back to real time';
}
