namespace AgriStock.Api.Models;

public enum OrderStatus
{
    Pending,
    Confirmed,
    OutForDelivery,
    Delivered,
    Cancelled
}

// A customer's order — placed from the mobile app, managed from the web admin.
public class Order
{
    public int Id { get; set; }

    public int CustomerId { get; set; }
    public Customer? Customer { get; set; }

    public DateTime OrderDate { get; set; } = DateTime.UtcNow;
    public OrderStatus Status { get; set; } = OrderStatus.Pending;
    public decimal TotalAmount { get; set; }

    public List<OrderItem> Items { get; set; } = new();
}
