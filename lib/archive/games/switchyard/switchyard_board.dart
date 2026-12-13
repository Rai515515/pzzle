import 'package:material_ui/material_ui.dart';

import 'switchyard_engine.dart';

class SwitchyardBoard extends StatelessWidget {
  const SwitchyardBoard({
    super.key,
    required this.state,
    required this.onInput,
  });
  final SwitchyardState state;
  final ValueChanged<Object> onInput;

  @override
  Widget build(BuildContext context) {
    final layout = state.layout;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cell = (constraints.maxWidth / layout.width).clamp(
                38.0,
                constraints.maxHeight / layout.height,
              );
              final boardWidth = cell * layout.width;
              final boardHeight = cell * layout.height;
              final left = (constraints.maxWidth - boardWidth) / 2;
              final top = (constraints.maxHeight - boardHeight) / 2;
              return Stack(
                children: [
                  Positioned(
                    left: left,
                    top: top,
                    width: boardWidth,
                    height: boardHeight,
                    child: GestureDetector(
                      onTapUp: (details) {
                        final x = (details.localPosition.dx / cell).floor();
                        final y = (details.localPosition.dy / cell).floor();
                        final id = layout.tileAt[y * layout.width + x];
                        if (id == null) return;
                        final tile = layout.tiles[id]!;
                        if (tile.kind == 'junction') onInput('switch:$id');
                        if (tile.rotatable) onInput('rotate:$id');
                      },
                      child: CustomPaint(
                        painter: _RailPainter(state: state),
                        size: Size(boardWidth, boardHeight),
                      ),
                    ),
                  ),
                  for (final spec in layout.trains)
                    _AnimatedTrain(
                      spec: spec,
                      state: state.trains[spec.id]!,
                      tile: layout.tiles[state.trains[spec.id]!.position]!,
                      cell: cell,
                      left: left,
                      top: top,
                      onPressed: state.trains[spec.id]!.arrived
                          ? null
                          : () => onInput(
                              state.trains[spec.id]!.held
                                  ? 'release:${spec.id}'
                                  : 'hold:${spec.id}',
                            ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final tile in layout.tiles.values)
              if (tile.rotatable)
                OutlinedButton.icon(
                  onPressed: () => onInput('rotate:${tile.id}'),
                  icon: const Icon(Icons.rotate_right, size: 17),
                  label: Text('Rotate ${tile.id.replaceAll('_', ' ')}'),
                ),
            for (final tile in layout.tiles.values)
              if (tile.kind == 'junction')
                OutlinedButton.icon(
                  onPressed: () => onInput('switch:${tile.id}'),
                  icon: const Icon(Icons.alt_route, size: 17),
                  label: Text('Change ${tile.id.replaceAll('_', ' ')}'),
                ),
            for (final train in layout.trains)
              if (!state.trains[train.id]!.arrived)
                OutlinedButton.icon(
                  onPressed: () => onInput(
                    state.trains[train.id]!.held
                        ? 'release:${train.id}'
                        : 'hold:${train.id}',
                  ),
                  icon: Icon(
                    state.trains[train.id]!.held
                        ? Icons.play_arrow
                        : Icons.pause,
                    size: 17,
                  ),
                  label: Text(
                    '${state.trains[train.id]!.held ? 'Release' : 'Hold'} ${train.id}',
                  ),
                ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: state.won || state.lost
                ? null
                : () => onInput('dispatch'),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Dispatch trains'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xffc9783e),
              foregroundColor: const Color(0xff17100a),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedTrain extends StatelessWidget {
  const _AnimatedTrain({
    required this.spec,
    required this.state,
    required this.tile,
    required this.cell,
    required this.left,
    required this.top,
    required this.onPressed,
  });
  final RailTrainSpec spec;
  final RailTrainState state;
  final RailTile tile;
  final double cell, left, top;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final x = left + tile.x * cell;
    final y = top + tile.y * cell;
    final color = spec.id == 'red'
        ? const Color(0xffd96b59)
        : const Color(0xff65b9cb);
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      left: x + cell * .18,
      top: y + cell * .2,
      width: cell * .64,
      height: cell * .6,
      child: Semantics(
        button: !state.arrived,
        label: state.arrived
            ? '${spec.id} train, at platform'
            : '${spec.id} train, ${state.held ? 'held' : 'running'}; tap to ${state.held ? 'release' : 'hold'}',
        child: Tooltip(
          message: '${state.held ? 'Release' : 'Hold'} ${spec.id}',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(9),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .9),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: .42),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.train,
                    size: cell * .37,
                    color: const Color(0xff24180f),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter({required this.state});
  final SwitchyardState state;
  static const _background = Color(0xff263b36);
  static const _rail = Color(0xffaca78f);
  static const _glint = Color(0xffe8dfc3);

  @override
  void paint(Canvas canvas, Size size) {
    final layout = state.layout;
    final cell = Size(size.width / layout.width, size.height / layout.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      Paint()..color = _background,
    );
    for (var y = 0; y < layout.height; y++) {
      for (var x = 0; x < layout.width; x++) {
        final rect = Rect.fromLTWH(
          x * cell.width,
          y * cell.height,
          cell.width,
          cell.height,
        ).deflate(1);
        canvas.drawRect(
          rect,
          Paint()
            ..color = ((x + y).isEven
                ? const Color(0xff2b413b)
                : const Color(0xff293e38)),
        );
        canvas.drawRect(
          rect,
          Paint()
            ..color = const Color(0xffd2c7a2).withValues(alpha: .035)
            ..style = PaintingStyle.stroke,
        );
      }
    }
    for (final tile in layout.tiles.values) {
      final center = Offset(
        (tile.x + .5) * cell.width,
        (tile.y + .5) * cell.height,
      );
      final ports = tile.portsAt(state.rotations[tile.id]!);
      final trackPaint = Paint()
        ..color = _rail
        ..strokeWidth = cell.shortestSide * .27
        ..strokeCap = StrokeCap.square;
      final highlight = Paint()
        ..color = _glint
        ..strokeWidth = cell.shortestSide * .045
        ..strokeCap = StrokeCap.round;
      for (final direction in ports) {
        final delta = switch (direction) {
          'N' => Offset(0, -cell.height * .48),
          'E' => Offset(cell.width * .48, 0),
          'S' => Offset(0, cell.height * .48),
          _ => Offset(-cell.width * .48, 0),
        };
        canvas.drawLine(center, center + delta, trackPaint);
        canvas.drawLine(center, center + delta, highlight);
      }
      if (tile.kind == 'junction') {
        canvas.drawCircle(
          center,
          cell.shortestSide * .19,
          Paint()..color = const Color(0xff8e6547),
        );
        canvas.drawCircle(
          center,
          cell.shortestSide * .11,
          Paint()..color = const Color(0xffffc66e),
        );
        final setting = state.settings[tile.id]!;
        _label(
          canvas,
          'P${setting + 1}',
          center + Offset(0, cell.height * .29),
          cell.shortestSide * .13,
          const Color(0xffffdfa5),
        );
      } else if (tile.kind == 'crossing') {
        canvas.drawCircle(
          center,
          cell.shortestSide * .14,
          Paint()..color = const Color(0xff60574a),
        );
      } else if (tile.kind == 'station') {
        final platform = Rect.fromCenter(
          center: center,
          width: cell.width * .6,
          height: cell.height * .48,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(platform, const Radius.circular(4)),
          Paint()..color = const Color(0xffd9c6a0),
        );
        _label(
          canvas,
          tile.stationFor?.toUpperCase() ?? 'ST',
          center,
          cell.shortestSide * .17,
          const Color(0xff45372b),
        );
      }
      if (tile.rotatable) {
        _label(
          canvas,
          '↻',
          center + Offset(cell.width * .32, -cell.height * .31),
          cell.shortestSide * .23,
          const Color(0xffffd089),
        );
      }
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _RailPainter oldDelegate) =>
      oldDelegate.state != state;
}
