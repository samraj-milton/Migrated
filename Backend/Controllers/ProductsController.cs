using Backend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ProductsController : ControllerBase
{
    private readonly ILogger<ProductsController> _logger;
    private readonly string _jsonPath = Path.Combine(Directory.GetCurrentDirectory(), "products.json");

    public ProductsController(ILogger<ProductsController> logger)
    {
        _logger = logger;
    }

    [HttpGet]
    public IActionResult Get()
    {
        try
        {
            if (!System.IO.File.Exists(_jsonPath)) return Ok(new List<Product>());
            var json = System.IO.File.ReadAllText(_jsonPath);
            var products = JsonSerializer.Deserialize<List<Product>>(json) ?? new List<Product>();
            return Ok(products);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error reading products");
            return StatusCode(500, "Internal server error");
        }
    }

    [HttpPost]
    public IActionResult Add(Product product)
    {
        try
        {
            var products = new List<Product>();
            if (System.IO.File.Exists(_jsonPath))
            {
                var json = System.IO.File.ReadAllText(_jsonPath);
                products = JsonSerializer.Deserialize<List<Product>>(json) ?? new List<Product>();
            }
            product.Id = products.Count > 0 ? products.Max(p => p.Id) + 1 : 1;
            products.Add(product);
            var newJson = JsonSerializer.Serialize(products);
            System.IO.File.WriteAllText(_jsonPath, newJson);
            return Ok(product);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error adding product");
            return StatusCode(500, "Internal server error");
        }
    }

    [HttpPut("{id}")]
    public IActionResult Edit(int id, [FromBody] Product product)
    {
        try
        {
            if (!System.IO.File.Exists(_jsonPath)) return NotFound();
            var json = System.IO.File.ReadAllText(_jsonPath);
            var products = JsonSerializer.Deserialize<List<Product>>(json) ?? new List<Product>();
            var existing = products.FirstOrDefault(p => p.Id == id);
            if (existing == null) return NotFound();
            existing.Name = product.Name;
            existing.Price = product.Price;
            existing.Description = product.Description;
            existing.Category = product.Category;
            existing.Stock = product.Stock;
            var newJson = JsonSerializer.Serialize(products);
            System.IO.File.WriteAllText(_jsonPath, newJson);
            return Ok(existing);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error editing product");
            return StatusCode(500, "Internal server error");
        }
    }

    [HttpDelete("{id}")]
    public IActionResult Delete(int id)
    {
        try
        {
            if (!System.IO.File.Exists(_jsonPath)) return NotFound();
            var json = System.IO.File.ReadAllText(_jsonPath);
            var products = JsonSerializer.Deserialize<List<Product>>(json) ?? new List<Product>();
            var product = products.FirstOrDefault(p => p.Id == id);
            if (product == null) return NotFound();
            products.Remove(product);
            var newJson = JsonSerializer.Serialize(products);
            System.IO.File.WriteAllText(_jsonPath, newJson);
            return Ok();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting product");
            return StatusCode(500, "Internal server error");
        }
    }
}
