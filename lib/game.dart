class DartThrow {
  const DartThrow(this.segment, this.multiplier);

  final int segment;
  final int multiplier;

  bool get isValid =>
      multiplier >= 1 &&
      multiplier <= 3 &&
      ((segment == 0 && multiplier == 1) ||
          (segment >= 1 && segment <= 20) ||
          (segment == 25 && multiplier <= 2));
  int get score => segment * multiplier;
  bool get isDouble => multiplier == 2 && segment != 0;
}

final Set<int> _dartScores = {
  0,
  for (var segment = 1; segment <= 20; segment++)
    for (var multiplier = 1; multiplier <= 3; multiplier++) segment * multiplier,
  25,
  50,
};

bool isPossibleTotal(int total, {bool finishingDouble = false}) {
  final lastDarts = finishingDouble
      ? {for (var i = 1; i <= 20; i++) i * 2, 50}
      : _dartScores;
  for (final first in _dartScores) {
    for (final second in _dartScores) {
      if (lastDarts.contains(total - first - second)) return true;
    }
  }
  return false;
}

class TurnResult {
  const TurnResult(this.player, this.previousScore, this.scored, this.bust, this.legWon);
  final String player;
  final int previousScore;
  final int scored;
  final bool bust;
  final bool legWon;
}

class _Snapshot {
  const _Snapshot(this.scores, this.dartsThrown, this.pointsScored, this.legsWon,
      this.currentIndex, this.legStarterIndex, this.winner);
  final List<int> scores;
  final List<int> dartsThrown;
  final List<int> pointsScored;
  final List<int> legsWon;
  final int currentIndex;
  final int legStarterIndex;
  final String? winner;
}

class DartGame {
  DartGame(List<String> names, this.startingScore, {required this.doubleOut, this.legsToWin = 1})
    : players = List.unmodifiable(names),
      scores = List.filled(names.length, startingScore),
      _dartsThrown = List.filled(names.length, 0),
      _pointsScored = List.filled(names.length, 0),
      legsWon = List.filled(names.length, 0) {
    if (names.isEmpty || startingScore <= 1 || legsToWin < 1) {
      throw ArgumentError('A game needs players, a valid starting score and at least one leg to win.');
    }
  }

  final List<String> players;
  final List<int> scores;
  final List<int> _dartsThrown;
  final List<int> _pointsScored;
  final List<int> legsWon;
  final int startingScore;
  final bool doubleOut;
  final int legsToWin;
  final List<_Snapshot> _history = [];
  int currentIndex = 0;
  int _legStarterIndex = 0;
  String? winner;

  String get currentPlayer => players[currentIndex];
  int get currentScore => scores[currentIndex];
  bool get canUndo => _history.isNotEmpty;

  double? averageFor(int playerIndex) {
    final darts = _dartsThrown[playerIndex];
    if (darts == 0) return null;
    return _pointsScored[playerIndex] * 3 / darts;
  }

  TurnResult playTotal(int total, {bool finishedOnDouble = false}) {
    _ensurePlaying();
    if (total < 0 || total > 180 || !isPossibleTotal(total)) {
      throw const FormatException('Enter a possible total from 0 to 180.');
    }
    if (doubleOut && total == currentScore && finishedOnDouble &&
        !isPossibleTotal(total, finishingDouble: true)) {
      throw const FormatException('That total cannot finish on a double.');
    }
    final remaining = currentScore - total;
    final bust = remaining < 0 ||
        (doubleOut && (remaining == 1 || (remaining == 0 && !finishedOnDouble)));
    return _record(total, bust, 3);
  }

  TurnResult playDarts(List<DartThrow> darts) {
    _ensurePlaying();
    if (darts.isEmpty || darts.length > 3 || darts.any((dart) => !dart.isValid)) {
      throw const FormatException('Enter valid segments: 1–20, single or double 25, or single 0 for a miss.');
    }
    var remaining = currentScore;
    var total = 0;
    var ended = false;
    var bust = false;
    for (var i = 0; i < darts.length; i++) {
      final dart = darts[i];
      total += dart.score;
      remaining -= dart.score;
      bust = remaining < 0 ||
          (doubleOut && (remaining == 1 || (remaining == 0 && !dart.isDouble)));
      ended = bust || remaining == 0;
      if (ended && i != darts.length - 1) {
        throw const FormatException('Remove darts entered after the turn ended.');
      }
    }
    if (!ended && darts.length != 3) {
      throw const FormatException('Enter all three darts unless the turn ends early.');
    }
    return _record(total, bust, darts.length);
  }

  void _ensurePlaying() {
    if (winner != null) throw const FormatException('The game has already ended.');
  }

  TurnResult _record(int total, bool bust, int dartsThrown) {
    final player = currentPlayer;
    final previous = currentScore;
    _history.add(_Snapshot(
      List.of(scores), List.of(_dartsThrown), List.of(_pointsScored),
      List.of(legsWon), currentIndex, _legStarterIndex, winner,
    ));
    _dartsThrown[currentIndex] += dartsThrown;
    if (!bust) {
      scores[currentIndex] -= total;
      _pointsScored[currentIndex] += total;
    }
    final legWon = !bust && scores[currentIndex] == 0;
    if (legWon) {
      legsWon[currentIndex]++;
      if (legsWon[currentIndex] == legsToWin) {
        winner = player;
      } else {
        scores.fillRange(0, scores.length, startingScore);
        _legStarterIndex = (_legStarterIndex + 1) % players.length;
        currentIndex = _legStarterIndex;
      }
    } else {
      currentIndex = (currentIndex + 1) % players.length;
    }
    return TurnResult(player, previous, bust ? 0 : total, bust, legWon);
  }

  void undo() {
    if (_history.isEmpty) return;
    final snapshot = _history.removeLast();
    scores.setAll(0, snapshot.scores);
    _dartsThrown.setAll(0, snapshot.dartsThrown);
    _pointsScored.setAll(0, snapshot.pointsScored);
    legsWon.setAll(0, snapshot.legsWon);
    currentIndex = snapshot.currentIndex;
    _legStarterIndex = snapshot.legStarterIndex;
    winner = snapshot.winner;
  }
}
