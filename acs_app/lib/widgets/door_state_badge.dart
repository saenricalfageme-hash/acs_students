import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

// Únic lloc on es tradueix l'estat d'una porta a icona, color i text, perquè
// totes les pantalles el mostrin igual (decisions §6). El color només va a la
// icona: el text porta la informació per a qui no distingeix els colors.
class DoorStateBadge extends StatelessWidget {
  final String state;

  const DoorStateBadge({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final String label = doorStateText(AppLocalizations.of(context), state);
    return _Badge(doorStateIcon(state), doorStateColor(state), label);
  }
}

IconData doorStateIcon(String state) {
  switch (state) {
    case 'locked':
      return Icons.lock;
    case 'unlocked':
      return Icons.lock_open;
    case 'unlocked_shortly':
      return Icons.lock_clock;
    case 'propped':
      return Icons.warning_amber;
    default:
      return Icons.help_outline;
  }
}

Color doorStateColor(String state) {
  switch (state) {
    case 'locked':
      return Colors.red;
    case 'unlocked':
      return Colors.green;
    case 'unlocked_shortly':
      return Colors.orange;
    case 'propped':
      return Colors.amber;
    default:
      return Colors.grey;
  }
}

// Text de l'estat i de l'obertura, el mateix dels badges.
String doorStateText(AppLocalizations texts, String state) {
  switch (state) {
    case 'locked':
      return texts.stateLocked;
    case 'unlocked':
      return texts.stateUnlocked;
    case 'unlocked_shortly':
      return texts.stateUnlockedShortly;
    case 'propped':
      return texts.statePropped;
    default:
      return texts.stateUnknown;
  }
}

String doorClosedText(AppLocalizations texts, bool closed) =>
    closed ? texts.doorClosed : texts.doorOpen;

class DoorClosedBadge extends StatelessWidget {
  final bool closed;

  const DoorClosedBadge({super.key, required this.closed});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context);
    // No hi ha cap icona de porta oberta: meeting_room és una porta entreoberta.
    return closed
        ? _Badge(Icons.door_front_door_outlined, null, texts.doorClosed)
        : _Badge(Icons.meeting_room_outlined, null, texts.doorOpen);
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final String label;

  const _Badge(this.icon, this.color, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}
