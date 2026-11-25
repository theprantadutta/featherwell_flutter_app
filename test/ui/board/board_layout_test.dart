import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:featherwell_flutter_app/ui/board/board_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final eight = parseBoard(List.filled(8, '4:'));

  test('matches the mockup geometry at 390 px wide', () {
    final layout = BoardLayout.of(eight, const Size(390, 2000));
    expect(layout.scale, 1);
    final first = layout.branches[0];
    expect(first.isLeft, isTrue);
    expect(first.slots.first.dx, 160);
    expect(first.slots.last.dx, 40);
    final second = layout.branches[1];
    expect(second.slots.first.dx, 230);
    expect(second.perch.dy - first.perch.dy, 70);
    expect(layout.branches[2].perch.dy - first.perch.dy, 140);
    expect(second.birdsFaceLeft, isTrue);
    expect(first.birdsFaceLeft, isFalse);
  });

  test('a full 8-branch tree fits a small phone; each branch stays a big target', () {
    const area = Size(360, 640 - 76 - 90);
    final layout = BoardLayout.of(eight, area);
    expect(layout.designHeight * layout.scale, lessThanOrEqualTo(area.height));
    final hit = layout.branches.first.hitRect;
    expect(hit.height * layout.scale, greaterThanOrEqualTo(48));
    expect(hit.width * layout.scale, greaterThanOrEqualTo(120));
  });

  test('taps map to the right branch', () {
    final layout = BoardLayout.of(eight, const Size(390, 900));
    for (final b in layout.branches) {
      final p = layout.toScreen(b.slots[1] - const Offset(0, 20));
      expect(layout.branchAt(p), b.index);
    }
    expect(layout.branchAt(const Offset(-50, -50)), isNull);
  });

  test('twigs are shorter and keep their capacity', () {
    final board = parseBoard(['4:', '2:', '3:']);
    final layout = BoardLayout.of(board, const Size(390, 900));
    expect(layout.branches[1].length, 100);
    expect(layout.branches[2].slots.length, 3);
  });
}
