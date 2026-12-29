using Microsoft.EntityFrameworkCore;
using AgriStock.Api.Data;

var builder = WebApplication.CreateBuilder(args);

// --- Services (dependency injection container) ---

builder.Services.AddControllers()
    .AddJsonOptions(opts => opts.JsonSerializerOptions.Converters.Add(new System.Text.Json.Serialization.JsonStringEnumConverter()));

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new Microsoft.OpenApi.Models.OpenApiInfo
    {
        Title = "AgriStock API",
        Version = "v1",
        Description = "Backend for the AgriStock distribution demo: products, customers and orders."
    });
});

// SQLite for local/demo use. Point this at a different provider later without touching any controller.
var connectionString = builder.Configuration.GetConnectionString("Default") ?? "Data Source=agristock.db";
builder.Services.AddDbContext<AgriStockDbContext>(options => options.UseSqlite(connectionString));

// CORS: the Angular admin app and the Flutter app both run on different origins than the API,
// so the browser/mobile runtime needs explicit permission to call this API.
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowClients", policy =>
    {
        policy.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader();
    });
});

var app = builder.Build();

// Apply any pending migrations and create the DB file automatically on startup —
// so a fresh deploy (e.g. on Render) just works without a manual migration step.
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AgriStockDbContext>();
    db.Database.Migrate();
}

// --- HTTP request pipeline ---

app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint("/swagger/v1/swagger.json", "AgriStock API v1");
    c.RoutePrefix = string.Empty; // Swagger UI at the root URL, so the live link doubles as the demo page
});

app.UseCors("AllowClients");
app.UseAuthorization();
app.MapControllers();

app.MapGet("/health", () => Results.Ok(new { status = "ok", service = "AgriStock.Api" }));

app.Run();
