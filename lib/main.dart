import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'game.dart';

void main() => runApp(const DartScoreApp());

const ink = Color(0xff172d2a);
const green = Color(0xff206b56);
const cream = Color(0xfff5f4ed);
const orange = Color(0xffdd8455);

Color _foreground(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xffe1eee7) : ink;
Color _muted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xffb3c8bd) : const Color(0xff6a7972);
Color _accent(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xff9ad5b9) : green;
Color _card(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xff243730) : Colors.white;
Color _onAccent(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xff103b2d) : Colors.white;

class DartScoreApp extends StatelessWidget {
  const DartScoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dart Score Counter',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: const SetupScreen(),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? const Color(0xff101c1a) : cream;
    final foreground = isDark ? const Color(0xffe1eee7) : ink;
    final scheme = ColorScheme.fromSeed(
      seedColor: green,
      brightness: brightness,
      surface: background,
      primary: isDark ? const Color(0xff9ad5b9) : green,
      onPrimary: isDark ? const Color(0xff103b2d) : Colors.white,
    );
    return ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: background,
        appBarTheme: AppBarTheme(
          backgroundColor: background,
          foregroundColor: foreground,
        ),
        textTheme: ThemeData(brightness: brightness).textTheme.apply(
          bodyColor: foreground,
          displayColor: foreground,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDark ? const Color(0xff243730) : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final players = <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
  ];
  int startingScore = 501;
  int legsToWin = 1;
  bool doubleOut = false;
  String? error;

  @override
  void dispose() {
    for (final player in players) {
      player.dispose();
    }
    super.dispose();
  }

  void startGame() {
    final names = players.map((player) => player.text.trim()).toList();
    if (names.any((name) => name.isEmpty)) {
      setState(() => error = 'Give every player a name before starting.');
      return;
    }
    if (names.map((name) => name.toLowerCase()).toSet().length != names.length) {
      setState(() => error = 'Please use a different name for each player.');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          game: DartGame(names, startingScore, doubleOut: doubleOut, legsToWin: legsToWin),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
              children: [
                const _Brand(),
                const SizedBox(height: 28),
                const _SectionTitle('GAME MODE', 'Choose your starting score'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final score in [301, 501, 701])
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: score == 701 ? 0 : 8),
                          child: _ChoiceTile(
                            label: '$score',
                            selected: startingScore == score,
                            onTap: () => setState(() => startingScore = score),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const _SectionTitle('CHECKOUT', 'How to finish'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _ChoiceTile(label: 'Straight out', selected: !doubleOut, onTap: () => setState(() => doubleOut = false))),
                    const SizedBox(width: 8),
                    Expanded(child: _ChoiceTile(label: 'Double out', selected: doubleOut, onTap: () => setState(() => doubleOut = true))),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(child: _SectionTitle('PLAYERS', 'Enter names in playing order')),
                    TextButton.icon(
                      onPressed: () => setState(() => players.add(TextEditingController())),
                      icon: const Icon(Icons.add, size: 19),
                      label: const Text('Add player'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < players.length; i++)
                  Padding(
                    key: ObjectKey(players[i]),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(width: 28, child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.bold, color: _accent(context)))),
                        Expanded(
                          child: TextField(
                            controller: players[i],
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(hintText: 'Player ${i + 1}', contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
                            onChanged: (_) { if (error != null) setState(() => error = null); },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Move player up',
                          onPressed: i == 0 ? null : () => setState(() { final player = players.removeAt(i); players.insert(i - 1, player); }),
                          icon: const Icon(Icons.arrow_upward, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Remove player',
                          onPressed: players.length == 1 ? null : () => setState(() { final removed = players.removeAt(i); removed.dispose(); }),
                          icon: const Icon(Icons.close, size: 20),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const _SectionTitle('MATCH LENGTH', 'First player to win this many legs'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var legs = 1; legs <= 5; legs++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: legs == 5 ? 0 : 8),
                          child: _ChoiceTile(
                            label: '$legs',
                            selected: legsToWin == legs,
                            onTap: () => setState(() => legsToWin = legs),
                          ),
                        ),
                      ),
                  ],
                ),
                if (error != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                const SizedBox(height: 12),
                FilledButton.icon(onPressed: startGame, icon: const Icon(Icons.sports_score), label: const Text('Start game')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.game});
  final DartGame game;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String total = '';
  final darts = List.generate(3, (_) => TextEditingController());
  final multipliers = [1, 1, 1];
  bool individual = false;
  String? error;
  String? notice;

  @override
  void dispose() {
    for (final dart in darts) {
      dart.dispose();
    }
    super.dispose();
  }

  void clearEntry() {
    total = '';
    for (final dart in darts) {
      dart.clear();
    }
    multipliers.setAll(0, [1, 1, 1]);
    error = null;
  }

  void enterDigit(String digit) {
    if (total.split('+').last.length >= 3) return;
    setState(() {
      total += digit;
      error = null;
    });
  }

  void enterPlus() {
    if (total.isEmpty || total.endsWith('+')) {
      setState(() => error = 'Enter a number before adding.');
      return;
    }
    setState(() {
      total += '+';
      error = null;
    });
  }

  void eraseDigit() {
    if (total.isEmpty) return;
    setState(() {
      total = total.substring(0, total.length - 1);
      error = null;
    });
  }

  void selectEntryMode(bool useIndividual) {
    FocusScope.of(context).unfocus();
    setState(() {
      individual = useIndividual;
      clearEntry();
    });
  }

  Future<void> submit() async {
    try {
      TurnResult result;
      if (individual) {
        final throws = <DartThrow>[];
        var sawBlank = false;
        for (var i = 0; i < 3; i++) {
          final value = darts[i].text.trim();
          if (value.isEmpty) {
            sawBlank = true;
          } else {
            if (sawBlank) throw const FormatException('Enter darts in order without gaps.');
            final number = int.tryParse(value);
            if (number == null) throw const FormatException('Enter a valid dart segment.');
            throws.add(DartThrow(number, multipliers[i]));
          }
        }
        result = widget.game.playDarts(throws);
      } else {
        if (total.isEmpty || total.endsWith('+')) {
          throw FormatException(total.endsWith('+') ? 'Enter a number after +.' : 'Enter a three-dart total.');
        }
        final score = total.split('+').map(int.parse).reduce((a, b) => a + b);
        var finishedOnDouble = false;
        if (widget.game.doubleOut && score == widget.game.currentScore && isPossibleTotal(score)) {
          final answer = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Finished on a double?'),
              content: const Text('Was the final dart a double, including double bull? Select No to record a bust.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No, bust')),
                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes, double')),
              ],
            ),
          );
          if (answer == null || !mounted) return;
          finishedOnDouble = answer;
        }
        result = widget.game.playTotal(score, finishedOnDouble: finishedOnDouble);
      }
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      setState(() {
        clearEntry();
        notice = result.bust
            ? '${result.player} busted — score stays at ${result.previousScore}.'
            : result.legWon
                ? '${result.player} won the leg!'
                : '${result.player} scored ${result.scored}.';
      });
      final winner = widget.game.winner;
      if (winner != null) {
        final average = widget.game.averageFor(widget.game.currentIndex)!;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => WinnerScreen(
              player: winner,
              average: average,
            ),
          ),
        );
      }
    } on FormatException catch (exception) {
      setState(() => error = exception.message);
    }
  }

  Future<void> leaveGame() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this game?'),
        content: const Text('The current game will be lost.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep playing')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave game')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final foreground = _foreground(context);
    final accent = _accent(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) { if (!didPop) leaveGame(); },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(onPressed: leaveGame, icon: const Icon(Icons.arrow_back), tooltip: 'Leave game'),
          title: Text('${game.startingScore}  /  ${game.doubleOut ? 'DOUBLE OUT' : 'STRAIGHT OUT'}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1)),
          actions: [
            IconButton(
              tooltip: 'Undo last turn',
              onPressed: game.canUndo ? () => setState(() { game.undo(); clearEntry(); notice = 'Last turn undone.'; }) : null,
              icon: const Icon(Icons.undo),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    Expanded(child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                      child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 6, 22, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    decoration: BoxDecoration(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff23443a) : ink, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.winner == null ? '${game.currentPlayer}’s turn' : '${game.winner} wins!', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          '3-dart average: ${game.averageFor(game.currentIndex)?.toStringAsFixed(2) ?? '—'}',
                          style: const TextStyle(color: Color(0xffb5c9c1)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (notice != null) Padding(padding: const EdgeInsets.only(bottom: 2), child: Text(notice!, style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600))),
                  for (var i = 0; i < game.players.length; i++)
                    Container(
                      key: ValueKey('player-card-$i'),
                      margin: const EdgeInsets.only(bottom: 8),
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: _card(context), borderRadius: BorderRadius.circular(14), border: Border.all(color: game.winner == null && i == game.currentIndex ? accent : Colors.transparent, width: 1.5)),
                      child: Row(
                        children: [
                          CircleAvatar(radius: 16, backgroundColor: game.winner == null && i == game.currentIndex ? accent : Theme.of(context).brightness == Brightness.dark ? const Color(0xff3d554b) : const Color(0xffe6ede8), child: Text('${i + 1}', style: TextStyle(color: game.winner == null && i == game.currentIndex ? _onAccent(context) : accent, fontSize: 13, fontWeight: FontWeight.bold))),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(game.players[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 5),
                                Semantics(
                                  container: true,
                                  label: '${game.players[i]}: ${game.legsWon[i]} of ${game.legsToWin} legs won',
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (var leg = 0; leg < game.legsToWin; leg++)
                                        Padding(
                                          padding: const EdgeInsets.only(right: 4),
                                          child: Container(
                                            key: ValueKey('leg-$i-$leg'),
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: leg < game.legsWon[i] ? foreground : Colors.transparent,
                                              border: Border.all(color: foreground),
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text('${game.scores[i]}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                ],
                      ))),
                      if (game.winner == null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 4, 22, 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => selectEntryMode(!individual),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  icon: const Icon(Icons.swap_horiz, size: 18),
                                  label: Text(individual ? 'Switch to total score' : 'Switch to dart by dart'),
                                ),
                              ),
                              if (individual)
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: constraints.maxHeight * .55),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const _SectionTitle('ENTER SCORE', 'Record this turn'),
                                        const SizedBox(height: 14),
                                        const Text('Enter segment numbers 1–20, 25 for bull, or 0 for a miss.', style: TextStyle(fontSize: 13)),
                                        const SizedBox(height: 10),
                                        for (var i = 0; i < 3; i++)
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 8),
                                            child: Row(children: [
                                              SizedBox(width: 56, child: Text('Dart ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700))),
                                              Expanded(
                                                child: TextField(
                                                  controller: darts[i],
                                                  keyboardType: TextInputType.number,
                                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                                                  decoration: const InputDecoration(hintText: 'Segment', contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              DropdownButton<int>(
                                                value: multipliers[i],
                                                items: const [
                                                  DropdownMenuItem(value: 1, child: Text('Single')),
                                                  DropdownMenuItem(value: 2, child: Text('Double')),
                                                  DropdownMenuItem(value: 3, child: Text('Triple')),
                                                ],
                                                onChanged: (value) => setState(() => multipliers[i] = value!),
                                              ),
                                            ]),
                                          ),
                                        const Text('Leave later darts blank only after a finish or bust.', style: TextStyle(fontSize: 12)),
                                        if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                                        const SizedBox(height: 16),
                                        SizedBox(width: double.infinity, child: FilledButton(onPressed: submit, child: const Text('Save turn'))),
                                      ],
                                    ),
                                  ),
                                ),
                              if (!individual) ...[
                                const SizedBox(height: 8),
                                Row(children: [
                                  Expanded(
                                    child: Semantics(
                                      liveRegion: true,
                                      label: 'Three-dart total: ${total.isEmpty ? 'empty' : total}',
                                      excludeSemantics: true,
                                      child: Container(
                                        height: 56,
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        decoration: BoxDecoration(
                                          color: _card(context),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Row(
                                          children: total.isNotEmpty ? [
                                            Expanded(
                                              child: SingleChildScrollView(
                                                scrollDirection: Axis.horizontal,
                                                reverse: true,
                                                child: Text(
                                                  total.replaceAll('+', ' + '),
                                                  maxLines: 1,
                                                  style: TextStyle(fontSize: 18, color: foreground),
                                                ),
                                              ),
                                            ),
                                          ] : [
                                            Expanded(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.centerLeft,
                                                child: Text('Three-dart total', maxLines: 1, style: TextStyle(fontSize: 14, color: _muted(context))),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.centerRight,
                                                child: Text('0 – 180', maxLines: 1, style: TextStyle(fontSize: 18, color: _muted(context))),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(onPressed: submit, child: const Text('Save turn')),
                                ]),
                                if (error != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Semantics(liveRegion: true, child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                                  ),
                                const SizedBox(height: 6),
                                for (final row in [
                                  ['1', '2', '3'],
                                  ['4', '5', '6'],
                                  ['7', '8', '9'],
                                  ['plus', '0', 'backspace'],
                                ])
                                  SizedBox(
                                    height: (constraints.maxHeight * .08).clamp(44.0, 56.0),
                                    child: Row(children: [
                                      for (final key in row)
                                        Expanded(
                                          child: TextButton(
                                                  key: ValueKey('keypad-$key'),
                                                  onPressed: key == 'backspace' ? eraseDigit : key == 'plus' ? enterPlus : () => enterDigit(key),
                                                  style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                                                  child: key == 'backspace'
                                                      ? const Icon(Icons.backspace_outlined, semanticLabel: 'Delete last digit')
                                                      : key == 'plus'
                                                          ? const Icon(Icons.add, semanticLabel: 'Add')
                                                          : Text(key, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                                                ),
                                        ),
                                    ]),
                                  ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WinnerScreen extends StatelessWidget {
  const WinnerScreen({super.key, required this.player, required this.average});

  final String player;
  final double average;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$player won the game',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _foreground(context), fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 32),
                Icon(Icons.emoji_events, size: 120, color: orange, semanticLabel: 'Trophy'),
                const SizedBox(height: 32),
                Text(
                  '3-dart average: ${average.toStringAsFixed(2)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _foreground(context), fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.track_changes, color: Colors.white),
      ),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DART SCORE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
        Text('COUNTER', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.8, color: orange)),
      ]),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.subtitle);
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: TextStyle(fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: _accent(context))),
    const SizedBox(height: 3),
    Text(subtitle, style: TextStyle(fontSize: 13, color: _muted(context))),
  ]);
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? _accent(context) : _card(context),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
        alignment: Alignment.center,
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: selected ? _onAccent(context) : _foreground(context), fontWeight: FontWeight.w800)),
      ),
    ),
  );
}
