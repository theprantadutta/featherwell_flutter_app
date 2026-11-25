import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/layer_rules.dart';

void main() {
  group('planted violations are caught', () {
    final cases = <String, (String, String)>{
      'engine imports package:flutter': ('lib/engine/rules/move.dart', "import 'package:flutter/foundation.dart';"),
      'engine imports dart:io': ('lib/engine/solver/solver.dart', "import 'dart:io';"),
      'engine imports dart:collection': ('lib/engine/model/board.dart', 'import "dart:collection";'),
      'engine imports a third-party package': ('lib/engine/model/board.dart', "import 'package:collection/collection.dart';"),
      'engine imports state via package': ('lib/engine/model/board.dart', "import 'package:featherwell_flutter_app/state/game.dart';"),
      'engine imports outside engine via relative path': ('lib/engine/model/board.dart', "import '../../services/audio.dart';"),
      'engine exports a non-engine file': ('lib/engine/engine.dart', "export '../ui/board.dart';"),
      'engine parts a non-engine file': ('lib/engine/engine.dart', "part '../data/db.dart';"),
      'ui imports engine/solver via package': ('lib/ui/board/hint.dart', "import 'package:featherwell_flutter_app/engine/solver/solver.dart';"),
      'ui imports engine/solver via relative path': ('lib/ui/board/hint.dart', "import '../../engine/solver/solver.dart';"),
      'ui imports engine/generator': ('lib/ui/screens/x.dart', "import 'package:featherwell_flutter_app/engine/generator/generator.dart';"),
      'ui imports engine/rules': ('lib/ui/screens/x.dart', "import '../../engine/rules/rules.dart';"),
      'data imports ui': ('lib/data/db.dart', "import 'package:featherwell_flutter_app/ui/theme/tokens.dart';"),
      'services imports ui via relative path': ('lib/services/audio.dart', "import '../ui/theme/tokens.dart';"),
      'state imports ui': ('lib/state/game.dart', "import '../ui/board/painter.dart';"),
      'conditional import target is checked': (
        'lib/engine/platform.dart',
        "import 'stub.dart' if (dart.library.io) 'dart:io';",
      ),
      'multi-line import': ('lib/engine/a.dart', "import\n    'dart:io'\n    show File;"),
    };
    cases.forEach((name, c) {
      test(name, () => expect(checkFile(c.$1, c.$2), isNotEmpty));
    });
  });

  group('clean code passes', () {
    final cases = <String, (String, String)>{
      'engine imports dart:math and engine files': (
        'lib/engine/solver/solver.dart',
        "import 'dart:math';\nimport 'dart:core';\nimport '../model/board.dart';\nimport 'package:featherwell_flutter_app/engine/rules/rules.dart';",
      ),
      'engine part of': ('lib/engine/model/x.dart', "part of 'board.dart';"),
      'ui imports engine/model': (
        'lib/ui/board/painter.dart',
        "import 'package:featherwell_flutter_app/engine/model/board.dart';\nimport '../../engine/model/move.dart';\nimport 'package:material_ui/material_ui.dart';",
      ),
      'state imports engine logic': ('lib/state/game.dart', "import '../engine/solver/solver.dart';"),
      'imports inside comments are ignored': ('lib/engine/a.dart', "// import 'dart:io';\n/* import 'package:flutter/x.dart'; */"),
    };
    cases.forEach((name, c) {
      test(name, () => expect(checkFile(c.$1, c.$2), isEmpty));
    });
  });

  test('reports the directive line', () {
    final v = checkFile('lib/engine/a.dart', "import 'dart:math';\n\nimport 'dart:io';");
    expect(v.single.line, 3);
  });

  test('checkTree scans a fixture tree', () {
    final dir = Directory.systemTemp.createTempSync('layers');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/lib/engine/bad.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync("import 'dart:io';");
    File('${dir.path}/lib/ui/ok.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync("import '../engine/model/board.dart';");
    final v = checkTree(dir.path);
    expect(v.map((e) => e.file), ['lib/engine/bad.dart']);
  });
}
