import 'package:flutter/material.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';

import '../../entities/game.dart';
import 'my_game_info.dart';

class MyGames extends StatefulWidget {
  const MyGames({super.key});

  @override
  State<MyGames> createState() => _MyGamesState();
}

class _MyGamesState extends State<MyGames> {
  final List<Game> _games = [];
  late Future<bool> _loadedLibrary;

  Future<bool> _loadLibrary() async {
    _games.clear();
    List<Map<String, dynamic>> libraryItems = await DatabaseHelper.instance.getAllLibraryItems();
    
    for (var item in libraryItems) {
      _games.add(Game.fromMap(item));
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _loadedLibrary = _loadLibrary();
  }

  void _refreshLibrary() {
    setState(() {
      _loadedLibrary = _loadLibrary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _loadedLibrary,
      builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
        if (snapshot.hasData) {
          if (_games.isEmpty) {
            return const Center(child: Text("Votre bibliothèque est vide"));
          }
          return GridView.builder(
            itemCount: _games.length,
            itemBuilder: (BuildContext context, int index) {
              return MyGameInfo(_games[index]);
            },
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
                mainAxisExtent: 120
            ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
