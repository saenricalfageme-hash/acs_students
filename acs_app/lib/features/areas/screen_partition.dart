import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../model/tree.dart';
import '../../widgets/error_message.dart';
import '../../widgets/language_selector.dart';
import '../../widgets/navigate_home.dart';
import '../doors/screen_space.dart';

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
    futureTree = getTree(widget.id)
        .then((Tree t) => _lastTree = t)
        .whenComplete(() => _loading = false);
    // Un refresc pot fallar abans que el FutureBuilder s'hi subscrigui (al
    // frame següent) i l'error sortiria com a no gestionat. getTree ja el
    // registra i el FutureBuilder el rep igualment.
    futureTree.ignore();
  }

  // mounted evita el setState d'una ruta que Home ja ha tret de la pila. Si
  // l'anterior petició encara no ha respost (servidor lent) no se'n llança cap
  // altra: una resposta endarrerida podria tapar dades més noves.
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
    return FutureBuilder<Tree>(
      future: futureTree,
      builder: (context, snapshot) {
        final Tree? tree = _lastTree;
        if (tree != null) {
          final Area root = tree.root;
          return Scaffold(
            appBar: _buildAppBar(root.id),
            body: Column(
              children: <Widget>[
                if (snapshot.hasError) const ErrorBanner(),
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

  AppBar _buildAppBar(String title) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      title: Text(title),
      actions: <Widget>[
        const LanguageSelector(),
        IconButton(
          icon: const Icon(Icons.home),
          tooltip: AppLocalizations.of(context).homeTooltip,
          onPressed: () => navigateHome(context),
        ),
      ],
    );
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

  Widget _buildRow(Area area) {
    assert(area is Partition || area is Space);
    if (area is Partition) {
      return ListTile(
        leading: const Icon(Icons.layers),
        title: Text(area.id),
        onTap: () => _navigateDownPartition(area.id),
      );
    } else {
      return ListTile(
        leading: const Icon(Icons.meeting_room),
        title: Text(area.id),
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
