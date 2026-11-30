package baseNoStates;

import java.time.LocalDateTime;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Estat d'una porta desbloquejada només durant uns segons (patró State), per
// deixar passar algú sense deixar-la oberta indefinidament.
// Per saber quan s'ha acabat el temps, observa el rellotge del sistema (patró
// Observer: és un ClockObserver de Clock). Quan s'acaba el temps, es dona de
// baixa del rellotge i canvia l'estat de la porta:
// - si està tancada, la torna a bloquejar (Locked);
// - si l'han deixada oberta, passa a Propped, per avisar que la porta hauria
//   d'estar tancada i no ho està.
public class UnlockedShortly extends DoorState implements ClockObserver {
  private static final Logger logger = LoggerFactory.getLogger(UnlockedShortly.class);
  // Segons que la porta queda desbloquejada abans de bloquejar-se sola.
  private static final int UNLOCK_DURATION_SECONDS = 10;
  private final LocalDateTime expirationTime;

  public UnlockedShortly(Door door) {
    super(door);
    this.expirationTime = LocalDateTime.now().plusSeconds(UNLOCK_DURATION_SECONDS);
    Clock.getInstance().addObserver(this);
    logger.info("Door {} unlocked shortly until {}", door.getId(), expirationTime);
  }

  @Override
  public void open() {
    door.setClosed(false);
  }

  @Override
  public void close() {
    door.setClosed(true);
  }

  @Override
  public void update(LocalDateTime date) {
    if (date.isAfter(expirationTime) || date.isEqual(expirationTime)) {
      // Ens donem de baixa abans de canviar d'estat, perquè aquest objecte ja no
      // serà l'estat de la porta i no ha de rebre més avisos del rellotge.
      Clock.getInstance().removeObserver(this);
      logger.debug("Unlock time of door {} expired", door.getId());

      if (door.isClosed()) {
        door.setState(new Locked(door));
      } else {
        door.setState(new Propped(door));
      }
    }
  }

  @Override
  public String getName() {
    return "unlocked_shortly";
  }
}
