package baseNoStates;

import java.util.ArrayList;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Node compost de l'arbre d'àrees (patró Composite): agrupa altres àrees, que
// poden ser espais o altres particions. Per exemple, una planta conté sales, i
// l'edifici conté plantes.
// Una partició no té portes pròpies: les seves portes són les dels espais que
// té a sota.
// En el patró Visitor fa el rol d'element concret: quan rep un visitant, el
// redirigeix a visitPartition. Recórrer els fills no és responsabilitat seva,
// sinó del visitant, que els obté amb getChildren().
// L'excepció és toJson(depth), afegit a la Fita 3 per respondre get_children:
// escriu ella mateixa els fills fins a la profunditat demanada.
public class Partition extends Area {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(Partition.class);
  private final ArrayList<Area> children; // Àrees o spaces fills

  public Partition(String id) {
    super(id);
    this.children = new ArrayList<>();
  }

  public void addArea(Area area) {
    if (!children.contains(area)) {
      children.add(area);
    }
  }

  @Override
  public void acceptVisitor(Visitor visitor) {
    visitor.visitPartition(this);
  }

  public ArrayList<Area> getChildren() {
    return children;
  }

  // Amb depth = 1 s'escriu la partició i els seus fills directes; cada nivell
  // resta 1, i quan arriba a 0 els fills que són particions no inclouen areas.
  @Override
  public JSONObject toJson(int depth) {
    JSONObject json = new JSONObject();
    json.put("class", "partition");
    json.put("id", getId());
    if (depth > 0) {
      JSONArray jsonAreas = new JSONArray();
      for (Area area : children) {
        jsonAreas.put(area.toJson(depth - 1));
      }
      json.put("areas", jsonAreas);
    }
    return json;
  }
}
