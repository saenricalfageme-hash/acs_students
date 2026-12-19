import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/texts.dart';
import '../../model/tree.dart';
import '../doors/screen_space.dart';

class ScreenPartition extends StatefulWidget {
  final String id;

  const ScreenPartition({super.key, required this.id});

  @override
  State<ScreenPartition> createState() => _ScreenPartitionState();
}

class _ScreenPartitionState extends State<ScreenPartition> {
  late Future<Tree> futureTree;

  @override
  void initState() {
    super.initState();
    futureTree = getTree(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Tree>(
      future: futureTree,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final Area root = snapshot.data!.root;
          return Scaffold(
            appBar: _buildAppBar(root.id),
            body: ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: root.children.length,
              itemBuilder: (BuildContext context, int i) =>
                  _buildRow(root.children[i]),
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(),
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
  String get _loadingTitle => widget.id == 'ROOT' ? appTitle : widget.id;

  AppBar _buildAppBar(String title) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      title: Text(title),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.home),
          tooltip: homeTooltip,
          onPressed: () => navigateHome(context),
        ),
      ],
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

  void _navigateDownPartition(String childId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ScreenPartition(id: childId),
      ),
    );
  }

  void _navigateDownSpace(String childId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => ScreenSpace(id: childId)),
    );
  }
}

// Buida la pila i obre una pantalla de l'arrel nova, també si ja s'hi és: així
// es tornen a demanar les dades i es pot sortir d'un error de connexió.
void navigateHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (context) => const ScreenPartition(id: 'ROOT'),
    ),
    (route) => false,
  );
}

// La fan servir també les pantalles de portes.
class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            const Text(connectionError, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
