package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Noms de les accions que es poden demanar sobre una porta.
// Es fan servir constants per no escriure els textos a mà
// a cada lloc i evitar errors d'escriptura.
public final class Actions {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(Actions.class);
  // possible actions in reader and area requests
  public static final String LOCK = "lock";
  public static final String UNLOCK = "unlock";
  public static final String UNLOCK_SHORTLY = "unlock_shortly";
  // possible actions in door requests
  public static final String OPEN = "open";
  public static final String CLOSE = "close";
}
