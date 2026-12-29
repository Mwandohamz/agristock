import 'package:equatable/equatable.dart';

// Every way the Products screen can ask the Bloc to do something — the Bloc
// equivalent of NgRX actions. The UI only ever adds one of these; it never
// touches the API or decides what the result means.
abstract class ProductsEvent extends Equatable {
  const ProductsEvent();
  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductsEvent {
  const LoadProducts();
}

class PlaceOrder extends ProductsEvent {
  final int productId;
  final int quantity;
  const PlaceOrder({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}
