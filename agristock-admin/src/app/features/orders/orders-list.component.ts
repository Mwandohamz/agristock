import { ChangeDetectionStrategy, Component, OnInit, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { OrderService } from '../../core/services/order.service';
import { Order } from '../../core/models/order.model';

// Orders is kept deliberately simple (service + signal, no NgRx) to show both
// patterns side by side: Products demonstrates the full NgRx store for data that's
// read in many places; Orders shows a lighter approach that's perfectly fine for a
// single screen. The Products pattern is what scales out as more features are added.
@Component({
  selector: 'app-orders-list',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <section class="panel">
      <h2>Orders</h2>
      @if (loading()) {
        <p>Loading orders…</p>
      } @else {
        <table>
          <thead>
            <tr><th>#</th><th>Customer</th><th>Date</th><th>Status</th><th>Total (ZMW)</th></tr>
          </thead>
          <tbody>
            @for (o of orders(); track o.id) {
              <tr>
                <td>{{ o.id }}</td>
                <td>{{ o.customerName }}</td>
                <td>{{ o.orderDate | date: 'medium' }}</td>
                <td><span class="badge">{{ o.status }}</span></td>
                <td>{{ o.totalAmount | number: '1.2-2' }}</td>
              </tr>
            }
          </tbody>
        </table>
      }
    </section>
  `,
  styles: [`
    .panel { padding: 1.5rem; font-family: system-ui, sans-serif; }
    table { width: 100%; border-collapse: collapse; margin-top: 1rem; }
    th, td { text-align: left; padding: 0.5rem 0.75rem; border-bottom: 1px solid #e2e2e2; }
    .badge { background: #eef5ee; color: #2a7d2a; padding: 0.2rem 0.6rem; border-radius: 999px; font-size: 0.85rem; }
  `]
})
export class OrdersListComponent implements OnInit {
  private orderService = inject(OrderService);

  orders = signal<Order[]>([]);
  loading = signal(true);

  ngOnInit(): void {
    this.orderService.getAll().subscribe({
      next: (orders) => { this.orders.set(orders); this.loading.set(false); },
      error: () => { this.loading.set(false); }
    });
  }
}
