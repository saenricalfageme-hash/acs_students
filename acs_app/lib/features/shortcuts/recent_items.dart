enum RecentKind { partition, space, door }

// Per a una porta, id és la porta i spaceId l'espai on s'obre en tocar-la.
class RecentItem {
  final RecentKind kind;
  final String id;
  final String? spaceId;

  const RecentItem(this.kind, this.id, {this.spaceId});

  @override
  bool operator ==(Object other) =>
      other is RecentItem && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

// Només en memòria: no es desa enlloc i es perd en tancar l'app.
class RecentItems {
  static const int maxItems = 10;

  static final RecentItems instance = RecentItems._();

  RecentItems._();

  final List<RecentItem> _items = <RecentItem>[];

  List<RecentItem> get items => List<RecentItem>.unmodifiable(_items);

  // El més recent primer, sense duplicats.
  void add(RecentItem item) {
    _items.remove(item);
    _items.insert(0, item);
    if (_items.length > maxItems) _items.removeLast();
  }

  void clear() => _items.clear();
}
