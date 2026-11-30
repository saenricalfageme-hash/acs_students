package baseNoStates;

import java.util.ArrayList;
import java.util.Arrays;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Registre de totes les portes de l'edifici. Crea les portes, indicant per a
// cadascuna els dos espais que connecta, i permet trobar-les pel seu
// identificador, que és com es referencien a les peticions dels lectors de
// targetes.
// És un Singleton perquè només hi ha un conjunt de portes a l'edifici, i tant
// les peticions com el "refresh" de l'estat al simulador han de veure les
// mateixes. A diferència de DirectoryAreas, les portes no es creen en demanar
// la instància, sinó quan Main crida makeDoors(), perquè necessiten que les
// àrees ja existeixin.
public final class DirectoryDoors {
  private static final Logger logger = LoggerFactory.getLogger(DirectoryDoors.class);
  private ArrayList<Door> allDoors;
  private static DirectoryDoors instance = null;

  private DirectoryDoors() {
  }

  public static DirectoryDoors getInstance() {
    if (instance == null) {
      instance = new DirectoryDoors();
    }
    return instance;
  }

  public void makeDoors() {
    // Rebem la instancia de DirectoryAreas
    DirectoryAreas dirAreas = DirectoryAreas.getInstance();
    // Recuperem els spaces
    Space exterior = (Space) dirAreas.findAreaById("exterior");
    Space parking = (Space) dirAreas.findAreaById("parking");
    Space stairs = (Space) dirAreas.findAreaById("stairs");
    Space room1 = (Space) dirAreas.findAreaById("room1");
    Space room2 = (Space) dirAreas.findAreaById("room2");
    Space room3 = (Space) dirAreas.findAreaById("room3");
    Space hall = (Space) dirAreas.findAreaById("hall");
    Space corridor = (Space) dirAreas.findAreaById("corridor");
    Space itRoom = (Space) dirAreas.findAreaById("IT");

    // basement
    Door d1 = new Door("D1", exterior, parking); // exterior, parking
    Door d2 = new Door("D2", stairs, parking); // stairs, parking

    // ground floor
    Door d3 = new Door("D3", exterior, hall); // exterior, hall
    Door d4 = new Door("D4", stairs, hall); // stairs, hall
    Door d5 = new Door("D5", hall, room1); // hall, room1
    Door d6 = new Door("D6", hall, room2); // hall, room2

    // first floor
    Door d7 = new Door("D7", stairs, corridor); // stairs, corridor
    Door d8 = new Door("D8", corridor, room3); // corridor, room3
    Door d9 = new Door("D9", corridor, itRoom); // corridor, IT

    allDoors = new ArrayList<>(Arrays.asList(d1, d2, d3, d4, d5, d6, d7, d8, d9));
    logger.info("{} doors created", allDoors.size());
  }

  public Door findDoorById(String id) {
    for (Door door : allDoors) {
      if (door.getId().equals(id)) {
        return door;
      }
    }
    logger.warn("Door with id {} not found", id);
    return null;
  }

  // mètode utilitzat a RequestRefresh
  public ArrayList<Door> getAllDoors() {
    return allDoors;
  }
}
