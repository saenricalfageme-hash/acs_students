// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('en'),
    Locale('es'),
  ];

  /// Títol de l'app. És un nom propi i no es tradueix.
  ///
  /// In ca, this message translates to:
  /// **'ACS'**
  String get appTitle;

  /// Tooltip del botó Home de la barra superior.
  ///
  /// In ca, this message translates to:
  /// **'Torna a l\'inici'**
  String get homeTooltip;

  /// Missatge d'un espai que no té cap porta.
  ///
  /// In ca, this message translates to:
  /// **'Aquest espai no té portes.'**
  String get noDoors;

  /// Missatge quan el servidor no respon o respon amb error.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut connectar amb el servidor. Comprova que està engegat: l\'app ho torna a provar sola cada pocs segons, o prem el botó d\'inici.'**
  String get connectionError;

  /// Estat locked d'una porta.
  ///
  /// In ca, this message translates to:
  /// **'Bloquejada'**
  String get stateLocked;

  /// Estat unlocked d'una porta.
  ///
  /// In ca, this message translates to:
  /// **'Desbloquejada'**
  String get stateUnlocked;

  /// Estat unlocked_shortly d'una porta.
  ///
  /// In ca, this message translates to:
  /// **'Desbloquejada uns segons'**
  String get stateUnlockedShortly;

  /// Estat propped d'una porta: oberta més temps del permès.
  ///
  /// In ca, this message translates to:
  /// **'Oberta massa estona'**
  String get statePropped;

  /// Estat d'una porta que l'app no coneix.
  ///
  /// In ca, this message translates to:
  /// **'Estat desconegut'**
  String get stateUnknown;

  /// Porta oberta (closed = false).
  ///
  /// In ca, this message translates to:
  /// **'Oberta'**
  String get doorOpen;

  /// Porta tancada (closed = true).
  ///
  /// In ca, this message translates to:
  /// **'Tancada'**
  String get doorClosed;

  /// Espais que uneix una porta, amb els ids del servidor.
  ///
  /// In ca, this message translates to:
  /// **'{fromSpace} → {toSpace}'**
  String doorRoute(String fromSpace, String toSpace);

  /// Tooltip del selector d'idioma.
  ///
  /// In ca, this message translates to:
  /// **'Idioma'**
  String get languageTooltip;

  /// Nom del català en català, igual a tots els idiomes.
  ///
  /// In ca, this message translates to:
  /// **'Català'**
  String get languageCatalan;

  /// Nom del castellà en castellà, igual a tots els idiomes.
  ///
  /// In ca, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// Nom de l'anglès en anglès, igual a tots els idiomes.
  ///
  /// In ca, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Tooltip del botó que bloqueja una porta.
  ///
  /// In ca, this message translates to:
  /// **'Bloqueja'**
  String get tooltipLock;

  /// Tooltip del botó que desbloqueja una porta.
  ///
  /// In ca, this message translates to:
  /// **'Desbloqueja'**
  String get tooltipUnlock;

  /// Tooltip del botó que obre una porta.
  ///
  /// In ca, this message translates to:
  /// **'Obre'**
  String get tooltipOpen;

  /// Tooltip del botó que tanca una porta.
  ///
  /// In ca, this message translates to:
  /// **'Tanca'**
  String get tooltipClose;

  /// Resultat d'una acció autoritzada: estat i obertura posteriors.
  ///
  /// In ca, this message translates to:
  /// **'{doorId}: {state}, {closed}'**
  String actionResult(String doorId, String state, String closed);

  /// Acció rebutjada pel servidor, amb els motius ja traduïts.
  ///
  /// In ca, this message translates to:
  /// **'{doorId}: acció no permesa. {reasons}'**
  String actionDenied(String doorId, String reasons);

  /// Error de xarxa en enviar una acció.
  ///
  /// In ca, this message translates to:
  /// **'{doorId}: no s\'ha pogut enviar l\'acció. Comprova la connexió amb el servidor.'**
  String actionError(String doorId);

  /// Motiu del servidor: user doesn't exists.
  ///
  /// In ca, this message translates to:
  /// **'L\'usuari no existeix'**
  String get reasonUserNotFound;

  /// Motiu del servidor: l'usuari no té grup.
  ///
  /// In ca, this message translates to:
  /// **'L\'usuari {user} no té cap grup assignat'**
  String reasonNoGroup(String user);

  /// Motiu del servidor: acció no permesa al grup.
  ///
  /// In ca, this message translates to:
  /// **'L\'acció {action} no està permesa per al grup {group}'**
  String reasonActionNotAllowed(String action, String group);

  /// Motiu del servidor: fora de l'horari del grup.
  ///
  /// In ca, this message translates to:
  /// **'Ara no és dins l\'horari del grup {group}'**
  String reasonOutsideSchedule(String group);

  /// Motiu del servidor: el grup no pot estar en l'espai.
  ///
  /// In ca, this message translates to:
  /// **'El grup {group} no té accés a aquest espai'**
  String reasonSpaceNotAllowed(String group);

  /// Capçalera de la secció de particions (plantes) a la llista d'àrees.
  ///
  /// In ca, this message translates to:
  /// **'Plantes'**
  String get sectionFloors;

  /// Capçalera de la secció d'espais a la llista d'àrees.
  ///
  /// In ca, this message translates to:
  /// **'Espais'**
  String get sectionSpaces;

  /// Tooltip del botó que bloqueja totes les portes d'una àrea.
  ///
  /// In ca, this message translates to:
  /// **'Bloqueja l\'àrea'**
  String get tooltipLockArea;

  /// Tooltip del botó que desbloqueja totes les portes d'una àrea.
  ///
  /// In ca, this message translates to:
  /// **'Desbloqueja l\'àrea'**
  String get tooltipUnlockArea;

  /// Resum d'un bloqueig d'àrea: portes que han quedat locked sobre el total.
  ///
  /// In ca, this message translates to:
  /// **'{done} de {total} bloquejades'**
  String areaLockSummary(int done, int total);

  /// Resum d'un desbloqueig d'àrea: portes que han quedat unlocked sobre el total.
  ///
  /// In ca, this message translates to:
  /// **'{done} de {total} desbloquejades'**
  String areaUnlockSummary(int done, int total);

  /// Línia d'una porta que ha fallat al diàleg del resum d'àrea.
  ///
  /// In ca, this message translates to:
  /// **'{doorId}: {detail}'**
  String areaDoorLine(String doorId, String detail);

  /// Porta que no s'ha bloquejat perquè és oberta i el servidor no dona cap motiu.
  ///
  /// In ca, this message translates to:
  /// **'No s\'ha pogut bloquejar: la porta és oberta'**
  String get areaCouldNotLockOpen;

  /// Botó que tanca el diàleg del resum d'àrea.
  ///
  /// In ca, this message translates to:
  /// **'D\'acord'**
  String get areaDialogClose;

  /// Missatge quan l'àrea no té cap porta.
  ///
  /// In ca, this message translates to:
  /// **'{areaId}: aquesta àrea no té portes.'**
  String areaNoDoors(String areaId);

  /// Error de xarxa en enviar una acció d'àrea.
  ///
  /// In ca, this message translates to:
  /// **'{areaId}: no s\'ha pogut enviar l\'acció. Comprova la connexió amb el servidor.'**
  String areaActionError(String areaId);

  /// Resum a sobre de les portes d'un espai: quantes són bloquejades.
  ///
  /// In ca, this message translates to:
  /// **'{locked} de {total} bloquejades'**
  String spaceLockSummary(int locked, int total);

  /// Resum quan totes les portes de l'espai són locked.
  ///
  /// In ca, this message translates to:
  /// **'Totes les portes bloquejades'**
  String get spaceAllLocked;

  /// Resum quan totes les portes de l'espai són unlocked.
  ///
  /// In ca, this message translates to:
  /// **'Totes les portes desbloquejades'**
  String get spaceAllUnlocked;

  /// Indicador d'una àrea quan totes les seves portes són locked.
  ///
  /// In ca, this message translates to:
  /// **'Totes bloquejades'**
  String get areaAllLocked;

  /// Indicador d'una àrea quan totes les seves portes són unlocked.
  ///
  /// In ca, this message translates to:
  /// **'Totes desbloquejades'**
  String get areaAllUnlocked;

  /// Indicador d'una àrea amb portes propped.
  ///
  /// In ca, this message translates to:
  /// **'{count, plural, =1{1 oberta massa estona} other{{count} obertes massa estona}}'**
  String areaProppedDoors(int count);

  /// Tooltip del botó de dreceres.
  ///
  /// In ca, this message translates to:
  /// **'Dreceres'**
  String get shortcutsTooltip;

  /// Títol de la pantalla de dreceres.
  ///
  /// In ca, this message translates to:
  /// **'Dreceres'**
  String get shortcutsTitle;

  /// Pestanya d'àrees i portes recents.
  ///
  /// In ca, this message translates to:
  /// **'Recents'**
  String get tabRecent;

  /// Pestanya de portes propped.
  ///
  /// In ca, this message translates to:
  /// **'Obertes massa estona'**
  String get tabPropped;

  /// Missatge de la pestanya Recents buida.
  ///
  /// In ca, this message translates to:
  /// **'Encara no has visitat cap àrea ni cap porta.'**
  String get noRecents;

  /// Missatge quan cap porta és propped.
  ///
  /// In ca, this message translates to:
  /// **'Cap porta oberta massa estona'**
  String get noProppedDoors;

  /// Títol de la pantalla d'inici de sessió.
  ///
  /// In ca, this message translates to:
  /// **'Iniciar sessió'**
  String get loginTitle;

  /// Text que demana triar un usuari.
  ///
  /// In ca, this message translates to:
  /// **'Selecciona un usuari'**
  String get loginPrompt;

  /// Tooltip del botó que desbloqueja una porta uns segons.
  ///
  /// In ca, this message translates to:
  /// **'Desbloqueja uns segons'**
  String get tooltipUnlockShortly;

  /// Tooltip del nom de l'usuari actual a la barra superior.
  ///
  /// In ca, this message translates to:
  /// **'Canvia d\'usuari'**
  String get userSelectorTooltip;

  /// Text que indica que el rellotge mostra una hora simulada.
  ///
  /// In ca, this message translates to:
  /// **'Hora simulada'**
  String get simulatedTimeLabel;

  /// Tooltip del botó que obre els selectors de data i hora simulades.
  ///
  /// In ca, this message translates to:
  /// **'Tria una hora simulada'**
  String get simulatedTimePickTooltip;

  /// Tooltip del botó que desactiva l'hora simulada.
  ///
  /// In ca, this message translates to:
  /// **'Torna a l\'hora real'**
  String get simulatedTimeResetTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
