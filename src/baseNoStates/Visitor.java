package baseNoStates;

// Operació que es pot aplicar a tot l'arbre d'àrees de l'edifici sense haver
// d'afegir mètodes a Area, Space i Partition.
// Implementa el patró Visitor: cada recorregut de l'arbre (buscar una àrea per
// id, obtenir les portes, obtenir els espais...) és una classe que implementa
// aquesta interfície. Quan calgui un recorregut nou, només caldrà crear un visitant nou,
// i les classes de l'arbre no canviaran.
// Cada visitant decideix què fer en trobar un Space i què fer en trobar una
// Partition, i també com baixa pels fills. Tots fan un recorregut en
// profunditat en preordre: primer el node i després els seus fills.

public interface Visitor {
  void visitSpace(Space space);

  void visitPartition(Partition partition);
}
