import 'package:logger/logger.dart';

final Logger _logger = Logger();

// Cronometra una petició i en deixa una sola línia al log (decisions §5):
// tipus, àrea o porta, temps en ms i codi de resposta, o l'error.
class RequestTimer {
  final String kind;
  final String target;
  final Stopwatch _stopwatch = Stopwatch()..start();
  bool _logged = false;

  RequestTimer(this.kind, this.target);

  void done(int statusCode) {
    if (_logged) return;
    _logged = true;
    _stopwatch.stop();
    _logger.i(
      '$kind $target ${_stopwatch.elapsedMilliseconds} ms -> $statusCode',
    );
  }

  // Ignora l'error si la petició ja s'ha registrat amb el seu codi (p. ex. un
  // 500): així cada petició deixa una sola línia.
  void failed(Object error) {
    if (_logged) return;
    _logged = true;
    _stopwatch.stop();
    _logger.e(
      '$kind $target ${_stopwatch.elapsedMilliseconds} ms -> error',
      error: error,
    );
  }
}
