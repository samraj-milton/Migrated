using Backend.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace Backend.Controllers;

[ApiController]
[Route("api/[controller]")]
public class UsersController : ControllerBase
{
    private readonly ILogger<UsersController> _logger;
    private readonly string _jsonPath = Path.Combine(Directory.GetCurrentDirectory(), "users.json");

    public UsersController(ILogger<UsersController> logger)
    {
        _logger = logger;
    }

    [HttpPost("login")]
    public IActionResult Login([FromBody] User user)
    {
        try
        {
            if (!System.IO.File.Exists(_jsonPath)) return Unauthorized("No users found");
            var json = System.IO.File.ReadAllText(_jsonPath);
            var users = JsonSerializer.Deserialize<List<User>>(json) ?? new List<User>();
            var found = users.FirstOrDefault(u => u.Username == user.Username && u.Password == user.Password);
            if (found != null)
            {
                return Ok("Login successful");
            }
            return Unauthorized("Invalid credentials");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during login");
            return StatusCode(500, "Internal server error");
        }
    }
}
