import 'package:material_ui/material_ui.dart';

import 'game.dart';

const background = Color(0xff0d121b);
const panel = Color(0xff1a2331);
const mint = Color(0xff5df5bd);
const gold = Color(0xffffd477);
const muted = Color(0xffa1afc5);
const dimWire = Color(0xff657791);

class Board extends StatelessWidget {
  const Board(this.game, this.onTurn, {super.key, this.highlight});
  final Game game;
  final ValueChanged<int> onTurn;
  final int? highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xff344052)),
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xff101722),
      ),
      child: GridView.count(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: game.size,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        children: List.generate(game.tiles.length, (i) {
          final active = game.powered.contains(i);
          final lamp = game.isLamp(i);
          final source = i == game.source;
          final type = source
              ? 'Источник'
              : lamp
              ? 'Лампа'
              : 'Провод';
          final fixed = game.tiles[i] == 15;
          return Semantics(
            label:
                '$type, ${active ? "под током" : "без тока"}, клетка ${i + 1}',
            button: !fixed,
            child: GestureDetector(
              key: ValueKey('tile-$i'),
              onTap: fixed ? null : () => onTurn(i),
              child: MouseRegion(
                cursor: fixed
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xff153132) : panel,
                    borderRadius: BorderRadius.circular(
                      game.size <= 4 ? 15 : 10,
                    ),
                    border: Border.all(
                      color: highlight == i
                          ? gold
                          : active
                          ? const Color(0xff26514b)
                          : const Color(0xff242f41),
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 170),
                        curve: Curves.easeOut,
                        turns: game.history.where((v) => v == i).length / 4,
                        child: CustomPaint(
                          painter: WirePainter(game.initial[i], active),
                        ),
                      ),
                      if (source || lamp)
                        Center(
                          child: DeviceIcon(source: source, active: active),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class DeviceIcon extends StatelessWidget {
  const DeviceIcon({super.key, required this.source, required this.active});
  final bool source;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = source
        ? mint
        : active
        ? gold
        : muted;
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = constraints.maxWidth * 0.53;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : const Color(0xff212c3e),
            border: Border.all(color: active ? color : dimWire, width: 2),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.29),
                      blurRadius: diameter * 0.35,
                    ),
                  ]
                : [],
          ),
          child: Icon(
            source
                ? Icons.bolt_rounded
                : active
                ? Icons.lightbulb_rounded
                : Icons.lightbulb_outline_rounded,
            size: diameter * (source ? 0.84 : 0.64),
            color: active ? background : muted,
          ),
        );
      },
    );
  }
}

class WirePainter extends CustomPainter {
  WirePainter(this.wire, this.active);
  final int wire;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final ends = [
      Offset(r, -3.5),
      Offset(2 * r + 3.5, r),
      Offset(r, 2 * r + 3.5),
      Offset(-3.5, r),
    ];
    final contacts = [
      for (int j = 0; j < 4; j++)
        if ((wire & directions[j]) != 0) ends[j],
    ];
    final path = Path();
    if (contacts.length == 2 && wire != (up | down) && wire != (left | right)) {
      // Скругляем поворот между двумя соседними сторонами.
      final a = contacts.first;
      final b = contacts.last;
      final start = Offset.lerp(a, center, 0.55)!;
      final end = Offset.lerp(b, center, 0.55)!;
      path.moveTo(a.dx, a.dy);
      path.lineTo(start.dx, start.dy);
      path.quadraticBezierTo(r, r, end.dx, end.dy);
      path.lineTo(b.dx, b.dy);
    } else {
      for (final end in contacts) {
        path.moveTo(r, r);
        path.lineTo(end.dx, end.dy);
      }
    }
    final paint = Paint()
      ..color = active ? mint : dimWire
      ..strokeWidth = r * 0.16
      ..style = PaintingStyle.stroke;
    if (active) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.13);
      canvas.drawPath(path, paint);
      paint.maskFilter = null;
    }
    canvas.drawPath(path, paint);
    if (contacts.length > 2) {
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(center, r * 0.17, paint);
      paint.color = background;
      canvas.drawCircle(center, r * 0.075, paint);
    }
  }

  @override
  bool shouldRepaint(WirePainter old) =>
      old.wire != wire || old.active != active;
}
