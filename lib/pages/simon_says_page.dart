import 'dart:math';

import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';

class SimonSays extends StatefulWidget {
  const SimonSays({super.key});

  @override
  State<SimonSays> createState() => _SimonSaysState();
}

class _SimonSaysState extends State<SimonSays> {
  final int _numberOfBoxes = 9;
  List<int> _sequence = [];
  List<int> _userSequence = [];
  bool _isSequencePlaying = false;
  int? _highlighted;
  final Random _random = Random();
  int _gameSessionId = 0;

  List<Color> get _colors {
    return [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.cyan,
      Colors.lime,
      Colors.brown,
      Colors.teal,
      Colors.indigo,
      Colors.amber,
      Colors.deepOrange,
      Theme.of(context).brightness == Brightness.dark
          ? Colors.white
          : Colors.black,
      Colors.grey,
    ];
  }

  final int _gridSize = simonSaysGridSizeNotifier.value;

  String _gameStatus = "Press Start button...";
  int _level = 1;
  bool _gameStarted = false;

  void _startGame() {
    _gameSessionId++;
    _gameStarted = true;
    _sequence = [];
    _nextRound();
  }

  void _restartGame() {
    _gameSessionId++;
    _userSequence = [];
    _sequence = [];
    _isSequencePlaying = false;
    _highlighted = null;
    setState(() {
      _gameStatus = "Press Start button...";
      _gameStarted = false;
      _level = 1;
    });
  }

  void _showWinDialog() {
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
            "You managed to get to Level: $_level",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18.0),
          ),
          actions: [
            Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.replay),
                onPressed: () {
                  Navigator.pop(context);
                  _restartGame();
                },
                label: const Text('Play Again'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _nextRound() {
    _userSequence = [];
    _sequence.add(_random.nextInt(_numberOfBoxes));
    setState(() {
      _gameStatus = "Watch carefully...";
    });
    _playSequence();
  }

  void _playSequence() async {
    final int currentSession = _gameSessionId;
    setState(() {
      _isSequencePlaying = true;
    });

    for (int step in _sequence) {
      if (currentSession != _gameSessionId) return;
      await Future.delayed(const Duration(milliseconds: 250));
      setState(() {
        _highlighted = step;
      });
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _highlighted = null;
      });
    }
    setState(() {
      _isSequencePlaying = false;
      _gameStatus = 'Your Turn!';
    });
  }

  void _handleUserInnput(int i) async {
    if (_isSequencePlaying) return;

    _userSequence.add(i);
    if (_userSequence.last != _sequence[_userSequence.length - 1]) {
      setState(() {
        _gameStatus = 'Game Over!';
        _sequence = [];
        _showWinDialog();
      });
    } else if (_userSequence.length == _sequence.length) {
      setState(() {
        _level++;
      });
      await Future.delayed(const Duration(milliseconds: 500));
      _nextRound();
    }
  }

  Widget _buildButton(int i, Color color) {
    bool isButtonLit = _highlighted == i;
    return GestureDetector(
      onTapDown: _gameStarted
          ? (_) {
              setState(() {
                _highlighted = i;
              });
            }
          : null,
      onTapUp: _gameStarted
          ? (_) {
              setState(() {
                _highlighted = null;
                _handleUserInnput(i);
              });
            }
          : null,
      child: AnimatedContainer(
        curve: Curves.easeOutCubic,
        duration: animationsEnabled.value
            ? const Duration(milliseconds: 150)
            : Duration.zero,
        margin: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: isButtonLit
              ? color.withValues(alpha: 1.0)
              //   : Color.lerp(color, Colors.black, 0.5)!.withValues(alpha: 0.3),
              : color.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isButtonLit
                  ? color.withValues(alpha: 0.6)
                  : Colors.transparent,
              blurRadius: isButtonLit ? 10 : 0,
              spreadRadius: isButtonLit ? 5 : 0,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 110,
        centerTitle: true,
        title: const Text(
          'Simon Says',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        leading: TextButton.icon(
          icon: Icon(Icons.chevron_left, size: 24),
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
            onPressed: _restartGame,
            icon: Icon(Icons.restart_alt_outlined),
            label: const Text('Restart'),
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
            color: Theme.of(context).dividerColor,
            height: 1.0,
            thickness: 2.0,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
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
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          child: Icon(
                            Icons.touch_app,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Simon says",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.0,
                                ),
                              ),
                              Text(
                                'Crack the secret code! Watch the pattern and repeat it back.',
                                style: TextStyle(fontSize: 12.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.2),
                          width: 2.0,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.scoreboard_outlined, size: 24),
                                const SizedBox(width: 8.0),
                                Text(
                                  'Level: $_level',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1.5,
                            height: 24,
                            color: Theme.of(
                              context,
                            ).dividerColor.withValues(alpha: 0.3),
                          ),

                          Expanded(
                            flex: 2,
                            child: Center(
                              child: Text(
                                _gameStatus,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Align(
                alignment: Alignment.center,
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: _gridSize,
                  physics: const NeverScrollableScrollPhysics(),
                  children: List.generate(_gridSize * _gridSize, (index) {
                    return _buildButton(index, _colors[index]);
                  }),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.topCenter,
              child: FilledButton.icon(
                onPressed: _gameStarted ? null : _startGame,
                label: Text('Start', style: TextStyle(fontSize: 16.0)),
                icon: Icon(Icons.play_arrow, size: 24.0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
