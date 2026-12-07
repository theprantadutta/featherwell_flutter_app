import 'package:featherwell_flutter_app/ui/felt/joins_the_song_banner.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(theme: AppTheme.light, home: Scaffold(body: Center(child: child)));

JoinsTheSongBanner _banner({required bool hurry, required VoidCallback onFinished}) => JoinsTheSongBanner(
      title: 'Robin flock!',
      subtitle: 'Flute joins the song',
      chipColor: const Color(0xFFFF8A3D),
      chipIcon: 'flute',
      hurry: hurry,
      onFinished: onFinished,
    );

void main() {
  testWidgets('a banner left alone plays its full hold', (tester) async {
    var done = false;
    await tester.pumpWidget(_host(_banner(hurry: false, onFinished: () => done = true)));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(done, isFalse);
    await tester.pump(Duration(milliseconds: JoinsTheSongBanner.totalMs.round()));
    expect(done, isTrue);
  });

  testWidgets('a hurried banner hands over early but stays readable first', (tester) async {
    var done = false;
    await tester.pumpWidget(_host(_banner(hurry: false, onFinished: () => done = true)));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(_host(_banner(hurry: true, onFinished: () => done = true)));
    final readable = JoinsTheSongBanner.inMs + JoinsTheSongBanner.hurryHoldMs;
    await tester.pump(Duration(milliseconds: (readable - 260).round()));
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(Duration(milliseconds: (JoinsTheSongBanner.outMs + 40).round()));
    expect(done, isTrue);
  });
}
