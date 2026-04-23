import 'package:brain_bites/helper/dots_and_boxes_painter.dart';
import 'package:flutter/material.dart';

class DotsAndBoxes extends StatefulWidget {
  const DotsAndBoxes({super.key});

  @override
  State<DotsAndBoxes> createState() => _DotsAndBoxesState();
}

class _DotsAndBoxesState extends State<DotsAndBoxes> {
  final int _rows = 5;
  final int _cols = 5;

  List<bool> _horizontalLines = List.filled(30, false);
  List<bool> _verticalLines = List.filled(30, false);
  List<int> _boxOwners = List.filled(25, 0);
  int _currentPlayer = 1;

  void _checkForBox() {
    bool madeBoxThisTurn = false; // Reset for every single line drawn

    for (int r = 0; r < _rows; r++) {
      for (int c = 0; c < _cols; c++) {
        int boxIdx = r * _cols + c;

        // We only check boxes that haven't been claimed yet
        if (_boxOwners[boxIdx] == 0) {
          bool top = _horizontalLines[r * _cols + c];
          bool bottom = _horizontalLines[(r + 1) * _cols + c];
          bool left = _verticalLines[r * (_cols + 1) + c];
          bool right = _verticalLines[r * (_cols + 1) + (c + 1)];

          if (top && bottom && left && right) {
            setState(() {
              _boxOwners[boxIdx] = _currentPlayer;
              madeBoxThisTurn = true;
            });
          }
        }
      }
    }

    // ONLY switch players if the current player failed to close a box
    if (!madeBoxThisTurn) {
      setState(() {
        _currentPlayer = _currentPlayer == 1 ? 2 : 1;
      });
    }
  }

  void _handleTap(Offset localOffset, double spacing, double margin) {
    double x = localOffset.dx - margin;
    double y = localOffset.dy - margin;

    int col = (x / spacing).round();
    int row = (y / spacing).round();

    double deltaX = (x - col * spacing).abs();
    double deltaY = (y - row * spacing).abs();

    setState(() {
      if (deltaX < deltaY) {
        if (row < _rows && col <= _cols) {
          int index = row * (_cols + 1) + col;
          if (!_verticalLines[index]) {
            _verticalLines[index] = true;
            //todo
            _checkForBox();
          }
        }
      } else {
        if (row <= _rows && col < _cols) {
          int index = row * _cols + col;
          if (!_horizontalLines[index]) {
            _horizontalLines[index] = true;
            //todo
            _checkForBox();
          }
        }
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
            onPressed: () {},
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
                                'Dots & Boxes desription',
                                style: TextStyle(fontSize: 12.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    Container(
                      padding: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.6),
                        borderRadius: BorderRadiusGeometry.circular(20.0),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.2),
                          width: 2.0,
                        ),
                      ),
                      child: const Text('placeholder for somethingg'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: LayoutBuilder(
              builder: (context, constraints) {
                double width = constraints.maxWidth;
                double margin = 20.0;
                double spacing = (width - (margin * 2)) / _cols;

                return GestureDetector(
                  onTapUp: (details) =>
                      _handleTap(details.localPosition, spacing, margin),
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: CustomPaint(
                      painter: DotsAndBoxesPainter(
                        boxOwners: _boxOwners,
                        horizontalLines: _horizontalLines,
                        verticalLines: _verticalLines,
                        rows: _rows,
                        cols: _cols,
                        margin: margin,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
