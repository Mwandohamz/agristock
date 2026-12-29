using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AgriStock.Api.Data;
using AgriStock.Api.Models;

namespace AgriStock.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CustomersController : ControllerBase
{
    private readonly AgriStockDbContext _db;
    public CustomersController(AgriStockDbContext db) => _db = db;

    // GET /api/customers -> used by the admin dashboard, and to populate the "place order" screen
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Customer>>> GetAll() => Ok(await _db.Customers.ToListAsync());

    // POST /api/customers -> a new retailer registers (e.g. first time they open the mobile app)
    [HttpPost]
    public async Task<ActionResult<Customer>> Create(Customer customer)
    {
        _db.Customers.Add(customer);
        await _db.SaveChangesAsync();
        return CreatedAtAction(nameof(GetAll), customer);
    }
}
