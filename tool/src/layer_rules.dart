import 'dart:io';

const packageName = 'featherwell_flutter_app';

class Violation {
  const Violation(this.file, this.line, this.uri, this.rule);

  final String file;
  final int line;
  final String uri;
  final String rule;

  @override
  String toString() => '$file:$line: $rule ($uri)';
}

class Directive {
  const Directive(this.keyword, this.uris, this.line);

  final String keyword;
  final List<String> uris;
  final int line;
}

final _directiveRe = RegExp(r'^\s*(import|export|part)\s+([^;]*);', multiLine: true);
final _quotedRe = RegExp(r'''['"]([^'"]+)['"]''');

List<Directive> parseDirectives(String source) {
  final stripped = _stripComments(source);
  final result = <Directive>[];
  for (final m in _directiveRe.allMatches(stripped)) {
    final body = m.group(2)!;
    if (m.group(1) == 'part' && body.trimLeft().startsWith('of')) continue;
    final uris = _quotedRe.allMatches(body).map((q) => q.group(1)!).toList();
    if (uris.isEmpty) continue;
    final line = '\n'.allMatches(stripped.substring(0, m.start)).length + 1 + _leadingNewlines(m.group(0)!);
    result.add(Directive(m.group(1)!, uris, line));
  }
  return result;
}

int _leadingNewlines(String s) {
  var n = 0;
  for (final c in s.codeUnits) {
    if (c == 0x0A) {
      n++;
    } else if (c != 0x20 && c != 0x09 && c != 0x0D) {
      break;
    }
  }
  return n;
}

// Blanks out comments while keeping offsets and newlines intact.
String _stripComments(String s) {
  final out = StringBuffer();
  var i = 0;
  while (i < s.length) {
    if (s.startsWith('//', i)) {
      while (i < s.length && s[i] != '\n') {
        out.write(' ');
        i++;
      }
    } else if (s.startsWith('/*', i)) {
      final end = s.indexOf('*/', i + 2);
      final stop = end == -1 ? s.length : end + 2;
      for (; i < stop; i++) {
        out.write(s[i] == '\n' ? '\n' : ' ');
      }
    } else {
      out.write(s[i]);
      i++;
    }
  }
  return out.toString();
}

/// Resolves [uri] from [fromFile] (repo-relative, posix) to `dart:x`, `package:x/...`, or a repo path.
String resolve(String fromFile, String uri) {
  if (uri.startsWith('dart:')) return uri;
  if (uri.startsWith('package:$packageName/')) return 'lib/${uri.substring('package:$packageName/'.length)}';
  if (uri.startsWith('package:')) return uri;
  final dir = fromFile.contains('/') ? fromFile.substring(0, fromFile.lastIndexOf('/')) : '';
  return _normalize('$dir/$uri');
}

String _normalize(String path) {
  final parts = <String>[];
  for (final seg in path.split('/')) {
    if (seg.isEmpty || seg == '.') continue;
    if (seg == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(seg);
    }
  }
  return parts.join('/');
}

bool _under(String path, String dir) => path.startsWith('$dir/');

List<Violation> checkFile(String file, String source) {
  final violations = <Violation>[];
  for (final d in parseDirectives(source)) {
    for (final uri in d.uris) {
      final rule = _ruleFor(file, d.keyword, resolve(file, uri));
      if (rule != null) violations.add(Violation(file, d.line, uri, rule));
    }
  }
  return violations;
}

String? _ruleFor(String file, String keyword, String target) {
  if (_under(file, 'lib/engine')) {
    if (target == 'dart:core' || target == 'dart:math') return null;
    if (_under(target, 'lib/engine')) return null;
    return 'engine/ may only $keyword dart:core, dart:math and engine/';
  }
  if (_under(file, 'lib/ui')) {
    if (_under(target, 'lib/engine') && !_under(target, 'lib/engine/model')) {
      return 'ui/ may only use engine/model/, not engine logic';
    }
    return null;
  }
  for (final layer in const ['data', 'services', 'state']) {
    if (_under(file, 'lib/$layer') && _under(target, 'lib/ui')) {
      return '$layer/ must not depend on ui/';
    }
  }
  return null;
}

List<Violation> checkTree(String root) {
  final libDir = Directory('$root/lib');
  if (!libDir.existsSync()) return const [];
  final violations = <Violation>[];
  final files = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    final rel = f.path.substring(root.length + 1).replaceAll('\\', '/');
    violations.addAll(checkFile(rel, f.readAsStringSync()));
  }
  return violations;
}
