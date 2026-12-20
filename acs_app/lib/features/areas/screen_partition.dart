import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../model/area_door_summary.dart';
import '../../model/tree.dart';
import '../../widgets/area_lock_indicator.dart';
import '../../widgets/clock_display.dart';
import '../../widgets/error_message.dart';
import '../../widgets/language_selector.dart';
import '../../widgets/navigate_home.dart';
import '../../widgets/user_selector.dart';
import '../doors/screen_space.dart';
import '../shortcuts/recent_items.dart';
import '../shortcuts/screen_shortcuts.dart';
import 'area_actions.dart';

class ScreenPartition extends StatefulWidget {
  final String id;

  const ScreenPartition({super.key, required this.id});

  @override
  State<ScreenPartition> createState() => _ScreenPartitionState();
}

class _ScreenPartitionState extends State<ScreenPartition> {
  late Future<Tree> futureTree;
  // Última resposta bona: si un refresc falla, es continua mostrant.
  Tree? _lastTree;
  bool _loading = false;
  // Cada càrrega té un número: només l'última pot escriure _lastTree, perquè
  // un refresc endarrerit no tapi l'estat posterior a una acció.
  int _loadGeneration = 0;
  // Àrea amb una acció en curs. Viu aquí i no al Future perquè el
  // FutureBuilder es reconstrueix a cada refresc i perdria l'indicador.
  String? _busyAreaId;
  late final Timer _timer;
  // Estructura de l'edifici (una sola vegada per arrencada) i últimes portes
  // rebudes amb un únic refresh per cicle.
  BuildingIndex? _index;
  List<Door>? _lastDoors;
  bool _loadingDoors = false;
  bool _doorsFailed = false;

  @override
  void initState() {
    super.initState();
    // ROOT no es registra: el botó Home ja hi porta.
    if (widget.id != 'ROOT') {
      RecentItems.instance.add(RecentItem(RecentKind.partition, widget.id));
    }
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
    _loadDoors();
  }

  // Si falla, es manté l'últim estat bo i es mostra el banner d'error i l'estructura es
  // reintenta al refresc següent.
  Future<void> _loadDoors() async {
    if (_loadingDoors) return;
    _loadingDoors = true;
    try {
      final BuildingIndex? index = _index ?? await _tryIndex();
      final List<Door> doors = await getAllDoors();
      if (!mounted) return;
      setState(() {
        _index = index;
        _lastDoors = doors;
        _doorsFailed = false;
      });
    } catch (_) {
      // Ja registrat per getAllDoors. L'estat mostrat pot estar caducat.
      if (mounted) setState(() => _doorsFailed = true);
    } finally {
      _loadingDoors = false;
    }
  }

  Future<BuildingIndex?> _tryIndex() async {
    try {
      return await getBuildingIndex();
    } catch (_) {
      return null;
    }
  }

  // Mentre hi ha una acció en curs no es refresca res: en acabar es torna a
  // demanar l'àrea.
  // mounted evita el setState d'una ruta que Home ja ha tret de la pila. Si
  // l'anterior petició encara no ha respost (servidor lent) no se'n llança cap
  // altra: una resposta endarrerida podria tapar dades més noves.
  void _refresh() {
    if (mounted && !_loading && _busyAreaId == null) setState(_load);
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
            appBar: _buildAppBar(root.id, areaId: widget.id),
            body: Column(
              children: <Widget>[
                if (snapshot.hasError || _doorsFailed) const ErrorBanner(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: _buildItems(root),
                  ),
                ),
              ],
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: _buildAppBar(_loadingTitle),
            body: const ErrorMessage(),
          );
        }
        return Scaffold(
          appBar: _buildAppBar(_loadingTitle),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  // ROOT és un id intern: fins que el servidor no diu el nom de l'arrel es
  // mostra el títol de l'app.
  String get _loadingTitle =>
      widget.id == 'ROOT' ? AppLocalizations.of(context).appTitle : widget.id;

  // areaId només es passa quan l'àrea ja és carregada: si no, no hi ha botons.
  AppBar _buildAppBar(String title, {String? areaId}) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      title: Text(title),
      actions: <Widget>[
        if (areaId != null) _buildAreaActions(areaId),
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

  // Sense estructura o sense portes encara no se sap si l'àrea en té: els
  // botons es mantenen. Amb dades carregades i cap porta, l'acció no faria res.
  bool _hasNoDoors(String areaId) {
    final BuildingIndex? index = _index;
    final List<Door>? doors = _lastDoors;
    if (index == null || doors == null) return false;
    // L'índex coneix l'arrel pel seu nom real, no per l'id ROOT de la petició.
    final String key = areaId == 'ROOT'
        ? (_lastTree?.root.id ?? areaId)
        : areaId;
    return summarizeAreaDoors(index.spacesOf(key), doors).total == 0;
  }

  Widget _buildAreaActions(String areaId) {
    if (_hasNoDoors(areaId)) return const SizedBox.shrink();
    return AreaActions(
      inProgress: _busyAreaId == areaId,
      busy: _busyAreaId != null,
      onAction: (String action) => _act(areaId, action),
    );
  }

  Future<void> _act(String areaId, String action) async {
    if (_busyAreaId != null) return;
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

  // Plantes (particions) abans que Espais, cadascuna en l'ordre del servidor.
  // La capçalera només es mostra si hi ha fills dels dos tipus.
  List<Widget> _buildItems(Area root) {
    final List<Area> floors = root.children.whereType<Partition>().toList();
    final List<Area> spaces = root.children.whereType<Space>().toList();
    final bool showHeaders = floors.isNotEmpty && spaces.isNotEmpty;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Widget> items = <Widget>[];
    void addSection(String title, List<Area> areas) {
      if (areas.isEmpty) return;
      if (showHeaders) items.add(_buildHeader(title));
      for (int i = 0; i < areas.length; i++) {
        if (i > 0) items.add(const Divider());
        items.add(_buildRow(areas[i]));
      }
    }

    addSection(l10n.sectionFloors, floors);
    addSection(l10n.sectionSpaces, spaces);
    return items;
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 4.0),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  // Sense estructura o sense portes encara, la fila no mostra indicador. Si
  // l'àrea no té portes, actions ja és buit (_hasNoDoors).
  Widget _buildTrailing(String areaId) {
    final BuildingIndex? index = _index;
    final List<Door>? doors = _lastDoors;
    final Widget actions = _buildAreaActions(areaId);
    if (index == null || doors == null) return actions;
    final AreaDoorSummary summary = summarizeAreaDoors(
      index.spacesOf(areaId),
      doors,
    );
    if (summary.total == 0) return actions;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AreaLockIndicator(summary: summary),
        actions,
      ],
    );
  }

  Widget _buildRow(Area area) {
    assert(area is Partition || area is Space);
    if (area is Partition) {
      return ListTile(
        leading: const Icon(Icons.layers),
        title: Text(area.id),
        trailing: _buildTrailing(area.id),
        onTap: () => _navigateDownPartition(area.id),
      );
    } else {
      return ListTile(
        leading: const Icon(Icons.meeting_room),
        title: Text(area.id),
        trailing: _buildTrailing(area.id),
        onTap: () => _navigateDownSpace(area.id),
      );
    }
  }

  // En tornar enrere es tornen a demanar les dades (tutorial §5.3).
  void _navigateDownPartition(String childId) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => ScreenPartition(id: childId),
          ),
        )
        .then((_) => _refresh());
  }

  void _navigateDownSpace(String childId) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (context) => ScreenSpace(id: childId),
          ),
        )
        .then((_) => _refresh());
  }
}
