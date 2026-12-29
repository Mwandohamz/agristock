namespace AgriStock.Api.Models;

// One product line inside an order (e.g. "3 trays of Large Eggs").
public class OrderItem
{
    public int Id { get; set; }

    public int OrderId { get; set; }
    public Order? Order { get; set; }

    public int ProductId { get; set; }
    public Product? Product { get; set; }

    public int Quantity { get; set; }
    public decimal UnitPriceAtOrderTime { get; set; } // price snapshot, in case the product price changes later
}
