import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../model/tree.dart';
import '../../widgets/door_state_badge.dart';
import '../../widgets/error_message.dart';
import '../../widgets/language_selector.dart';
import '../../widgets/navigate_home.dart';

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
    );
  }
}
