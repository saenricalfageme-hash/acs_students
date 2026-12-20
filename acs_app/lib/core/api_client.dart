import 'dart:convert' as convert;

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../model/tree.dart';
import 'app_clock.dart';
import 'date_utils.dart';
import 'request_timer.dart';
import 'users.dart';

// Si el servidor s'exposa amb ngrok, només cal canviar aquesta URL.
const String baseUrl = 'http://localhost:8080';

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

// L'estructura es demana una sola vegada per arrencada; si falla, el següent
// intent la torna a demanar.
Future<BuildingIndex>? _buildingIndex;
BuildingIndex? _seededIndex;

Future<BuildingIndex> getBuildingIndex() {
  final BuildingIndex? seeded = _seededIndex;
  if (seeded != null) return Future<BuildingIndex>.value(seeded);
  final Future<BuildingIndex> future = _buildingIndex ??= _fetchBuildingIndex();
  future.catchError((Object _) {
    if (identical(_buildingIndex, future)) _buildingIndex = null;
    return BuildingIndex(<Tree>[]);
  });
  return future;
}

// Només per als tests: oblida l'estructura en cache o hi posa una de feta.
void resetBuildingIndex([BuildingIndex? seed]) {
  _buildingIndex = null;
  _seededIndex = seed;
}

// get_children només baixa un nivell: es demana cada partició.
Future<BuildingIndex> _fetchBuildingIndex() async {
  final List<Tree> trees = <Tree>[];
  Future<void> visit(String id) async {
    final Tree tree = await getTree(id);
    trees.add(tree);
    await Future.wait(<Future<void>>[
      for (final Area child in tree.root.children.whereType<Partition>())
        visit(child.id),
    ]);
  }

  await visit('ROOT');
  return BuildingIndex(trees);
}

// Totes les portes de l'edifici, amb la petició refresh que ja existeix (no se
// n'usa el timestamp).
Future<List<Door>> getAllDoors() async {
  final Uri uri = Uri.parse('$baseUrl/refresh');
  final RequestTimer timer = RequestTimer('refresh', 'all');
  try {
    final http.Response response = await http.get(uri).timeout(_timeout);
    timer.done(response.statusCode);
    _logger.d('GET $uri -> ${response.statusCode}\n${response.body}');
    if (response.statusCode != 200) {
      throw Exception('el servidor ha respost ${response.statusCode} a $uri');
    }
    final Map<String, dynamic> decoded = convert.jsonDecode(response.body);
    return <Door>[
      for (final Map<String, dynamic> d in decoded['doors'] ?? <dynamic>[])
        Door.fromJson(d),
    ];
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

// action: open, close, lock, unlock o unlock_shortly. now només es passa als tests.
Future<ReaderResult> sendReader(
  String doorId,
  String action, {
  DateTime? now,
}) async {
  final Uri uri = Uri.parse(
    '$baseUrl/reader?credential=${currentUser.value!.credential}&action=$action'
    '&datetime=${formatDateTime(now ?? currentTime())}&doorId=$doorId',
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

// Estat d'una porta després d'una petició area. Només es fa servir state per
// saber si l'acció ha arribat a la porta (INV-1): authorized no ho diu.
class AreaDoorResult {
  final String doorId;
  final String state;
  final bool closed;
  final List<String> reasons;

  AreaDoorResult({
    required this.doorId,
    required this.state,
    required this.closed,
    required this.reasons,
  });
}

class AreaResult {
  final String areaId;
  final String action;
  final List<AreaDoorResult> doors;

  AreaResult({required this.areaId, required this.action, required this.doors});
}

// action: lock o unlock. now només es passa als tests.
Future<AreaResult> sendArea(
  String areaId,
  String action, {
  DateTime? now,
}) async {
  final Uri uri = Uri.parse(
    '$baseUrl/area?credential=${currentUser.value!.credential}&action=$action'
    '&datetime=${formatDateTime(now ?? currentTime())}&areaId=$areaId',
  );
  final RequestTimer timer = RequestTimer('area', '$areaId $action');
  try {
    final http.Response response = await http.get(uri).timeout(_timeout);
    timer.done(response.statusCode);
    _logger.d('GET $uri -> ${response.statusCode}\n${response.body}');
    if (response.statusCode != 200) {
      throw Exception('el servidor ha respost ${response.statusCode} a $uri');
    }
    final Map<String, dynamic> d = convert.jsonDecode(response.body);
    final List<AreaDoorResult> doors = <AreaDoorResult>[];
    for (final Map<String, dynamic> r in d['requestsDoors'] ?? <dynamic>[]) {
      doors.add(
        AreaDoorResult(
          doorId: r['doorId'],
          state: r['state'],
          closed: r['closed'],
          reasons: List<String>.from(r['reasons'] ?? <String>[]),
        ),
      );
    }
    return AreaResult(
      areaId: d['areaId'] ?? areaId,
      action: d['action'] ?? action,
      doors: doors,
    );
  } catch (e) {
    timer.failed(e);
    _logger.e('error a la petició $uri', error: e);
    rethrow;
  }
}
