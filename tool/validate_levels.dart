// ignore_for_file: avoid_print
import 'dart:io';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';

import 'src/level_validation.dart';

/// Validates the committed level sets; exits non-zero on any problem.
///   dart run tool/validate_levels.dart [--quick]   (--quick skips re-solving)
void main(List<String> args) {
  final resolve = !args.contains('--quick');
  final campaign =
      decodeLevelSet(File('assets/levels/campaign.bin').readAsBytesSync());
  final dailyFile = File('assets/levels/daily.bin');
  final daily =
      dailyFile.existsSync() ? decodeLevelSet(dailyFile.readAsBytesSync()) : null;
  final problems = [
    ...validateCampaign(campaign, resolve: resolve),
    if (daily == null) 'daily.bin is missing'
    else ...validateDaily(daily, campaign, resolve: resolve),
  ];
  for (final p in problems) {
    print(p);
  }
  print('campaign: ${campaign.levels.length} levels (set v${campaign.levelSetVersion}), '
      'daily: ${daily?.levels.length ?? 0}, feathers for a full 3-star run: '
      '${campaignFeathers(campaign)}');
  if (problems.isNotEmpty) {
    print('${problems.length} problem(s).');
    exit(1);
  }
  print('All levels valid.');
}
