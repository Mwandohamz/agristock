import { createActionGroup, emptyProps, props } from '@ngrx/store';
import { Product } from '../../core/models/product.model';

// Every way the Products feature of the app can change: these are the only
// "entry points" into the products slice of state. Components never mutate
// state directly — they dispatch one of these, and the reducer below decides
// what that means for the data.
export const ProductsActions = createActionGroup({
  source: 'Products',
  events: {
    'Load Products': emptyProps(),
    'Load Products Success': props<{ products: Product[] }>(),
    'Load Products Failure': props<{ error: string }>(),
  }
});
