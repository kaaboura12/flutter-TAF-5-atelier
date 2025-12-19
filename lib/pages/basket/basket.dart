import 'package:flutter/material.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';

import '../../entities/game.dart';
import 'element_info.dart';

class Basket extends StatefulWidget {
  const Basket({super.key});

  @override
  State<Basket> createState() => _BasketState();
}

class _BasketState extends State<Basket> {
  final List<Game> _games = [];
  late Future<bool> _loadedBasket;

  Future<bool> _loadBasket() async {
    _games.clear();
    List<Map<String, dynamic>> basketItems = await DatabaseHelper.instance.getAllBasketItems();
    
    for (var item in basketItems) {
      _games.add(Game.fromMap(item));
    }
    return true;
  }

  void _deleteItem(String id) async {
    await DatabaseHelper.instance.deleteBasketItem(id);
    setState(() {
      _loadedBasket = _loadBasket();
    });
  }

  int _calculateTotal() {
    return _games.fold(0, (sum, game) => sum + game.price);
  }

  @override
  void initState() {
    super.initState();
    _loadedBasket = _loadBasket();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _loadedBasket,
      builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
        if (snapshot.hasData) {
          return Column(
            children: [
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "Total : ${_calculateTotal()} TND",
                      textScaleFactor: 1.5,
                    ),
                  )
                ],
              ),
              Container(margin: const EdgeInsets.fromLTRB(20, 0, 20, 0), child: const Divider(color: Colors.red)),
              Expanded(
                child: _games.isEmpty
                    ? const Center(child: Text("Votre panier est vide"))
                    : ListView.builder(
                        itemCount: _games.length,
                        itemBuilder: (BuildContext context, int index) {
                          return ElementInfo(_games[index], onDelete: () {
                            _deleteItem(_games[index].id ?? _games[index].title);
                          });
                        })
              )
            ],
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}