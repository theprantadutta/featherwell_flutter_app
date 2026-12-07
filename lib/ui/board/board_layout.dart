import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../engine/model/board.dart';
import '../../engine/model/branch.dart';

/// Design-space constants from backgrounds.json (390 px wide portrait).
abstract final class TreeMetrics {
  static const designWidth = 390.0;
  static const trunkX = 195.0;
  static const rowGap = 140.0;
  static const rightOffset = 70.0;
  static const firstSlot = 35.0;
  static const slotGap = 40.0;
  static const branchLength = 177.0;
  static const canopy = 110.0;
  static const trunkBase = 110.0;

  /// The reserved spot for the extra-branch helper twig (left, below row 3).
  static const helperRow = 4;
  static const perchLineInPiece = 30.0;
  static const birdUnitScale = 0.4;
  static const slotHitWidth = 40.0;
  static const slotHitHeight = 64.0;

  static double twigLength(int capacity) => capacity * 40.0 + 20;
}

final class BranchGeometry {
  const BranchGeometry({
    required this.index,
    required this.side,
    required this.perch,
    required this.length,
    required this.capacity,
    required this.slots,
    required this.hitRect,
  });

  final int index;
  final BranchSide side;

  /// Perch line: y of the branch top edge, x at the trunk end (design px).
  final Offset perch;
  final double length;
  final int capacity;

  /// Bird foot positions, trunk outward (design px).
  final List<Offset> slots;
  final Rect hitRect;

  bool get isLeft => side != BranchSide.right;
  bool get isHelper => side == BranchSide.helper;

  /// Birds face the trunk.
  bool get birdsFaceLeft => !isLeft;

  Offset get tip => slots.isEmpty ? perch : slots.last;
}

/// Lays out a zigzag tree for [board] and maps design px to screen px. Scale and
/// trunk base come from the full four-row tree, so every level's birds are the
/// same size and stand on the same ground; small levels just get a shorter tree.
final class BoardLayout {
  BoardLayout._(this.branches, this.scale, this.origin, this.designHeight);

  static double _heightFor(int lastRow, {required bool rightLast}) =>
      TreeMetrics.canopy +
      lastRow * TreeMetrics.rowGap +
      (rightLast ? TreeMetrics.rightOffset : 0) +
      TreeMetrics.trunkBase;

  factory BoardLayout.of(Board board, Size area) {
    // An empty board (Home's ambience) keeps the full tree.
    var maxRow = board.branches.isEmpty ? TreeMetrics.helperRow - 1 : 0;
    for (final b in board.branches) {
      if (b.side != BranchSide.helper && b.row > maxRow) maxRow = b.row;
    }
    // The extra-branch twig sits on the left, one row below the lowest branch.
    final helperRow = maxRow + 1;
    final hasHelper = board.branches.any((b) => b.side == BranchSide.helper);
    final rightLast = board.branches.isEmpty ||
        board.branches.any((b) => b.side == BranchSide.right && b.row == maxRow);
    final height = math.max(
      _heightFor(maxRow, rightLast: rightLast),
      hasHelper ? _heightFor(helperRow, rightLast: false) : 0.0,
    );
    final fullHeight = _heightFor(TreeMetrics.helperRow - 1, rightLast: true);
    final fullScale = math.min(area.width / TreeMetrics.designWidth, area.height / fullHeight);
    // The trunk base stays where the full tree's base is; a short tree may grow up to
    // 1.3x where there is room (height-limited screens), never past the screen width.
    final base = (area.height - fullHeight * fullScale) / 2 + (fullHeight - 20) * fullScale;
    final scale = math.min(
      math.min(area.width / TreeMetrics.designWidth, fullScale * 1.3),
      // Keep the tree's top inside the area: the base is 20 units above the design bottom.
      base / (height - 20),
    );
    final origin = Offset(
      (area.width - TreeMetrics.designWidth * scale) / 2,
      base - (height - 20) * scale,
    );
    final geometry = <BranchGeometry>[];
    for (var i = 0; i < board.length; i++) {
      geometry.add(_branch(i, board[i], helperRow));
    }
    return BoardLayout._(geometry, scale, origin, height);
  }

  static BranchGeometry _branch(int index, Branch branch, int helperRow) {
    final helper = branch.side == BranchSide.helper;
    final left = branch.side != BranchSide.right;
    final row = helper ? helperRow : branch.row;
    final y = TreeMetrics.canopy +
        row * TreeMetrics.rowGap +
        (left ? 0 : TreeMetrics.rightOffset);
    final dir = left ? -1.0 : 1.0;
    final length = branch.isTwig || helper
        ? TreeMetrics.twigLength(branch.capacity)
        : TreeMetrics.branchLength;
    final slots = [
      for (var k = 0; k < branch.capacity; k++)
        Offset(TreeMetrics.trunkX +
            dir * (TreeMetrics.firstSlot + k * TreeMetrics.slotGap), y),
    ];
    final far = TreeMetrics.trunkX + dir * (length + 15);
    final hit = Rect.fromLTRB(
      math.min(TreeMetrics.trunkX, far),
      y - TreeMetrics.slotHitHeight,
      math.max(TreeMetrics.trunkX, far),
      y + 18,
    );
    return BranchGeometry(
      index: index,
      side: branch.side,
      perch: Offset(TreeMetrics.trunkX, y),
      length: length,
      capacity: branch.capacity,
      slots: slots,
      hitRect: hit,
    );
  }

  final List<BranchGeometry> branches;

  /// Screen px per design px.
  final double scale;
  final Offset origin;
  final double designHeight;

  /// Screen px the 390-unit design width takes up.
  double get designWidthOnScreen => TreeMetrics.designWidth * scale;

  /// Design px of the trunk base.
  double get trunkBottom => designHeight - 20;

  BoardLayout shift(Offset by) =>
      BoardLayout._(branches, scale, origin + by, designHeight);

  Offset toScreen(Offset design) => origin + design * scale;
  Offset toDesign(Offset screen) => (screen - origin) / scale;

  /// The branch under a screen point, by hit rect, nearest perch on ties.
  int? branchAt(Offset screen) {
    final p = toDesign(screen);
    int? best;
    var bestDistance = double.infinity;
    for (final b in branches) {
      if (!b.hitRect.contains(p)) continue;
      final d = (p.dy - (b.perch.dy - 24)).abs();
      if (d < bestDistance) {
        bestDistance = d;
        best = b.index;
      }
    }
    return best;
  }
}
