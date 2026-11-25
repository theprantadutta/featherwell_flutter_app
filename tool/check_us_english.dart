import 'dart:io';

import 'src/us_english.dart';

void main(List<String> args) {
  final root = args.isNotEmpty ? args.first : Directory.current.path;
  final hits = scanRepo(root);
  for (final h in hits) {
    stderr.writeln(h);
  }
  if (hits.isNotEmpty) {
    stderr.writeln('${hits.length} UK spelling(s); use US English.');
    exit(1);
  }
  stdout.writeln('US English OK.');
}
