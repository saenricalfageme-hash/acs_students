import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../model/tree.dart';

// Botons d'icona d'una porta. Quins es mostren només és presentació (decisions
// §2): el servidor decideix el resultat de cada acció.
class DoorActions extends StatelessWidget {
  final Door door;
  final bool busy;
  final void Function(String action) onAction;

  const DoorActions({
    super.key,
    required this.door,
    required this.busy,
    required this.onAction,
  });

  List<String> _actions() {
    switch (door.state) {
      case 'locked':
        return <String>['unlock', 'unlock_shortly'];
      case 'unlocked':
        return door.closed ? <String>['open', 'lock'] : <String>['close'];
      case 'unlocked_shortly':
        return door.closed ? <String>['open'] : <String>['close'];
      case 'propped':
        return <String>['close'];
      default:
        return <String>[];
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context);
    final Map<String, (IconData, String)> buttons =
        <String, (IconData, String)>{
          'lock': (Icons.lock, texts.tooltipLock),
          'unlock': (Icons.lock_open, texts.tooltipUnlock),
          'unlock_shortly': (Icons.lock_clock, texts.tooltipUnlockShortly),
          'open': (Icons.meeting_room_outlined, texts.tooltipOpen),
          'close': (Icons.door_front_door_outlined, texts.tooltipClose),
        };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final String action in _actions())
          IconButton(
            icon: Icon(buttons[action]!.$1),
            tooltip: buttons[action]!.$2,
            onPressed: busy ? null : () => onAction(action),
          ),
      ],
    );
  }
}

// Tradueix els motius que dona el servidor. Els coneguts es reconeixen pel seu
// text; el grup, l'usuari i l'acció es deixen tal com arriben. Qualsevol altre
// motiu surt literal.
String translateReason(AppLocalizations texts, String reason) {
  if (reason == "user doesn't exists") return texts.reasonUserNotFound;
  RegExpMatch? m = RegExp(r'^User (.+) has no group assigned$')
      .firstMatch(reason);
  if (m != null) return texts.reasonNoGroup(m[1]!);
  m = RegExp(r'^Not allowed action (.+) for group (.+)$').firstMatch(reason);
  if (m != null) return texts.reasonActionNotAllowed(m[1]!, m[2]!);
  m = RegExp(r'^Current date or time is not in Schedule for group (.+)$')
      .firstMatch(reason);
  if (m != null) return texts.reasonOutsideSchedule(m[1]!);
  m = RegExp(r'^User group (.+) is not authorized for this space$')
      .firstMatch(reason);
  if (m != null) return texts.reasonSpaceNotAllowed(m[1]!);
  return reason;
}
