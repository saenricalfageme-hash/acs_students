package baseNoStates;

import java.time.LocalDateTime;

// Interfície per als objectes que volen ser avisats cada vegada que avança el
// rellotge del sistema (Clock). Forma part del patró Observer: aquesta és la
// interfície d'observador, i Clock és l'observable.
// Es fa servir, per exemple, perquè una porta en estat UnlockedShortly pugui
// comptar el temps que ha passat i tornar-se a tancar sola.
public interface ClockObserver {
  void update(LocalDateTime date);
}


