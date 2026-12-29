import { Order } from '../../core/models/order.model';

// One place that decides what color an order status badge gets, so the
// dashboard's "recent orders" and the full Orders page can never disagree.
export function statusBadgeClass(status: Order['status']): string {
  switch (status) {
    case 'Pending': return 'badge badge-pending';
    case 'Confirmed': return 'badge badge-confirmed';
    case 'OutForDelivery': return 'badge badge-transit';
    case 'Delivered': return 'badge badge-delivered';
    case 'Cancelled': return 'badge badge-cancelled';
    default: return 'badge';
  }
}
