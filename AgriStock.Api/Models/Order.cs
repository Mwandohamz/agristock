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

    // How the retailer paid — chosen on the mobile app's checkout screen.
    // A demo flow (no real payment gateway is wired up), but the choice is stored
    // for real, so the admin's Orders list shows exactly what was selected.
    public string PaymentMethod { get; set; } = "Cash on Delivery";

    public List<OrderItem> Items { get; set; } = new();
}
