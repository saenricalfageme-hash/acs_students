package baseNoStates;

import java.util.ArrayList;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Visitant que recull tots els espais (fulles de l'arbre) que hi ha dins d'una
// àrea. Es fa servir per comprovar si un grup d'usuaris té permís per entrar a
// un espai: el grup té assignada una àrea, i l'usuari hi pot entrar si l'espai
// és un dels que conté aquesta àrea.
// Un mateix espai només s'afegeix un cop, perquè algunes particions comparteixen
// fills (per exemple, employeeArea i building contenen les mateixes plantes).
public class GetSpacesVisitor implements Visitor {
  private static final Logger logger = LoggerFactory.getLogger(GetSpacesVisitor.class);
  private final ArrayList<Space> spaces = new ArrayList<>();

  public ArrayList<Space> getSpaces() {
    return spaces;
  }

  @Override
  public void visitSpace(Space space) {
    logger.debug("Visiting space {}", space.getId());
    if (!spaces.contains(space)) {
      spaces.add(space);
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
