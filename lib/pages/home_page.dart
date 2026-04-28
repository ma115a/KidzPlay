import 'package:brain_bites/pages/dots_and_boxes_page.dart';
import 'package:brain_bites/pages/simon_says_page.dart';
import 'package:brain_bites/pages/snake_page.dart';
import 'package:brain_bites/pages/tic_tac_toe.dart';
import 'package:flutter/material.dart';
import 'package:brain_bites/models/game_info.dart';
import 'package:brain_bites/pages/settings_page.dart';
import 'package:brain_bites/settings_state.dart';
import 'package:brain_bites/components/pulsing_circle.dart';
import 'memory_match.dart';

class HomePage extends StatefulWidget {
  HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<GameInfo> games = [
    GameInfo(
      title: 'Dots & Boxes',
      description:
          'Connect the dots to build your own colorful neighborhood! Close the most boxes to win the teritory battle.',
      icon: Icons.grid_4x4,
      color: Colors.orange,
      page: DotsAndBoxes(),
    ),
    GameInfo(
      title: 'Tic-Tac-Toe',
      description:
          'The ultimate classic! Outsmart your opponent by getting three in a row before they do.',
      icon: Icons.close,
      color: Colors.blue,
      page: TicTacToe(),
    ),
    GameInfo(
      title: 'Memory Match',
      description:
          'Hunt for hidden pairs! Flip the cards, remember where they are, and clear the board to become a Memory Master.',
      icon: Icons.psychology,
      color: Colors.purple,
      page: MemoryMatch(),
    ),
    GameInfo(
      title: 'Retro Snake',
      description:
          'Eat the snacks to grow your snake longer and longer! But be careful - don\'t bump into the walls or your own tail! ',
      icon: Icons.gesture,
      color: Colors.green,
      page: RetroSnake(),
    ),
    GameInfo(
      title: 'Simon Says',
      description:
          'A classic game of memory. Watch the sequence, remember the colors, and repeat the pattern to win!',
      icon: Icons.touch_app,
      color: Colors.red,
      page: SimonSays(),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  Widget _buildAnimatedCircle({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double size,
    required Color color,
    Duration? delay,
    required Duration duration,
    required double maxProgressScale,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: PulsingCircle(
        size: size,
        color: color,
        delay: delay ?? Duration.zero,
        duration: duration,
        maxProgressScale: maxProgressScale,
        staticWidget: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        circleAlpha: 0.12,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Theme.of(context).canvasColor,
            surfaceTintColor: Theme.of(context).canvasColor,
            title: const Text(
              'BrainBites',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 42),
            ),
            shape: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 2.0,
              ),
            ),
            actions: [
              IconButton.filled(
                icon: Icon(
                  Icons.settings_outlined,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsPage()),
                  );
                },
                style: IconButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24.0),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 500,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 240,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final game = games[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => game.page),
                    );
                  },
                  child: Hero(
                    tag: game.title,
                    child: Card(
                      // clipBehavior: Clip.antiAlias,
                      color: Theme.of(context).colorScheme.surface,
                      child: Stack(
                        alignment: AlignmentGeometry.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                //icon
                                Container(
                                  padding: const EdgeInsets.all(10.0),
                                  decoration: BoxDecoration(
                                    color: game.color,
                                    shape: BoxShape.rectangle,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    game.icon,
                                    size: 42,
                                    color: Colors.white,
                                  ),
                                ),
                                //spacer
                                const SizedBox(height: 16),
                                //game title
                                Text(
                                  game.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                //spacer
                                const SizedBox(height: 32),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          showGeneralDialog(
                                            context: context,
                                            barrierDismissible: true,
                                            barrierLabel: '',
                                            transitionDuration:
                                                animationsEnabled.value
                                                ? const Duration(
                                                    milliseconds: 400,
                                                  )
                                                : Duration.zero,
                                            transitionBuilder:
                                                (context, anim1, anim2, child) {
                                                  if (!animationsEnabled
                                                      .value) {
                                                    return child;
                                                  }
                                                  final curvedValue =
                                                      Curves.easeInOutBack
                                                          .transform(
                                                            anim1.value,
                                                          ) -
                                                      1.0;

                                                  return Transform(
                                                    transform:
                                                        Matrix4.translationValues(
                                                          0.0,
                                                          curvedValue * 100,
                                                          0.0,
                                                        ),
                                                    child: Opacity(
                                                      opacity: anim1.value,
                                                      child: child,
                                                    ),
                                                  );
                                                },
                                            pageBuilder: (context, anim1, anim2) {
                                              return AlertDialog(
                                                title: Text(
                                                  '${game.title} Information',
                                                ),
                                                content: Text(game.description),
                                                actions: [
                                                  Center(
                                                    child: FilledButton.icon(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                      icon: Icon(
                                                        Icons.cancel_outlined,
                                                      ),
                                                      label: Text('Close'),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        icon: const Icon(Icons.info),
                                        label: const Text('Info'),
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => game.page,
                                            ),
                                          );
                                        },
                                        icon: Icon(Icons.play_circle_fill),
                                        label: const Text('Play'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          _buildAnimatedCircle(
                            size: 90,
                            color: game.color.withValues(alpha: 0.14),
                            top: -11,
                            right: -10,
                            delay: Duration(milliseconds: 0),
                            duration: Duration(milliseconds: 1800),
                            maxProgressScale: 1.5,
                          ),
                          _buildAnimatedCircle(
                            size: 70,
                            bottom: 80,
                            left: -25,
                            color: game.color.withValues(alpha: 0.14),
                            delay: Duration(milliseconds: 300),
                            duration: Duration(milliseconds: 1800),
                            maxProgressScale: 2.0,
                          ),
                          _buildAnimatedCircle(
                            size: 40,
                            bottom: 60,
                            right: -25,
                            color: game.color.withValues(alpha: 0.14),
                            delay: Duration(milliseconds: 500),
                            duration: Duration(milliseconds: 1800),
                            maxProgressScale: 2.5,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }, childCount: games.length),
            ),
          ),
        ],
      ),
    );
  }
}
