import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/progress.dart';

enum Sfx { tap, place, invalid, win }

/// Sound and haptics, both obeying the settings toggles. Sound failures are
/// ignored: a missing audio device must never break a puzzle.
class Feedbacker {
  Feedbacker(this.progress, {this.silent = false});
  final Progress progress;
  final bool silent;
  final Map<Sfx, AudioPlayer> _players = {};

  Future<void> play(Sfx sfx) async {
    if (progress.haptics) {
      switch (sfx) {
        case Sfx.tap:
          break;
        case Sfx.place:
          HapticFeedback.selectionClick();
        case Sfx.invalid:
          HapticFeedback.mediumImpact();
        case Sfx.win:
          HapticFeedback.heavyImpact();
      }
    }
    if (!progress.sound || silent) return;
    try {
      final player = _players[sfx] ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource('sfx/${sfx.name}.wav'));
    } on Object catch (e) {
      debugPrint('sound unavailable: $e');
    }
  }
}
