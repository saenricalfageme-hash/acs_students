import 'tree.dart';

class AreaDoorSummary {
  final int total;
  final int locked;
  final int unlocked;
  final int propped;

  const AreaDoorSummary({
    required this.total,
    required this.locked,
    required this.unlocked,
    required this.propped,
  });
}

// Una porta compta per a l'àrea quan el seu toSpace és un dels espais de
// l'àrea; les portes sense toSpace s'ignoren.
AreaDoorSummary summarizeAreaDoors(Set<String> spaceIds, List<Door> doors) {
  int total = 0;
  int locked = 0;
  int unlocked = 0;
  int propped = 0;
  for (final Door d in doors) {
    final String? to = d.toSpace;
    if (to == null || !spaceIds.contains(to)) continue;
    total++;
    if (d.state == 'locked') locked++;
    if (d.state == 'unlocked') unlocked++;
    if (d.state == 'propped') propped++;
  }
  return AreaDoorSummary(
    total: total,
    locked: locked,
    unlocked: unlocked,
    propped: propped,
  );
}
