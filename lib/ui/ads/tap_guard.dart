import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Ignores taps for [delay] after it appears, so a tap meant for what was
/// there before never lands on an ad button (accidental ad taps are invalid traffic).
class TapGuard extends StatefulWidget {
  const TapGuard({super.key, required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<TapGuard> createState() => _TapGuardState();
}

class _TapGuardState extends State<TapGuard> {
  bool _armed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _armed = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(ignoring: !_armed, child: widget.child);
}
