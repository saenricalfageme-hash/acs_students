package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Visitant que busca dins l'arbre d'àrees l'àrea (espai o partició) que té un
// identificador concret. Es fa servir, per exemple, per trobar l'àrea sobre la
// qual l'usuari fa una petició.
// El resultat no es retorna des dels mètodes visit, que són void, sinó que es
// guarda a l'atribut areaFound i es recupera amb getAreaFound() al final del
// recorregut. Si no es troba cap àrea amb aquest id, pren el valor null.
public class FindAreaByIdVisitor implements Visitor {
  private static final Logger logger = LoggerFactory.getLogger(FindAreaByIdVisitor.class);
  private final String idToFind;
  private Area areaFound = null;

  public FindAreaByIdVisitor(String idToFind) {
    this.idToFind = idToFind;
  }

  public Area getAreaFound() {
    return areaFound;
  }

  // El missatge "Area {} found" es repeteix a visitPartition; es manté igual per
  // no canviar el text dels missatges de log.
  @SuppressWarnings("LoggingSimilarMessage")
  @Override
  public void visitSpace(Space space) {
    logger.debug("Visiting space {} looking for {}", space.getId(), idToFind);
    if (space.getId().equals(idToFind)) {
      areaFound = space;
      logger.debug("Area {} found", idToFind);
    }
  }

  // El missatge "Area {} found" es repeteix a visitSpace; es manté igual per
  // no canviar el text dels missatges de log.
  @SuppressWarnings("LoggingSimilarMessage")
  @Override
  public void visitPartition(Partition partition) {
    logger.debug("Visiting partition {} looking for {}", partition.getId(), idToFind);
    if (partition.getId().equals(idToFind)) {
      areaFound = partition;
      logger.debug("Area {} found", idToFind);
      return;
    }
    for (Area child : partition.getChildren()) {
      if (areaFound != null) {
        return;
      }
      child.acceptVisitor(this);
    }
  }
}