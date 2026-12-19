import 'package:material_ui/material_ui.dart';

import '../l10n/texts.dart';

// Únic lloc on es tradueix l'estat d'una porta a icona, color i text, perquè
// totes les pantalles el mostrin igual (decisions §6). El color només va a la
// icona: el text porta la informació per a qui no distingeix els colors.
class DoorStateBadge extends StatelessWidget {
  final String state;

  const DoorStateBadge({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case 'locked':
        return const _Badge(Icons.lock, Colors.red, stateLocked);
      case 'unlocked':
        return const _Badge(Icons.lock_open, Colors.green, stateUnlocked);
      case 'unlocked_shortly':
        return const _Badge(
          Icons.lock_clock,
          Colors.orange,
          stateUnlockedShortly,
        );
      case 'propped':
        return const _Badge(Icons.warning_amber, Colors.amber, statePropped);
      default:
        return const _Badge(Icons.help_outline, Colors.grey, stateUnknown);
    }
  }
}

class DoorClosedBadge extends StatelessWidget {
  final bool closed;

  const DoorClosedBadge({super.key, required this.closed});

  @override
  Widget build(BuildContext context) {
    // No hi ha cap icona de porta oberta: meeting_room és una porta entreoberta.
    return closed
        ? const _Badge(Icons.door_front_door_outlined, null, doorClosed)
        : const _Badge(Icons.meeting_room_outlined, null, doorOpen);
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
