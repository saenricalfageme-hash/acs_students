package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// PackageName: el Checkstyle de Google demana que els noms de paquet siguin en
// minúscules, però mantenim baseNoStates perquè és el nom del paquet del codi base
// i canviar-lo obligaria a modificar tots els arxius.
public class Main {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(Main.class);

  // És el punt d'entrada del programa: el crida la JVM, no el nostre codi. Es
  // manté public perquè treure'l canviaria la signatura pública del mètode.
  @SuppressWarnings({"unused", "UnnecessaryModifier"})
  public static void main(String[] args) {
    DirectoryDoors.getInstance().makeDoors();
    DirectoryUsers.getInstance().makeUsers();
    new WebServer();
  }
}
