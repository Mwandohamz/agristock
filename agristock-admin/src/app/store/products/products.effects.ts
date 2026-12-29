import { Injectable, inject } from '@angular/core';
import { Actions, createEffect, ofType } from '@ngrx/effects';
import { catchError, map, mergeMap, of } from 'rxjs';
import { ProductService } from '../../core/services/product.service';
import { ProductsActions } from './products.actions';

// Effects are where side effects (talking to the API) live, kept out of components
// and out of the reducer (which must stay a "pure" function of state + action).
// Flow: component dispatches loadProducts -> this effect calls the API ->
// dispatches loadProductsSuccess/Failure -> the reducer above updates the store ->
// any component reading the selector re-renders automatically.
@Injectable()
export class ProductsEffects {
  private actions$ = inject(Actions);
  private productService = inject(ProductService);

  loadProducts$ = createEffect(() =>
    this.actions$.pipe(
      ofType(ProductsActions.loadProducts),
      mergeMap(() =>
        this.productService.getAll().pipe(
          map((products) => ProductsActions.loadProductsSuccess({ products })),
          catchError((error) =>
            of(ProductsActions.loadProductsFailure({ error: error?.message ?? 'Failed to load products' }))
          )
        )
      )
    )
  );
}
