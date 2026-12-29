import { ChangeDetectionStrategy, Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Store } from '@ngrx/store';
import { ProductsActions } from '../../store/products/products.actions';
import { selectAllProducts, selectProductsLoading } from '../../store/products/products.reducer';

@Component({
  selector: 'app-products-list',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <section class="panel">
      <h2>Inventory</h2>

      @if (loading()) {
        <p>Loading stock levels…</p>
      } @else {
        <table>
          <thead>
            <tr>
              <th>SKU</th><th>Name</th><th>Category</th>
              <th>Unit price (ZMW)</th><th>Stock</th><th>Unit</th>
            </tr>
          </thead>
          <tbody>
            @for (p of products(); track p.id) {
              <tr [class.low-stock]="p.stockQuantity < 50">
                <td>{{ p.sku }}</td>
                <td>{{ p.name }}</td>
                <td>{{ p.category }}</td>
                <td>{{ p.unitPrice | number: '1.2-2' }}</td>
                <td>{{ p.stockQuantity }}</td>
                <td>{{ p.unit }}</td>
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
    tr.low-stock td { color: #b02a2a; font-weight: 600; }
  `]
})
export class ProductsListComponent implements OnInit {
  private store = inject(Store);

  products = this.store.selectSignal(selectAllProducts);
  loading = this.store.selectSignal(selectProductsLoading);

  // Component stays "dumb": it dispatches an action and reads a selector.
  // It has no idea the data comes from an HTTP call — that's the Effect's job.
  ngOnInit(): void {
    this.store.dispatch(ProductsActions.loadProducts());
  }
}
