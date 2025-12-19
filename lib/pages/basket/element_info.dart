import 'package:flutter/material.dart';

import '../../entities/game.dart';

class ElementInfo extends StatelessWidget {
  final Game _game;
  final VoidCallback? onDelete;

  const ElementInfo(this._game, {super.key, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Card(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: onDelete,
              child: const Icon(
                Icons.restore_from_trash_rounded,
                size: 50,
                color: Colors.red,
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: _game.image.startsWith('http')
                  ? Image.network(_game.image, width: 155, height: 58, fit: BoxFit.cover)
                  : Image.asset(_game.image, width: 155, height: 58),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _game.title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "${_game.price} TND",
                    textScaleFactor: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
