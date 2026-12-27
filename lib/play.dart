import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'board.dart';
import 'game.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.records, required this.onRecord});
  final List<int> records;
  final Future<void> Function(int, int) onRecord;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late Game game;
  int? highlighted;
  int round = 0;

  @override
  void initState() {
    super.initState();
    final next = widget.records.indexOf(0);
    game = Game(next < 0 ? 0 : next);
  }

  void start(int level) {
    setState(() {
      game = Game(level);
      highlighted = null;
      round++;
    });
  }

  Future<void> play(int? cell) async {
    if (game.won) return;
    setState(() {
      highlighted = null;
      if (cell == null) {
        highlighted = game.hint();
      } else {
        game.turn(cell);
      }
    });
    if (game.won && game.stars > widget.records[game.level]) {
      widget.records[game.level] = game.stars;
      try {
        await widget.onRecord(game.level, game.stars);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Не удалось сохранить звёзды на устройстве'),
            ),
          );
        }
      }
    }
  }

  Future<void> chooseLevel() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: panel,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Выбор уровня',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.star_rounded, color: gold),
                  Text(
                    ' ${widget.records.reduce((a, b) => a + b)} / ${levelNames.length * 3}',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              for (int row = 0; row < 4; row++)
                Row(
                  children: [
                    SizedBox(
                      width: 42,
                      child: Text(
                        '${3 + row}×${3 + row}',
                        style: const TextStyle(color: muted),
                      ),
                    ),
                    for (int i = row * 3; i < row * 3 + 3; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, i),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              side: BorderSide(
                                color: i == game.level ? mint : dimWire,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                                Stars(widget.records[i], size: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted && (selected != game.level || game.won)) {
      start(selected);
    }
  }

  void showRules() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Как играть'),
        content: const SingleChildScrollView(
          child: Text(
            'Соедини все провода и лампы с источником тока. Под током провода становятся зелёными, а лампы загораются.\n\n'
            'Нажимай на клетку, чтобы повернуть её на 90° по часовой стрелке. Источник тоже можно вращать. Крестовина неподвижна.\n\n'
            'Подсказка делает один ход за тебя. Отмена возвращает ход, но использованная подсказка остаётся.\n\n'
            '★★★  Уложись в цель без подсказок.\n\n'
            '★★  Допускается одна подсказка и столько лишних ходов, сколько клеток в ряду.\n\n'
            '★  Собери схему за любое число ходов.',
            style: TextStyle(height: 1.4),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, space) {
            final width = min(480.0, space.maxWidth - 36);
            final side = min(width, max(260.0, space.maxHeight - 334));
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: space.maxHeight),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              color: mint,
                              size: 32,
                            ),
                            const Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Под напряжением',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: showRules,
                              tooltip: 'Как играть',
                              icon: const Icon(
                                Icons.help_outline_rounded,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: Color(0xff263244), height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'УРОВЕНЬ ${(game.level + 1).toString().padLeft(2, '0')} / ${levelNames.length}',
                                    style: const TextStyle(
                                      color: mint,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      levelNames[game.level],
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.7,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: chooseLevel,
                              icon: const Icon(
                                Icons.grid_view_rounded,
                                size: 18,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color(0xff3a4659),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              label: const Text('Уровни'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            stat(
                              Icons.lightbulb_rounded,
                              gold,
                              '${game.lit} / ${game.lamps}',
                            ),
                            stat(
                              Icons.touch_app_rounded,
                              muted,
                              'Ходы ${game.moves}',
                            ),
                            stat(
                              Icons.flag_rounded,
                              mint,
                              'Цель ${game.target}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox.square(
                          dimension: side,
                          child: Board(
                            game,
                            play,
                            key: ValueKey(round),
                            highlight: highlighted,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (game.won) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stars(game.stars),
                              const SizedBox(width: 8),
                              const Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Сеть работает!',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              IconButton.filledTonal(
                                tooltip: 'Переиграть',
                                onPressed: () => start(game.level),
                                icon: const Icon(Icons.refresh_rounded),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: game.level == levelNames.length - 1
                                      ? chooseLevel
                                      : () => start(game.level + 1),
                                  child: Text(
                                    game.level == levelNames.length - 1
                                        ? 'Все уровни'
                                        : 'Следующий уровень',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Text(
                            highlighted == null
                                ? 'Поворачивай клетки, чтобы зажечь все лампы'
                                : 'Подсказка повернула выделенную клетку',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: highlighted == null ? muted : gold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              control(
                                Icons.undo_rounded,
                                'Отмена',
                                game.moves == 0
                                    ? null
                                    : () {
                                        setState(() {
                                          highlighted = null;
                                          game.undo();
                                        });
                                      },
                              ),
                              const SizedBox(width: 8),
                              control(
                                Icons.refresh_rounded,
                                'Заново',
                                () => start(game.level),
                              ),
                              const SizedBox(width: 8),
                              control(
                                Icons.tips_and_updates_outlined,
                                'Подсказка',
                                () => play(null),
                                primary: true,
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget stat(IconData icon, Color color, String text) {
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 4),
            Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget control(
    IconData icon,
    String label,
    VoidCallback? action, {
    bool primary = false,
  }) {
    return Expanded(
      child: FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          backgroundColor: primary ? mint : panel,
          foregroundColor: primary ? background : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 4),
            FittedBox(child: Text(label, style: const TextStyle(fontSize: 13))),
          ],
        ),
      ),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars(this.count, {super.key, this.size = 26});
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (int i = 0; i < 3; i++)
        Icon(Icons.star_rounded, size: size, color: i < count ? gold : dimWire),
    ],
  );
}
