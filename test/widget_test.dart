import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_android/game.dart';
import 'package:hello_android/main.dart';

void main() {
  testWidgets('sets up players and records a total', (tester) async {
    await tester.pumpWidget(const DartScoreApp());
    expect(
      tester.getCenter(find.text('Straight out')).dx,
      lessThan(tester.getCenter(find.text('Double out')).dx),
    );
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Sam');
    await tester.scrollUntilVisible(
      find.text('Start game'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<GameScreen>(find.byType(GameScreen)).game.doubleOut,
      isFalse,
    );
    expect(find.text('Alex’s turn'), findsOneWidget);
    expect(find.text('3-dart average: —'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Save turn'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(find.byType(TextField), '60');
    await tester.ensureVisible(find.text('Save turn'));
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Sam’s turn'), findsOneWidget);
    expect(find.text('3-dart average: —'), findsOneWidget);
    expect(find.text('441'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '30');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex’s turn'), findsOneWidget);
    expect(find.text('3-dart average: 60.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo last turn'));
    await tester.pumpAndSettle();
    expect(find.text('Sam’s turn'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo last turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex’s turn'), findsOneWidget);
    expect(find.text('3-dart average: —'), findsOneWidget);
  });

  testWidgets('selects a match length in setup', (tester) async {
    await tester.pumpWidget(const DartScoreApp());
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Sam');
    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('MATCH LENGTH'),
      250,
      scrollable: scrollable,
    );
    await tester.ensureVisible(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Start game'),
      250,
      scrollable: scrollable,
    );
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<GameScreen>(find.byType(GameScreen)).game.legsToWin,
      3,
    );
    expect(find.text('Remaining points · First to 3 legs'), findsOneWidget);
  });

  testWidgets('shows leg wins and plays until the match is won', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Color? legColor(int player, int leg) {
      final box = tester.widget<Container>(
        find.byKey(ValueKey('leg-$player-$leg')),
      );
      return (box.decoration! as BoxDecoration).color;
    }

    final game = DartGame(['Alex', 'Sam'], 40, doubleOut: false, legsToWin: 2);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Save turn'),
      250,
      scrollable: scrollable,
    );
    await tester.enterText(find.byType(TextField), '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex won the leg!'), findsOneWidget);
    expect(find.text('Sam’s turn'), findsOneWidget);
    expect(find.bySemanticsLabel('Alex: 1 of 2 legs won'), findsOneWidget);
    expect(legColor(0, 0), ink);
    expect(legColor(0, 1), Colors.transparent);
    expect(legColor(1, 0), Colors.transparent);
    await tester.enterText(find.byType(TextField), '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex’s turn'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex wins!'), findsOneWidget);
    expect(find.bySemanticsLabel('Alex: 2 of 2 legs won'), findsOneWidget);
    expect(legColor(0, 1), ink);
    await tester.tap(find.byTooltip('Undo last turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex’s turn'), findsOneWidget);
    expect(game.legsWon, [1, 1]);
    expect(legColor(0, 1), Colors.transparent);
    expect(legColor(1, 0), ink);
    semantics.dispose();
  });
}
