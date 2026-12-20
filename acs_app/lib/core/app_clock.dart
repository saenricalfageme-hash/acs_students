import 'package:flutter/foundation.dart';

// Hora simulada de proves, com el selector del simulador. null = hora real.
// És fixa (no avança) i només és en memòria.
final ValueNotifier<DateTime?> simulatedTime = ValueNotifier<DateTime?>(null);

// Única font de l'hora que s'envia al servidor.
DateTime currentTime() => simulatedTime.value ?? DateTime.now();
