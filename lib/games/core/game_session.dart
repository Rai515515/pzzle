import 'campaign_level.dart';
import 'game_module.dart';

class GameSession<S> {
  factory GameSession({
    required GameModule<S> module,
    required CampaignLevel level,
  }) {
    final initial = module.initial(level);
    return GameSession._(module, level, initial);
  }

  GameSession._(this.module, this.level, this._initial) : state = _initial;

  final GameModule<S> module;
  final CampaignLevel level;
  final S _initial;
  final List<S> _history = [];
  S state;

  int get actionCount => module.actionCount(state);
  bool get canUndo => _history.isNotEmpty;
  bool get isTerminal => module.isWon(state) || module.isLost(state);
  int get confirmedTutorialBeat => module.tutorial.confirmedBeat(state);
  bool verifyLevel() =>
      module.verifier.validate(level) && module.verifier.verifyWitness(level);

  bool apply(Object input) {
    if (isTerminal) return false;
    final next = module.applyInput(state, input);
    if (next == null) return false;
    _history.add(state);
    state = next;
    return true;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    state = _history.removeLast();
    return true;
  }

  void reset() {
    _history.clear();
    state = _initial;
  }
}
