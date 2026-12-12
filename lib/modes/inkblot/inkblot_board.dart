import 'package:material_ui/material_ui.dart';

import 'inkblot_engine.dart';

class InkblotBoard extends StatefulWidget {
  const InkblotBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final InkblotEngine engine;
  final InkblotState state;
  final ValueChanged<Object> onInput;
  @override
  State<InkblotBoard> createState() => _InkblotBoardState();
}

class _InkblotBoardState extends State<InkblotBoard> {
  int _dropIndex = 0;
  @override
  Widget build(BuildContext context) {
    final selected = widget.state.remaining.isEmpty
        ? null
        : (_dropIndex < widget.state.remaining.length ? _dropIndex : 0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('DROP STRENGTH'),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: selected,
              items: [
                for (var i = 0; i < widget.state.remaining.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text('${widget.state.remaining[i]}'),
                  ),
              ],
              onChanged: widget.state.remaining.isEmpty
                  ? null
                  : (value) => setState(() => _dropIndex = value ?? 0),
            ),
          ],
        ),
        Expanded(
          child: Column(
            children: List.generate(
              widget.engine.height,
              (y) => Expanded(
                child: Row(
                  children: List.generate(widget.engine.width, (x) {
                    final cell = y * widget.engine.width + x;
                    final tile = widget.engine.grid[y][x];
                    final inked = widget.state.inked.contains(cell);
                    final outside =
                        inked && !widget.engine.silhouette.contains(cell);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Material(
                          color: tile == '#'
                              ? const Color(0xff101115)
                              : inked
                              ? (outside
                                    ? const Color(0xff8d3547)
                                    : const Color(0xff54c7c0))
                              : tile == 's'
                              ? const Color(0xff46504a)
                              : const Color(0xff24262d),
                          borderRadius: BorderRadius.circular(5),
                          child: InkWell(
                            onTap:
                                tile == '#' ||
                                    inked ||
                                    widget.state.remaining.isEmpty
                                ? null
                                : () => widget.onInput(
                                    'drop:$cell:${selected ?? 0}',
                                  ),
                            borderRadius: BorderRadius.circular(5),
                            child: Center(
                              child: Text(
                                inked
                                    ? '●'
                                    : tile == 's'
                                    ? '○'
                                    : '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        Text(
          '${widget.state.remaining.length} drops left · tap an uninked cell',
          style: const TextStyle(color: Color(0xff858790), fontSize: 12),
        ),
      ],
    );
  }
}
