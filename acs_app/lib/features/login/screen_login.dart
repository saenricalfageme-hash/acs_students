import 'package:material_ui/material_ui.dart';

import '../../core/users.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/language_selector.dart';
import '../areas/screen_partition.dart';
import '../shortcuts/recent_items.dart';

// Torna a la pantalla d'inici de sessió esborrant la resta de pantalles: així
// cap pantalla antiga queda amb dades d'un altre usuari.
void openLogin(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => const ScreenLogin(),
    ),
    (Route<dynamic> route) => false,
  );
}

class ScreenLogin extends StatelessWidget {
  const ScreenLogin({super.key});

  void _choose(BuildContext context, AppUser user) {
    currentUser.value = user;
    // Les dreceres són de cada usuari: en triar-ne un, comencen de nou.
    RecentItems.instance.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        // ROOT és l'id especial que el servidor tradueix a l'àrea arrel.
        builder: (BuildContext context) => const ScreenPartition(id: 'ROOT'),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(texts.loginTitle),
        actions: const <Widget>[LanguageSelector()],
      ),
      body: ListView(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              texts.loginPrompt,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final AppUser user in users)
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(user.name),
              subtitle: Text('${user.group} · ${user.credential}'),
              onTap: () => _choose(context, user),
            ),
        ],
      ),
    );
  }
}
