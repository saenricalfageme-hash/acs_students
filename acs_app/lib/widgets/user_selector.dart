import 'package:material_ui/material_ui.dart';

import '../core/users.dart';
import '../features/login/screen_login.dart';
import '../l10n/app_localizations.dart';

// Nom de l'usuari actual a la barra superior. En tocar-lo es torna a la
// pantalla d'inici de sessió per triar-ne un altre.
class UserSelector extends StatelessWidget {
  const UserSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppLocalizations.of(context).userSelectorTooltip,
      child: InkWell(
        onTap: () => openLogin(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Center(
            child: Text(
              currentUser.value?.name ?? '',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
