import 'package:flutter/foundation.dart';

// Usuari de demo. Els grups són els noms que fa servir el servidor. L'app no
// sap els permisos de cada grup (decisions §2): el grup només es mostra.
class AppUser {
  final String name;
  final String credential;
  final String group;

  const AppUser(this.name, this.credential, this.group);
}

// Còpia de demo de src/baseNoStates/DirectoryUsers.java: el servidor no té cap
// petició per obtenir els usuaris. Si canvien allà, s'ha d'actualitzar aquí.
const List<AppUser> users = <AppUser>[
  AppUser('Ana', '11343', 'Administrator'),
  AppUser('Manel', '95783', 'Manager'),
  AppUser('Marta', '05827', 'Manager'),
  AppUser('Ernest', '74984', 'Employee'),
  AppUser('Eulalia', '43295', 'Employee'),
  AppUser('Bernat', '12345', 'Blank'),
  AppUser('Blai', '77532', 'Blank'),
];

// null mentre no s'ha triat cap usuari (pantalla d'inici de sessió).
final ValueNotifier<AppUser?> currentUser = ValueNotifier<AppUser?>(null);
