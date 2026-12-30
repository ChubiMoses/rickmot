import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const RickMotApp());
}

class RickMotApp extends StatelessWidget {
  const RickMotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}
