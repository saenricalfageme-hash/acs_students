package baseNoStates;

import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Una àrea és qualsevol zona de l'edifici sobre la qual es poden fer peticions
// d'accés, tant un espai concret (exemple: una sala) com un conjunt
// d'espais (exemple: una planta o l'edifici sencer).
// Les àrees formen un arbre seguint el patró Composite: Partition és el node
// compost, que conté altres àrees, i Space és la fulla, que no en conté cap.
// D'aquesta manera les peticions es tracten d'igual manera tant si l'àrea és una
// sala (Space) com si és tota una planta (Partition).
// Les operacions que han de recórrer l'arbre (buscar per id, obtenir portes,
// obtenir espais...) no són aquí, sinó en classes visitant (patró Visitor).
// Per això l'únic mètode abstracte és acceptVisitor: les subclasses només han
// de saber dir al visitant quin tipus d'àrea són.
// A la Fita 3 s'hi afegeix un segon mètode abstracte, toJson(depth), perquè
// cada subclasse sàpiga escriure's en JSON per respondre get_children.
public abstract class Area {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(Area.class);
  private final String id;

  public Area(String id) {
    this.id = id;
  }

  public String getId() {
    return id;
  }

  public abstract void acceptVisitor(Visitor visitor);

  public abstract JSONObject toJson(int depth);
}
