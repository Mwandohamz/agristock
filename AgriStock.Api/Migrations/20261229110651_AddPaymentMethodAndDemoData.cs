using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace AgriStock.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddPaymentMethodAndDemoData : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "PaymentMethod",
                table: "Orders",
                type: "TEXT",
                nullable: false,
                defaultValue: "");

            migrationBuilder.InsertData(
                table: "Customers",
                columns: new[] { "Id", "Email", "Location", "Name", "Phone" },
                values: new object[] { 3, null, "Kitwe", "Chambishi Grocers", "0977000003" });

            migrationBuilder.InsertData(
                table: "Orders",
                columns: new[] { "Id", "CustomerId", "OrderDate", "PaymentMethod", "Status", "TotalAmount" },
                values: new object[,]
                {
                    { 1, 1, new DateTime(2026, 12, 20, 9, 15, 0, 0, DateTimeKind.Utc), "MTN Mobile Money", 3, 725.00m },
                    { 2, 2, new DateTime(2026, 12, 24, 13, 40, 0, 0, DateTimeKind.Utc), "Airtel Money", 2, 960.00m }
                });

            migrationBuilder.InsertData(
                table: "Products",
                columns: new[] { "Id", "Category", "Name", "Sku", "StockQuantity", "Unit", "UnitPrice" },
                values: new object[,]
                {
                    { 4, "Processed", "Liquid Whole Egg - 1L Pouch", "EGG-LIQ-1L", 200, "pouch", 38.00m },
                    { 5, "Processed", "Egg Powder - 1kg Pack", "EGG-PWD-1KG", 80, "pack", 165.00m }
                });

            migrationBuilder.InsertData(
                table: "OrderItems",
                columns: new[] { "Id", "OrderId", "ProductId", "Quantity", "UnitPriceAtOrderTime" },
                values: new object[,]
                {
                    { 1, 1, 1, 10, 45.00m },
                    { 2, 1, 2, 5, 55.00m },
                    { 3, 2, 3, 2, 480.00m }
                });

            migrationBuilder.InsertData(
                table: "Orders",
                columns: new[] { "Id", "CustomerId", "OrderDate", "PaymentMethod", "Status", "TotalAmount" },
                values: new object[] { 3, 3, new DateTime(2026, 12, 27, 16, 5, 0, 0, DateTimeKind.Utc), "Card", 0, 760.00m });

            migrationBuilder.InsertData(
                table: "OrderItems",
                columns: new[] { "Id", "OrderId", "ProductId", "Quantity", "UnitPriceAtOrderTime" },
                values: new object[] { 4, 3, 4, 20, 38.00m });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "OrderItems",
                keyColumn: "Id",
                keyValue: 1);

            migrationBuilder.DeleteData(
                table: "OrderItems",
                keyColumn: "Id",
                keyValue: 2);

            migrationBuilder.DeleteData(
                table: "OrderItems",
                keyColumn: "Id",
                keyValue: 3);

            migrationBuilder.DeleteData(
                table: "OrderItems",
                keyColumn: "Id",
                keyValue: 4);

            migrationBuilder.DeleteData(
                table: "Products",
                keyColumn: "Id",
                keyValue: 5);

            migrationBuilder.DeleteData(
                table: "Orders",
                keyColumn: "Id",
                keyValue: 1);

            migrationBuilder.DeleteData(
                table: "Orders",
                keyColumn: "Id",
                keyValue: 2);

            migrationBuilder.DeleteData(
                table: "Orders",
                keyColumn: "Id",
                keyValue: 3);

            migrationBuilder.DeleteData(
                table: "Products",
                keyColumn: "Id",
                keyValue: 4);

            migrationBuilder.DeleteData(
                table: "Customers",
                keyColumn: "Id",
                keyValue: 3);

            migrationBuilder.DropColumn(
                name: "PaymentMethod",
                table: "Orders");
        }
    }
}
