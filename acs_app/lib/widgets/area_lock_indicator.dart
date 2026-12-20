import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../model/area_door_summary.dart';
import 'door_state_badge.dart';

// Resum de l'estat de les portes d'una àrea: icona + color + text. Sense
// portes no mostra res.
class AreaLockIndicator extends StatelessWidget {
  final AreaDoorSummary summary;

  const AreaLockIndicator({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    if (summary.total == 0) return const SizedBox.shrink();
    final AppLocalizations texts = AppLocalizations.of(context);
    final String state;
    final String text;
    if (summary.propped > 0) {
      state = 'propped';
      text = texts.areaProppedDoors(summary.propped);
    } else if (summary.locked == summary.total) {
      state = 'locked';
      text = texts.areaAllLocked;
    } else if (summary.unlocked == summary.total) {
      state = 'unlocked';
      text = texts.areaAllUnlocked;
    } else {
      state = 'unlocked_shortly';
      text = texts.spaceLockSummary(summary.locked, summary.total);
    }
    return Semantics(
      label: text,
      child: Tooltip(
        message: text,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 130),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  // Barreja: cadenat obert en taronja, com unlocked_shortly.
                  state == 'unlocked_shortly'
                      ? Icons.lock_open
                      : doorStateIcon(state),
                  color: doorStateColor(state),
                  size: 20,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
