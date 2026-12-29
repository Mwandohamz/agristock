using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AgriStock.Api.Data;
using AgriStock.Api.Models;

namespace AgriStock.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ProductsController : ControllerBase
{
    private readonly AgriStockDbContext _db;
    public ProductsController(AgriStockDbContext db) => _db = db;

    // GET /api/products  -> list of everything in stock (used by both the Angular admin and the Flutter app)
    [HttpGet]
    public async Task<ActionResult<IEnumerable<ProductDto>>> GetAll()
    {
        var products = await _db.Products
            .Select(p => new ProductDto(p.Id, p.Name, p.Sku, p.Category, p.UnitPrice, p.StockQuantity, p.Unit))
            .ToListAsync();
        return Ok(products);
    }

    // GET /api/products/3 -> a single product
    [HttpGet("{id:int}")]
    public async Task<ActionResult<ProductDto>> GetById(int id)
    {
        var p = await _db.Products.FindAsync(id);
        if (p is null) return NotFound();
        return Ok(new ProductDto(p.Id, p.Name, p.Sku, p.Category, p.UnitPrice, p.StockQuantity, p.Unit));
    }

    // POST /api/products -> the admin adds a new product to the catalogue
    [HttpPost]
    public async Task<ActionResult<ProductDto>> Create(CreateProductRequest request)
    {
        var product = new Product
        {
            Name = request.Name,
            Sku = request.Sku,
            Category = request.Category,
            UnitPrice = request.UnitPrice,
            StockQuantity = request.StockQuantity,
            Unit = request.Unit
        };
        _db.Products.Add(product);
        await _db.SaveChangesAsync();

        var dto = new ProductDto(product.Id, product.Name, product.Sku, product.Category, product.UnitPrice, product.StockQuantity, product.Unit);
        return CreatedAtAction(nameof(GetById), new { id = product.Id }, dto);
    }

    // PUT /api/products/3 -> the admin edits stock level / price / etc.
    [HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, CreateProductRequest request)
    {
        var product = await _db.Products.FindAsync(id);
        if (product is null) return NotFound();

        product.Name = request.Name;
        product.Sku = request.Sku;
        product.Category = request.Category;
        product.UnitPrice = request.UnitPrice;
        product.StockQuantity = request.StockQuantity;
        product.Unit = request.Unit;

        await _db.SaveChangesAsync();
        return NoContent();
    }

    // DELETE /api/products/3 -> the admin removes a discontinued product
    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var product = await _db.Products.FindAsync(id);
        if (product is null) return NotFound();

        _db.Products.Remove(product);
        await _db.SaveChangesAsync();
        return NoContent();
    }
}
