import 'midi.dart';
import 'wav.dart';

/// One biome's song: a loop of bed + six species stems, a sting and ambience.
abstract class BiomeSong {
  const BiomeSong();

  String get name;
  String get key;
  double get bpm;
  int get beatsPerBar => 4;
  int get bars;
  int get loopBeats => beatsPerBar * bars;

  /// Pentatonic MIDI notes the game pitches chirps to.
  List<int> get scale;

  List<Part> bed();
  Map<String, Part Function()> get stems;

  int get stingOffsetBeats => 1;
  List<Part> sting();

  Stereo ambience(int loopFrames);
}
