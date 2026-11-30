package baseNoStates;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Rellotge del sistema: cada segon actualitza la data i hora actuals i avisa
// tots els objectes que s'hi han registrat.
// Combina dos patrons:
// - Singleton: tot el sistema ha de compartir el mateix temps, així que només
//   hi pot haver un rellotge.
// - Observer: Clock és l'observable i els ClockObserver són els observadors.
//   Així, qui necessita saber que passa el temps (per exemple, una porta
//   desbloquejada per uns segons) no ha de preguntar-ho contínuament: rep
//   l'avís a cada "tic" de rellotge.
public class Clock {
  private static final Logger logger = LoggerFactory.getLogger(Clock.class);
  private static Clock instance;
  private final List<ClockObserver> observers = new ArrayList<>();
  private LocalDateTime date = LocalDateTime.now();
  // Es guarda com a atribut, i no com a variable local de startTimer(), per
  // poder aturar el rellotge més endavant amb timer.cancel().
  // Per aquest motiu se silencia l'avís de convertir-lo en variable local.
  @SuppressWarnings("FieldCanBeLocal")
  private Timer timer;

  private Clock() {
    startTimer();
  }

  // És synchronized perquè el poden cridar alhora diversos fils (cada petició
  // del servidor web va en un fil diferent), i sense això es podrien crear dos
  // rellotges.
  public static synchronized Clock getInstance() {
    if (instance == null) {
      instance = new Clock();
    }
    return instance;
  }

  public void addObserver(ClockObserver observer) {
    if (!observers.contains(observer)) {
      observers.add(observer);
    }
  }

  public void removeObserver(ClockObserver observer) {
    observers.remove(observer);
  }

  // Es recorre una còpia de la llista perquè un observador pot donar-se de baixa
  // dins del seu update() (per exemple, quan una porta ja s'ha tornat a tancar),
  // i modificar la llista original mentre es recorre faria petar el bucle.
  private void notifyObservers() {
    for (ClockObserver observer : new ArrayList<>(observers)) {
      observer.update(date);
    }
  }

  private void startTimer() {
    // El true fa que el fil del timer sigui un dimoni (daemon): no impedeix que
    // el programa s'acabi quan ja no queda cap altre fil en marxa.
    timer = new Timer(true);
    timer.scheduleAtFixedRate(new TimerTask() {
      @Override
      public void run() {
        date = LocalDateTime.now();
        notifyObservers();
      }
    }, 0, 1000);
    logger.debug("Clock started");
  }

  // No es fa servir ara mateix, però no es pot esborrar codi: és el getter públic
  // de l'hora actual del rellotge.
  @SuppressWarnings("unused")
  public LocalDateTime getDate() {
    return date;
  }
}
