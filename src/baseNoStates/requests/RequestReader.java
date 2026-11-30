package baseNoStates.requests;

import baseNoStates.DirectoryDoors;
import baseNoStates.DirectoryUsers;
import baseNoStates.Door;
import baseNoStates.Space;
import baseNoStates.User;
import baseNoStates.UserGroup;
import java.time.LocalDateTime;
import java.util.ArrayList;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Petició feta quan un usuari passa la targeta pel lector d'una porta per fer-hi
// una acció (obrir, tancar, bloquejar...). Guarda qui la fa (credencial), què
// vol fer (acció), quan (data i hora) i on (porta).
// En processar-la, primer decideix si està autoritzada, consultant els permisos
// del grup de l'usuari, i després la passa a la porta, que fa l'acció només si
// ho està. Si no està autoritzada, guarda els motius per poder-los mostrar al
// simulador.
public class RequestReader implements Request {
  private static final Logger logger = LoggerFactory.getLogger(RequestReader.class);
  private final String credential; // who
  private final String action;     // what
  private final LocalDateTime now; // when
  private final String doorId;     // where
  private String userName;
  private boolean authorized;
  private final ArrayList<String> reasons; // why not authorized
  private String doorStateName;
  private boolean doorClosed;

  public RequestReader(String credential, String action, LocalDateTime now, String doorId) {
    this.credential = credential;
    this.action = action;
    this.doorId = doorId;
    reasons = new ArrayList<>();
    this.now = now;
  }

  public void setDoorStateName(String name) {
    doorStateName = name;
  }

  public String getAction() {
    return action;
  }

  public boolean isAuthorized() {
    return authorized;
  }

  public void addReason(String reason) {
    reasons.add(reason);
  }

  @Override
  public String toString() {
    if (userName == null) {
      userName = "unknown";
    }
    return "Request{"
        + "credential=" + credential
        + ", userName=" + userName
        + ", action=" + action
        + ", now=" + now
        + ", doorID=" + doorId
        + ", closed=" + doorClosed
        + ", authorized=" + authorized
        + ", reasons=" + reasons
        + "}";
  }

  public JSONObject answerToJson() {
    JSONObject json = new JSONObject();
    json.put("authorized", authorized);
    json.put("action", action);
    json.put("doorId", doorId);
    json.put("closed", doorClosed);
    json.put("state", doorStateName);
    json.put("reasons", new JSONArray(reasons));
    return json;
  }

  // see if the request is authorized and put this into the request, then send it to the door.
  // if authorized, perform the action.
  public void process() {
    User user = DirectoryUsers.getInstance().findUserByCredential(credential);
    Door door = DirectoryDoors.getInstance().findDoorById(doorId);
    assert door != null : "door " + doorId + " not found";
    authorize(user, door);
    if (authorized) {
      logger.info("Request of {} to {} door {} authorized", userName, action, doorId);
    } else {
      logger.info("Request of {} to {} door {} not authorized: {}", userName, action, doorId,
          reasons);
    }
    // this sets the boolean authorize attribute of the request
    door.processRequest(this);
    // even if not authorized we process the request, so that if desired we could log all
    // the requests made to the server as part of processing the request
    doorClosed = door.isClosed();
  }

  // the result is put into the request object plus, if not authorized, why not,
  // only for testing
  private void authorize(User user, Door door) {
    if (user != null) {
      this.userName = user.getName();
    }

    if (user == null) {
      authorized = false;
      addReason("user doesn't exists");
      return;
    }
    UserGroup group = user.getUserGroup();

    if (group == null) {
      authorized = false;
      addReason("User " + userName + " has no group assigned");
      return;
    }
    // Comprovem l'acció que vol fer -> open, close, lock, unlock...
    if (!group.canDoAction(action)) {
      authorized = false;
      addReason("Not allowed action " + action + " for group " + group.getName());
      return;
    }

    // Comprovem que la data i l'hora siguin dins l'horari del grup
    if (!group.canSendRequest(now)) {
      authorized = false;
      addReason("Current date or time is not in Schedule for group " + group.getName());
      return;
    }

    // L'espai que es comprova és aquell al qual dona accés la porta (toSpace),
    // perquè és on entrarà l'usuari si la porta s'obre.
    Space doorSpace = door.getToSpace();
    if (!group.canBeInSpace(doorSpace)) {
      authorized = false;
      addReason("User group " + group.getName() + " is not authorized for this space");
      return;
    }

    authorized = true;
  }
}


