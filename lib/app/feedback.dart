import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/progress.dart';

enum Sfx { tap, place, invalid, win, button, complete }

/// Sound and haptics, both obeying the settings toggles. Sound failures are
/// ignored: a missing audio device must never break a puzzle.
class Feedbacker {
  Feedbacker(this.progress, {this.silent = false});
  final Progress progress;
  final bool silent;
  final Map<Sfx, AudioPlayer> _players = {};
  bool _configured = false;

  Future<void> play(Sfx sfx) async {
    if (progress.haptics) {
      switch (sfx) {
        case Sfx.button:
        case Sfx.complete:
          break;
        case Sfx.tap:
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
      if (!_configured) {
        _configured = true;
        // Never pause the player's own music for a puzzle click.
        await AudioPlayer.global.setAudioContext(
          AudioContextConfig(
            focus: AudioContextConfigFocus.mixWithOthers,
          ).build(),
        );
      }
      final player = _players[sfx] ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource('sfx/${sfx.name}.wav'));
    } on Object catch (e) {
      debugPrint('sound unavailable: $e');
    }
  }
}
