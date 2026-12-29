using Microsoft.EntityFrameworkCore;
using AgriStock.Api.Models;

namespace AgriStock.Api.Data;

// The single source of truth for talking to the database.
// EF Core turns these DbSet properties into real SQLite tables.
public class AgriStockDbContext : DbContext
{
    public AgriStockDbContext(DbContextOptions<AgriStockDbContext> options) : base(options) { }

    public DbSet<Product> Products => Set<Product>();
    public DbSet<Customer> Customers => Set<Customer>();
    public DbSet<Order> Orders => Set<Order>();
    public DbSet<OrderItem> OrderItems => Set<OrderItem>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Order>()
            .HasMany(o => o.Items)
            .WithOne(i => i.Order)
            .HasForeignKey(i => i.OrderId);

        modelBuilder.Entity<Product>().HasData(
            new Product { Id = 1, Name = "Large Eggs - Tray of 30", Sku = "EGG-L-30", Category = "Eggs", UnitPrice = 45.00m, StockQuantity = 500, Unit = "tray" },
            new Product { Id = 2, Name = "Jumbo Eggs - Tray of 30", Sku = "EGG-J-30", Category = "Eggs", UnitPrice = 55.00m, StockQuantity = 300, Unit = "tray" },
            new Product { Id = 3, Name = "Medium Eggs - Crate of 360", Sku = "EGG-M-360", Category = "Eggs", UnitPrice = 480.00m, StockQuantity = 120, Unit = "crate" },
            new Product { Id = 4, Name = "Liquid Whole Egg - 1L Pouch", Sku = "EGG-LIQ-1L", Category = "Processed", UnitPrice = 38.00m, StockQuantity = 200, Unit = "pouch" },
            new Product { Id = 5, Name = "Egg Powder - 1kg Pack", Sku = "EGG-PWD-1KG", Category = "Processed", UnitPrice = 165.00m, StockQuantity = 80, Unit = "pack" }
        );

        modelBuilder.Entity<Customer>().HasData(
            new Customer { Id = 1, Name = "Kafubu Retailers Ltd", Phone = "0977000001", Location = "Luanshya" },
            new Customer { Id = 2, Name = "Baluba Fresh Mart", Phone = "0977000002", Location = "Luanshya" },
            new Customer { Id = 3, Name = "Chambishi Grocers", Phone = "0977000003", Location = "Kitwe" }
        );

        // A few historical demo orders, so the admin's dashboard and Orders list
        // look like a real, already-running business from the very first load —
        // not just an empty shell waiting for the live mobile demo.
        modelBuilder.Entity<Order>().HasData(
            new Order { Id = 1, CustomerId = 1, OrderDate = new DateTime(2026, 12, 20, 9, 15, 0, DateTimeKind.Utc), Status = OrderStatus.Delivered, TotalAmount = 725.00m, PaymentMethod = "MTN Mobile Money" },
            new Order { Id = 2, CustomerId = 2, OrderDate = new DateTime(2026, 12, 24, 13, 40, 0, DateTimeKind.Utc), Status = OrderStatus.OutForDelivery, TotalAmount = 960.00m, PaymentMethod = "Airtel Money" },
            new Order { Id = 3, CustomerId = 3, OrderDate = new DateTime(2026, 12, 27, 16, 5, 0, DateTimeKind.Utc), Status = OrderStatus.Pending, TotalAmount = 760.00m, PaymentMethod = "Card" }
        );

        modelBuilder.Entity<OrderItem>().HasData(
            new OrderItem { Id = 1, OrderId = 1, ProductId = 1, Quantity = 10, UnitPriceAtOrderTime = 45.00m },
            new OrderItem { Id = 2, OrderId = 1, ProductId = 2, Quantity = 5, UnitPriceAtOrderTime = 55.00m },
            new OrderItem { Id = 3, OrderId = 2, ProductId = 3, Quantity = 2, UnitPriceAtOrderTime = 480.00m },
            new OrderItem { Id = 4, OrderId = 3, ProductId = 4, Quantity = 20, UnitPriceAtOrderTime = 38.00m }
        );
    }
}
