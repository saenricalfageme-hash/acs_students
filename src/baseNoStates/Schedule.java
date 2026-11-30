package baseNoStates;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

// Restricció de temps d'un grup d'usuaris: indica en quin interval de dates, en
// quins dies de la setmana i en quina franja horària poden actuar.
// Totes tres condicions s'han de complir alhora. Els límits estan inclosos (per
// exemple, si l'horari és de 9:00 a 17:00, a les 17:00 encara està permès).
public class Schedule {
  // Es manté el logger encara que ara no es faci servir, per poder afegir-hi
  // missatges de log més endavant sense tornar-lo a declarar.
  @SuppressWarnings("unused")
  private static final Logger logger = LoggerFactory.getLogger(Schedule.class);
  private final LocalDate startDate;
  private final LocalDate endDate;
  private final ArrayList<DayOfWeek> daysOfWeek;
  private final LocalTime startTime;
  private final LocalTime endTime;

  public Schedule(LocalDate startDate, LocalDate endDate, ArrayList<DayOfWeek> daysOfWeek,
                  LocalTime startTime, LocalTime endTime) {
    this.startDate = startDate;
    this.endDate = endDate;
    this.daysOfWeek = daysOfWeek;
    this.startTime = startTime;
    this.endTime = endTime;
  }

  public boolean isInSchedule(LocalDateTime dateTime) {
    if (dateTime == null) {
      return false;
    }

    LocalDate date = dateTime.toLocalDate();
    LocalTime time = dateTime.toLocalTime();
    DayOfWeek day = dateTime.getDayOfWeek();
    // Fora de l'interval de dates
    if (date.isBefore(startDate) || date.isAfter(endDate)) {
      return false;
    }
    // Dia de la setmana no permès. Si daysOfWeek és null, s'accepten tots els dies.
    if (daysOfWeek != null && !daysOfWeek.contains(day)) {
      return false;
    }

    // Dins la franja horària, amb els límits inclosos
    return !time.isBefore(startTime) && !time.isAfter(endTime);
  }
}
