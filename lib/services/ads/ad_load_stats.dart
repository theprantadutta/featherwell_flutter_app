/// Per-format request/fill/failure tallies; AdMob only reports a match rate.
final class AdLoadStats {
  final Map<String, _Tally> _tallies = {};

  _Tally _of(String format) => _tallies.putIfAbsent(format, _Tally.new);

  void requested(String format) => _of(format).requests++;
  void filled(String format) => _of(format).filled++;

  void failed(String format, int code) {
    final t = _of(format);
    t.failed++;
    t.codes[code] = (t.codes[code] ?? 0) + 1;
  }

  /// One `ad_load_stats` event per format with activity, then resets.
  List<Map<String, Object>> drain() {
    final out = <Map<String, Object>>[];
    for (final MapEntry(key: format, value: t) in _tallies.entries) {
      if (t.requests == 0 && t.failed == 0) continue;
      final codes = (t.codes.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .map((e) => '${e.key}:${e.value}')
          .join(',');
      out.add({
        'format': format,
        'requests': t.requests,
        'filled': t.filled,
        'failed': t.failed,
        if (codes.isNotEmpty) 'codes': codes,
      });
    }
    _tallies.clear();
    return out;
  }
}

final class _Tally {
  int requests = 0;
  int filled = 0;
  int failed = 0;
  final Map<int, int> codes = {};
}
