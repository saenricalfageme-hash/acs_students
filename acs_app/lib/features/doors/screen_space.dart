import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../l10n/texts.dart';
import '../../model/tree.dart';
import '../../widgets/error_message.dart';
import '../../widgets/navigate_home.dart';

class ScreenSpace extends StatefulWidget {
  final String id;

  const ScreenSpace({super.key, required this.id});

  @override
  State<ScreenSpace> createState() => _ScreenSpaceState();
}

class _ScreenSpaceState extends State<ScreenSpace> {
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
            body: root.children.isEmpty
                ? const Center(child: Text(noDoors))
                : ListView.separated(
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
        IconButton(
          icon: const Icon(Icons.home),
          tooltip: homeTooltip,
          onPressed: () => navigateHome(context),
        ),
      ],
    );
  }

  // L'estat de la porta i si és oberta o tancada es mostraran a la història 1.3.
  Widget _buildRow(Door door) {
    return ListTile(
      leading: const Icon(Icons.door_front_door),
      title: Text(door.id),
    );
  }
}
