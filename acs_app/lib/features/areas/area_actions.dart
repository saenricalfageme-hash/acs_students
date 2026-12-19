import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/door_state_badge.dart';
import '../doors/door_actions.dart';

// Botons cadenat d'una àrea. Sempre actius si no hi ha cap acció en curs
// (INV-2): el servidor decideix què passa amb cada porta. Si l'acció en curs
// és d'aquesta àrea, l'indicador ocupa el lloc dels botons.
class AreaActions extends StatelessWidget {
  final bool inProgress;
  final bool busy;
  final void Function(String action) onAction;

  const AreaActions({
    super.key,
    required this.inProgress,
    required this.busy,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    if (inProgress) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.0),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
    }
    final AppLocalizations texts = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          icon: const Icon(Icons.lock),
          tooltip: texts.tooltipLockArea,
          onPressed: busy ? null : () => onAction('lock'),
        ),
        IconButton(
          icon: const Icon(Icons.lock_open),
          tooltip: texts.tooltipUnlockArea,
          onPressed: busy ? null : () => onAction('unlock'),
        ),
      ],
    );
  }
}

// Resum «X de N»: X es compta pel state de la resposta, mai per authorized.
// failures té una línia per cada porta que no ha quedat com es demanava.
class AreaOutcome {
  final String summary;
  final List<String> failures;

  AreaOutcome(this.summary, this.failures);

  bool get complete => failures.isEmpty;
}

AreaOutcome summarizeArea(AppLocalizations texts, AreaResult result) {
  final bool lock = result.action == 'lock';
  final String target = lock ? 'locked' : 'unlocked';
  final List<String> failures = <String>[];
  int done = 0;
  for (final AreaDoorResult door in result.doors) {
    if (door.state == target) {
      done++;
    } else if (door.reasons.isNotEmpty) {
      for (final String reason in door.reasons) {
        failures.add(
          texts.areaDoorLine(door.doorId, translateReason(texts, reason)),
        );
      }
    } else if (lock && !door.closed) {
      failures.add(texts.areaDoorLine(door.doorId, texts.areaCouldNotLockOpen));
    } else {
      failures.add(
        texts.areaDoorLine(
          door.doorId,
          '${doorStateText(texts, door.state)}, '
          '${doorClosedText(texts, door.closed)}',
        ),
      );
    }
  }
  final int total = result.doors.length;
  final String summary = lock
      ? texts.areaLockSummary(done, total)
      : texts.areaUnlockSummary(done, total);
  return AreaOutcome(summary, failures);
}

// Missatge temporal si tot ha anat bé; diàleg amb les portes fallades si no.
Future<void> showAreaOutcome(
  BuildContext context,
  ScaffoldMessengerState messenger,
  AreaOutcome outcome,
) async {
  if (outcome.complete) {
    messenger.showSnackBar(SnackBar(content: Text(outcome.summary)));
    return;
  }
  final AppLocalizations texts = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: Text(outcome.summary),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final String line in outcome.failures) Text(line),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(texts.areaDialogClose),
        ),
      ],
    ),
  );
}
