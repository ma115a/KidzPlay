import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:brain_bites/components/flip_card.dart';
import 'package:brain_bites/settings_state.dart';

class MemoryMatch extends StatefulWidget {
  const MemoryMatch({super.key});

  @override
  State<MemoryMatch> createState() => _MemoryMatchState();
}

class _MemoryMatchState extends State<MemoryMatch> {
  final List<String> emojis = ["🍎", "🐶", "🚀", "🎸", "🍕", "🍦", "🦁", "🏎️"];
  late List<String> items = [];
  int? firstIndex;
  late List<bool> matched;
  bool processing = false;
  int numberOfSteps = 0;

  late List<bool> cardFlipped;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    _resetGame();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _resetGame() {
    items = [...emojis, ...emojis]..shuffle();
    cardFlipped = List.generate(16, (index) => false);
    matched = List.generate(16, (index) => false);
    numberOfSteps = 0;
    firstIndex = null;
    processing = false;
  }

  void _checkForWin() {
    if (matched.every((isMatched) => isMatched)) {
      print('game over');
      _showWinDialog();
    }
  }

  void _cardTap(int i) {
    if (processing || cardFlipped[i] || matched[i]) return;

    setState(() {
      cardFlipped[i] = !cardFlipped[i];
    });

    // ignore: prefer_conditional_assignment
    if (firstIndex == null) {
      firstIndex = i;
    } else {
      numberOfSteps++;
      processing = true;
      if (items[firstIndex!] == items[i]) {
        setState(() {
          matched[firstIndex!] = true;
          matched[i] = true;
          firstIndex = null;
          processing = false;
        });
        _checkForWin();
      } else {
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() {
            cardFlipped[firstIndex!] = false;
            cardFlipped[i] = false;
            firstIndex = null;
            processing = false;
          });
        });
      }
    }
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
            'You found all the pairs in $numberOfSteps steps!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18.0),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 110,
        centerTitle: true,
        title: const Text(
          'Memory Match',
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

      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2.0,
                  ),
                ),
                child: Column(
                  spacing: 16.0,
                  children: [
                    Row(
                      spacing: 8.0,
                      children: [
                        Icon(Icons.info_outline),
                        Text(
                          'Find the pairs with minumum number of steps!',
                          style: TextStyle(
                            fontSize: 14.0,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      color: Theme.of(context).colorScheme.secondary,
                      height: 1.0,
                      thickness: 1.0,
                    ),
                    Row(
                      spacing: 8.0,
                      children: [
                        Icon(Icons.touch_app),
                        Text('Number of moves: $numberOfSteps'),
                      ],
                    ),
                  ],
                ),
              ),

              //main grid
              Expanded(
                flex: 10,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Center(
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: 16,
                        itemBuilder: (context, i) {
                          return GestureDetector(
                            onTap: () {
                              _cardTap(i);
                            },
                            child: FlipCard(
                              isFlipped: cardFlipped[i] || matched[i],
                              front: Card(
                                elevation: 8.0,
                                color: Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    12.0,
                                  ),
                                  side: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.secondary,
                                    width: 1.0,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '?',
                                    style: TextStyle(
                                      fontSize: 24.0,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                              back: Card(
                                elevation: 8.0,
                                color: matched[i]
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer
                                    : Theme.of(
                                        context,
                                      ).colorScheme.secondaryContainer,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    12.0,
                                  ),
                                  side: BorderSide(
                                    color: matched[i]
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(
                                            context,
                                          ).colorScheme.secondary,

                                    width: 1.0,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    items[i],
                                    style: TextStyle(fontSize: 24.0),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              //reset button
              Container(
                margin: EdgeInsets.only(bottom: 22.0),
                child: FilledButton.icon(
                  icon: Icon(Icons.restart_alt_outlined),
                  onPressed: () => setState(_resetGame),
                  label: const Text('Reset Game'),
                ),
              ),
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
