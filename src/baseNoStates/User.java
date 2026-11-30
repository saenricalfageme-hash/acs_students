package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Persona que pot fer servir les portes de l'edifici. S'identifica amb la
// credencial (el codi de la seva targeta), que és el que envia el lector quan
// la passa.
// L'usuari no guarda els seus permisos: els obté del grup al qual pertany
// (UserGroup). Així, per canviar què pot fer algú, n'hi ha prou de canviar-lo
// de grup.
// No es converteix en record perquè canviaria l'API pública de la classe
// (getName() passaria a ser name(), etc.).
@SuppressWarnings("ClassCanBeRecord")
public class User {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(User.class);
  private final String name;
  private final String credential;
  private final UserGroup userGroup; // d'aquí surten tots els seus permisos

  public User(String name, String credential, UserGroup userGroup) {
    this.name = name;
    this.credential = credential;
    this.userGroup = userGroup;
  }

  public String getName() {
    return name;
  }

  public String getCredential() {
    return credential;
  }

  public UserGroup getUserGroup() {
    return userGroup;
  }

  @Override
  public String toString() {
    return "User{name=" + name + ", credential=" + credential + ", group=" + userGroup + "}";
  }
}
