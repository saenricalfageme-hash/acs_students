import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';

// Botó de la barra superior que mostra el codi de l'idioma actual (CA, ES, EN)
// i obre un menú amb el nom de cada idioma escrit en aquell idioma.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context);
    final Map<Locale, String> names = <Locale, String>{
      const Locale('ca'): texts.languageCatalan,
      const Locale('es'): texts.languageSpanish,
      const Locale('en'): texts.languageEnglish,
    };
    return PopupMenuButton<Locale>(
      tooltip: texts.languageTooltip,
      onSelected: (Locale locale) => MyApp.setLocale(context, locale),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
        for (final MapEntry<Locale, String> entry in names.entries)
          PopupMenuItem<Locale>(value: entry.key, child: Text(entry.value)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Center(
          child: Text(
            Localizations.localeOf(context).languageCode.toUpperCase(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
