import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import 'products_event.dart';
import 'products_state.dart';

// Flow: UI calls add(LoadProducts()) -> this handler calls the API ->
// emits ProductsLoaded/ProductsError -> BlocBuilder in the UI rebuilds automatically.
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ApiService _api;

  ProductsBloc(this._api) : super(ProductsLoading()) {
    on<LoadProducts>(_onLoadProducts);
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
}
