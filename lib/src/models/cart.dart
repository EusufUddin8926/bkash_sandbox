import 'package:flutter/foundation.dart';
import 'product.dart';

class Cart {
  // Singleton pattern
  static final Cart _instance = Cart._internal();
  factory Cart() => _instance;
  Cart._internal();

  final ValueNotifier<List<Product>> itemsNotifier = ValueNotifier([]);

  List<Product> get items => itemsNotifier.value;

  void addProduct(Product product) {
    itemsNotifier.value = [...itemsNotifier.value, product];
  }

  void removeProduct(Product product) {
    final list = List<Product>.from(itemsNotifier.value);
    list.remove(product);
    itemsNotifier.value = list;
  }

  void clear() {
    itemsNotifier.value = [];
  }

  double get totalPrice {
    return items.fold(0, (sum, item) => sum + item.price);
  }
}
