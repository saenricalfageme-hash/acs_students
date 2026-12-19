import 'dart:convert' as convert;

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../model/tree.dart';

// Si el servidor s'exposa amb ngrok, només cal canviar aquesta URL.
const String baseUrl = 'http://localhost:8080';

// L'app actua sempre amb la credencial de l'Ana (administradora). La faran
// servir les peticions reader i area de les properes històries.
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
  try {
    final http.Response response = await http.get(uri).timeout(_timeout);
    _logger.d('GET $uri -> ${response.statusCode}\n${response.body}');
    if (response.statusCode != 200) {
      throw Exception('el servidor ha respost ${response.statusCode} a $uri');
    }
    final Map<String, dynamic> decoded = convert.jsonDecode(response.body);
    return Tree(decoded);
  } catch (e) {
    _logger.e('error a la petició $uri', error: e);
    rethrow;
  }
}
