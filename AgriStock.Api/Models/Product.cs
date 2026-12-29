namespace AgriStock.Api.Models;

// A single product in the catalogue (e.g. "Large Eggs - Tray of 30").
public class Product
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Sku { get; set; } = string.Empty;      // short stock code, e.g. "EGG-L-30"
    public string Category { get; set; } = string.Empty; // e.g. "Eggs", "Poultry"
    public decimal UnitPrice { get; set; }
    public int StockQuantity { get; set; }
    public string Unit { get; set; } = "unit";            // e.g. "tray", "crate", "kg"
}
