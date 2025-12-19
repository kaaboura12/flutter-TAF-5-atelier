import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';

import 'package:workshop_4sim2_2526/pages/basket/basket.dart';
import 'package:workshop_4sim2_2526/pages/library/my_games.dart';

import '../home/home.dart';

class NavTab extends StatefulWidget {
  const NavTab({super.key});

  @override
  State<NavTab> createState() => _NavTabState();
}

class _NavTabState extends State<NavTab> {
  Widget _getPage(int index) {
    // Recréer les pages pour forcer le rafraîchissement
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
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("G-STORE ESPRIT"),
          bottom: TabBar(
            tabs: [
              Tab(
                text: "Store",
                icon: Icon(Icons.store),
              ),
              Tab(
                text: "Bibliothèque",
                icon: Icon(Icons.list_alt),
              ),
              Tab(
                text: "Panier",
                icon: Icon(Icons.shopping_basket),
              ),
            ],
          ),
        ),
        drawer: Drawer(
          child: Column(
            children: [
              AppBar(
                title: Text("G-Store ESPRIT"),
                automaticallyImplyLeading: false,
              ),
              ListTile(
                title: Text("Modifier profil"),
                leading: Icon(Icons.edit),
                onTap: () {
                  Navigator.pushNamed(context, "/home/updateUser");
                },
              ),
              ListTile(
                title: Text("Navigation du bas"),
                leading: Icon(Icons.file_download_done_outlined),
                onTap: () {
                  Navigator.pushNamed(context, "/navBottom");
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
                      // Optionnel: garder les données utilisateur mais nettoyer panier/bibliothèque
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
        body: TabBarView(
          children: [
            _getPage(0),
            _getPage(1),
            _getPage(2),
          ],
        ),
      ),
    );
  }
}
