package baseNoStates;

import java.time.LocalDateTime;
import java.util.ArrayList;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Conjunt de permisos compartits per un grup d'usuaris (Administrator, Manager,
// Employee, Blank). Una petició d'un usuari només s'autoritza si el seu grup
// compleix les tres condicions:
// - és dins l'horari permès (Schedule);
// - l'acció és una de les permeses (open, close, lock...);
// - l'espai on vol entrar és dins l'àrea assignada al grup.
// Els mètodes canDoAction, canBeInSpace, canSendRequest comproven cadascuna d'aquestes condicions.
public class UserGroup {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(UserGroup.class);
  private final String name;
  private final Schedule schedule;
  private final ArrayList<String> actions;
  private final Area area; // àrea a tots els espais de la qual té accés el grup

  public UserGroup(String name, Schedule schedule, ArrayList<String> actions, Area area) {
    this.name = name;
    this.schedule = schedule;
    this.actions = actions;
    this.area = area;
  }

  public String getName() {
    return name;
  }

  // Comprova si l'acció és una de les permeses al grup (sense distingir majúscules).
  public boolean canDoAction(String action) {
    if (actions == null || action == null) {
      return false;
    }
    for (String a : actions) {
      if (a.equalsIgnoreCase(action)) {
        return true;
      }
    }
    return false;
  }

  // Comprova si l'espai és dins l'àrea assignada al grup.
  public boolean canBeInSpace(Space space) {
    if (space == null || area == null) {
      return false;
    }
    GetSpacesVisitor visitor = new GetSpacesVisitor();
    area.acceptVisitor(visitor);
    return visitor.getSpaces().contains(space);
  }

  // Comprovem si la data i la hora actual estan dins el rang permès al grup
  public boolean canSendRequest(LocalDateTime now) {
    if (schedule == null) {
      // Si el grup no té horari assignat, no té cap restricció de temps.
      return true;
    }
    return schedule.isInSchedule(now);
  }

  @Override
  public String toString() {
    return name;
  }
}
