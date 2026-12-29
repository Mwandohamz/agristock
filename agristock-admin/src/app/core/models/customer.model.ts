// Mirrors the API's Customer model (see AgriStock.Api/Models/Customer.cs).
export interface Customer {
  id: number;
  name: string;
  phone: string;
  email?: string | null;
  location: string;
}
