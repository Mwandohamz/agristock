import 'package:equatable/equatable.dart';
import '../../models/product.dart';

// Every possible state the Products screen can be in — the UI just renders
// whichever one it currently sees, never figures out "what's happening" itself.
abstract class ProductsState extends Equatable {
  const ProductsState();
  @override
  List<Object?> get props => [];
}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final String? orderMessage; // set briefly after a successful order, to drive a confirmation banner
  const ProductsLoaded(this.products, {this.orderMessage});

  @override
  List<Object?> get props => [products, orderMessage];
}

class ProductsError extends ProductsState {
  final String message;
  const ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}
