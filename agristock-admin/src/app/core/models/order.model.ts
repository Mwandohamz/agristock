export interface OrderItem {
  productId: number;
  productName: string;
  quantity: number;
  unitPriceAtOrderTime: number;
  lineTotal: number;
}

export interface Order {
  id: number;
  customerId: number;
  customerName: string;
  orderDate: string;
  status: 'Pending' | 'Confirmed' | 'OutForDelivery' | 'Delivered' | 'Cancelled';
  totalAmount: number;
  paymentMethod: string;
  items: OrderItem[];
}
