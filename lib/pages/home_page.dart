import 'package:flutter/material.dart';
import 'package:kidz_play/models/game_info.dart';




class HomePage extends StatelessWidget {
  HomePage({super.key});


  final List<GameInfo> games = [

    GameInfo(title: 'Dots & Boxes', description: 'Aaaaaaaa aaaaaaaaa', icon: Icons.grid_4x4, color: Colors.orange),
    GameInfo(title: 'Tic-Tac-Toe', description: 'Quick Logic Game', icon: Icons.close, color: Colors.blue),
    GameInfo(title: 'Memory Match', description: 'Visual Memory Game', icon: Icons.amp_stories, color: Colors.purple),
    GameInfo(title: 'Retro Snake', description: 'Reflexes & Skill Game', icon: Icons.gesture, color: Colors.green),
    GameInfo(title: 'Simon Says', description: 'Rythmic Memory Game', icon: Icons.touch_app, color: Colors.red)
  ];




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
            title: const Text('TODO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 42 ),),
            // flexibleSpace: FlexibleSpaceBar(
            //   title: const Text('KidzPlay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32 ),),
            //   titlePadding: EdgeInsetsDirectional.only(start: 20, bottom: 50),

            // ),
            shape: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 2.0
              )
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {},
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Theme.of(context).colorScheme.onInverseSurface,
                  padding: const EdgeInsets.all(10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(12)
                  )

                ),
              ),
                const SizedBox(width: 20),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 500,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.5
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                    final game = games[index];
                    return Hero(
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
                                      borderRadius: BorderRadius.circular(12)
                                    ),
                                    child: Icon(game.icon,size:42, color: Colors.white),
                                  ),
                                  //spacer
                                  const SizedBox(height: 16),
                                  //game title
                                  Text(
                                    game.title,
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                  //spacer
                                  const SizedBox(height: 32),
                                  // Text(
                                  //   game.description,
                                  //   style: TextStyle(
                                  //     fontSize: 14, 
                                  //     color: Theme.of(context).colorScheme.onSurfaceVariant
                                  //     )
                                  // )
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        showGeneralDialog(
                                          context: context, 
                                          barrierDismissible: true,
                                          barrierLabel: '',
                                          transitionDuration: const Duration(milliseconds: 400),
                                          transitionBuilder: ( context,  anim1,  anim2, child) {
                                            final curvedValue = Curves.easeInOutBack.transform(anim1.value) - 1.0;
                                    
                                            return Transform(transform: Matrix4.translationValues(0.0, curvedValue * 100, 0.0), child: Opacity(opacity: anim1.value, child: child));
                                          },
                                          pageBuilder: (context, anim1, anim2) {
                                            return AlertDialog(
                                              title: Text('${game.title} Information'),
                                              content: Text(game.description),
                                              actions: [
                                                Center(child: FilledButton.icon(onPressed: () { Navigator.pop(context);}, icon: Icon(Icons.cancel_outlined), label: Text('Close')))
                                              ],
                                            );
                                          }
                                          );
                                      }, 
                                      icon: const Icon(Icons.info),
                                      label: const Text('Info'),
                                      ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () {}, 
                                        icon: Icon(Icons.play_circle_fill),
                                        label: const Text('Play'),
                                        ),
                                    )

                                    ],
                                  ),
                                  
                              ],
                              ),
                            ),
                            Positioned(
                              top:-10,
                              right: -8,
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: game.color.withValues(alpha: 0.14),
                                  shape: BoxShape.circle
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 80,
                              left: -25,
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: game.color.withValues(alpha: 0.20),
                                  shape: BoxShape.circle
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 60,
                              right: -25,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: game.color.withValues(alpha: 0.20),
                                  shape: BoxShape.circle
                                ),
                              ),
                            )
                          ]
                        ),
                      )
                      );
                },
                childCount: games.length
              ), 
              ),
            )
        ],

      ),
    );
  }
}