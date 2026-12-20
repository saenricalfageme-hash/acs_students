import 'package:material_ui/material_ui.dart';

import '../features/areas/screen_partition.dart';

// Buida la pila i obre una pantalla de l'arrel nova, també si ja s'hi és: així
// es tornen a demanar les dades i es pot sortir d'un error de connexió. La
// ruta '/' ja és la pantalla d'inici de sessió, per això no es fa servir.
void navigateHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => const ScreenPartition(id: 'ROOT'),
    ),
    (route) => false,
  );
}
