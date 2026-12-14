import 'package:material_ui/material_ui.dart';
import 'package:sun/home_page.dart';

void main() {
  runApp(const MyApp());
}

// Fitzpatrick skin types
//
// 2. On position changed -> curl uvindexapi.com
// 3. On response, present plot ->

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sun',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: .fromSeed(
          brightness: Brightness.dark,
          seedColor: Colors.yellow,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.black,
          scrolledUnderElevation: 0.0,
        ),
        dialogTheme: DialogThemeData(backgroundColor: Colors.black),
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const HomePage(),
    );
  }
}
