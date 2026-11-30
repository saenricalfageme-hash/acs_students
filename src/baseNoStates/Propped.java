package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Estat d'una porta que s'ha quedat oberta quan havia de tornar a estar
// bloquejada: estava desbloquejada uns segons i ningú no l'ha tancada (patró
// State). L'única acció que té sentit és tancar-la, i en fer-ho es bloqueja
// automàticament. La resta d'accions s'ignoren.
public class Propped extends DoorState {
  private static final Logger logger = LoggerFactory.getLogger(Propped.class);

  public Propped(Door door) {
    super(door);
    logger.warn("Door {} is propped: it was left open after being unlocked shortly",
        door.getId());
  }

  @Override
  public String getName() {
    return "propped";
  }

  @Override
  public void close() {
    door.setClosed(true);
    logger.info("Door {} closed and locked again", door.getId());
    door.setState(new Locked(door));
  }
}



