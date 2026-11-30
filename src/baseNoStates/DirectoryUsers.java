package baseNoStates;

import java.util.ArrayList;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Registre de tots els usuaris. Permet trobar un usuari a partir
// de la credencial que arriba del lector d'una porta.
// És un Singleton perquè només hi ha una llista d'usuaris a l'edifici.
// Cada usuari pertany a un grup (DirectoryUserGroups), i és el grup qui decideix
// què pot fer. Per això, abans de crear els usuaris, makeUsers() crea els grups.
public final class DirectoryUsers {
  private static final Logger logger = LoggerFactory.getLogger(DirectoryUsers.class);
  private final ArrayList<User> users = new ArrayList<>();
  private static DirectoryUsers instance = null;

  private DirectoryUsers() {
  }

  public static DirectoryUsers getInstance() {
    if (instance == null) {
      instance = new DirectoryUsers();
    }
    return instance;
  }

  public void makeUsers() {
    users.clear();

    // Creem els UserGroups en cas de que no estiguin creats
    DirectoryUserGroups.getInstance().makeUserGroups();

    // Obtenim els grups creats o ja existents
    UserGroup adminGroup = DirectoryUserGroups.getInstance().findGroupByName("Administrator");
    UserGroup managerGroup = DirectoryUserGroups.getInstance().findGroupByName("Manager");
    UserGroup employeeGroup = DirectoryUserGroups.getInstance().findGroupByName("Employee");
    UserGroup blankGroup = DirectoryUserGroups.getInstance().findGroupByName("Blank");
    // users without any privilege, just to keep temporally users instead of deleting them,
    // this is to withdraw all permissions but still to keep user data to give back
    // permissions later
    users.add(new User("Bernat", "12345", blankGroup));
    users.add(new User("Blai", "77532", blankGroup));

    // employees :
    // Sep. 1 this year to Mar. 1 next year
    // week days 9-17h
    // just shortly unlock
    // ground floor, floor1, exterior, stairs (this, for all), that is, everywhere but the parking
    users.add(new User("Ernest", "74984", employeeGroup));
    users.add(new User("Eulalia", "43295", employeeGroup));

    // managers :
    // Sep. 1 this year to Mar. 1 next year
    // week days + saturday, 8-20h
    // all actions
    // all spaces
    users.add(new User("Manel", "95783", managerGroup));
    users.add(new User("Marta", "05827", managerGroup));

    // admin :
    // always=Jan. 1 this year to 2100
    // all days of the week
    // all actions
    // all spaces
    users.add(new User("Ana", "11343", adminGroup));
    logger.info("{} users created", users.size());
  }

  public User findUserByCredential(String credential) {
    for (User user : users) {
      if (user.getCredential().equals(credential)) {
        return user;
      }
    }
    logger.warn("User with credential {} not found", credential);
    return null; // otherwise we get a Java error
  }
}
