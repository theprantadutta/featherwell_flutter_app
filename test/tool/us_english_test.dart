import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/us_english.dart';

void main() {
  group('flags UK spellings', () {
    const flagged = {
      'The colour is red': 'colour',
      'final birdColour = 1;': 'Colour',
      'COLOUR_MAIN': 'COLOUR',
      'my favourite hat': 'favourite',
      'favourites list': 'favourites',
      'odd behaviours': 'behaviours',
      'centre the tray': 'centre',
      'centred text': 'centred',
      'five metres': 'metres',
      'a grey owl': 'grey',
      'the neighbouring branch': 'neighbouring',
      'organisation': 'organisation',
      'I realise': 'realise',
      'analysed data': 'analysed',
      'the licence text': 'licence',
      'a catalogue': 'catalogue',
      'a dialogue box': 'dialogue',
      'it was cancelled': 'cancelled',
      'travelling birds': 'travelling',
      'modelling clay': 'modelling',
      'labelled slots': 'labelled',
      'fulfil it': 'fulfil',
      'enrol now': 'enrol',
      'the programme': 'programme',
      'good judgement': 'judgement',
      'an aeroplane': 'aeroplane',
      'defence': 'defence',
      'the theatre': 'theatre',
      'apologise': 'apologise',
      'optimisation pass': 'optimisation',
      'please initialise it': 'initialise',
      'serialiser': 'serialiser',
      'flavours': 'flavours',
      'colourful': 'colourful',
      'emphasise': 'emphasise',
      'synchronised stems': 'synchronised',
    };
    flagged.forEach((text, word) {
      test(text, () => expect(findUkWords(text), [word]));
    });
  });

  group('leaves US English alone', () {
    const clean = [
      'parameter',
      'a dialog box',
      'color, favorite, behavior, center',
      'gray owl',
      'neighbor',
      'organization realize analyze',
      'license catalog',
      'canceled cancellation traveling modeling labeled',
      'fulfill fulfilled enroll',
      'program judgment airplane defense theater',
      'the emphasis is on analyses',
      'greyhound', // not a whole-word match
      'optimize initialize serialize normalize',
      'diameter thermometer',
    ];
    for (final text in clean) {
      test(text, () => expect(findUkWords(text), isEmpty));
    }
  });

  test('scanRepo reports file and line, skipping assets', () {
    final dir = Directory.systemTemp.createTempSync('usen');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/lib/a.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('// ok\nconst c = "colour";\n');
    File('${dir.path}/assets/spec.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('colour');
    File('${dir.path}/CLAUDE.md').writeAsStringSync('neighbour');
    expect(scanRepo(dir.path).map((h) => h.toString()), ['CLAUDE.md:1:neighbour', 'lib/a.dart:2:colour']);
  });
}
