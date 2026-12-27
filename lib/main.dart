import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'game.dart';

void main() => runApp(const DartScoreApp());

const ink = Color(0xff172d2a);
const green = Color(0xff206b56);
const cream = Color(0xfff5f4ed);
const orange = Color(0xffdd8455);

class DartScoreApp extends StatelessWidget {
  const DartScoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: green,
      surface: cream,
      primary: green,
    );
    return MaterialApp(
      title: 'Dart Score Counter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: ink,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: ink,
          displayColor: ink,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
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
      ),
      home: const SetupScreen(),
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
  bool randomOrder = false;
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
    if (randomOrder) names.shuffle();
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
                        SizedBox(width: 28, child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: green))),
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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Shuffle player order', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Randomize when the game starts'),
                  value: randomOrder,
                  onChanged: (value) => setState(() => randomOrder = value),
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
  final total = TextEditingController();
  final darts = List.generate(3, (_) => TextEditingController());
  final multipliers = [1, 1, 1];
  bool individual = false;
  String? error;
  String? notice;

  @override
  void dispose() {
    total.dispose();
    for (final dart in darts) {
      dart.dispose();
    }
    super.dispose();
  }

  void clearEntry() {
    total.clear();
    for (final dart in darts) {
      dart.clear();
    }
    multipliers.setAll(0, [1, 1, 1]);
    error = null;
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
        final score = int.tryParse(total.text.trim());
        if (score == null) throw const FormatException('Enter a three-dart total.');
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.winner == null ? '${game.currentPlayer}’s turn' : '${game.winner} wins!', style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(
                          '3-dart average: ${game.averageFor(game.currentIndex)?.toStringAsFixed(2) ?? '—'}',
                          style: const TextStyle(color: Color(0xffb5c9c1)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle('SCOREBOARD', 'Remaining points · First to ${game.legsToWin} ${game.legsToWin == 1 ? 'leg' : 'legs'}'),
                  const SizedBox(height: 10),
                  for (var i = 0; i < game.players.length; i++)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: game.winner == null && i == game.currentIndex ? green : Colors.transparent, width: 1.5)),
                      child: Row(
                        children: [
                          CircleAvatar(radius: 16, backgroundColor: game.winner == null && i == game.currentIndex ? green : const Color(0xffe6ede8), child: Text('${i + 1}', style: TextStyle(color: game.winner == null && i == game.currentIndex ? Colors.white : green, fontSize: 13, fontWeight: FontWeight.bold))),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(game.players[i], overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 5),
                                Semantics(
                                  container: true,
                                  label: '${game.players[i]}: ${game.legsWon[i]} of ${game.legsToWin} legs won',
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (var leg = 0; leg < game.legsToWin; leg++)
                                        Container(
                                          key: ValueKey('leg-$i-$leg'),
                                          width: 10,
                                          height: 10,
                                          margin: const EdgeInsets.only(right: 4),
                                          decoration: BoxDecoration(
                                            color: leg < game.legsWon[i] ? ink : Colors.transparent,
                                            border: Border.all(color: ink),
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text('${game.scores[i]}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  if (notice != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(notice!, style: const TextStyle(color: green, fontWeight: FontWeight.w600))),
                  if (game.winner == null) ...[
                    const SizedBox(height: 26),
                    const _SectionTitle('ENTER SCORE', 'Record this turn'),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _ChoiceTile(label: 'Total score', selected: !individual, onTap: () => setState(() { individual = false; clearEntry(); }))),
                      const SizedBox(width: 8),
                      Expanded(child: _ChoiceTile(label: 'Dart by dart', selected: individual, onTap: () => setState(() { individual = true; clearEntry(); }))),
                    ]),
                    const SizedBox(height: 14),
                    if (!individual)
                      TextField(
                        controller: total,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                        decoration: const InputDecoration(labelText: 'Three-dart total', hintText: '0 – 180', prefixIcon: Icon(Icons.scoreboard_outlined)),
                        onSubmitted: (_) => submit(),
                      )
                    else ...[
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
                    ],
                    if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: submit, child: const Text('Save turn')),
                  ] else ...[
                    const SizedBox(height: 24),
                    FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('New game')),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
    Text(title, style: const TextStyle(fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: green)),
    const SizedBox(height: 3),
    Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xff6a7972))),
  ]);
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? green : Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
        alignment: Alignment.center,
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: selected ? Colors.white : ink, fontWeight: FontWeight.w800)),
      ),
    ),
  );
}
