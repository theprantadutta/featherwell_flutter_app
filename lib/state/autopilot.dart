/// Developer autopilot, compile-time only so release builds tree-shake it out:
/// `flutter run --profile --dart-define=AUTOPILOT=true [--dart-define=AUTOPILOT_LEVEL=903] [--dart-define=AUTOPILOT_CHAIN=true]`.
/// The solver plays through the same branch-tap handler a real tap ends in.
/// Ads, analytics, prompts and progress writes must stay off while it runs.
const bool kAutopilot = bool.fromEnvironment('AUTOPILOT');
const int kAutopilotLevel = int.fromEnvironment('AUTOPILOT_LEVEL');
const bool kAutopilotChain = bool.fromEnvironment('AUTOPILOT_CHAIN');

/// Pause between selecting and landing, and between moves (ms).
const int kAutopilotStepMs = int.fromEnvironment('AUTOPILOT_STEP_MS', defaultValue: 450);
