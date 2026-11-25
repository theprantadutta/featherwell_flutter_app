import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/l10n/generated/app_localizations.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_button.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_modal.dart';
import 'package:featherwell_flutter_app/ui/felt/instrument_tray.dart';
import 'package:featherwell_flutter_app/ui/felt/joins_the_song_banner.dart';
import 'package:featherwell_flutter_app/ui/felt/stitch_border.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
      theme: theme ?? AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('stitch path', () {
    test('dash count matches the outline length', () {
      const size = Size(200, 60);
      final path = stitchPath(size, outerRadius: 22);
      final metrics = path.computeMetrics().toList();
      // Inner rounded rect 188x48, radius 16: perimeter ≈ 2*(188+48) - 8*16 + 2π*16.
      const r = 16.0;
      final perimeter = 2 * (188 + 48) - 8 * r + 2 * 3.14159 * r;
      final expected = perimeter / 11;
      expect(metrics.length, closeTo(expected, 2));
      for (final m in metrics) {
        expect(m.length, lessThanOrEqualTo(6.1));
      }
      final bounds = path.getBounds();
      expect(bounds.left, closeTo(6, 0.5));
      expect(bounds.top, closeTo(6, 0.5));
    });

    test('radius is clamped to the inner rect', () {
      final path = stitchPath(const Size(20, 20), outerRadius: 999);
      expect(path.computeMetrics().isNotEmpty, isTrue);
    });
  });

  group('FeltButton', () {
    testWidgets('fires press-down and pressed callbacks', (tester) async {
      var down = 0, pressed = 0;
      await tester.pumpWidget(_app(FeltButton(
        label: 'Play',
        onPressed: () => pressed++,
        onPressDown: () => down++,
      )));
      final gesture = await tester.startGesture(tester.getCenter(find.text('Play')));
      await tester.pump(const Duration(milliseconds: 90));
      expect(down, 1);
      expect(pressed, 0);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(pressed, 1);
    });

    testWidgets('disabled button ignores taps', (tester) async {
      var down = 0;
      await tester.pumpWidget(_app(FeltButton(
        label: 'Play',
        onPressed: null,
        onPressDown: () => down++,
      )));
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(down, 0);
    });

    testWidgets('renders in the dark theme too', (tester) async {
      await tester.pumpWidget(_app(
        FeltIconButton(icon: 'pause', semanticLabel: 'Pause', onPressed: () {}),
        theme: AppTheme.dark,
      ));
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);
    });
  });

  group('InstrumentTray', () {
    testWidgets('a newly lit species animates its slot to full color',
        (tester) async {
      Widget tray(Set<Species> lit) => _app(InstrumentTray(
            lit: lit,
            semanticLabel: 'Level song: ${lit.length} of 6 instruments playing',
          ));
      await tester.pumpWidget(tray({}));
      final state = tester.state<InstrumentTrayState>(find.byType(InstrumentTray));
      expect(state.mounted, isTrue);
      await tester.pumpWidget(tray({Species.bluebird}));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Level song: 1 of 6 instruments playing'),
          findsOneWidget);
      final colors = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => (c.decoration as BoxDecoration?)?.color)
          .whereType<ui.Color>()
          .toList();
      expect(colors, contains(const ui.Color(0xFF2E9EFF)));
    });
  });

  group('JoinsTheSongBanner', () {
    testWidgets('runs in, holds 1600 ms, runs out, then finishes',
        (tester) async {
      var finished = false;
      await tester.pumpWidget(_app(JoinsTheSongBanner(
        title: 'Bluebird flock!',
        subtitle: 'Harp joins the song',
        chipColor: const Color(0xFF2E9EFF),
        chipIcon: 'harp',
        onFinished: () => finished = true,
      )));
      expect(find.text('Bluebird flock!'), findsOneWidget);
      double opacity() =>
          tester.widget<Opacity>(find.byType(Opacity).first).opacity;
      await tester.pump(const Duration(milliseconds: 1000));
      expect(opacity(), 1);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(finished, isFalse);
      await tester.pump(const Duration(milliseconds: 250));
      expect(opacity(), lessThan(0.5));
      await tester.pump(const Duration(milliseconds: 100));
      expect(finished, isTrue);
    });

    testWidgets('reduce motion fades only and keeps the hold', (tester) async {
      var finished = false;
      await tester.pumpWidget(_app(JoinsTheSongBanner(
        title: 'Owl flock!',
        subtitle: 'Clarinet joins the song',
        chipColor: const Color(0xFF9450DA),
        chipIcon: 'clarinet',
        reduceMotion: true,
        onFinished: () => finished = true,
      )));
      await tester.pump(const Duration(milliseconds: 1000));
      expect(tester.widget<Transform>(find.byType(Transform).first).transform,
          Matrix4.identity());
      await tester.pump(const Duration(milliseconds: 1001));
      expect(finished, isTrue);
    });
  });

  testWidgets('felt modal opens and closes', (tester) async {
    await tester.pumpWidget(_app(Builder(
      builder: (context) => FeltButton(
        label: 'Open',
        onPressed: () => showFeltModal<void>(
          context,
          builder: (_) => const FeltModalSheet(child: Text('Paused')),
        ),
      ),
    )));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    Navigator.of(tester.element(find.text('Paused'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsNothing);
  });
}
