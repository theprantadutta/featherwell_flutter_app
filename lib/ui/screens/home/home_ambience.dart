import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/board.dart';
import '../../../engine/model/level.dart';
import '../../asset_providers.dart';
import '../../board/ambient_particles.dart';
import '../../board/board_layout.dart';
import 'home_map.dart';

/// The game's ambience over the map: petals in Blossom Grove, leaves in Autumn
/// Woods, fireflies at night, following the biome in view. Ticks only while
/// something moves.
class HomeAmbience extends ConsumerStatefulWidget {
  const HomeAmbience({
    super.key,
    required this.scroll,
    required this.geometry,
    required this.night,
    required this.reduceMotion,
  });

  final ScrollController scroll;
  final HomeMapGeometry geometry;
  final bool night;
  final bool reduceMotion;

  @override
  ConsumerState<HomeAmbience> createState() => _HomeAmbienceState();
}

class _HomeAmbienceState extends ConsumerState<HomeAmbience>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _repaint = ValueNotifier<int>(0);
  AmbientParticles? _particles;
  Biome _biome = Biome.meadow;
  double _viewport = 0;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(HomeAmbience old) {
    super.didUpdateWidget(old);
    if (old.scroll != widget.scroll) {
      old.scroll.removeListener(_onScroll);
      widget.scroll.addListener(_onScroll);
    }
    _configure();
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_onScroll);
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!widget.scroll.hasClients) return;
    final center = widget.scroll.offset + _viewport / 2;
    final biome = widget.geometry.biomeAt(center);
    if (biome != _biome) {
      _biome = biome;
      _configure();
    }
  }

  void _configure() {
    final p = _particles;
    if (p == null) return;
    p
      ..reconfigure(biome: _biome, night: widget.night)
      ..reduceMotion = widget.reduceMotion;
    final moving = !widget.reduceMotion &&
        (p.drifterCount > 0 || p.fireflyCount > 0);
    if (moving && !_ticker.isActive) {
      _ticker.start();
    } else if (!moving && _ticker.isActive) {
      _ticker.stop();
    }
    _repaint.value++;
  }

  void _tick(Duration elapsed) {
    _particles?.tick(elapsed.inMicroseconds / 1000, sleeperHeads: const []);
    _repaint.value++;
  }

  @override
  Widget build(BuildContext context) {
    final spec = ref.watch(motionSpecProvider).value;
    if (spec == null) return const SizedBox.expand();
    if (_particles == null) {
      _particles = AmbientParticles(
        spec: spec,
        biome: _biome,
        night: widget.night,
        reduceMotion: widget.reduceMotion,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _onScroll();
        _configure();
      });
    }
    return LayoutBuilder(builder: (context, constraints) {
      _viewport = constraints.maxHeight;
      return RepaintBoundary(
        child: CustomPaint(
          size: constraints.biggest,
          painter: _AmbiencePainter(_particles!, _repaint),
        ),
      );
    });
  }
}

class _AmbiencePainter extends CustomPainter {
  _AmbiencePainter(this.particles, Listenable repaint) : super(repaint: repaint);

  final AmbientParticles particles;
  static final _empty = Board(const []);
  BoardLayout? _layout;
  Size? _layoutSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (_layoutSize != size) {
      _layoutSize = size;
      _layout = BoardLayout.of(_empty, size);
    }
    particles.paint(canvas, _layout!, size);
  }

  @override
  bool shouldRepaint(_AmbiencePainter old) => old.particles != particles;
}
