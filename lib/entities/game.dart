class Game {
  final String? id;
  final String title;
  final String description;
  final String image;
  final int price;
  final int quantity;

  Game(this.title, this.description, this.image, this.price, this.quantity, {this.id});

  Map<String, dynamic> toMap() {
    return {
      '_id': id ?? title, // Utiliser title comme ID si pas d'ID fourni
      'title': title,
      'description': description,
      'image': image,
      'price': price,
      'quantity': quantity,
    };
  }

  factory Game.fromMap(Map<String, dynamic> map) {
    return Game(
      map['title'] ?? '',
      map['description'] ?? '',
      map['image'] ?? '',
      map['price'] ?? 0,
      map['quantity'] ?? 0,
      id: map['_id'],
    );
  }

  @override
  String toString() {
    return 'Game{id: $id, title: $title, description: $description, image: $image, price: $price, quantity: $quantity}';
  }
}