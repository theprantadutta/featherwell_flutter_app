// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:typed_data';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';

import 'src/level_generation.dart';

/// Generates the bundled level sets. The app never generates at runtime.
///   dart run tool/generate_levels.dart [--seed N] [--daily-seed N]
///       [--daily-count N] [--workers N] [--only campaign|daily] [--verify]
/// --verify regenerates from scratch (no cache) and fails if the committed
/// files differ. Normal runs resume from tool/.cache/levels after interruptions.
Future<void> main(List<String> args) async {
  String? value(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final seed = int.parse(value('--seed') ?? '$defaultCampaignSeed');
  final dailySeed = int.parse(value('--daily-seed') ?? '$defaultDailySeed');
  final dailyCount = int.parse(value('--daily-count') ?? '$defaultDailyCount');
  final workers = int.parse(value('--workers') ?? '12');
  final only = value('--only');
  final verify = args.contains('--verify');
  final sw = Stopwatch()..start();

  void Function(int, int) progress(String what) => (int done, int total) {
        if (done % 10 == 0 || done == total) {
          print('$what $done/$total (${sw.elapsed.inSeconds}s)');
        }
      };

  var ok = true;
  Future<void> emit(String file, Future<LevelSet> Function() build) async {
    final bytes = encodeLevelSet(await build());
    final out = File('assets/levels/$file');
    if (verify) {
      final same = out.existsSync() && _equal(out.readAsBytesSync(), bytes);
      print('$file: ${same ? 'matches' : 'DIFFERS'} the committed asset');
      ok &= same;
    } else {
      out.writeAsBytesSync(bytes);
      print('wrote ${out.path} (${bytes.length} bytes)');
    }
  }

  if (only != 'daily') {
    await emit('campaign.bin', () => generateCampaign(
        seed: seed,
        workers: workers,
        useCache: !verify,
        onProgress: progress('campaign')));
  }
  if (only != 'campaign') {
    await emit('daily.bin', () => generateDaily(
        seed: dailySeed,
        count: dailyCount,
        workers: workers,
        useCache: !verify,
        onProgress: progress('daily')));
  }
  print('done in ${sw.elapsed.inSeconds}s');
  if (!ok) exit(1);
}

bool _equal(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
