package baseNoStates;

import java.util.ArrayList;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Fulla de l'arbre d'àrees (patró Composite): una zona física de l'edifici que
// no es divideix en altres àrees, com una sala, el parking o el passadís.
// És l'única àrea que té portes associades directament. Guarda les portes que
// donen accés A aquest espai, és a dir, aquelles per les quals s'hi entra; no
// totes les portes que toca. Quan es demanen les portes d'una partició, el que
// es fa és recollir les portes de tots els espais que conté.
// En el patró Visitor fa el rol d'element concret: quan rep un visitant, el
// redirigeix a visitSpace.
public class Space extends Area {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(Space.class);
  private final ArrayList<Door> doors;

  public Space(String id) {
    super(id);
    this.doors = new ArrayList<>();
  }

  public void addDoor(Door door) {
    if (!doors.contains(door)) {
      doors.add(door);
    }
  }

  public ArrayList<Door> getDoorsGivingAccess() {
    return doors;
  }

  @Override
  public void acceptVisitor(Visitor visitor) {
    visitor.visitSpace(this);
  }

  // Un espai no té àrees filles, així que depth no s'utilitza: sempre inclou
  // les portes que hi donen accés.
  @Override
  public JSONObject toJson(int depth) {
    JSONObject json = new JSONObject();
    json.put("class", "space");
    json.put("id", getId());
    JSONArray jsonDoors = new JSONArray();
    for (Door door : doors) {
      jsonDoors.put(door.toJson());
    }
    json.put("access_doors", jsonDoors);
    return json;
  }
}
