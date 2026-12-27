import 'package:flutter_test/flutter_test.dart';
import 'package:power_grid/game.dart';

void main() {
  test('Четыре поворота возвращают исходное положение', () {
    for (int i = 1; i < 16; i++) {
      expect(rotate(rotate(rotate(rotate(i)))), i);
    }
    expect(rotate(up), right);
    expect(rotate(left), up);
  });

  test('Первая схема зажигается за три хода', () {
    final game = Game(0);
    expect(game.lit, 1);
    expect(game.lamps, 4);
    game.turn(2);
    expect(game.lit, 2);
    game.turn(6);
    game.turn(7);
    expect(game.won, isTrue);
    expect(game.moves, 3);
    expect(game.stars, 3);
  });

  test('Отмена восстанавливает состояние поля и счётчик', () {
    final game = Game(0);
    final before = game.powered;
    game.turn(0);
    expect(game.lit, 0);
    game.undo();
    game.undo();
    expect(game.moves, 0);
    expect(game.powered, before);
    expect(game.tiles, game.initial);
  });

  for (int level = 0; level < levelNames.length; level++) {
    test(
      'Уровень ${level + 1} воспроизводится и решается за целевое число ходов',
      () {
        final game = Game(level);
        expect(game.initial, Game(level).initial);
        expect(game.won, isFalse);
        expect(game.lamps, greaterThan(0));
        for (int i = 0; i < game.tiles.length; i++) {
          final steps = turnsTo(game.tiles[i], game.solution[i]);
          for (int j = 0; j < steps; j++) {
            game.turn(i);
          }
        }
        expect(game.moves, game.target);
        expect(game.lit, game.lamps);
        expect(game.won, isTrue);
        expect(game.stars, 3);
      },
    );

    test('Подсказки доводят уровень ${level + 1} до победы', () {
      final game = Game(level);
      for (int k = 0; k < game.target; k++) {
        expect(game.hint(), isNotNull);
      }
      expect(game.won, isTrue);
      expect(game.hint(), isNull);
      expect(game.stars, 1);
    });
  }
}
