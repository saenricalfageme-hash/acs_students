package baseNoStates;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Arrays;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Registre dels grups d'usuaris (Administrator, Manager, Employee, Blank).
// Cada grup defineix els permisos que tenen els seus usuaris: en quines dates,
// dies i hores poden actuar, quines accions poden fer sobre les portes i a
// quina àrea tenen accés. Agrupar els permisos evita haver de repetir-los a
// cada usuari i permet canviar-los per a tots alhora.
// És un Singleton perquè els grups són únics a tot el sistema i els usuaris
// han de compartir la mateixa instància de cada grup.
public class DirectoryUserGroups {
  private static final Logger logger = LoggerFactory.getLogger(DirectoryUserGroups.class);
  private final ArrayList<UserGroup> userGroups = new ArrayList<>();
  private static DirectoryUserGroups instance = null;

  private DirectoryUserGroups() {
  }

  public static DirectoryUserGroups getInstance() {
    if (instance == null) {
      instance = new DirectoryUserGroups();
    }
    return instance;
  }

  public void makeUserGroups() {
    userGroups.clear();

    DirectoryAreas dirAreas = DirectoryAreas.getInstance();
    Area building = dirAreas.findAreaById("building");

    // Accions permeses
    ArrayList<String> allActions = new ArrayList<>(Arrays.asList("open", "close", "lock", "unlock",
        "unlock_shortly"));
    ArrayList<String> employeeActions = new ArrayList<>(Arrays.asList("open", "close",
        "unlock_shortly"));

    // 1. ADMINISTRATOR (Sense restriccions de temps ni espais)
    Schedule adminSchedule = new Schedule(
        LocalDate.of(2026, 1, 1),
        LocalDate.of(2100, 12, 31),
        new ArrayList<>(Arrays.asList(
            DayOfWeek.MONDAY, DayOfWeek.TUESDAY, DayOfWeek.WEDNESDAY,
            DayOfWeek.THURSDAY, DayOfWeek.FRIDAY, DayOfWeek.SATURDAY, DayOfWeek.SUNDAY
        )),
        LocalTime.of(0, 0),
        LocalTime.of(23, 59)
    );
    userGroups.add(new UserGroup("Administrator", adminSchedule, allActions, building));

    // 2. MANAGER (Lunes a Sábado, 8:00 a 20:00, todas las acciones y espacios)
    Schedule managerSchedule = new Schedule(
        LocalDate.of(2026, 9, 1),
        LocalDate.of(2027, 3, 1),
        new ArrayList<>(Arrays.asList(
            DayOfWeek.MONDAY, DayOfWeek.TUESDAY, DayOfWeek.WEDNESDAY,
            DayOfWeek.THURSDAY, DayOfWeek.FRIDAY, DayOfWeek.SATURDAY
        )),
        LocalTime.of(8, 0),
        LocalTime.of(20, 0)
    );
    userGroups.add(new UserGroup("Manager", managerSchedule, allActions, building));

    // 3. EMPLOYEE (Dilluns a Divendres: 9:00 a 17:00, open/close/unlock_shortly, tots els espais
    // excepte parking)
    Schedule employeeSchedule = new Schedule(
        LocalDate.of(2026, 9, 1),
        LocalDate.of(2027, 3, 1),
        new ArrayList<>(Arrays.asList(
            DayOfWeek.MONDAY, DayOfWeek.TUESDAY, DayOfWeek.WEDNESDAY,
            DayOfWeek.THURSDAY, DayOfWeek.FRIDAY
        )),
        LocalTime.of(9, 0),
        LocalTime.of(17, 0)
    );
    Area employeeArea = dirAreas.findAreaById("employeeArea");
    userGroups.add(new UserGroup("Employee", employeeSchedule, employeeActions,
        employeeArea));

    // Grup sense cap permís. Es podria utilitzar per retirar temporalment l'accés a un
    // usuari sense necessitat d'esborrar-lo, i poder-li tornar més endavant canviant-lo de grup.
    Schedule blankSchedule = new Schedule(
        LocalDate.of(2000, 1, 1),
        LocalDate.of(2000, 1, 1),
        new ArrayList<>(),
        LocalTime.of(0, 0),
        LocalTime.of(0, 0)
    );
    userGroups.add(new UserGroup("Blank", blankSchedule, new ArrayList<>(), null));
    logger.info("{} user groups created", userGroups.size());
  }

  public UserGroup findGroupByName(String name) {
    for (UserGroup group : userGroups) {
      if (group.getName().equalsIgnoreCase(name)) {
        return group;
      }
    }
    logger.warn("User group {} not found", name);
    return null;
  }
}
