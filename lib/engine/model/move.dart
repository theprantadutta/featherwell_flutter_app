/// Move the matching run at the tip of branch [from] onto branch [to].
final class Move {
  const Move(this.from, this.to);

  final int from;
  final int to;

  @override
  bool operator ==(Object other) =>
      other is Move && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => '$from→$to';
}
