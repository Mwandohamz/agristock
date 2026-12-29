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
            new Product { Id = 3, Name = "Medium Eggs - Crate of 360", Sku = "EGG-M-360", Category = "Eggs", UnitPrice = 480.00m, StockQuantity = 120, Unit = "crate" }
        );

        modelBuilder.Entity<Customer>().HasData(
            new Customer { Id = 1, Name = "Kafubu Retailers Ltd", Phone = "0977000001", Location = "Luanshya" },
            new Customer { Id = 2, Name = "Baluba Fresh Mart", Phone = "0977000002", Location = "Luanshya" }
        );
    }
}
