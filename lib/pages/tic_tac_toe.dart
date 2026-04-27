import 'package:brain_bites/helper/animated_tic_tac_toe_symbol.dart';
import 'package:brain_bites/helper/win_line_tic_tac_toe.dart';
import 'package:brain_bites/settings_state.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class TicTacToe extends StatefulWidget {
  const TicTacToe({super.key});

  @override
  State<TicTacToe> createState() => _TicTacToeState();
}

class _TicTacToeState extends State<TicTacToe> {
  late ConfettiController _confettiController;
  List<String> _board = List.filled(9, '');
  final List<List<int>> lineIndexes = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];
  final Random _random = Random();
  final String player1Symbol = ticTacToeSymbolNotifier.value;
  late final String player2Symbol;

  List<int> winLine = [];

  bool xTurn = true;
  bool _isResetting = false;
  String winnerSymbol = '';
  bool _vsComputer = false;

  @override
  void initState() {
    if (player1Symbol == 'X') {
      player2Symbol = 'O';
    } else {
      player2Symbol = 'X';
    }
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  int? _findWinningOrBlockingMove(String symbol) {
    for (var line in lineIndexes) {
      int count = 0;
      int? emptyIndex;

      for (int index in line) {
        if (_board[index] == symbol) count++;
        if (_board[index] == '') emptyIndex = index;
      }

      if (count == 2 && emptyIndex != null) {
        return emptyIndex;
      }
    }
    return null;
  }

  void _computerMove() {
    if (winnerSymbol != '' || _isResetting) return;

    List<int> availableSpots = [];
    for (int i = 0; i < _board.length; i++) {
      if (_board[i] == '') availableSpots.add(i);
    }

    if (availableSpots.isEmpty) return;

    int? move;
    double difficulty = 0.8;

    if (_random.nextDouble() < difficulty) {
      move = _findWinningOrBlockingMove(player2Symbol);
      move ??= _findWinningOrBlockingMove(player1Symbol);

      if (move == null && _board[4] == '') {
        move = 4;
      }
    }

    move ??= (availableSpots..shuffle()).first;

    setState(() {
      _board[move!] = player2Symbol;
      xTurn = true;
      _checkWinner();
    });
  }

  void _checkWinner() {
    for (var line in lineIndexes) {
      if (_board[line[0]] != '' &&
          _board[line[0]] == _board[line[1]] &&
          _board[line[0]] == _board[line[2]]) {
        winnerSymbol = _board[line[0]];
        winLine = line;
        Future.delayed(const Duration(milliseconds: 1000), () {
          _showWinDialog();
        });
        return;
      }
    }
    if (!_board.contains('') && winnerSymbol == '') {
      winnerSymbol = 'Draw';
      Future.delayed(const Duration(milliseconds: 1000), () {
        _showWinDialog();
      });
    }
  }

  void _handleTap(int i) {
    if (_board[i] != '' || winnerSymbol != '' || _isResetting) return;

    if (_vsComputer && !xTurn) return;

    setState(() {
      if (_vsComputer) {
        _board[i] = player1Symbol;
        xTurn = false;
      } else {
        _board[i] = xTurn ? player1Symbol : player2Symbol;
        xTurn = !xTurn;
      }
      _checkWinner();
    });

    if (_vsComputer && !xTurn && winnerSymbol == '') {
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _computerMove();
      });
    }
  }

  void _reset() {
    setState(() {
      _isResetting = true;
      _confettiController.stop();
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() {
        _board = List.filled(9, '');
        xTurn = true;
        _isResetting = false;
        winnerSymbol = '';
        winLine = [];
      });
    });
  }

  void _showWinDialog() {
    _confettiController.play();
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      transitionDuration: animationsEnabled.value
          ? const Duration(milliseconds: 400)
          : Duration.zero,
      transitionBuilder: (context, anim1, anim2, child) {
        if (!animationsEnabled.value) {
          return child;
        }
        final curvedValue = Curves.easeInOutBack.transform(anim1.value) - 1.0;

        return Transform(
          transform: Matrix4.translationValues(0.0, curvedValue * 100, 0.0),
          child: Opacity(opacity: anim1.value, child: child),
        );
      },
      pageBuilder: (context, anim1, anim2) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          title: const Column(
            children: [
              Icon(Icons.emoji_events_outlined, size: 64),
              SizedBox(height: 16),
              Text('Amazing Job', textAlign: TextAlign.center),
            ],
          ),
          content: Text(
            winnerSymbol == 'Draw' ? 'It\'s a draw' : '$winnerSymbol won!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18.0),
          ),
          actions: [
            Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.replay),
                onPressed: () {
                  Navigator.pop(context);
                  _reset();
                },
                label: const Text('Play Again'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tic Tac Toe',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: true,
        leadingWidth: 110,
        leading: TextButton.icon(
          icon: const Icon(Icons.chevron_left, size: 24),
          onPressed: () {
            Navigator.pop(context);
          },
          label: const Text(
            'Back',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          FilledButton.icon(
            onPressed: () {
              setState(_reset);
            },
            icon: Icon(Icons.restart_alt_outlined),
            label: Text('Restart'),
            style: ButtonStyle(
              padding: WidgetStateProperty.all(
                EdgeInsets.symmetric(horizontal: 12.0),
              ),
            ),
          ),
          const SizedBox(width: 8.0),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Divider(
            height: 1.0,
            thickness: 2.0,
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.all(16.0),
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.5),
                    width: 2.0,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          child: const Icon(
                            Icons.videogame_asset,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Game Mode',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Choose your opponent and start the fun!',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('vs Friend'),
                          icon: Icon(Icons.people_outline),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('vs Computer'),
                          icon: Icon(Icons.smart_toy_outlined),
                        ),
                      ],
                      selected: {_vsComputer},
                      onSelectionChanged: (newSelection) {
                        setState(() {
                          _vsComputer = newSelection.first;
                          _reset();
                        });
                      },
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: Theme.of(
                          context,
                        ).colorScheme.primary,
                        selectedForegroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 550),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18.0,
                      vertical: 18.0,
                    ),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: Stack(
                          children: [
                            Container(
                              color: Theme.of(
                                context,
                              ).dividerColor.withValues(alpha: 0.8),
                              child: GridView.builder(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 4,
                                      mainAxisSpacing: 4,
                                      childAspectRatio: 1.0,
                                    ),
                                itemCount: 9,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: NeverScrollableScrollPhysics(),
                                itemBuilder: (context, i) => Material(
                                  color: Theme.of(context).colorScheme.surface,
                                  child: InkWell(
                                    onTap:
                                        (_board[i] != '' ||
                                            winnerSymbol != '' ||
                                            _isResetting ||
                                            (_vsComputer &&
                                                !xTurn)) // Only block 'O' turn if it's the computer
                                        ? null
                                        : () => _handleTap(i),
                                    radius: 32.0,
                                    splashColor: xTurn
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.secondaryContainer
                                        : Theme.of(
                                            context,
                                          ).colorScheme.tertiaryContainer,
                                    highlightColor: xTurn
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.secondaryContainer
                                        : Theme.of(
                                            context,
                                          ).colorScheme.tertiaryContainer,
                                    child: Center(
                                      child: AnimatedTicTacToeSymbol(
                                        key: ValueKey('cell_${i}'),
                                        isResetting: _isResetting,
                                        symbol: _board[i],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (winLine.isNotEmpty)
                              IgnorePointer(
                                child: WinLineTicTacToe(
                                  winLine: winLine,
                                  lineColor: Theme.of(
                                    context,
                                  ).colorScheme.error,
                                  isResseting: _isResetting,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              //   Container(
              //     margin: EdgeInsets.only(bottom: 22.0),
              //     child: FilledButton.icon(
              //       icon: Icon(Icons.restart_alt_outlined),
              //       onPressed: _reset,
              //       label: const Text('Reset Game'),
              //     ),
              //   ),
            ],
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
            ),
          ),
        ],
      ),
    );
  }
}
