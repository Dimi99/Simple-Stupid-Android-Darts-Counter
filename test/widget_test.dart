import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_android/game.dart';
import 'package:hello_android/main.dart';

Future<void> enterTotal(WidgetTester tester, String score) async {
  for (final digit in score.split('')) {
    await tester.tap(find.byKey(ValueKey('keypad-$digit')));
    await tester.pump();
  }
}

void main() {
  testWidgets('follows system appearance on setup and during a game', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(const DartScoreApp());
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Sam');
    expect(
      Theme.of(tester.element(find.text('GAME MODE'))).brightness,
      Brightness.light,
    );
    expect(tester.widget<Text>(find.text('GAME MODE')).style!.color, green);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    final darkTheme = Theme.of(tester.element(find.text('GAME MODE')));
    expect(darkTheme.brightness, Brightness.dark);
    expect(darkTheme.scaffoldBackgroundColor.computeLuminance(), lessThan(0.1));
    expect(
      darkTheme.inputDecorationTheme.fillColor!.computeLuminance(),
      lessThan(0.1),
    );
    expect(
      tester
          .widget<Text>(find.text('GAME MODE'))
          .style!
          .color!
          .computeLuminance(),
      greaterThan(0.4),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
      'Alex',
    );

    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Start game'),
      300,
      scrollable: scrollable,
    );
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Alex’s turn'))).brightness,
      Brightness.dark,
    );
    expect(
      tester
          .widget<Text>(find.text('0 – 180'))
          .style!
          .color!
          .computeLuminance(),
      greaterThan(0.4),
    );
    final leg = tester.widget<Container>(find.byKey(const ValueKey('leg-0-0')));
    final border = (leg.decoration! as BoxDecoration).border! as Border;
    expect(border.top.color.computeLuminance(), greaterThan(0.4));
    await enterTotal(tester, '60');

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Alex’s turn'))).brightness,
      Brightness.light,
    );
    expect(find.text('60'), findsOneWidget);
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Sam’s turn'), findsOneWidget);
  });

  testWidgets('sets up players and records a total', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const DartScoreApp());
    expect(find.text('Shuffle player order'), findsNothing);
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
    await enterTotal(tester, '60');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Sam’s turn'), findsOneWidget);
    expect(find.text('3-dart average: —'), findsOneWidget);
    expect(find.text('441'), findsOneWidget);
    await enterTotal(tester, '30');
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
    expect(find.text('SCOREBOARD'), findsNothing);
    expect(find.text('Remaining points · First to 3 legs'), findsNothing);
  });

  testWidgets('shows leg wins and plays until the match is won', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    Color? legColor(int player, int leg) {
      final box = tester.widget<Container>(
        find.byKey(ValueKey('leg-$player-$leg')),
      );
      return (box.decoration! as BoxDecoration).color;
    }

    final game = DartGame(['Alex', 'Sam'], 40, doubleOut: false, legsToWin: 2);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await enterTotal(tester, '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex won the leg!'), findsOneWidget);
    expect(find.text('Sam’s turn'), findsOneWidget);
    expect(find.bySemanticsLabel('Alex: 1 of 2 legs won'), findsOneWidget);
    expect(legColor(0, 0), ink);
    expect(legColor(0, 1), Colors.transparent);
    expect(legColor(1, 0), Colors.transparent);
    await enterTotal(tester, '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex’s turn'), findsOneWidget);
    await enterTotal(tester, '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Alex won the game'), findsOneWidget);
    expect(find.text('3-dart average: 40.00'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    expect(game.legsWon, [2, 1]);
    semantics.dispose();
  });

  testWidgets('winner continues to setup without returning to the finished game', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const DartScoreApp());
    await tester.tap(find.text('301'));
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Sam');
    await tester.scrollUntilVisible(
      find.text('Start game'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    for (final score in ['0', '180', '0', '121']) {
      await enterTotal(tester, score);
      await tester.tap(find.text('Save turn'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Sam won the game'), findsOneWidget);
    expect(find.text('3-dart average: 150.50'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(SetupScreen), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);
    expect(find.byType(WinnerScreen), findsNothing);
  });

  testWidgets('winner average includes an early dart-by-dart checkout', (
    tester,
  ) async {
    final game = DartGame(['Alex', 'Sam'], 40, doubleOut: true);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await enterTotal(tester, '0');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to dart by dart'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '20');
    await tester.tap(find.text('Single').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Double').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save turn'));
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Sam won the game'), findsOneWidget);
    expect(find.text('3-dart average: 120.00'), findsOneWidget);
  });

  testWidgets('keypad edits scores and reports invalid totals', (tester) async {
    final game = DartGame(['Alex'], 301, doubleOut: false);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(find.text('Enter a three-dart total.'), findsOneWidget);
    await enterTotal(tester, '1790');
    expect(find.text('179'), findsOneWidget);
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(find.text('Enter a possible total from 0 to 180.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keypad-backspace')));
    await tester.pump();
    expect(find.text('17'), findsOneWidget);
    await enterTotal(tester, '0');
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(game.currentScore, 131);
    expect(find.text('0 – 180'), findsOneWidget);
    await enterTotal(tester, '1');
    expect(find.text('Three-dart total'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('keypad-backspace')));
    await tester.pump();
    expect(find.text('Three-dart total'), findsOneWidget);
    expect(find.text('0 – 180'), findsOneWidget);
  });

  testWidgets('adds subtotals, edits them and validates the resulting score', (
    tester,
  ) async {
    final game = DartGame(['Alex', 'Sam'], 301, doubleOut: false);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await tester.pump();
    expect(find.text('Enter a number before adding.'), findsOneWidget);
    await enterTotal(tester, '18');
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await tester.pump();
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(find.text('Enter a number after +.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await tester.pump();
    expect(find.text('Enter a number before adding.'), findsOneWidget);
    await enterTotal(tester, '30');
    expect(find.text('18 + 30'), findsOneWidget);
    expect(find.text('Three-dart total'), findsNothing);
    expect(find.text('0 – 180'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('keypad-backspace')));
    await tester.pump();
    expect(find.text('18 + 3'), findsOneWidget);
    await enterTotal(tester, '0');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(game.scores, [253, 301]);
    expect(find.text('0 – 180'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo last turn'));
    await tester.pumpAndSettle();
    expect(game.scores, [301, 301]);
    await enterTotal(tester, '100');
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await enterTotal(tester, '80');
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await enterTotal(tester, '1');
    expect(find.text('100 + 80 + 1'), findsOneWidget);
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(find.text('Enter a possible total from 0 to 180.'), findsOneWidget);
    expect(game.currentScore, 301);
    await tester.tap(find.byKey(const ValueKey('keypad-backspace')));
    await tester.tap(find.byKey(const ValueKey('keypad-backspace')));
    await tester.pump();
    expect(find.text('100 + 80'), findsOneWidget);
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(game.scores.first, 121);
    await enterTotal(tester, '100');
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await enterTotal(tester, '79');
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(find.text('Enter a possible total from 0 to 180.'), findsOneWidget);
    await tester.tap(find.text('Switch to dart by dart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to total score'));
    await tester.pumpAndSettle();
    expect(find.text('0 – 180'), findsOneWidget);
    await enterTotal(tester, '0');
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await enterTotal(tester, '0');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(game.currentPlayer, 'Alex');
  });

  testWidgets('added total uses double-out checkout confirmation', (
    tester,
  ) async {
    final game = DartGame(['Alex'], 40, doubleOut: true);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await enterTotal(tester, '10');
    await tester.tap(find.byKey(const ValueKey('keypad-plus')));
    await enterTotal(tester, '30');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Finished on a double?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('10 + 30'), findsOneWidget);
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, double'));
    await tester.pumpAndSettle();
    expect(game.winner, 'Alex');
  });

  testWidgets('keypad checkout confirmation and switching entry modes', (
    tester,
  ) async {
    final game = DartGame(['Alex'], 40, doubleOut: true);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await enterTotal(tester, '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('40'), findsWidgets);
    expect(game.currentScore, 40);
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No, bust'));
    await tester.pumpAndSettle();
    expect(game.currentScore, 40);
    expect(find.text('0 – 180'), findsOneWidget);
    expect(find.text('Switch to total score'), findsNothing);
    await tester.tap(find.text('Switch to dart by dart'));
    await tester.pumpAndSettle();
    expect(find.text('Switch to dart by dart'), findsNothing);
    expect(find.text('Switch to total score'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Switch to total score')).dy,
      lessThan(tester.getTopLeft(find.byType(TextField).first).dy),
    );
    final scrollable = find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Save turn'),
      250,
      scrollable: scrollable,
    );
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.byKey(const ValueKey('keypad-1')), findsNothing);
    await tester.tap(find.text('Switch to total score'));
    await tester.pumpAndSettle();
    expect(find.text('Switch to dart by dart'), findsOneWidget);
    await enterTotal(tester, '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, double'));
    await tester.pumpAndSettle();
    expect(game.winner, 'Alex');
    expect(find.byKey(const ValueKey('keypad-1')), findsNothing);
  });

  testWidgets('keypad stays visible when scrolling a long scoreboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final game = DartGame(
      ['Alex', 'Sam', 'Pat', 'Jo', 'Kim', 'Lee'],
      301,
      doubleOut: false,
    );
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    final key = find.byKey(const ValueKey('keypad-1'));
    final initialPosition = tester.getCenter(key);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.getCenter(key), initialPosition);
    await enterTotal(tester, '100');
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(game.scores.first, 201);
    expect(game.currentPlayer, 'Sam');
  });

  testWidgets('player leg indicators remain visible and do not stretch', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final game = DartGame(
      ['Alex', 'Sam', 'Pat', 'Jo', 'Kim'],
      40,
      doubleOut: false,
      legsToWin: 2,
    );
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    final viewport = find.byType(Viewport).first;

    void expectLegVisible() {
      for (final player in [0, 1]) {
        final rect = tester.getRect(find.byKey(ValueKey('leg-$player-0')));
        final bounds = tester.getRect(viewport);
        expect(rect.size, const Size(10, 10));
        expect(rect.top, greaterThanOrEqualTo(bounds.top));
        expect(rect.bottom, lessThanOrEqualTo(bounds.bottom));
        final card = tester.getRect(
          find.byKey(ValueKey('player-card-$player')),
        );
        expect(card.top, greaterThanOrEqualTo(bounds.top));
        expect(card.bottom - 8, lessThanOrEqualTo(bounds.bottom));
        expect(card.height - 8, greaterThanOrEqualTo(64));
      }
    }

    expectLegVisible();
    expect(tester.widget<Text>(find.text('40').first).style!.fontSize, 28);
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Alex’s turn')),
    );
    await gesture.moveBy(const Offset(0, 100));
    await tester.pump();
    expectLegVisible();
    await gesture.up();
    await tester.pumpAndSettle();
    await enterTotal(tester, '40');
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expectLegVisible();
    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    final fifthCard = find.byKey(const ValueKey('player-card-4'));
    await tester.scrollUntilVisible(fifthCard, 100, scrollable: scrollable);
    await tester.ensureVisible(fifthCard);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(fifthCard).bottom - 8,
      lessThanOrEqualTo(tester.getRect(viewport).bottom),
    );
    expect(
      find.byKey(const ValueKey('keypad-1')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('score display stays on one line on narrow screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final game = DartGame(['Alex'], 301, doubleOut: false);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: GameScreen(game: game),
        ),
      ),
    );
    final label = find.text('Three-dart total');
    final value = find.text('0 – 180');
    expect(tester.widget<Text>(label).maxLines, 1);
    expect(tester.widget<Text>(value).maxLines, 1);
    expect(
      tester.getRect(label).center.dy,
      closeTo(tester.getRect(value).center.dy, 1),
    );
    expect(tester.getRect(label).right, lessThan(tester.getRect(value).left));
    await enterTotal(tester, '180');
    expect(label, findsNothing);
    expect(value, findsNothing);
    expect(tester.widget<Text>(find.text('180')).maxLines, 1);
    await tester.tap(find.text('Save turn'));
    await tester.pump();
    expect(game.currentScore, 121);
  });

  testWidgets('dart-by-dart entry still saves a turn', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final game = DartGame(['Alex'], 301, doubleOut: false);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await tester.tap(find.text('Switch to dart by dart'));
    await tester.pumpAndSettle();
    final scrollable = find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Save turn'),
      250,
      scrollable: scrollable,
    );
    for (var i = 0; i < 3; i++) {
      await tester.enterText(find.byType(TextField).at(i), '20');
    }
    await tester.ensureVisible(find.text('Save turn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(game.currentScore, 241);
  });

  testWidgets('individual entry remains usable with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final game = DartGame(['Alex'], 301, doubleOut: false);
    await tester.pumpWidget(MaterialApp(home: GameScreen(game: game)));
    await tester.tap(find.text('Switch to dart by dart'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('Switch to total score')).dy,
      lessThan(tester.getTopLeft(find.byType(TextField).first).dy),
    );
    await tester.ensureVisible(find.text('Save turn'));
    await tester.pumpAndSettle();
    expect(find.text('Save turn').hitTestable(), findsOneWidget);
    expect(find.text('Switch to total score').hitTestable(), findsOneWidget);
  });
}
