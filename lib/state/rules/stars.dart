/// Stars for a finished level: 3★ within min + 20% (at least +2), 2★ within
/// +60%, else 1★. Levels 1–15 use min + 50% for 3★. Any assist caps at 2★.
int starsFor({
  required int moves,
  required int minMoves,
  required int levelId,
  required bool usedAssist,
}) {
  final three = threeStarMoves(minMoves: minMoves, levelId: levelId);
  final two = (minMoves * 1.6).floor();
  var stars = moves <= three ? 3 : (moves <= two ? 2 : 1);
  if (usedAssist && stars > 2) stars = 2;
  return stars;
}

/// The move target shown on level complete ("3 stars at N moves or fewer").
int threeStarMoves({required int minMoves, required int levelId}) {
  if (levelId <= 15) return (minMoves * 1.5).floor();
  final slack = (minMoves * 0.2).floor();
  return minMoves + (slack < 2 ? 2 : slack);
}
