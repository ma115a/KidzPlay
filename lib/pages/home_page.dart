import 'package:flutter/material.dart';
import 'package:kidz_play/models/game_info.dart';




class HomePage extends StatelessWidget {
  HomePage({super.key});


  final List<GameInfo> games = [

    GameInfo(title: 'Tic-Tac-Toe', description: 'Tic-Tac-Toe description', icon: Icons.close, color: Colors.blue)
  ];




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
           title: const Text('KidzPlay', style: TextStyle(fontWeight: FontWeight.bold, backgroundColor: Colors.blue),),
           backgroundColor: Colors.green,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {},
              )
            ],
          ),
        ],

      ),
    );
  }
}