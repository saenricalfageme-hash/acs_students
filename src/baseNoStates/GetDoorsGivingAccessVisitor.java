package baseNoStates;

import java.util.ArrayList;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Visitant que recull totes les portes que donen accés a una àrea.
// Es fa servir quan es fa una petició sobre una àrea sencera (per exemple,
// tancar amb clau tota una planta): la petició s'aplica a cadascuna d'aquestes portes.
// Les particions no aporten portes, només fan baixar el recorregut als fills.
// Una mateixa porta només s'afegeix un cop, encara que s'hi arribi per més d'un
// camí de l'arbre.
public class GetDoorsGivingAccessVisitor implements Visitor {
  private static final Logger logger =
      LoggerFactory.getLogger(GetDoorsGivingAccessVisitor.class);
  private final ArrayList<Door> doors = new ArrayList<>();

  public ArrayList<Door> getDoors() {
    return doors;
  }

  @Override
  public void visitSpace(Space space) {
    logger.debug("Visiting space {} to collect its doors", space.getId());
    for (Door door : space.getDoorsGivingAccess()) {
      if (!doors.contains(door)) {
        doors.add(door);
      }
    }
  }

  @Override
  public void visitPartition(Partition partition) {
    logger.debug("Visiting partition {}", partition.getId());
    for (Area child : partition.getChildren()) {
      child.acceptVisitor(this);
    }
  }
}
