
class Item {
  final int id;
  final String title;
  final String description;
  final int price;

  Item({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: json['price'],
    );
  }
}
