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
import '../areas/area_actions.dart';
import '../shortcuts/recent_items.dart';
import '../shortcuts/screen_shortcuts.dart';
import 'door_actions.dart';

class ScreenSpace extends StatefulWidget {
  final String id;

  const ScreenSpace({super.key, required this.id});

  @override
  State<ScreenSpace> createState() => _ScreenSpaceState();
}

class _ScreenSpaceState extends State<ScreenSpace> {
  late Future<Tree> futureTree;
  // Última resposta bona: si un refresc falla, es continua mostrant.
  Tree? _lastTree;
  bool _loading = false;
  // Cada càrrega té un número: només l'última pot escriure _lastTree, perquè
  // un refresc endarrerit no tapi l'estat posterior a una acció.
  int _loadGeneration = 0;
  // Porta amb una acció en curs. Viu aquí i no al Future perquè el
  // FutureBuilder es reconstrueix a cada refresc i perdria l'indicador.
  String? _busyDoorId;
  // Àrea (aquest espai) amb una acció en curs; comparteix el bloqueig amb
  // _busyDoorId: només hi pot haver una acció per pantalla.
  String? _busyAreaId;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    RecentItems.instance.add(RecentItem(RecentKind.space, widget.id));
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
    final int generation = ++_loadGeneration;
    futureTree = getTree(widget.id)
        .then((Tree t) {
          if (generation == _loadGeneration) _lastTree = t;
          return t;
        })
        .whenComplete(() {
          if (generation == _loadGeneration) _loading = false;
        });
    // Un refresc pot fallar abans que el FutureBuilder s'hi subscrigui (al
    // frame següent) i l'error sortiria com a no gestionat. getTree ja el
    // registra i el FutureBuilder el rep igualment.
    futureTree.ignore();
  }

  bool get _busy => _busyDoorId != null || _busyAreaId != null;

  // Mentre hi ha una acció en curs no es refresca res: en acabar es torna a
  // demanar l'espai.
  // mounted evita el setState d'una ruta que Home ja ha tret de la pila. Si
  // l'anterior petició encara no ha respost (servidor lent) no se'n llança cap
  // altra: una resposta endarrerida podria tapar dades més noves.
  void _refresh() {
    if (mounted && !_loading && !_busy) setState(_load);
  }

  // Només es refresca la pantalla que es veu.
  void _refreshIfVisible() {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Tree>(
      future: futureTree,
      builder: (context, snapshot) {
        final Tree? tree = _lastTree;
        if (tree != null) {
          final Area root = tree.root;
          return Scaffold(
            // Un espai sense portes d'accés no mostra botons: no farien res.
            appBar: _buildAppBar(
              root.id,
              areaId: root.children.isEmpty ? null : widget.id,
            ),
            body: Column(
              children: <Widget>[
                if (snapshot.hasError) const ErrorBanner(),
                if (root.children.isNotEmpty)
                  _buildLockSummary(root.children.cast<Door>()),
                Expanded(
                  child: root.children.isEmpty
                      ? Center(
                          child: Text(AppLocalizations.of(context).noDoors),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: root.children.length,
                          itemBuilder: (BuildContext context, int i) =>
                              _buildRow(root.children[i]),
                          separatorBuilder: (BuildContext context, int index) =>
                              const Divider(),
                        ),
                ),
              ],
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: _buildAppBar(widget.id),
            body: const ErrorMessage(),
          );
        }
        return Scaffold(
          appBar: _buildAppBar(widget.id),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  // areaId només es passa quan l'espai ja és carregat i té portes: si no, no
  // hi ha botons.
  AppBar _buildAppBar(String title, {String? areaId}) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      title: Text(title),
      actions: <Widget>[
        if (areaId != null)
          AreaActions(
            inProgress: _busyAreaId == areaId,
            busy: _busy,
            onAction: (String action) => _actArea(areaId, action),
          ),
        IconButton(
          icon: const Icon(Icons.history),
          tooltip: AppLocalizations.of(context).shortcutsTooltip,
          onPressed: () => openShortcuts(context),
        ),
        const ClockDisplay(),
        const UserSelector(),
        const LanguageSelector(),
        IconButton(
          icon: const Icon(Icons.home),
          tooltip: AppLocalizations.of(context).homeTooltip,
          onPressed: () => navigateHome(context),
        ),
      ],
    );
  }

  Future<void> _act(Door door, String action) async {
    if (_busy) return;
    final AppLocalizations texts = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busyDoorId = door.id);
    RecentItems.instance.add(
      RecentItem(
        RecentKind.door,
        door.id,
        spaceId: door.toSpace ?? door.fromSpace ?? widget.id,
      ),
    );
    String message;
    try {
      final ReaderResult result = await sendReader(door.id, action);
      if (result.authorized) {
        message = texts.actionResult(
          door.id,
          doorStateText(texts, result.state),
          doorClosedText(texts, result.closed),
        );
      } else {
        message = texts.actionDenied(
          door.id,
          result.reasons
              .map((String r) => translateReason(texts, r))
              .join('; '),
        );
      }
    } catch (_) {
      message = texts.actionError(door.id);
    }
    if (!mounted) return;
    setState(() {
      _busyDoorId = null;
      _load();
    });
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _actArea(String areaId, String action) async {
    if (_busy) return;
    final AppLocalizations texts = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _busyAreaId = areaId);
    AreaOutcome? outcome;
    String? message;
    try {
      final AreaResult result = await sendArea(areaId, action);
      if (result.doors.isEmpty) {
        message = texts.areaNoDoors(areaId);
      } else {
        outcome = summarizeArea(texts, result);
      }
    } catch (_) {
      message = texts.areaActionError(areaId);
    }
    if (!mounted) return;
    setState(() {
      _busyAreaId = null;
      _load();
    });
    if (outcome != null) {
      await showAreaOutcome(context, messenger, outcome);
    } else if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // Resum calculat amb les portes que ja es mostren; es refà a cada build.
  Widget _buildLockSummary(List<Door> doors) {
    final AppLocalizations texts = AppLocalizations.of(context);
    final int locked = doors.where((Door d) => d.state == 'locked').length;
    final bool allUnlocked = doors.every((Door d) => d.state == 'unlocked');
    final String? state = locked == doors.length
        ? 'locked'
        : (allUnlocked ? 'unlocked' : null);
    final String text = state == 'locked'
        ? texts.spaceAllLocked
        : (state == 'unlocked'
              ? texts.spaceAllUnlocked
              : texts.spaceLockSummary(locked, doors.length));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 0.0),
      child: Row(
        children: <Widget>[
          if (state != null) ...<Widget>[
            Icon(doorStateIcon(state), color: doorStateColor(state)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(Door door) {
    final String? fromSpace = door.fromSpace;
    final String? toSpace = door.toSpace;
    return ListTile(
      leading: const Icon(Icons.door_front_door),
      title: Text(door.id),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (fromSpace != null && toSpace != null)
            Text(AppLocalizations.of(context).doorRoute(fromSpace, toSpace)),
          Wrap(
            spacing: 16.0,
            runSpacing: 4.0,
            children: <Widget>[
              DoorStateBadge(state: door.state),
              DoorClosedBadge(closed: door.closed),
            ],
          ),
        ],
      ),
      trailing: _busyDoorId == door.id
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            )
          : DoorActions(
              door: door,
              busy: _busy,
              onAction: (String action) => _act(door, action),
            ),
    );
  }
}
