// Mirrors the API's ProductDto (see AgriStock.Api/Models/Dtos.cs) exactly.
// Keeping the shape identical on both sides means no mapping layer is needed.
export interface Product {
  id: number;
  name: string;
  sku: string;
  category: string;
  unitPrice: number;
  stockQuantity: number;
  unit: string;
}

export type CreateProductRequest = Omit<Product, 'id'>;
