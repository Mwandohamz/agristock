import { Routes } from '@angular/router';
import { ProductsListComponent } from './features/products/products-list.component';
import { OrdersListComponent } from './features/orders/orders-list.component';

export const routes: Routes = [
  { path: '', redirectTo: 'products', pathMatch: 'full' },
  { path: 'products', component: ProductsListComponent },
  { path: 'orders', component: OrdersListComponent },
];
