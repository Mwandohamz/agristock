import { ChangeDetectionStrategy, Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Store } from '@ngrx/store';
import { ProductsActions } from '../../store/products/products.actions';
import { selectAllProducts, selectProductsLoading } from '../../store/products/products.reducer';
import { productIconPath } from '../../core/utils/product-icon';

@Component({
  selector: 'app-products-list',
  standalone: true,
  imports: [CommonModule],
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './products-list.component.html',
  styleUrls: ['./products-list.component.scss'],
})
export class ProductsListComponent implements OnInit {
  private store = inject(Store);

  protected readonly productIconPath = productIconPath;

  products = this.store.selectSignal(selectAllProducts);
  loading = this.store.selectSignal(selectProductsLoading);

  // Component stays "dumb": it dispatches an action and reads a selector.
  // It has no idea the data comes from an HTTP call — that's the Effect's job.
  ngOnInit(): void {
    this.store.dispatch(ProductsActions.loadProducts());
  }

  stockLevel(stock: number): 'low' | 'medium' | 'good' {
    if (stock < 50) return 'low';
    if (stock < 150) return 'medium';
    return 'good';
  }
}
