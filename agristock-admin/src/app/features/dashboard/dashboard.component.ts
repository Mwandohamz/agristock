import { ChangeDetectionStrategy, Component, OnInit, computed, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { Store } from '@ngrx/store';
import { ProductsActions } from '../../store/products/products.actions';
import { selectAllProducts } from '../../store/products/products.reducer';
import { OrderService } from '../../core/services/order.service';
import { CustomerService } from '../../core/services/customer.service';
import { Order } from '../../core/models/order.model';
import { Customer } from '../../core/models/customer.model';
import { statusBadgeClass } from '../orders/order-status.util';

// The landing page: a quick read of "is the business healthy right now" —
// stock levels, how many retailers are on the books, and what's moving.
// Pulls from the same store/services every other screen uses, so the
// numbers here can never drift from what Inventory/Customers/Orders show.
@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, RouterLink],
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.scss'],
})
export class DashboardComponent implements OnInit {
  private store = inject(Store);
  private orderService = inject(OrderService);
  private customerService = inject(CustomerService);

  protected readonly statusBadgeClass = statusBadgeClass;

  products = this.store.selectSignal(selectAllProducts);
  orders = signal<Order[]>([]);
  customers = signal<Customer[]>([]);
  loadingSecondary = signal(true);

  lowStockCount = computed(() => this.products().filter((p) => p.stockQuantity < 50).length);
  totalRevenue = computed(() => this.orders().reduce((sum, o) => sum + o.totalAmount, 0));
  ordersThisWeek = computed(() => {
    const cutoff = Date.now() - 7 * 24 * 60 * 60 * 1000;
    return this.orders().filter((o) => new Date(o.orderDate).getTime() >= cutoff).length;
  });
  recentOrders = computed(() =>
    [...this.orders()].sort((a, b) => +new Date(b.orderDate) - +new Date(a.orderDate)).slice(0, 5)
  );

  ngOnInit(): void {
    this.store.dispatch(ProductsActions.loadProducts());

    this.orderService.getAll().subscribe({
      next: (orders) => { this.orders.set(orders); this.loadingSecondary.set(false); },
      error: () => this.loadingSecondary.set(false),
    });
    this.customerService.getAll().subscribe({
      next: (customers) => this.customers.set(customers),
      error: () => {},
    });
  }
}
