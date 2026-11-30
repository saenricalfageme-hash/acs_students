package baseNoStates;

import java.util.ArrayList;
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
}
