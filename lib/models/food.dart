class Food {
  final String id;
  final String name;
  final double price;
  final String imageUrl;

  Food({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
  });

  factory Food.fromJson(Map<dynamic, dynamic> json, String id) {
    final name = (json['name'] ?? '') as String;
    final priceVal = json['price'];
    double price;
    if (priceVal is num) {
      price = priceVal.toDouble();
    } else if (priceVal is String) {
      price = double.tryParse(priceVal) ?? 0.0;
    } else {
      price = 0.0;
    }
    final imageUrl = (json['imageUrl'] ?? '') as String;
    return Food(id: id, name: name, price: price, imageUrl: imageUrl);
  }
}
