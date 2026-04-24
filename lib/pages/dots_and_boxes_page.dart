import 'package:brain_bites/helper/dots_and_boxes_painter.dart';
import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';

class DotsAndBoxes extends StatefulWidget {
  const DotsAndBoxes({super.key});

  @override
  State<DotsAndBoxes> createState() => _DotsAndBoxesState();
}

class _DotsAndBoxesState extends State<DotsAndBoxes>
    with SingleTickerProviderStateMixin {
  final int _rows = dotsAndBoxesSizeNotifier.value;
  final int _cols = dotsAndBoxesSizeNotifier.value;

  List<int> _horizontalLines = [];
  List<int> _verticalLines = [];
  List<int> _boxOwners = [];

  int _currentPlayer = 1;

  int? _lastMoveIndex;
  bool? _lastMoveIsVertical;

  bool _isResetting = false;

  late AnimationController _lineController;

  int get player1Score => _boxOwners.where((owner) => owner == 1).length;
  int get player2Score => _boxOwners.where((owner) => owner == 2).length;

  @override
  void initState() {
    super.initState();
    _horizontalLines = List.filled(_cols * (_cols + 1), 0);
    _verticalLines = List.filled(_rows * (_rows + 1), 0);
    _boxOwners = List.filled(_rows * _cols, 0);
    _lineController = AnimationController(
      vsync: this,
      duration: animationsEnabled.value
          ? const Duration(milliseconds: 300)
          : Duration.zero,
    );
  }

  void _resetGame() {
    if (_lineController.isAnimating) return;

    setState(() {
      _isResetting = true;
    });

    _lineController.reverse(from: 1.0).then((_) {
      setState(() {
        _horizontalLines = List.filled(_cols * (_cols + 1), 0);
        _verticalLines = List.filled(_rows * (_rows + 1), 0);
        _boxOwners = List.filled(_rows * _cols, 0);
        _currentPlayer = 1;
        _lastMoveIndex = null;
        _isResetting = false;
      });
    });
  }

  void _showWinDialog() {
    String title;
    IconData icon;

    if (player1Score > player2Score) {
      title = 'Player 1 Wins!';
      icon = Icons.emoji_events;
    } else if (player2Score > player1Score) {
      title = 'Player 2 Wins!';
      icon = Icons.emoji_events;
    } else {
      title = "It's a Tie!";
      icon = Icons.handshake;
    }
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
          title: Column(
            children: [
              Icon(icon, size: 64),
              SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Final Score",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text("Player 1: $player1Score"),
              Text("Player 2: $player2Score"),
            ],
          ),
          actions: [
            Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.replay),
                onPressed: () {
                  Navigator.pop(context);
                  _resetGame();
                },
                label: const Text('Play Again'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _checkForBox() {
    bool madeBoxThisTurn = false;

    for (int r = 0; r < _rows; r++) {
      for (int c = 0; c < _cols; c++) {
        int boxIdx = r * _cols + c;

        if (_boxOwners[boxIdx] == 0) {
          bool top = _horizontalLines[r * _cols + c] != 0;
          bool bottom = _horizontalLines[(r + 1) * _cols + c] != 0;
          bool left = _verticalLines[r * (_cols + 1) + c] != 0;
          bool right = _verticalLines[r * (_cols + 1) + (c + 1)] != 0;

          if (top && bottom && left && right) {
            setState(() {
              _boxOwners[boxIdx] = _currentPlayer;
              madeBoxThisTurn = true;
            });
          }
        }
      }
    }
    if (player1Score + player2Score == _rows * _cols) {
      _showWinDialog();
      return; // Stop execution here
    }

    if (!madeBoxThisTurn) {
      setState(() {
        _currentPlayer = _currentPlayer == 1 ? 2 : 1;
      });
    }
  }

  void _handleTap(Offset localOffset, double spacing, double margin) {
    double x = localOffset.dx - margin;
    double y = localOffset.dy - margin;

    int c = (x / spacing).floor();
    int r = (y / spacing).floor();

    double relX = (x % spacing) / spacing;
    double relY = (y % spacing) / spacing;

    setState(() {
      bool lineDrawn = false;
      int? tappedIndex;
      bool isVertical = false;

      double distToLeft = relX;
      double distToRight = 1 - relX;
      double distToTop = relY;
      double distToBottom = 1 - relY;

      double minDist = [
        distToLeft,
        distToRight,
        distToTop,
        distToBottom,
      ].reduce((a, b) => a < b ? a : b);

      if (minDist == distToTop && r >= 0 && r <= _rows && c >= 0 && c < _cols) {
        int index = r * _cols + c;
        tappedIndex = r * _cols + c;
        if (_horizontalLines[index] == 0) {
          _horizontalLines[index] = _currentPlayer;
          lineDrawn = true;
          isVertical = false;
        }
      } else if (minDist == distToBottom &&
          r >= -1 &&
          r < _rows &&
          c >= 0 &&
          c < _cols) {
        int index = (r + 1) * _cols + c;
        tappedIndex = (r + 1) * _cols + c;
        if (_horizontalLines[index] == 0) {
          _horizontalLines[index] = _currentPlayer;
          lineDrawn = true;
          isVertical = false;
        }
      } else if (minDist == distToLeft &&
          c >= 0 &&
          c <= _cols &&
          r >= 0 &&
          r < _rows) {
        int index = r * (_cols + 1) + c;
        tappedIndex = r * (_cols + 1) + c;
        if (_verticalLines[index] == 0) {
          _verticalLines[index] = _currentPlayer;
          lineDrawn = true;
          isVertical = true;
        }
      } else if (minDist == distToRight &&
          c >= -1 &&
          c < _cols &&
          r >= 0 &&
          r < _rows) {
        int index = r * (_cols + 1) + (c + 1);
        tappedIndex = r * (_cols + 1) + (c + 1);
        if (_verticalLines[index] == 0) {
          _verticalLines[index] = _currentPlayer;
          lineDrawn = true;
          isVertical = true;
        }
      }

      if (lineDrawn) {
        _lastMoveIndex = tappedIndex;
        _lastMoveIsVertical = isVertical;
        _lineController.forward(from: 0.0);
        _checkForBox();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 110,
        centerTitle: true,
        title: const Text(
          'Dots & Boxes',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24.0),
        ),
        leading: TextButton.icon(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.chevron_left, size: 24),
          label: const Text(
            'Back',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
          ),
        ),
        actions: [
          FilledButton.icon(
            onPressed: _resetGame,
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
            flex: 1,
            child: Center(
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
                            Icons.grid_4x4,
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
                                'Dots & Boxes',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.0,
                                ),
                              ),
                              Text(
                                'Connect the dots to claim your territory!',
                                style: TextStyle(fontSize: 12.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Player 1 Score
                          Row(
                            children: [
                              const Icon(
                                Icons.person,
                                color: Colors.blue,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'P1: $player1Score',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _currentPlayer == 1
                                  ? Colors.blue.withValues(alpha: 0.2)
                                  : Colors.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _currentPlayer == 1 ? "P1 Turn" : "P2 Turn",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _currentPlayer == 1
                                    ? Colors.blue
                                    : Colors.red,
                              ),
                            ),
                          ),

                          Row(
                            children: [
                              const Icon(
                                Icons.person,
                                color: Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'P2: $player2Score',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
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
          ),
          Expanded(
            flex: 3,
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double width = constraints.maxWidth;
                  double margin = 30.0;
                  double spacing = (width - (margin * 2)) / _cols;

                  return GestureDetector(
                    onTapUp: (details) =>
                        _handleTap(details.localPosition, spacing, margin),
                    child: AnimatedBuilder(
                      animation: _lineController,
                      builder: (context, child) => AspectRatio(
                        aspectRatio: 1.0,
                        child: CustomPaint(
                          painter: DotsAndBoxesPainter(
                            boxOwners: _boxOwners,
                            horizontalLines: _horizontalLines,
                            verticalLines: _verticalLines,
                            rows: _rows,
                            cols: _cols,
                            margin: margin,
                            currentPlayer: _currentPlayer,
                            lastMoveIndex: _lastMoveIndex,
                            isVertical: _lastMoveIsVertical,
                            animationValue: _lineController.value,
                            isResetting: _isResetting,
                          ),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
