import 'package:flutter/material.dart';
import 'package:kidz_play/components/flip_card.dart';

class MemoryMatch extends StatefulWidget {
  const MemoryMatch({super.key});

  @override
  State<MemoryMatch> createState() => _MemoryMatchState();
}

class _MemoryMatchState extends State<MemoryMatch> {
  final List<String> emojis = ["🍎", "🐶", "🚀", "🎸", "🍕", "🍦", "🦁", "🏎️"];
  late List<String> items = [];

  late List<bool> cardFlipped;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    items = [...emojis, ...emojis]..shuffle();
    cardFlipped = List.generate(16, (index) => false);
  }

  void _cardTap(int i) {
    setState(() {
      cardFlipped[i] = !cardFlipped[i];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 100,
        centerTitle: true,
        title: const Text(
          'Tic Tac Toe',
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

      backgroundColor: Theme.of(context).canvasColor,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(12.0),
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
                  isFlipped: cardFlipped[i],
                  front: Card(
                    elevation: 8.0,
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Center(
                      child: Text('?', style: TextStyle(fontSize: 24.0)),
                    ),
                  ),
                  back: Card(
                    elevation: 8.0,
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Center(
                      child: Text(items[i], style: TextStyle(fontSize: 24.0)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
