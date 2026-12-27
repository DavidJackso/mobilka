import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:power_grid/game.dart';
import 'package:power_grid/play.dart';

void main() {
  testWidgets('Победа, запись результата и переход на второй уровень', (
    tester,
  ) async {
    final saved = <int, int>{};
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(
          records: List.filled(levelNames.length, 0),
          onRecord: (i, stars) async {
            saved[i] = stars;
          },
        ),
      ),
    );
    for (final i in [2, 6, 7]) {
      await tester.tap(find.byKey(ValueKey('tile-$i')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Сеть работает!'), findsOneWidget);
    expect(saved, {0: 3});
    await tester.ensureVisible(find.text('Следующий уровень'));
    await tester.tap(find.text('Следующий уровень'));
    await tester.pumpAndSettle();
    expect(find.text(levelNames[1]), findsOneWidget);
  });

  testWidgets('Подсказка, отмена и выбор уровня на узком экране', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PlayScreen(
          records: List.filled(levelNames.length, 0),
          onRecord: (_, _) async {},
        ),
      ),
    );
    await tester.tap(find.text('Подсказка'));
    await tester.pumpAndSettle();
    expect(find.text('Ходы 1'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Ходы 0'), findsOneWidget);
    await tester.tap(find.text('Уровни'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    expect(find.text(levelNames.last), findsOneWidget);
    expect(find.byKey(const ValueKey('tile-35')), findsOneWidget);
    await tester.tap(find.byTooltip('Как играть'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Понятно'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
