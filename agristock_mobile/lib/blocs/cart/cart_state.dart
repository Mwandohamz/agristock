import '../../models/cart_item.dart';

// Everything the Cart tab and the Checkout screen need to render.
class CartState {
  final List<CartItem> items;
  const CartState(this.items);

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.lineTotal);
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => items.isEmpty;
}
