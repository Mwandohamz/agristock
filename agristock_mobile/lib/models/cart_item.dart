import 'product.dart';

// A line in the retailer's in-progress cart — local-only until checkout
// turns it into a real order via ApiService.placeOrder.
class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  double get lineTotal => product.unitPrice * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}
