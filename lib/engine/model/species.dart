/// Bird species. The index is part of the level binary format, so append only.
enum Species {
  robin,
  bluebird,
  finch,
  parakeet,
  cardinal,
  owl;

  static const int flockSize = 4;
}
