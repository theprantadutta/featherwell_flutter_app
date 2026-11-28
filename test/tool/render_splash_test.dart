import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/ui/splash/splash_layout.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

// Renders the native splash assets from assets/brand/*.svg with the app's own
// SVG renderer, so the Flutter hand-off draws the identical scene.
// Write them: flutter test test/tool/render_splash_test.dart --dart-define=RENDER_SPLASH=true
// Previews too: add --dart-define=SPLASH_MOCKS=<dir>
const _write = bool.fromEnvironment('RENDER_SPLASH');
const _mocks = String.fromEnvironment('SPLASH_MOCKS');

const _android = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

Future<PictureInfo> _svg(String path) =>
    vg.loadPicture(SvgStringLoader(File(path).readAsStringSync()), null);

void _drawSvg(Canvas canvas, PictureInfo pic, Rect dst) {
  canvas.save();
  canvas.translate(dst.left, dst.top);
  canvas.scale(dst.width / pic.size.width, dst.height / pic.size.height);
  canvas.drawPicture(pic.picture);
  canvas.restore();
}

Future<ui.Image> _paint(Size logical, double scale, void Function(Canvas) draw) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  draw(canvas);
  return recorder
      .endRecording()
      .toImage((logical.width * scale).round(), (logical.height * scale).round());
}

Future<void> _save(ui.Image image, String path) async {
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void _gradient(Canvas canvas, Rect rect, bool dark) {
  canvas.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
        dark ? SplashLayout.darkTop : SplashLayout.lightTop,
        dark ? SplashLayout.darkBottom : SplashLayout.lightBottom,
      ]),
  );
}

void main() {
  testWidgets('renders the native splash assets', (tester) async {
    await tester.runAsync(() async {
      final mark = await _svg('assets/brand/mark.svg');
      final scenes = {
        false: await _svg('assets/brand/splash_scene_light.svg'),
        true: await _svg('assets/brand/splash_scene_dark.svg'),
      };
      final words = {
        false: await _svg('assets/brand/wordmark-light.svg'),
        true: await _svg('assets/brand/wordmark-dark.svg'),
      };

      void scene(Canvas c, bool dark) {
        _drawSvg(c, scenes[dark]!, Offset.zero & SplashLayout.sceneSize);
        _drawSvg(c, mark, SplashLayout.bird);
        _drawSvg(c, words[dark]!, SplashLayout.wordmark);
      }

      final check = await _paint(SplashLayout.sceneSize, 1, (c) => scene(c, false));
      expect(check.width, 360);
      if (!_write) return;

      const res = 'android/app/src/main/res';
      const ios = 'ios/Runner/Assets.xcassets';
      for (final dark in [false, true]) {
        final night = dark ? '-night' : '';
        for (final MapEntry(key: dpi, value: s) in _android.entries) {
          await _save(await _paint(SplashLayout.sceneSize, s, (c) => scene(c, dark)),
              '$res/drawable$night-$dpi/splash_scene.png');
          // Tablets (sw600dp) get the scene 1.5× larger, up to xhdpi (denser tablets downscale from it).
          if (s <= 2) {
            const t = SplashLayout.tabletScale;
            await _save(
                await _paint(SplashLayout.sceneSize * t, s, (c) {
                  c.scale(t);
                  scene(c, dark);
                }),
                '$res/drawable-sw600dp$night-$dpi/splash_scene.png');
          }
          await _save(
              await _paint(SplashLayout.brandingSize, s, (c) {
                const w = SplashLayout.brandingWordmarkWidth;
                final h = w * 128 / 583.82;
                _drawSvg(c, words[dark]!,
                    Rect.fromLTWH((200 - w) / 2, (80 - h) / 2, w, h));
              }),
              '$res/drawable$night-$dpi/splash_branding.png');
          await _save(
              await _paint(const Size.square(SplashLayout.systemCanvas), s, (c) {
                const center = Offset(SplashLayout.systemCanvas / 2, SplashLayout.systemCanvas / 2);
                final glow = dark ? SplashLayout.glowDark : SplashLayout.glowLight;
                c.drawCircle(
                    center,
                    SplashLayout.systemGlowRadius,
                    Paint()
                      ..shader = ui.Gradient.radial(center, SplashLayout.systemGlowRadius,
                          [glow, glow.withValues(alpha: 0)]));
                const w = SplashLayout.systemBirdWidth;
                _drawSvg(c, mark, Rect.fromCenter(center: center, width: w, height: w * 142 / 170));
              }),
              '$res/drawable$night-$dpi/splash_icon.png');
        }
        final suffix = dark ? 'Dark' : '';
        for (final s in [1, 2, 3]) {
          final at = s == 1 ? '' : '@${s}x';
          await _save(await _paint(SplashLayout.sceneSize, s.toDouble(), (c) => scene(c, dark)),
              '$ios/LaunchScene.imageset/LaunchScene$suffix$at.png');
        }
        for (final s in [1, 2]) {
          const t = SplashLayout.tabletScale;
          await _save(
              await _paint(SplashLayout.sceneSize * t, s.toDouble(), (c) {
                c.scale(t);
                scene(c, dark);
              }),
              '$ios/LaunchScene.imageset/LaunchScenePad$suffix@${s}x.png');
        }
        await _save(
            await _paint(const Size(4, 1024), 1,
                (c) => _gradient(c, const Rect.fromLTWH(0, 0, 4, 1024), dark)),
            '$ios/LaunchBackground.imageset/background$suffix.png');
      }

      File('$ios/LaunchScene.imageset/Contents.json').writeAsStringSync(_contents([
        for (final dark in [false, true]) ...[
          for (final s in [1, 2, 3])
            _image('LaunchScene${dark ? 'Dark' : ''}${s == 1 ? '' : '@${s}x'}.png',
                'universal', s, dark),
          for (final s in [1, 2])
            _image('LaunchScenePad${dark ? 'Dark' : ''}@${s}x.png', 'ipad', s, dark),
        ],
      ]));
      File('$ios/LaunchBackground.imageset/Contents.json').writeAsStringSync(_contents([
        _image('background.png', 'universal', 1, false),
        _image('backgroundDark.png', 'universal', 1, true),
      ]));

      if (_mocks.isEmpty) return;
      for (final (name, size) in [
        ('iphone-se', const Size(375, 667)),
        ('iphone-15-pro-max', const Size(430, 932)),
        ('ipad-11', const Size(834, 1194)),
        ('android-pre12-phone', const Size(360, 800)),
      ]) {
        final t = SplashLayout.scaleFor(size);
        for (final dark in [false, true]) {
          await _save(
              await _paint(size, 2, (c) {
                _gradient(c, Offset.zero & size, dark);
                c.translate((size.width - 360 * t) / 2, (size.height - 720 * t) / 2);
                c.scale(t);
                scene(c, dark);
              }),
              '$_mocks/$name-${dark ? 'dark' : 'light'}.png');
        }
      }
    });
  });
}

Map<String, Object> _image(String file, String idiom, int scale, bool dark) => {
      'filename': file,
      'idiom': idiom,
      'scale': '${scale}x',
      if (dark)
        'appearances': [
          {'appearance': 'luminosity', 'value': 'dark'},
        ],
    };

String _contents(List<Map<String, Object>> images) {
  final json = const JsonEncoder.withIndent('  ').convert({
    'images': images,
    'info': {'author': 'xcode', 'version': 1},
  });
  return '$json\n';
}
