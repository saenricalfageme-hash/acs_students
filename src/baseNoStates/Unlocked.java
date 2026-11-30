package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Estat d'una porta desbloquejada (patró State): es pot obrir i tancar
// lliurement. També es pot bloquejar, però només si està tancada, ja que una
// porta oberta no es pot tancar amb clau. És l'estat inicial de totes les portes.
public class Unlocked extends DoorState {
  private static final Logger logger = LoggerFactory.getLogger(Unlocked.class);

  public Unlocked(Door door) {
    super(door);
  }

  @Override
  public void open() {
    if (door.isClosed()) {
      door.setClosed(false);
    } else {
      logger.warn("Can't open door {} because it is already open", door.getId());
    }
  }

  @Override
  public void close() {
    if (door.isClosed()) {
      logger.warn("Can't close door {} because it is already closed", door.getId());
    } else {
      door.setClosed(true);
    }
  }

  @Override
  public void lock() {
    if (door.isClosed()) {
      door.setState(new Locked(door));
    } else {
      logger.warn("Can't lock door {} because it is open", door.getId());
    }
  }

  @Override
  public void unlock() {
    logger.warn("Can't unlock door {} because it is already unlocked", door.getId());
  }

  @Override
  public String getName() {
    return "unlocked";
  }
}
