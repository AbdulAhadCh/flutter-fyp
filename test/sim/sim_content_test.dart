import 'package:flutter_test/flutter_test.dart';
import 'package:lifeiq/sim/content/safe_route_content.dart';

void main() {
  test('Safe Route content includes every represented node in EN and UR', () {
    expect(safeRouteNodes.map((node) => node.id).toSet(), {
      'N01',
      'N03',
      'N03B',
      'N04',
      'N04B',
      'N05',
      'N05B',
      'N06',
      'N07a',
      'N07b',
      'N08',
      'N08B',
      'N09',
      'N10',
      'N11',
      'N12',
      'N14',
    });

    for (final node in safeRouteNodes) {
      for (final line in node.lines) {
        expect(line.text.en, isNotEmpty, reason: '${node.id} EN line');
        expect(line.text.ur, isNotEmpty, reason: '${node.id} UR line');
      }
      if (node.prompt != null) {
        expect(node.prompt!.en, isNotEmpty);
        expect(node.prompt!.ur, isNotEmpty);
      }
      for (final option in node.options) {
        expect(option.text.en, isNotEmpty);
        expect(option.text.ur, isNotEmpty);
      }
    }
  });
}
