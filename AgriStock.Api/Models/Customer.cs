namespace AgriStock.Api.Models;

// A retailer/customer who buys stock through the mobile app.
public class Customer
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? Email { get; set; }
    public string Location { get; set; } = string.Empty; // town/depot area
}
