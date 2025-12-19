import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';

import '../basket/basket.dart';
import '../home/home.dart';
import '../library/my_games.dart';

class NavBottom extends StatefulWidget {
  const NavBottom({super.key});

  @override
  State<NavBottom> createState() => _NavBottomState();
}

class _NavBottomState extends State<NavBottom> {
  int _selectedIndex = 0;
  late List<Widget> _page;

  @override
  void initState() {
    super.initState();
    _page = [const Home(), const MyGames(), const Basket()];
  }

  Widget _getPage(int index) {
    // Recréer la page pour forcer le rafraîchissement
    switch (index) {
      case 0:
        return const Home();
      case 1:
        return const MyGames();
      case 2:
        return const Basket();
      default:
        return const Home();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("G-STORE ESPRIT"),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            AppBar(
              title: const Text("G-Store ESPRIT"),
              automaticallyImplyLeading: false,
            ),
            ListTile(
              title: const Text("Modifier profil"),
              leading: const Icon(Icons.edit),
              onTap: () {
                Navigator.pushNamed(context, "/home/updateUser");
              },
            ),
            ListTile(
                title: const Text("Navigation par onglets"),
                leading: const Icon(Icons.tab_outlined),
                onTap: () {
                  Navigator.pushReplacementNamed(context, "/navTab");
                }
            ),
            ListTile(
                title: const Text("Se déconnecter"),
                leading: const Icon(Icons.logout),
                onTap: () async {
                  SharedPreferences prefs = await SharedPreferences.getInstance();
                  String? userId = prefs.getString("userId");
                  
                  // Nettoyer SharedPreferences
                  await prefs.remove("userId");
                  
                  // Nettoyer SQLite (panier et bibliothèque)
                  if (userId != null) {
                    await DatabaseHelper.instance.clearBasket();
                    // Note: On peut aussi supprimer l'utilisateur si nécessaire
                    // await DatabaseHelper.instance.deleteUser(userId);
                  }
                  
                  print("Déconnexion: userId supprimé de SharedPreferences");
                  print("Panier et bibliothèque nettoyés dans SQLite");
                  
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, "/signin");
                  }
                }
            )
          ],
        ),
      ),
      body: _getPage(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: "Store",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: "Bibliothèque",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_basket),
            label: "Panier",
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
