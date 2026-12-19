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
public class DirectoryAreas {
  private static final Logger logger = LoggerFactory.getLogger(DirectoryAreas.class);
  private static DirectoryAreas instance;
  private final ArrayList<Area> areas;

  private DirectoryAreas() {
    areas = new ArrayList<>();
    makeAreas();
  }

  public static DirectoryAreas getInstance() {
    if (instance == null) {
      instance = new DirectoryAreas();
    }
    return instance;
  }

  private void makeAreas() {

    // Spaces de BASEMENT
    Space parking = new Space("parking");
    Partition basement = new Partition("basement");
    basement.addArea(parking);

    // Spaces de GROUND FLOOR
    Space room1 = new Space("room1");
    Space room2 = new Space("room2");
    Space hall = new Space("hall");
    Partition groundFloor = new Partition("ground_floor");
    groundFloor.addArea(room1);
    groundFloor.addArea(room2);
    groundFloor.addArea(hall);

    // Spaces de FLOOR 1
    Space room3 = new Space("room3");
    Space corridor = new Space("corridor");
    Space itRoom = new Space("IT");
    Partition floor1 = new Partition("floor1");
    floor1.addArea(room3);
    floor1.addArea(itRoom);
    floor1.addArea(corridor);

    // Spaces que no sabem com classificar
    Space stairs = new Space("stairs");
    Space exterior = new Space("exterior");

    Partition building = new Partition("building");
    building.addArea(basement);
    building.addArea(groundFloor);
    building.addArea(floor1);
    building.addArea(stairs);
    building.addArea(exterior);

    areas.add(building);

    // Àrea a la qual tenen accés els empleats: tot l'edifici excepte el parking.
    // No és una zona física sinó una agrupació per a permisos, i per això
    // comparteix fills amb building: un mateix espai pot penjar de dues
    // particions. Es guarda com una segona arrel de la llista areas.
    Partition employeeArea = new Partition("employeeArea");
    employeeArea.addArea(groundFloor);
    employeeArea.addArea(floor1);
    employeeArea.addArea(stairs);
    employeeArea.addArea(exterior);
    areas.add(employeeArea);
    logger.info("Area tree created");
  }

  // Busca l'àrea a cadascuna de les arrels (building i employeeArea) fent servir
  // un FindAreaByIdVisitor. Retorna null si no existeix cap àrea amb aquest id.
  public Area findAreaById(String id) {
    // ROOT és un id especial per a l'app Flutter, que no sap quin és l'id de
    // l'arrel. Retorna building, la primera arrel; employeeArea és només una
    // agrupació per a permisos.
    if ("ROOT".equals(id)) {
      return areas.get(0);
    }
    for (Area area : areas) {
      FindAreaByIdVisitor visitor = new FindAreaByIdVisitor(id);
      area.acceptVisitor(visitor);
      if (visitor.getAreaFound() != null) {
        return visitor.getAreaFound();
      }
    }
    return null;
  }
}
