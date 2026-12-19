package baseNoStates.requests;

import baseNoStates.Area;
import baseNoStates.DirectoryAreas;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Petició de l'app Flutter per obtenir una àrea i els seus fills directes
// (get_children). Amb l'id ROOT retorna l'àrea arrel, perquè l'app no en sap
// l'id. La resposta és un arbre de profunditat 1: l'àrea i els seus fills, i si
// l'àrea és un espai, les portes que hi donen accés.
public class RequestChildren implements Request {
  private static final Logger logger = LoggerFactory.getLogger(RequestChildren.class);
  private final String areaId;
  private JSONObject jsonTree; // arbre d'un nivell: l'àrea i els seus fills

  public RequestChildren(String areaId) {
    this.areaId = areaId;
  }

  @Override
  public JSONObject answerToJson() {
    return jsonTree;
  }

  @Override
  public String toString() {
    return "RequestChildren{areaId=" + areaId + "}";
  }

  @Override
  public void process() {
    Area area = DirectoryAreas.getInstance().findAreaById(areaId);
    logger.debug("Children of area {} requested", areaId);
    jsonTree = area.toJson(1);
  }
}
