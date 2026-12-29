import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/cart_item.dart';
import '../../models/product.dart';
import 'cart_state.dart';

// A Cubit, not a full Bloc — deliberately, and for the same reason the
// Angular admin's Orders screen uses a plain signal instead of NgRx: the
// cart is pure local state with no API calls of its own, so there's no
// asynchronous flow worth modelling as events. ProductsBloc (full Bloc, see
// ../products) is for data that comes from the network; CartCubit is for
// data that only ever changes because of a tap on this screen.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState([]));

  void add(Product product, {int quantity = 1}) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + quantity);
    } else {
      items.add(CartItem(product: product, quantity: quantity));
    }
    emit(CartState(items));
  }

  void updateQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      remove(productId);
      return;
    }
    final items = state.items
        .map((i) => i.product.id == productId ? i.copyWith(quantity: quantity) : i)
        .toList();
    emit(CartState(items));
  }

  void remove(int productId) {
    emit(CartState(state.items.where((i) => i.product.id != productId).toList()));
  }

  void clear() => emit(const CartState([]));
}
