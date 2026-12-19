import 'package:material_ui/material_ui.dart';

import 'features/areas/screen_partition.dart';
import 'l10n/texts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      // ROOT és l'id especial que el servidor tradueix a l'àrea arrel.
      home: const ScreenPartition(id: 'ROOT'),
    );
  }
}
