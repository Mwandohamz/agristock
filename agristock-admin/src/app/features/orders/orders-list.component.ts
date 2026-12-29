import { ChangeDetectionStrategy, Component, OnInit, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { OrderService } from '../../core/services/order.service';
import { Order } from '../../core/models/order.model';
import { statusBadgeClass } from './order-status.util';
import { paymentChipClass } from '../../core/utils/payment-method.util';

// Orders is kept deliberately simple (service + signal, no NgRx) to show both
// patterns side by side: Products demonstrates the full NgRx store for data that's
// read in many places; Orders shows a lighter approach that's perfectly fine for a
// single screen. The Products pattern is what scales out as more features are added.
@Component({
  selector: 'app-orders-list',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './orders-list.component.html',
  styleUrls: ['./orders-list.component.scss'],
})
export class OrdersListComponent implements OnInit {
  private orderService = inject(OrderService);

  protected readonly statusBadgeClass = statusBadgeClass;
  protected readonly paymentChipClass = paymentChipClass;

  orders = signal<Order[]>([]);
  loading = signal(true);
  expanded = signal<number | null>(null);

  ngOnInit(): void {
    this.orderService.getAll().subscribe({
      next: (orders) => { this.orders.set(orders); this.loading.set(false); },
      error: () => { this.loading.set(false); }
    });
  }

  toggle(orderId: number): void {
    this.expanded.set(this.expanded() === orderId ? null : orderId);
  }
}
