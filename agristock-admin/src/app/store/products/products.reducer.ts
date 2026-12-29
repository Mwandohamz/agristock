import { createFeature, createReducer, on } from '@ngrx/store';
import { Product } from '../../core/models/product.model';
import { ProductsActions } from './products.actions';

export interface ProductsState {
  items: Product[];
  loading: boolean;
  error: string | null;
}

const initialState: ProductsState = {
  items: [],
  loading: false,
  error: null,
};

// The single source of truth for "what products does the app currently know about".
// Every screen that shows product data reads from here — never from its own local copy —
// so the stock count on the dashboard and the stock count on the order screen can never disagree.
export const productsFeature = createFeature({
  name: 'products',
  reducer: createReducer(
    initialState,
    on(ProductsActions.loadProducts, (state) => ({ ...state, loading: true, error: null })),
    on(ProductsActions.loadProductsSuccess, (state, { products }) => ({
      ...state,
      items: products,
      loading: false,
    })),
    on(ProductsActions.loadProductsFailure, (state, { error }) => ({
      ...state,
      loading: false,
      error,
    })),
  ),
});

export const {
  name: productsFeatureKey,
  reducer: productsReducer,
  selectItems: selectAllProducts,
  selectLoading: selectProductsLoading,
  selectError: selectProductsError,
} = productsFeature;
