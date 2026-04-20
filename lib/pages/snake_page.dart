import 'dart:math';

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

  List<Offset> _snake = [
    Offset(7, 7),
    Offset(7, 8),
    Offset(7, 9),
    Offset(7, 10),
  ];
  Offset _direction = Offset(0, -1);

  bool _isGameOver = false;

  int _score = 0;

  Offset _nextDirection = Offset(0, -1);

  Offset _food = Offset(10, 10);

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
    });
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
      } else {
        _snake.removeLast();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _wobbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();

    _moveController =
        AnimationController(
          vsync: this,
          duration: animationsEnabled.value
              ? const Duration(milliseconds: 600)
              : const Duration(milliseconds: 100),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _moveSnake();
            if (!_isGameOver) {
              _moveController.forward(from: 0);
            }
          }
        });
    _moveController.forward();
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
            children: [
              Container(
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
                            Icons.gesture,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Retro Snake',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Retro Snake long text placeholder',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: Stack(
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
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  children: [
                    IconButton.filled(
                      onPressed: () {
                        setState(() {
                          _nextDirection = Offset(0, -1);
                        });
                      },
                      icon: Icon(Icons.keyboard_arrow_up),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filled(
                          onPressed: () {
                            setState(() {
                              _nextDirection = Offset(-1, 0);
                            });
                          },
                          icon: Icon(Icons.keyboard_arrow_left),
                        ),
                        IconButton.filled(
                          onPressed: () {
                            setState(() {
                              _nextDirection = Offset(1, 0);
                            });
                          },
                          icon: Icon(Icons.keyboard_arrow_right),
                        ),
                      ],
                    ),
                    IconButton.filled(
                      onPressed: () {
                        setState(() {
                          _nextDirection = Offset(0, 1);
                        });
                      },
                      icon: Icon(Icons.keyboard_arrow_down),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
