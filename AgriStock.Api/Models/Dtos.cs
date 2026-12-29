namespace AgriStock.Api.Models;

// Shapes used only for API requests/responses (not stored directly in the DB).
// Keeping these separate from the EF models is what lets the API's "public face"
// stay stable even if the database tables change shape later.

public record ProductDto(int Id, string Name, string Sku, string Category, decimal UnitPrice, int StockQuantity, string Unit);

public record CreateProductRequest(string Name, string Sku, string Category, decimal UnitPrice, int StockQuantity, string Unit);

public record CreateOrderItemRequest(int ProductId, int Quantity);

public record CreateOrderRequest(int CustomerId, List<CreateOrderItemRequest> Items, string? PaymentMethod = null);

public record OrderItemDto(int ProductId, string ProductName, int Quantity, decimal UnitPriceAtOrderTime, decimal LineTotal);

public record OrderDto(int Id, int CustomerId, string CustomerName, DateTime OrderDate, string Status, decimal TotalAmount, string PaymentMethod, List<OrderItemDto> Items);
