import 'package:flutter/foundation.dart';
import 'food.dart';

class CartItem {
  final Food food;
  int quantity;

  CartItem({required this.food, this.quantity = 1});

  double get total => food.price * quantity;
}

class Cart extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => Map.unmodifiable(_items);

  int get itemCount => _items.values.fold(0, (s, it) => s + it.quantity);

  double get totalPrice => _items.values.fold(0.0, (s, it) => s + it.total);

  void addItem(Food food) {
    final id = food.id;
    if (_items.containsKey(id)) {
      _items[id]!.quantity += 1;
    } else {
      _items[id] = CartItem(food: food, quantity: 1);
    }
    notifyListeners();
  }

  void removeSingle(String id) {
    if (!_items.containsKey(id)) return;
    final item = _items[id]!;
    if (item.quantity > 1) {
      item.quantity -= 1;
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void removeAll(String id) {
    if (_items.containsKey(id)) {
      _items.remove(id);
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

// Create a single shared cart instance for simple apps
final Cart cart = Cart();
