import 'dart:math';

const levelNames = [
  'Первая искра',
  'Контакт',
  'Развилка',
  'Тихий двор',
  'Фонари',
  'Переулок',
  'Перекрёсток',
  'Депо',
  'Подстанция',
  'Ночной парк',
  'Высотки',
  'Огни города',
];

// Каждый из четырёх битов обозначает один конец провода.
const up = 1, right = 2, down = 4, left = 8;
const directions = [up, right, down, left];

int rotate(int wire) => ((wire << 1) & 15) | (wire >> 3);

int turnsTo(int wire, int target) {
  for (int i = 0; i < 4; i++) {
    if (wire == target) return i;
    wire = rotate(wire);
  }
  throw StateError('Участки провода несовместимы');
}

class Game {
  Game(this.level) : size = 3 + level ~/ 3 {
    source = (size ~/ 2) * size + size ~/ 2;
    // Эти начальные значения подобраны по возрастанию числа ходов.
    const seeds = [0, 112, 6, 59, 64, 4, 77, 5, 6, 10, 22, 16];
    final random = Random(seeds[level]);
    solution = level == 0
        ? [
            right,
            left | down | right,
            left,
            down | right,
            left | up | right,
            left | down,
            up,
            right,
            up | left,
          ]
        : _buildNetwork(random);
    initial = List.of(solution);
    for (int i = 0; i < initial.length; i++) {
      // В первом задании достаточно повернуть три лампы по одному разу.
      final steps = level == 0
          ? ([2, 6, 7].contains(i) ? 3 : 0)
          : random.nextInt(4);
      for (int j = 0; j < steps; j++) {
        initial[i] = rotate(initial[i]);
      }
      target += turnsTo(initial[i], solution[i]);
    }
    tiles = List.of(initial);
    powered = _findPowered();
  }

  final int level;
  final int size;
  late final int source;
  late final List<int> solution;
  late final List<int> initial;
  late final List<int> tiles;
  late Set<int> powered;
  final List<int> history = [];
  int target = 0;
  int hints = 0;

  bool get won => powered.length == tiles.length;
  bool isLamp(int i) => i != source && directions.contains(tiles[i]);
  int get lamps => tiles.asMap().keys.where(isLamp).length;
  int get lit => powered.where(isLamp).length;
  int get moves => history.length;
  int get stars {
    if (hints == 0 && moves <= target) return 3;
    if (hints <= 1 && moves <= target + size) return 2;
    return 1;
  }

  int? _neighbor(int i, int direction) => switch (direction) {
    up when i >= size => i - size,
    right when i % size < size - 1 => i + 1,
    down when i < size * (size - 1) => i + size,
    left when i % size > 0 => i - 1,
    _ => null,
  };

  // Присоединяем к сети по одной новой клетке. Получается связное дерево.
  List<int> _buildNetwork(Random random) {
    final wires = List.filled(size * size, 0);
    final connected = {source};
    while (connected.length < wires.length) {
      final edges = <(int, int, int)>[];
      for (final from in connected) {
        for (final d in directions) {
          final to = _neighbor(from, d);
          if (to != null && !connected.contains(to)) {
            edges.add((from, d, to));
          }
        }
      }
      final (from, d, to) = edges[random.nextInt(edges.length)];
      wires[from] |= d;
      wires[to] |= rotate(rotate(d));
      connected.add(to);
    }
    return wires;
  }

  // Обход в ширину. Ток проходит только через два встречных контакта.
  Set<int> _findPowered() {
    final seen = {source};
    final queue = [source];
    for (int k = 0; k < queue.length; k++) {
      final i = queue[k];
      for (final d in directions) {
        final next = _neighbor(i, d);
        if (next == null || seen.contains(next)) continue;
        if ((tiles[i] & d) != 0 && (tiles[next] & rotate(rotate(d))) != 0) {
          seen.add(next);
          queue.add(next);
        }
      }
    }
    return seen;
  }

  void turn(int i) {
    if (won || tiles[i] == 15) return;
    history.add(i);
    tiles[i] = rotate(tiles[i]);
    powered = _findPowered();
  }

  void undo() {
    if (history.isEmpty) return;
    final i = history.removeLast();
    tiles[i] = rotate(rotate(rotate(tiles[i])));
    powered = _findPowered();
  }

  // Сначала исправляем участки, до которых уже дошёл ток.
  int? hint() {
    if (won) return null;
    final i = powered.firstWhere(
      (i) => tiles[i] != solution[i],
      orElse: () =>
          tiles.asMap().keys.firstWhere((i) => tiles[i] != solution[i]),
    );
    hints++;
    turn(i);
    return i;
  }
}
