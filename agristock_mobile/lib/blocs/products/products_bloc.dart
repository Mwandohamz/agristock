import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import 'products_event.dart';
import 'products_state.dart';

// Flow: UI calls add(LoadProducts()) -> this handler calls the API ->
// emits ProductsLoaded/ProductsError -> BlocBuilder in the UI rebuilds automatically.
// Demo customer ID 1 ("Kafubu Retailers Ltd", seeded in the API) stands in for
// whichever retailer is logged into the app.
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ApiService _api;
  static const _demoCustomerId = 1;

  ProductsBloc(this._api) : super(ProductsLoading()) {
    on<LoadProducts>(_onLoadProducts);
    on<PlaceOrder>(_onPlaceOrder);
  }

  Future<void> _onLoadProducts(LoadProducts event, Emitter<ProductsState> emit) async {
    emit(ProductsLoading());
    try {
      final products = await _api.getProducts();
      emit(ProductsLoaded(products));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onPlaceOrder(PlaceOrder event, Emitter<ProductsState> emit) async {
    try {
      final result = await _api.placeOrder(
        customerId: _demoCustomerId,
        productId: event.productId,
        quantity: event.quantity,
      );
      final refreshed = await _api.getProducts(); // stock just changed on the server — reload it
      emit(ProductsLoaded(
        refreshed,
        orderMessage: 'Order #${result.id} placed — total ZMW ${result.totalAmount.toStringAsFixed(2)}',
      ));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }
}
