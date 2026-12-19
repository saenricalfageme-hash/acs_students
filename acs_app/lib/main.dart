import 'package:material_ui/material_ui.dart';

import 'features/areas/screen_partition.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // El selector d'idioma de qualsevol pantalla crida aquí. L'idioma triat no
  // es desa: en tornar a obrir l'app es torna a fer servir el del sistema.
  static void setLocale(BuildContext context, Locale locale) {
    context.findAncestorStateOfType<_MyAppState>()?._setLocale(locale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // null vol dir que es fa servir l'idioma del sistema.
  Locale? _locale;

  void _setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // No es fa servir AppLocalizations.localizationsDelegates perquè porta
      // els delegats de package:flutter/material, i l'app fa servir els de
      // material_ui, que són els que llegeixen els seus widgets (per exemple,
      // el tooltip de la fletxa enrere).
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // La resolució per defecte de Flutter també casa pel país i, si no
      // troba res, agafa el primer idioma de la llista (català). Aquí només
      // compta l'idioma, i si no és cap dels tres es fa servir l'anglès.
      localeResolutionCallback: (Locale? device, Iterable<Locale> supported) =>
          supported.firstWhere(
            (Locale l) => l.languageCode == device?.languageCode,
            orElse: () => const Locale('en'),
          ),
      // ROOT és l'id especial que el servidor tradueix a l'àrea arrel.
      home: const ScreenPartition(id: 'ROOT'),
    );
  }
}
