import 'dart:math';

import 'package:brain_bites/components/pulsing_circle.dart';
import 'package:brain_bites/helper/snake_painter.dart';
import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class RetroSnake extends StatefulWidget {
  const RetroSnake({super.key});

  @override
  State<RetroSnake> createState() => _RetroSnakeState();
}

class _RetroSnakeState extends State<RetroSnake> with TickerProviderStateMixin {
  final int _colCount = 15;
  final int _rowCount = 15;

  final _random = Random();

  double _currentSpeedMs = 600.0;
  final double _minSpeedMs = 150.0;
  final double _speedStep = 30.0;

  List<Offset> _snake = [Offset(7, 7), Offset(7, 8)];
  Offset _direction = Offset(0, -1);

  bool _isGameOver = false;

  int _score = 0;

  Offset _nextDirection = Offset(0, -1);

  Offset _food = Offset(10, 10);
  Offset? _previousTail;
  final Map<String, Color> _fruitMap = {
    "🍎": Colors.redAccent,
    "🍇": Colors.purpleAccent,
    "🍓": Colors.pinkAccent,
    "🍒": Colors.red,
    "🍍": Colors.amber,
    "🥑": Colors.lightGreenAccent,
    "🍊": Colors.orangeAccent,
    "🍋": Colors.yellow,
    "🍉": Colors.greenAccent,
    "🫐": Colors.blueAccent,
  };
  String _currentFoodEmoji = "🍎";
  Color _currentPulseColor = Colors.redAccent;

  late AnimationController _moveController;
  late AnimationController _wobbleController;

  void _generateFood() {
    Offset newFood;

    do {
      newFood = Offset(
        _random.nextInt(_colCount).toDouble(),
        _random.nextInt(_rowCount).toDouble(),
      );
    } while (_snake.contains(newFood));

    setState(() {
      _food = newFood;
      _currentFoodEmoji = _fruitMap.keys.elementAt(
        _random.nextInt(_fruitMap.length),
      );
      _currentPulseColor = _fruitMap[_currentFoodEmoji]!;
    });
  }

  Widget _buildFood(double cellSize) {
    return Positioned(
      left: _food.dx * cellSize,
      top: _food.dy * cellSize,
      height: cellSize,
      width: cellSize,
      child: animationsEnabled.value
          ? PulsingCircle(
              size: cellSize * 0.8,
              color: _currentPulseColor,
              duration: const Duration(milliseconds: 1500),
              maxProgressScale: 0.5,
              staticWidget: Center(
                child: Text(
                  _currentFoodEmoji,
                  style: TextStyle(fontSize: cellSize * 0.7),
                ),
              ),
              circleAlpha: 0.7,
            )
          : Center(
              child: Text(
                _currentFoodEmoji,
                style: TextStyle(fontSize: cellSize * 0.7),
              ),
            ),
    );
  }

  void _showEndDialog() {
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Number of food eaten: $_score',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18.0),
              ),
              Text(
                'Snake length: ${_snake.length}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18.0),
              ),
            ],
          ),
          actions: [
            Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.replay),
                onPressed: () {
                  Navigator.pop(context);
                  setState(_resetGame);
                },
                label: const Text('Play Again'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _moveSnake() {
    setState(() {
      _direction = _nextDirection;
      final newHead = _snake.first + _direction;
      if (newHead.dx < 0 ||
          newHead.dx >= _colCount ||
          newHead.dy < 0 ||
          newHead.dy >= _rowCount) {
        _isGameOver = true;
        _moveController.stop();
        _wobbleController.stop();
        _showEndDialog();
        return;
      }

      if (_snake.contains(newHead)) {
        _isGameOver = true;
        _moveController.stop();
        return;
      }

      _snake.insert(0, newHead);

      if (newHead == _food) {
        _score++;
        _generateFood();
        _previousTail = null;

        setState(() {
          if (_currentSpeedMs > _minSpeedMs) {
            _currentSpeedMs -= _speedStep;
            _moveController.duration = Duration(
              milliseconds: _currentSpeedMs.toInt(),
            );
          }
        });
      } else {
        _previousTail = _snake.removeLast();
      }
    });
  }

  void _resetGame() {
    _generateFood();
    _snake = [Offset(7, 7), Offset(7, 8), Offset(7, 9)];
    _direction = Offset(0, -1);
    _isGameOver = false;
    _nextDirection = Offset(0, -1);
    _score = 0;
    _currentSpeedMs = 600.0;
    _moveController.duration = Duration(milliseconds: _currentSpeedMs.toInt());
    _moveController.forward(from: 0);
    _wobbleController.repeat();
  }

  @override
  void initState() {
    super.initState();
    _generateFood();
    _wobbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();

    _moveController =
        AnimationController(
          vsync: this,
          duration: Duration(milliseconds: _currentSpeedMs.toInt()),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _moveSnake();
            if (!_isGameOver) {
              _moveController.forward(from: 0);
            }
          }
        });
    // _moveController.forward();
  }

  @override
  void dispose() {
    _moveController.dispose();
    _wobbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 110,
        centerTitle: true,
        title: const Text(
          'Retro Snake',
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
            onPressed: () {
              setState(_resetGame);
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
            color: Theme.of(context).dividerColor,
            height: 1.0,
            thickness: 2.0,
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            spacing: 0.0,
            children: [
              Center(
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
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            child: const Icon(
                              Icons.psychology,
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
                                  "Retro Snake",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.0,
                                  ),
                                ),
                                Text(
                                  'Go as long as you can',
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
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // 1. Score Group
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 8.0),
                                Text(
                                  'Score: $_score',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.0,
                                  ),
                                ),
                              ],
                            ),

                            // 2. The Vertical Divider
                            Container(
                              width: 1.5,
                              height: 24,
                              color: Theme.of(
                                context,
                              ).dividerColor.withValues(alpha: 0.3),
                            ),

                            // 3. Size Group
                            Row(
                              children: [
                                Icon(
                                  Icons.straighten,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.secondary,
                                  size: 24.0,
                                ),
                                const SizedBox(width: 8.0),
                                Text(
                                  'Size: ${_snake.length}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Column(
                      children: [
                        Expanded(
                          flex: 8,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: AspectRatio(
                              aspectRatio: 1.0,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final cellSize =
                                      constraints.maxWidth / _colCount;
                                  return Stack(
                                    children: [
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: _colCount,
                                            ),
                                        itemCount: _rowCount * _colCount,
                                        itemBuilder: (context, i) {
                                          Color color = Theme.of(
                                            context,
                                          ).colorScheme.secondaryContainer;
                                          return Container(
                                            margin: const EdgeInsets.all(1),
                                            color: color,
                                          );
                                        },
                                      ),

                                      AnimatedBuilder(
                                        animation: Listenable.merge([
                                          _moveController,
                                          _wobbleController,
                                        ]),
                                        builder: (context, child) {
                                          return CustomPaint(
                                            size: Size.infinite,
                                            painter: SnakePainter(
                                              _snake,
                                              _wobbleController.value,
                                              _moveController.value,
                                              _direction,
                                              Colors.green,
                                              _food,
                                              _previousTail,
                                            ),
                                          );
                                        },
                                      ),
                                      _buildFood(cellSize),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              //up
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(12),
                                ),
                                onPressed: () {
                                  setState(() {
                                    if (_direction.dy == 0) {
                                      _nextDirection = Offset(0, -1);
                                    }
                                  });
                                },
                                icon: Icon(Icons.keyboard_arrow_up, size: 40),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  //left
                                  IconButton.filled(
                                    style: IconButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.all(12),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (_direction.dx == 0) {
                                          _nextDirection = Offset(-1, 0);
                                        }
                                      });
                                    },
                                    icon: Icon(
                                      Icons.keyboard_arrow_left,
                                      size: 40,
                                    ),
                                  ),
                                  //right
                                  IconButton.filled(
                                    style: IconButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.all(12),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (_direction.dx == 0) {
                                          _nextDirection = Offset(1, 0);
                                        }
                                      });
                                    },
                                    icon: Icon(
                                      Icons.keyboard_arrow_right,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                              //down
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(12),
                                ),
                                onPressed: () {
                                  setState(() {
                                    if (_direction.dy == 0) {
                                      _nextDirection = Offset(0, 1);
                                    }
                                  });
                                },
                                icon: Icon(Icons.keyboard_arrow_down, size: 40),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
