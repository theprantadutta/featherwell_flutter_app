import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env', isOptional: true);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const FeatherwellApp());
}

class FeatherwellApp extends StatelessWidget {
  const FeatherwellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Featherwell',
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: [Locale('en', 'US')],
      home: Scaffold(body: Center(child: Text('Featherwell'))),
    );
  }
}
