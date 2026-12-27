import 'package:flutter_test/flutter_test.dart';
import 'package:hello_android/game.dart';

void main() {
  test('validates totals, turns, busts and undo', () {
    final game = DartGame(['Alex', 'Sam'], 301, doubleOut: true);
    expect(() => game.playTotal(179), throwsFormatException);
    game.playTotal(180);
    expect(game.currentPlayer, 'Sam');
    game.playTotal(0);
    expect(game.currentScore, 121);
    expect(game.playTotal(180).bust, isTrue);
    expect(game.scores.first, 121);
    game.undo();
    expect(game.currentPlayer, 'Alex');
    expect(game.currentScore, 121);
  });

  test('double out requires a double and restores busts', () {
    final game = DartGame(['Alex'], 40, doubleOut: true);
    expect(game.playDarts([const DartThrow(20, 2)]).bust, isFalse);
    expect(game.winner, 'Alex');
    game.undo();
    expect(game.winner, isNull);
    expect(
      game.playDarts([const DartThrow(20, 1), const DartThrow(20, 1)]).bust,
      isTrue,
    );
    expect(game.currentScore, 40);
    expect(game.playTotal(39).bust, isTrue);
    expect(game.playTotal(40, finishedOnDouble: true).bust, isFalse);
  });

  test('validates darts and incomplete or post-finish visits', () {
    final game = DartGame(['Alex'], 50, doubleOut: false);
    expect(
      () => game.playDarts([const DartThrow(25, 3)]),
      throwsFormatException,
    );
    expect(
      () => game.playDarts([const DartThrow(20, 1)]),
      throwsFormatException,
    );
    expect(
      () => game.playDarts([const DartThrow(25, 2), const DartThrow(0, 1)]),
      throwsFormatException,
    );
    game.playDarts([const DartThrow(25, 2)]);
    expect(game.winner, 'Alex');
  });

  test('checks whether a total can actually finish on a double', () {
    final game = DartGame(['Alex'], 159, doubleOut: true);
    expect(isPossibleTotal(159), isTrue);
    expect(isPossibleTotal(159, finishingDouble: true), isFalse);
    expect(
      () => game.playTotal(159, finishedOnDouble: true),
      throwsFormatException,
    );
    expect(game.playTotal(159).bust, isTrue);
  });

  test('tracks each player average and restores it on undo', () {
    final game = DartGame(['Alex', 'Sam'], 301, doubleOut: true);
    expect(game.averageFor(0), isNull);
    game.playTotal(180);
    game.playTotal(60);
    expect(game.averageFor(0), 180);
    expect(game.averageFor(1), 60);
    game.playDarts([const DartThrow(20, 3), const DartThrow(20, 3)]);
    expect(game.averageFor(0), 108);
    game.undo();
    expect(game.averageFor(0), 180);
    game.undo();
    expect(game.averageFor(1), isNull);
  });

  test('counts early busts and checkouts for averages', () {
    final game = DartGame(['Alex'], 40, doubleOut: true);
    game.playDarts([const DartThrow(20, 3)]);
    expect(game.averageFor(0), 0);
    game.playDarts([const DartThrow(20, 2)]);
    expect(game.averageFor(0), 60);
    game.undo();
    game.playTotal(40, finishedOnDouble: true);
    expect(game.averageFor(0), 30);
    game.undo();
    game.playTotal(60);
    expect(game.averageFor(0), 0);
  });

  test('rotates leg starters, preserves match averages and undoes leg wins', () {
    final game = DartGame(['Alex', 'Sam', 'Pat'], 40, doubleOut: false, legsToWin: 2);
    game.playTotal(20);
    game.playTotal(10);
    game.playTotal(0);
    expect(game.playTotal(20).legWon, isTrue);
    expect(game.legsWon, [1, 0, 0]);
    expect(game.scores, [40, 40, 40]);
    expect(game.currentPlayer, 'Sam');
    expect(game.averageFor(0), 20);
    game.undo();
    expect(game.scores, [20, 30, 40]);
    expect(game.legsWon, [0, 0, 0]);
    expect(game.currentPlayer, 'Alex');
    expect(game.averageFor(0), 20);
    game.playTotal(20);
    game.playTotal(40);
    expect(game.currentPlayer, 'Pat');
    game.playTotal(40);
    expect(game.currentPlayer, 'Alex');
    game.playTotal(40);
    expect(game.winner, 'Alex');
    expect(game.legsWon, [2, 1, 1]);
    expect(game.averageFor(0), closeTo(80 / 3, 0.001));
    expect(() => game.playTotal(0), throwsFormatException);
    game.undo();
    expect(game.winner, isNull);
    expect(game.legsWon, [1, 1, 1]);
    expect(game.currentPlayer, 'Alex');
    expect(game.scores, [40, 40, 40]);
    expect(game.averageFor(0), 20);
  });
}
