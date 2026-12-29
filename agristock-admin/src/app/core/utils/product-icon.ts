import { Product } from '../models/product.model';

// Maps a product to one of the small original icon illustrations in
// public/images/products/ — picked by keyword/unit, not stored per-row in the
// DB, so adding a new product never means remembering to also set an image.
export function productIconPath(product: Pick<Product, 'name' | 'unit'>): string {
  const name = product.name.toLowerCase();
  if (name.includes('liquid')) return '/images/products/egg-liquid.png';
  if (name.includes('powder')) return '/images/products/egg-powder.png';
  if (product.unit === 'crate') return '/images/products/egg-crate.png';
  if (product.unit === 'tray') return '/images/products/egg-tray.png';
  return '/images/products/egg-generic.png';
}
