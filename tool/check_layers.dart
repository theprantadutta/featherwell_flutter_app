import 'dart:io';

import 'src/layer_rules.dart';

void main(List<String> args) {
  final root = args.isNotEmpty ? args.first : Directory.current.path;
  final violations = checkTree(root);
  for (final v in violations) {
    stderr.writeln(v);
  }
  if (violations.isNotEmpty) {
    stderr.writeln('${violations.length} layering violation(s).');
    exit(1);
  }
  stdout.writeln('Layering OK.');
}
