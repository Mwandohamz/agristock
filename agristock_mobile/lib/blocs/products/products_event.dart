import 'package:equatable/equatable.dart';

// The catalog Bloc now only loads products — placing an order moved to the
// Cart/Checkout flow (see ../cart and ../../screens/checkout_screen.dart),
// since a real checkout needs to send a whole cart, not one product at a time.
abstract class ProductsEvent extends Equatable {
  const ProductsEvent();
  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductsEvent {
  const LoadProducts();
}
