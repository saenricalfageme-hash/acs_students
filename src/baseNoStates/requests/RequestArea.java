package baseNoStates.requests;

import baseNoStates.Actions;
import baseNoStates.Area;
import baseNoStates.DirectoryAreas;
import baseNoStates.Door;
import baseNoStates.GetDoorsGivingAccessVisitor;
import java.time.LocalDateTime;
import java.util.ArrayList;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Petició per bloquejar o desbloquejar de cop totes les portes d'una àrea (per
// exemple, una planta sencera), feta des de l'app.
// No actua directament sobre les portes: per cada porta que dona accés a l'àrea
// crea un RequestReader amb la mateixa credencial, acció i hora, i el processa.
// Així els permisos es comproven porta per porta, igual que si l'usuari passés
// la targeta per cadascuna, i pot passar que unes s'autoritzin i altres no.
public class RequestArea implements Request {
  private static final Logger logger = LoggerFactory.getLogger(RequestArea.class);
  private final String credential;
  private final String action;
  private final String areaId;
  private final LocalDateTime now;
  private final ArrayList<RequestReader> requests = new ArrayList<>();

  public RequestArea(String credential, String action, LocalDateTime now, String areaId) {
    this.credential = credential;
    this.areaId = areaId;
    assert action.equals(Actions.LOCK) || action.equals(Actions.UNLOCK)
        : "invalid action " + action + " for an area request";
    this.action = action;
    this.now = now;
  }

  // No es fa servir ara mateix, però no es pot esborrar codi: és un getter públic
  // de la petició.
  @SuppressWarnings("unused")
  public String getAction() {
    return action;
  }

  @Override
  public JSONObject answerToJson() {
    JSONObject json = new JSONObject();
    json.put("action", action);
    json.put("areaId", areaId);
    JSONArray jsonRequests = new JSONArray();
    for (RequestReader rd : requests) {
      jsonRequests.put(rd.answerToJson());
    }
    json.put("requestsDoors", jsonRequests);

    return json;
  }

  @Override
  public String toString() {
    String requestsDoorsStr;
    if (requests.isEmpty()) {
      requestsDoorsStr = "";
    } else {
      requestsDoorsStr = requests.toString();
    }
    return "Request{"
        + "credential=" + credential
        + ", action=" + action
        + ", now=" + now
        + ", areaId=" + areaId
        + ", requestsDoors=" + requestsDoorsStr
        + "}";
  }

  // processing the request of an area is creating the corresponding door requests and forwarding
  // them to all of its doors. For some it may be authorized and action will be done, for others
  // it won't be authorized and nothing will happen to them.
  public void process() {
    // Les portes de l'àrea s'obtenen recorrent l'arbre amb un visitant. Si l'àrea no
    // existeix (null), no es fa res. Pot passar si l'app envia una petició sense
    // haver seleccionat cap àrea.
    Area area = DirectoryAreas.getInstance().findAreaById(areaId);
    if (area != null) {
      GetDoorsGivingAccessVisitor visitor = new GetDoorsGivingAccessVisitor();
      area.acceptVisitor(visitor);
      logger.info("Area request to {} area {}, doors {}", action, areaId, visitor.getDoors());
      for (Door door : visitor.getDoors()) {
        RequestReader requestReader = new RequestReader(credential, action, now, door.getId());
        requestReader.process();

        requests.add(requestReader);
      }
    } else {
      logger.warn("Area {} not found", areaId);
    }
  }
}
