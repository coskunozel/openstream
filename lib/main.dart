import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'services/app_state.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(OpenStreamApp(state: state));
}

class OpenStreamApp extends StatelessWidget {
  const OpenStreamApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OpenStream',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(colorSchemeSeed: Colors.red, useMaterial3: true),
      darkTheme: ThemeData(
          colorSchemeSeed: Colors.red,
          brightness: Brightness.dark,
          useMaterial3: true),
      home: HomePage(state: state),
    );
  }
}
