import 'dart:convert' as convert;

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../model/tree.dart';
import 'date_utils.dart';
import 'request_timer.dart';

// Si el servidor s'exposa amb ngrok, només cal canviar aquesta URL.
const String baseUrl = 'http://localhost:8080';

// L'app actua sempre amb la credencial de l'Ana (administradora).
const String credential = '11343';

// Ha de quedar ben per sobre dels 5 s del Thread.sleep(5000) de l'experiment
// de retard (decisions §5): si no, es veuria l'error en lloc de la càrrega.
const Duration _timeout = Duration(seconds: 15);

// Cada quant les pantalles visibles tornen a demanar les dades, perquè es vegin
// els canvis fets des del simulador (tutorial §5.2).
const Duration refreshPeriod = Duration(seconds: 5);

final Logger _logger = Logger();

Future<Tree> getTree(String areaId) async {
  final Uri uri = Uri.parse('$baseUrl/get_children?$areaId');
  final RequestTimer timer = RequestTimer('get_children', areaId);
  try {
    final http.Response response = await http.get(uri).timeout(_timeout);
    timer.done(response.statusCode);
    _logger.d('GET $uri -> ${response.statusCode}\n${response.body}');
    if (response.statusCode != 200) {
      throw Exception('el servidor ha respost ${response.statusCode} a $uri');
    }
    final Map<String, dynamic> decoded = convert.jsonDecode(response.body);
    return Tree(decoded);
  } catch (e) {
    timer.failed(e);
    _logger.e('error a la petició $uri', error: e);
    rethrow;
  }
}

// Resposta del servidor a una petició reader. Tot el que se'n mostra surt
// d'aquí (INV-1): l'app no decideix si l'acció és permesa.
class ReaderResult {
  final bool authorized;
  final String state;
  final bool closed;
  final List<String> reasons;

  ReaderResult({
    required this.authorized,
    required this.state,
    required this.closed,
    required this.reasons,
  });
}

// action: open, close, lock o unlock. now només es passa als tests.
Future<ReaderResult> sendReader(
  String doorId,
  String action, {
  DateTime? now,
}) async {
  final Uri uri = Uri.parse(
    '$baseUrl/reader?credential=$credential&action=$action'
    '&datetime=${formatDateTime(now ?? DateTime.now())}&doorId=$doorId',
  );
  final RequestTimer timer = RequestTimer('reader', '$doorId $action');
  try {
    final http.Response response = await http.get(uri).timeout(_timeout);
    timer.done(response.statusCode);
    _logger.d('GET $uri -> ${response.statusCode}\n${response.body}');
    if (response.statusCode != 200) {
      throw Exception('el servidor ha respost ${response.statusCode} a $uri');
    }
    final Map<String, dynamic> d = convert.jsonDecode(response.body);
    return ReaderResult(
      authorized: d['authorized'],
      state: d['state'],
      closed: d['closed'],
      reasons: List<String>.from(d['reasons'] ?? <String>[]),
    );
  } catch (e) {
    timer.failed(e);
    _logger.e('error a la petició $uri', error: e);
    rethrow;
  }
}
