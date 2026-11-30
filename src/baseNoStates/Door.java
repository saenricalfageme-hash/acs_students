package baseNoStates;

import baseNoStates.requests.RequestReader;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Porta de l'edifici que connecta dos espais i té un lector de targetes.
// Una porta té dues propietats independents:
// - si està físicament oberta o tancada (atribut closed);
// - el seu estat (locked, unlocked, unlocked_shortly, propped),
//   que decideix quines accions s'hi poden fer.
// Aplica el patró State: Door és el context i delega cada acció (open, close,
// lock...) a l'objecte DoorState que té en aquell moment. Així cada estat
// decideix què passa, així evitem un condicional gegant amb tots els casos aquí.
// La porta no comprova permisos: quan rep una petició, aquesta ja arriba
// autoritzada o no des de RequestReader.
public class Door {
  private static final Logger logger = LoggerFactory.getLogger(Door.class);
  private final String id;
  private boolean closed; // physically
  private DoorState state; // Guardem l'estat actual
  private final Space fromSpace; // d'on ve
  private final Space toSpace; // a on va

  public Door(String id, Space fromSpace, Space toSpace) {
    this.id = id;
    this.closed = true;
    // Totes les portes comencen tancades i desbloquejades
    this.state = new Unlocked(this);
    this.fromSpace = fromSpace;
    this.toSpace = toSpace;

    // La porta s'afegeix ella mateixa a les portes de l'espai al qual dona
    // accés, per poder saber després quines portes té cada espai.
    if (toSpace != null) {
      toSpace.addDoor(this);
    }
  }

  public void processRequest(RequestReader request) {
    // it is the Door that process the request because the door has and knows
    // its state, and if closed or open
    if (request.isAuthorized()) {
      String action = request.getAction();
      logger.info("Door {} doing action {}", id, action);
      doAction(action);
    } else {
      logger.debug("Door {} ignores the request because it is not authorized", id);
    }
    logger.debug("Door {} is now {} and {}", id, getStateName(), closed ? "closed" : "open");
    request.setDoorStateName(getStateName());
  }

  private void doAction(String action) {

    if (action == null) {
      logger.warn("Door {} received a request with no action", id);
      return;
    }

    switch (action) {
      case Actions.OPEN:
        state.open();
        break;
      case Actions.CLOSE:
        state.close();
        break;
      case Actions.LOCK:
        state.lock();
        break;
      case Actions.UNLOCK:
        state.unlock();
        break;
      case Actions.UNLOCK_SHORTLY:
        state.unlockShortly();
        break;
      default:
        assert false : "Unknown action " + action;
        System.exit(-1);
    }
  }

  public boolean isClosed() {
    return closed;
  }

  public String getId() {
    return id;
  }

  public String getStateName() {
    return state.getName();
  }

  // No es fa servir ara mateix, però no es pot esborrar codi: és un getter públic
  // del context del patró State.
  @SuppressWarnings("unused")
  public DoorState getState() {
    return state;
  }

  // No es fa servir ara mateix, però no es pot esborrar codi: és un getter públic
  // de la porta.
  @SuppressWarnings("unused")
  public Space getFromSpace() {
    return fromSpace;
  }

  public Space getToSpace() {
    return toSpace;
  }

  public void setState(DoorState state) {
    this.state = state;
  }

  public void setClosed(boolean closed) {
    this.closed = closed;
  }

  @Override
  public String toString() {
    return "Door{"
        + ", id='" + id + '\''
        + ", closed=" + closed
        + ", state=" + getStateName()
        + "}";
  }

  public JSONObject toJson() {
    JSONObject json = new JSONObject();
    json.put("id", id);
    json.put("state", getStateName());
    json.put("closed", closed);

    if (fromSpace != null) {
      json.put("fromSpace", fromSpace.getId());
    }
    if (toSpace != null) {
      json.put("toSpace", toSpace.getId());
    }
    return json;
  }
}
