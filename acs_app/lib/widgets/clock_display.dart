import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_clock.dart';
import '../l10n/app_localizations.dart';

// Rellotge de la barra superior: hora real, o l'hora simulada si n'hi ha.
class ClockDisplay extends StatefulWidget {
  const ClockDisplay({super.key});

  @override
  State<ClockDisplay> createState() => _ClockDisplayState();
}

class _ClockDisplayState extends State<ClockDisplay> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pick() async {
    final DateTime base = currentTime();
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null) return;
    simulatedTime.value = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String locale = Localizations.localeOf(context).toString();
    return ValueListenableBuilder<DateTime?>(
      valueListenable: simulatedTime,
      builder: (BuildContext context, DateTime? simulated, Widget? _) {
        final DateTime t = simulated ?? DateTime.now();
        final bool isSimulated = simulated != null;
        final Color color = isSimulated ? Colors.amber : colors.onPrimary;
        final TextStyle style = TextStyle(color: color, fontSize: 12.0);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(DateFormat.yMMMEd(locale).format(t), style: style),
                Text(
                  isSimulated
                      ? '${DateFormat.Hm(locale).format(t)} · '
                            '${texts.simulatedTimeLabel}'
                      : DateFormat.Hms(locale).format(t),
                  style: style.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.schedule),
              color: color,
              tooltip: texts.simulatedTimePickTooltip,
              onPressed: _pick,
            ),
            if (isSimulated)
              IconButton(
                icon: const Icon(Icons.restore),
                color: color,
                tooltip: texts.simulatedTimeResetTooltip,
                onPressed: () => simulatedTime.value = null,
              ),
          ],
        );
      },
    );
  }
}
