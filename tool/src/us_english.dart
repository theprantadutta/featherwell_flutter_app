import 'dart:io';

// Longest first: alternation takes the first match, not the longest.
const _ourSuffixes = '(?:hoods|fully|ings|ites|less|able|ably|ally|hood|ists|ing|ful|ite|ers|ism|ist|ed|al|ly|er|s|y)?';
const _iseSuffixes = '(?:ations|ation|able|ing|ers|es|ed|er|e)';
const _reSuffixes = '(?:s|d)?';
const _llSuffixes = '(?:ing|ers|ed|er)';

const _patterns = <String>[
  'colour$_ourSuffixes',
  'favour$_ourSuffixes',
  'behaviour$_ourSuffixes',
  'neighbour$_ourSuffixes',
  'honour$_ourSuffixes',
  'humour$_ourSuffixes',
  'flavour$_ourSuffixes',
  'harbour$_ourSuffixes',
  'labour$_ourSuffixes',
  'rumour$_ourSuffixes',
  'savour$_ourSuffixes',
  'armour$_ourSuffixes',
  'splendour$_ourSuffixes',
  'vapour$_ourSuffixes',
  'centre$_reSuffixes',
  'centring',
  'metre$_reSuffixes',
  'theatre$_reSuffixes',
  'fibre$_reSuffixes',
  'calibre$_reSuffixes',
  'sombre(?:ly)?',
  'grey(?:ness|est|ish|ing|ed|er|s)?',
  'organis$_iseSuffixes',
  'realis$_iseSuffixes',
  'recognis$_iseSuffixes',
  'apologis$_iseSuffixes',
  'prioritis$_iseSuffixes',
  'optimis$_iseSuffixes',
  'minimis$_iseSuffixes',
  'maximis$_iseSuffixes',
  'customis$_iseSuffixes',
  'summaris$_iseSuffixes',
  'emphasis$_iseSuffixes',
  'visualis$_iseSuffixes',
  'synchronis$_iseSuffixes',
  'normalis$_iseSuffixes',
  'serialis$_iseSuffixes',
  'initialis$_iseSuffixes',
  'utilis$_iseSuffixes',
  'authoris$_iseSuffixes',
  'finalis$_iseSuffixes',
  'analys(?:ing|ers|ed|er|e)',
  'licence$_reSuffixes',
  'catalogue$_reSuffixes',
  'dialogue(?:s)?',
  'cancell$_llSuffixes',
  'travell$_llSuffixes',
  'modell$_llSuffixes',
  'labell$_llSuffixes',
  'fulfil(?:ments|ment|s)?',
  'enrol(?:ments|ment|s)?',
  'programme$_reSuffixes',
  'judgement(?:s|al)?',
  'aeroplane(?:s)?',
  'defence(?:s)?',
  'offence(?:s)?',
  'pretence(?:s)?',
];

final _re = RegExp(_patterns.map((p) => '(?:$p)').join('|'), caseSensitive: false);

bool _isLetter(int c) => (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A);
bool _isLower(int c) => c >= 0x61 && c <= 0x7A;
bool _isUpper(int c) => c >= 0x41 && c <= 0x5A;

class Hit {
  const Hit(this.file, this.line, this.word);

  final String file;
  final int line;
  final String word;

  @override
  String toString() => '$file:$line:$word';
}

/// UK spellings in [text], as whole words or camelCase/snake_case parts.
List<String> findUkWords(String text) {
  final hits = <String>[];
  for (final m in _re.allMatches(text)) {
    final word = m.group(0)!;
    final first = word.codeUnitAt(0);
    final startOk = m.start == 0 ||
        !_isLetter(text.codeUnitAt(m.start - 1)) ||
        (_isUpper(first) && _isLower(text.codeUnitAt(m.start - 1)));
    final endOk = m.end == text.length || !_isLower(text.codeUnitAt(m.end)) || _isAllUpper(word);
    final allCapsRun = _isAllUpper(word) && m.end < text.length && _isUpper(text.codeUnitAt(m.end));
    if (startOk && endOk && !allCapsRun) hits.add(word);
  }
  return hits;
}

bool _isAllUpper(String w) => w.codeUnits.every((c) => !_isLower(c));

const scanDirs = ['lib', 'tool', 'test', 'docs'];
const scanFiles = ['CLAUDE.md', 'pubspec.yaml'];
const _extensions = ['.dart', '.md', '.arb', '.yaml', '.yml', '.csv', '.txt'];
const skipped = ['tool/src/us_english.dart', 'test/tool/us_english_test.dart'];
final _translated = RegExp(r'app(_localizations)?_(?!en\.)[a-z]{2}\.(arb|dart)$');
const _skippedDirs = ['assets/', 'build/', '.dart_tool/'];

List<Hit> scanRepo(String root) {
  final paths = <String>[];
  for (final d in scanDirs) {
    final dir = Directory('$root/$d');
    if (!dir.existsSync()) continue;
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      paths.add(f.path.substring(root.length + 1).replaceAll('\\', '/'));
    }
  }
  for (final f in scanFiles) {
    if (File('$root/$f').existsSync()) paths.add(f);
  }
  paths.sort();
  final hits = <Hit>[];
  for (final rel in paths) {
    if (skipped.contains(rel)) continue;
    if (_skippedDirs.any((s) => rel.startsWith(s) || rel.contains('/$s'))) continue;
    if (!_extensions.any(rel.endsWith) || _translated.hasMatch(rel)) continue;
    final lines = File('$root/$rel').readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      for (final w in findUkWords(lines[i])) {
        hits.add(Hit(rel, i + 1, w));
      }
    }
  }
  return hits;
}
