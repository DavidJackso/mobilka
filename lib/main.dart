import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'board.dart';
import 'game.dart';
import 'play.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  final records = List.filled(levelNames.length, 0);
  try {
    final saved = await preferences.getAll();
    for (int i = 0; i < records.length; i++) {
      final score = saved['stars_$i'];
      if (score is int && score >= 1 && score <= 3) records[i] = score;
    }
  } catch (error) {
    debugPrint('Не удалось загрузить результаты: $error');
  }
  runApp(
    MaterialApp(
      title: 'Под напряжением',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'GameRoboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: mint,
          brightness: Brightness.dark,
          primary: mint,
          onPrimary: background,
        ),
        scaffoldBackgroundColor: background,
      ),
      home: PlayScreen(
        records: records,
        onRecord: (level, stars) => preferences.setInt('stars_$level', stars),
      ),
    ),
  );
}
