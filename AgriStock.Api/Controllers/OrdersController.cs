using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AgriStock.Api.Data;
using AgriStock.Api.Models;

namespace AgriStock.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OrdersController : ControllerBase
{
    private readonly AgriStockDbContext _db;
    public OrdersController(AgriStockDbContext db) => _db = db;

    // GET /api/orders -> the admin's order list / the "order history" screen on mobile
    [HttpGet]
    public async Task<ActionResult<IEnumerable<OrderDto>>> GetAll()
    {
        var orders = await _db.Orders
            .Include(o => o.Customer)
            .Include(o => o.Items).ThenInclude(i => i.Product)
            .OrderByDescending(o => o.OrderDate)
            .ToListAsync();

        return Ok(orders.Select(ToDto));
    }

    // GET /api/orders/5 -> a single order's detail (used by the "order status" screen)
    [HttpGet("{id:int}")]
    public async Task<ActionResult<OrderDto>> GetById(int id)
    {
        var order = await _db.Orders
            .Include(o => o.Customer)
            .Include(o => o.Items).ThenInclude(i => i.Product)
            .FirstOrDefaultAsync(o => o.Id == id);

        if (order is null) return NotFound();
        return Ok(ToDto(order));
    }

    // POST /api/orders -> the main business transaction: a retailer places an order from the Flutter app.
    // This is the one endpoint with real logic: it checks stock, snapshots the price, and reduces stock —
    // all inside one database transaction so a half-finished order can never be saved.
    [HttpPost]
    public async Task<ActionResult<OrderDto>> Create(CreateOrderRequest request)
    {
        if (request.Items is null || request.Items.Count == 0)
            return BadRequest("An order needs at least one item.");

        var customer = await _db.Customers.FindAsync(request.CustomerId);
        if (customer is null) return BadRequest($"Customer {request.CustomerId} does not exist.");

        using var transaction = await _db.Database.BeginTransactionAsync();

        var order = new Order
        {
            CustomerId = request.CustomerId,
            Status = OrderStatus.Pending,
            PaymentMethod = string.IsNullOrWhiteSpace(request.PaymentMethod) ? "Cash on Delivery" : request.PaymentMethod
        };
        decimal total = 0;

        foreach (var line in request.Items)
        {
            var product = await _db.Products.FindAsync(line.ProductId);
            if (product is null) return BadRequest($"Product {line.ProductId} does not exist.");
            if (product.StockQuantity < line.Quantity)
                return BadRequest($"Not enough stock for '{product.Name}'. Available: {product.StockQuantity}, requested: {line.Quantity}.");

            product.StockQuantity -= line.Quantity; // reduce stock immediately, so the next buyer sees the real number
            var lineTotal = product.UnitPrice * line.Quantity;
            total += lineTotal;

            order.Items.Add(new OrderItem
            {
                ProductId = product.Id,
                Quantity = line.Quantity,
                UnitPriceAtOrderTime = product.UnitPrice
            });
        }

        order.TotalAmount = total;
        _db.Orders.Add(order);
        await _db.SaveChangesAsync();
        await transaction.CommitAsync();

        // reload with navigation properties populated, so the response has readable names, not just IDs
        var saved = await _db.Orders
            .Include(o => o.Customer)
            .Include(o => o.Items).ThenInclude(i => i.Product)
            .FirstAsync(o => o.Id == order.Id);

        return CreatedAtAction(nameof(GetById), new { id = order.Id }, ToDto(saved));
    }

    // PUT /api/orders/5/status -> the admin moves an order along: Pending -> Confirmed -> OutForDelivery -> Delivered
    [HttpPut("{id:int}/status")]
    public async Task<IActionResult> UpdateStatus(int id, [FromBody] OrderStatus status)
    {
        var order = await _db.Orders.FindAsync(id);
        if (order is null) return NotFound();

        order.Status = status;
        await _db.SaveChangesAsync();
        return NoContent();
    }

    private static OrderDto ToDto(Order o) => new(
        o.Id,
        o.CustomerId,
        o.Customer?.Name ?? "",
        o.OrderDate,
        o.Status.ToString(),
        o.TotalAmount,
        o.PaymentMethod,
        o.Items.Select(i => new OrderItemDto(
            i.ProductId,
            i.Product?.Name ?? "",
            i.Quantity,
            i.UnitPriceAtOrderTime,
            i.Quantity * i.UnitPriceAtOrderTime
        )).ToList()
    );
}
