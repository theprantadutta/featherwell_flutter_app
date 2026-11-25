import 'species.dart';

/// Anything that occupies a slot on a branch.
sealed class Piece {
  const Piece(this.species);

  final Species species;
}

final class Bird extends Piece {
  const Bird(super.species, {this.asleep = false});

  final bool asleep;

  Bird awake() => asleep ? Bird(species) : this;

  @override
  bool operator ==(Object other) =>
      other is Bird && other.species == species && other.asleep == asleep;

  @override
  int get hashCode => Object.hash(1, species, asleep);

  @override
  String toString() => asleep ? 'z${species.name}' : species.name;
}

/// Hatches into a [Bird] of [species] the moment it is exposed at a branch tip.
final class Egg extends Piece {
  const Egg(super.species);

  @override
  bool operator ==(Object other) => other is Egg && other.species == species;

  @override
  int get hashCode => Object.hash(2, species);

  @override
  String toString() => 'egg(${species.name})';
}
