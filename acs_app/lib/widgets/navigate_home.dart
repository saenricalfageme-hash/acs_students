import 'package:material_ui/material_ui.dart';

// Buida la pila i obre una pantalla de l'arrel nova, també si ja s'hi és: així
// es tornen a demanar les dades i es pot sortir d'un error de connexió. La ruta
// '/' és la `home` del MaterialApp de main.dart, i així aquest fitxer no ha
// d'importar cap pantalla.
void navigateHome(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
}
