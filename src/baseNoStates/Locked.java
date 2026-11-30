package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Estat d'una porta tancada amb clau (patró State). Només es pot desbloquejar,
// ja sigui del tot (unlock) o uns segons (unlock_shortly). Obrir-la o tancar-la
// no té efecte, perquè una porta bloquejada sempre està tancada.
public class Locked extends DoorState {
  private static final Logger logger = LoggerFactory.getLogger(Locked.class);

  public Locked(Door door) {
    super(door);
  }

  @Override
  public void unlock() {
    logger.info("Door {} unlocked", door.getId());
    door.setState(new Unlocked(door));
  }

  @Override
  public String getName() {
    return "locked";
  }
}

