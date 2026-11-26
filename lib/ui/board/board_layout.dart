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

/// Lays out a zigzag tree for [board] and maps design px to screen px. The tree
/// always reserves at least four rows per side so every level shares one tree.
final class BoardLayout {
  BoardLayout._(this.branches, this.scale, this.origin, this.designHeight);

  factory BoardLayout.of(Board board, Size area) {
    var maxRow = 3;
    for (final b in board.branches) {
      if (b.side != BranchSide.helper && b.row > maxRow) maxRow = b.row;
    }
    final lastPerch = TreeMetrics.rightOffset + maxRow * TreeMetrics.rowGap;
    final height = TreeMetrics.canopy + lastPerch + TreeMetrics.trunkBase;
    final scale = math.min(area.width / TreeMetrics.designWidth,
        area.height / height);
    final origin = Offset(
      (area.width - TreeMetrics.designWidth * scale) / 2,
      (area.height - height * scale) / 2,
    );
    final geometry = <BranchGeometry>[];
    for (var i = 0; i < board.length; i++) {
      geometry.add(_branch(i, board[i]));
    }
    return BoardLayout._(geometry, scale, origin, height);
  }

  static BranchGeometry _branch(int index, Branch branch) {
    final helper = branch.side == BranchSide.helper;
    final left = branch.side != BranchSide.right;
    final row = helper ? TreeMetrics.helperRow : branch.row;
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
