import 'dart:convert' as convert;

import 'package:acs_app/model/tree.dart';
import 'package:flutter_test/flutter_test.dart';

// Respostes reals del servidor a get_children (copiades amb curl).
const String rootJson =
    '{"areas":[{"id":"basement","class":"partition"},'
    '{"id":"ground_floor","class":"partition"},'
    '{"id":"floor1","class":"partition"},'
    '{"access_doors":[],"id":"stairs","class":"space"},'
    '{"access_doors":[],"id":"exterior","class":"space"}],'
    '"id":"building","class":"partition"}';

const String hallJson =
    '{"access_doors":[{"fromSpace":"exterior","closed":true,"toSpace":"hall",'
    '"id":"D3","state":"unlocked"},{"fromSpace":"stairs","closed":true,'
    '"toSpace":"hall","id":"D4","state":"unlocked"}],"id":"hall",'
    '"class":"space"}';

const String exteriorJson =
    '{"access_doors":[],"id":"exterior","class":"space"}';

Tree parse(String json) =>
    Tree(convert.jsonDecode(json) as Map<String, dynamic>);

void main() {
  test('ROOT: building és una partició amb 5 fills', () {
    final Area root = parse(rootJson).root;
    expect(root, isA<Partition>());
    expect(root.id, 'building');
    expect(root.children.map((a) => (a as Area).id).toList(), <String>[
      'basement',
      'ground_floor',
      'floor1',
      'stairs',
      'exterior',
    ]);
    expect(root.children.sublist(0, 3), everyElement(isA<Partition>()));
    expect(root.children.sublist(3), everyElement(isA<Space>()));
  });

  test('hall: espai amb les portes D3 i D4', () {
    final Area root = parse(hallJson).root;
    expect(root, isA<Space>());
    expect(root.id, 'hall');
    expect(root.children, everyElement(isA<Door>()));
    final List<Door> doors = root.children.cast<Door>();
    expect(doors.map((d) => d.id).toList(), <String>['D3', 'D4']);
    expect(doors.first.state, 'unlocked');
    expect(doors.first.closed, isTrue);
  });

  test('E01-REQ-14: hall: origen i destinació de D3 i D4', () {
    final List<Door> doors = parse(hallJson).root.children.cast<Door>();
    expect(doors[0].fromSpace, 'exterior');
    expect(doors[0].toSpace, 'hall');
    expect(doors[1].fromSpace, 'stairs');
    expect(doors[1].toSpace, 'hall');
  });

  test('E01-REQ-14: una porta sense fromSpace el té a null', () {
    const String json =
        '{"access_doors":[{"closed":false,"toSpace":"hall","id":"D9",'
        '"state":"locked"}],"id":"hall","class":"space"}';
    final Door door = parse(json).root.children.single as Door;
    expect(door.fromSpace, isNull);
    expect(door.toSpace, 'hall');
    expect(door.closed, isFalse);
  });

  test('exterior: espai sense portes', () {
    final Area root = parse(exteriorJson).root;
    expect(root, isA<Space>());
    expect(root.id, 'exterior');
    expect(root.children, isEmpty);
  });
}
