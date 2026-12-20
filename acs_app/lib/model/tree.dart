// Composite del client, igual que al servidor Java: Area -> Partition / Space.
abstract class Area {
  final String id;
  final List<dynamic> children;

  Area(this.id, this.children);
}

class Partition extends Area {
  Partition(super.id, List<Area> super.children);
}

class Space extends Area {
  Space(super.id, List<Door> super.children);
}

class Door {
  final String id;
  final String state;
  final bool closed;
  // El servidor només envia els espais que no són null.
  final String? fromSpace;
  final String? toSpace;

  Door({
    required this.id,
    required this.state,
    required this.closed,
    this.fromSpace,
    this.toSpace,
  });

  factory Door.fromJson(Map<String, dynamic> d) => Door(
    id: d['id'],
    state: d['state'],
    closed: d['closed'],
    fromSpace: d['fromSpace'],
    toSpace: d['toSpace'],
  );
}

// Arbre d'un sol nivell, tal com el retorna get_children: l'arrel i els seus
// fills. Si l'arrel és una partició, els fills són àrees sense els seus propis
// fills; si és un espai, els fills són les portes que hi donen accés.
class Tree {
  late final Area root;

  Tree(Map<String, dynamic> dec) {
    if (dec['class'] == 'partition') {
      final List<Area> children = <Area>[];
      for (final Map<String, dynamic> area in dec['areas']) {
        if (area['class'] == 'partition') {
          children.add(Partition(area['id'], <Area>[]));
        } else if (area['class'] == 'space') {
          children.add(Space(area['id'], <Door>[]));
        } else {
          throw FormatException('classe d\'àrea desconeguda: ${area['class']}');
        }
      }
      root = Partition(dec['id'], children);
    } else if (dec['class'] == 'space') {
      final List<Door> children = <Door>[];
      for (final Map<String, dynamic> d in dec['access_doors']) {
        children.add(Door.fromJson(d));
      }
      root = Space(dec['id'], children);
    } else {
      throw FormatException('classe d\'àrea desconeguda: ${dec['class']}');
    }
  }
}

// Quins espais conté cada àrea, construït amb els arbres de totes les
// particions (un get_children per partició). Un espai conté el seu propi id.
class BuildingIndex {
  final Map<String, List<Area>> _childrenOf = <String, List<Area>>{};

  BuildingIndex(List<Tree> partitions) {
    for (final Tree t in partitions) {
      _childrenOf[t.root.id] = List<Area>.from(
        t.root.children.whereType<Area>(),
      );
    }
  }

  Set<String> spacesOf(String areaId) {
    final Set<String> spaces = <String>{};
    final List<String> pending = <String>[areaId];
    while (pending.isNotEmpty) {
      final String id = pending.removeLast();
      final List<Area>? children = _childrenOf[id];
      if (children == null) {
        // Sense fills coneguts: és un espai (o una partició no carregada).
        spaces.add(id);
        continue;
      }
      for (final Area child in children) {
        if (child is Space) {
          spaces.add(child.id);
        } else {
          pending.add(child.id);
        }
      }
    }
    return spaces;
  }
}
