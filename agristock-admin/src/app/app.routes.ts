import { Routes } from '@angular/router';
import { DashboardComponent } from './features/dashboard/dashboard.component';
import { ProductsListComponent } from './features/products/products-list.component';
import { CustomersListComponent } from './features/customers/customers-list.component';
import { OrdersListComponent } from './features/orders/orders-list.component';

export const routes: Routes = [
  { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'products', component: ProductsListComponent },
  { path: 'customers', component: CustomersListComponent },
  { path: 'orders', component: OrdersListComponent },
];
