package baseNoStates;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Estat d'una porta, dins el patró State (Door és el context).
// Cada subclasse representa un estat (Locked, Unlocked, UnlockedShortly,
// Propped) i sobreescriu només les accions que tenen sentit en aquell estat.
// Per defecte, les accions no fan res: una acció que no és vàlida en l'estat
// actual simplement s'ignora.
// Els estats són els que canvien l'estat de la porta, cridant door.setState(),
// i per això cadascun té una referència a la seva porta.
public abstract class DoorState {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(DoorState.class);
  protected final Door door;

  public DoorState(Door door) {
    this.door = door;
  }

  public void open() {
  }

  public void close() {
  }

  public void lock() {
  }

  public void unlock() {
  }

  // Desbloquejar uns segons es pot fer des de qualsevol estat, i per això està
  // implementat aquí i no a cada subclasse.
  public void unlockShortly() {
    door.setState(new UnlockedShortly(door));
  }

  public abstract String getName();
}
