import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../model/tree.dart';
import '../../widgets/clock_display.dart';
import '../../widgets/door_state_badge.dart';
import '../../widgets/error_message.dart';
import '../../widgets/language_selector.dart';
import '../../widgets/navigate_home.dart';
import '../../widgets/user_selector.dart';
import '../areas/screen_partition.dart';
import '../doors/screen_space.dart';
import 'recent_items.dart';

void openShortcuts(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => const ScreenShortcuts()),
  );
}

class ScreenShortcuts extends StatefulWidget {
  const ScreenShortcuts({super.key});

  @override
  State<ScreenShortcuts> createState() => _ScreenShortcutsState();
}

class _ScreenShortcutsState extends State<ScreenShortcuts> {
  late Future<List<Door>> futureDoors;
  // Última resposta bona: si un refresc falla, es continua mostrant.
  List<Door>? _lastDoors;
  bool _loading = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(refreshPeriod, (_) => _refreshIfVisible());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _load() {
    _loading = true;
    futureDoors = getAllDoors()
        .then((List<Door> d) {
          _lastDoors = d;
          return d;
        })
        .whenComplete(() => _loading = false);
    // Vegeu ScreenSpace._load: evita un error no gestionat abans que el
    // FutureBuilder s'hi subscrigui.
    futureDoors.ignore();
  }

  // Si l'anterior petició encara no ha respost no se'n llança cap altra.
  void _refresh() {
    if (mounted && !_loading) setState(_load);
  }

  // Només es refresca la pantalla que es veu.
  void _refreshIfVisible() {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          title: Text(texts.shortcutsTitle),
          actions: <Widget>[
            const ClockDisplay(),
            const UserSelector(),
            const LanguageSelector(),
            IconButton(
              icon: const Icon(Icons.home),
              tooltip: texts.homeTooltip,
              onPressed: () => navigateHome(context),
            ),
          ],
          bottom: TabBar(
            labelColor: Theme.of(context).colorScheme.onPrimary,
            unselectedLabelColor: Theme.of(context).colorScheme.onPrimary
                .withValues(alpha: 0.7),
            tabs: <Widget>[
              Tab(text: texts.tabRecent),
              Tab(text: texts.tabPropped),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[_buildRecents(texts), _buildPropped()],
        ),
      ),
    );
  }

  Widget _buildRecents(AppLocalizations texts) {
    final List<RecentItem> items = RecentItems.instance.items;
    if (items.isEmpty) {
      return Center(child: Text(texts.noRecents));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: items.length,
      itemBuilder: (BuildContext context, int i) => _buildRecentRow(items[i]),
      separatorBuilder: (BuildContext context, int index) => const Divider(),
    );
  }

  Widget _buildRecentRow(RecentItem item) {
    final IconData icon = switch (item.kind) {
      RecentKind.partition => Icons.layers,
      RecentKind.space => Icons.meeting_room,
      RecentKind.door => Icons.door_front_door,
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(item.id),
      subtitle: item.kind == RecentKind.door && item.spaceId != null
          ? Text(item.spaceId!)
          : null,
      onTap: () => item.kind == RecentKind.partition
          ? _open(ScreenPartition(id: item.id))
          : _open(
              ScreenSpace(
                id: item.kind == RecentKind.door
                    ? (item.spaceId ?? item.id)
                    : item.id,
              ),
            ),
    );
  }

  Widget _buildPropped() {
    return FutureBuilder<List<Door>>(
      future: futureDoors,
      builder: (context, snapshot) {
        final List<Door>? all = _lastDoors;
        if (all == null) {
          if (snapshot.hasError) return const ErrorMessage();
          return const Center(child: CircularProgressIndicator());
        }
        final List<Door> propped = all
            .where((Door d) => d.state == 'propped')
            .toList();
        return Column(
          children: <Widget>[
            if (snapshot.hasError) const ErrorBanner(),
            Expanded(
              child: propped.isEmpty
                  ? Center(
                      child: Text(AppLocalizations.of(context).noProppedDoors),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: propped.length,
                      itemBuilder: (BuildContext context, int i) =>
                          _buildProppedRow(propped[i]),
                      separatorBuilder: (BuildContext context, int index) =>
                          const Divider(),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProppedRow(Door door) {
    final String? fromSpace = door.fromSpace;
    final String? toSpace = door.toSpace;
    final String? spaceId = toSpace ?? fromSpace;
    return ListTile(
      leading: const Icon(Icons.door_front_door),
      title: Text(door.id),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (fromSpace != null && toSpace != null)
            Text(AppLocalizations.of(context).doorRoute(fromSpace, toSpace)),
          DoorStateBadge(state: door.state),
        ],
      ),
      onTap: spaceId == null ? null : () => _open(ScreenSpace(id: spaceId)),
    );
  }

  // En tornar enrere es refà la llista de recents i es demanen les portes.
  void _open(Widget screen) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (context) => screen))
        .then((_) {
          if (mounted) {
            setState(() {});
            _refresh();
          }
        });
  }
}
