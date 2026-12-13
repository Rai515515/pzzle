import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const sealColours = [
  Pz.brick,
  Pz.ochre,
  Pz.sage,
  Pz.indigo,
  Pz.plum,
  Pz.teal,
  Color(0xFF7A6A58),
];

/// A wax seal: colour plus its number, so colour is never the only cue.
void drawSeal(Canvas canvas, Offset at, double r, int colour) {
  drawInked(
    canvas,
    inkCirclePath(at, r, seed: colour, amp: r * .12),
    sealColours[colour],
    width: 2,
  );
  drawText(
    canvas,
    '${colour + 1}',
    at,
    r * 1.2,
    color: colour == 1 ? Pz.ink : Pz.paper,
  );
}

/// Rows of guesses, then the colour tray and two buttons.
class CodeLayout {
  CodeLayout(Size size, this.s) {
    final perRow = min(s.colours, 4);
    final trayRows = (s.colours / perRow).ceil();
    trayTop = size.height - trayRows * 54 - 56;
    rowH = min(46.0, (trayTop - 8) / s.rows);
    slot = min(rowH + 4, (size.width - 90) / s.length);
    left = (size.width - slot * s.length - 70) / 2;
    final keyW = min(70.0, (size.width - 12) / perRow);
    keys = [
      for (var c = 0; c < s.colours; c++)
        Rect.fromLTWH(
          (size.width - keyW * perRow) / 2 + (c % perRow) * keyW + 3,
          trayTop + (c ~/ perRow) * 54,
          keyW - 6,
          50,
        ),
    ];
    clearKey = Rect.fromLTWH(size.width / 2 - 112, size.height - 52, 108, 50);
    checkKey = Rect.fromLTWH(size.width / 2 + 4, size.height - 52, 108, 50);
  }
  final CodeState s;
  late final double trayTop;
  late final double rowH;
  late final double slot;
  late final double left;
  late final List<Rect> keys;
  late final Rect clearKey;
  late final Rect checkKey;

  Offset peg(int row, int i) =>
      Offset(left + slot * (i + .5), 6 + rowH * (row + .5));
}

class CodeBoard extends StatefulWidget {
  const CodeBoard(this.args, {super.key});
  final BoardArgs<CodeState, List<int>> args;

  @override
  State<CodeBoard> createState() => _CodeBoardState();
}

class _CodeBoardState extends State<CodeBoard> {
  List<int> _draft = [];

  void _check(List<int> code) {
    if (widget.args.play(code)) setState(() => _draft = []);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = CodeLayout(box.biggest, s);
      final draft = widget.args.highlight ?? _draft;
      return Touch(
        label: 'Guess ${s.all.length + 1} of ${s.rows}',
        onTap: (p) {
          for (var c = 0; c < s.colours; c++) {
            if (l.keys[c].contains(p) && _draft.length < s.length) {
              return setState(() => _draft = [..._draft, c]);
            }
          }
          if (l.clearKey.contains(p) && _draft.isNotEmpty) {
            setState(() => _draft = _draft.sublist(0, _draft.length - 1));
          }
          if (l.checkKey.contains(p) && draft.length == s.length) _check(draft);
        },
        painter: Draw((canvas, size) => _paint(canvas, size, l, draft)),
      );
    },
  );

  void _paint(Canvas canvas, Size size, CodeLayout l, List<int> draft) {
    final s = l.s;
    final sheet = Rect.fromLTRB(
      l.left - 10,
      0,
      l.left + l.slot * s.length + 80,
      l.trayTop - 6,
    );
    drawInked(
      canvas,
      inkRectPath(sheet, seed: 91, radius: 8),
      const Color(0xFFEFE2C2),
      width: 2.5,
    );
    final all = s.all;
    final r = min(l.slot, l.rowH) * .38;
    for (var row = 0; row < s.rows; row++) {
      final old = row < s.given.length;
      if (old)
        canvas.drawRect(
          Rect.fromLTWH(
            sheet.left + 4,
            6 + l.rowH * row,
            sheet.width - 8,
            l.rowH,
          ),
          inkFill(const Color(0x22704A24)),
        );
      for (var i = 0; i < s.length; i++) {
        final at = l.peg(row, i);
        if (row < all.length) {
          drawSeal(canvas, at, r, all[row][i]);
        } else if (row == all.length && i < draft.length) {
          drawSeal(canvas, at, r, draft[i]);
        } else {
          canvas.drawPath(
            inkCirclePath(at, r * .6, seed: row * 7 + i),
            inkStroke(row == all.length ? 2 : 1, Pz.inkSoft),
          );
        }
      }
      if (row < all.length) {
        final (exact, near) = s.score(all[row]);
        for (var k = 0; k < s.length; k++) {
          final at = Offset(
            l.left + l.slot * s.length + 14 + (k % 3) * 17,
            l.peg(row, 0).dy - (s.length > 3 ? 8 : 0) + (k ~/ 3) * 16,
          );
          if (k < exact) {
            canvas.drawCircle(at, 6, inkFill(Pz.ink));
          } else if (k < exact + near) {
            canvas.drawPath(inkCirclePath(at, 5.5, seed: k), inkStroke(2.4));
          } else {
            canvas.drawCircle(at, 1.6, inkFill(Pz.inkSoft));
          }
        }
      }
    }
    for (var c = 0; c < s.colours; c++) {
      drawInked(canvas, inkRectPath(l.keys[c], seed: c + 40), Pz.paper);
      drawSeal(canvas, l.keys[c].center, 18, c);
    }
    for (final (rect, label, on) in [
      (l.clearKey, 'Back', _draft.isNotEmpty),
      (l.checkKey, 'Check', draft.length == s.length),
    ]) {
      drawInked(
        canvas,
        inkRectPath(rect, seed: label.length),
        on ? Pz.ochre : Pz.paperDeep,
      );
      drawText(canvas, label, rect.center, 22, color: on ? Pz.ink : Pz.inkSoft);
    }
    if (widget.args.highlight != null) drawHighlight(canvas, l.checkKey);
  }
}
