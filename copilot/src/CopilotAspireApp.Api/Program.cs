using CopilotAspireApp.Api.Extensions;
using Microsoft.EntityFrameworkCore;
using CopilotAspireApp.Application.Item.Mappings;
using CopilotAspireApp.Application.Extensions;
using Scalar.AspNetCore;
using CopilotAspireApp.Infrastructure.Extensions;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.

builder.Services.AddOpenApi();

// Configure Entity Framework Core with PostgreSQL
builder.Services.AddDbContext<CopilotAspireApp.Infrastructure.Data.AppDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));

// Register repositories
builder.Services.AddScoped<CopilotAspireApp.Domain.Interfaces.IItemRepository, CopilotAspireApp.Infrastructure.Repositories.ItemRepository>();
builder.Services.AddScoped<CopilotAspireApp.Domain.Interfaces.IOutboxMessageRepository, CopilotAspireApp.Infrastructure.Repositories.OutboxMessageRepository>();

// Add ServiceDefaults (if using Aspire)
builder.AddServiceDefaults();

// Register application services
builder.Services.AddApplicationServices(builder.Configuration);

// Register infrastructure services
builder.Services.AddInfrastructureServices(builder.Configuration);

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    // Configure OpenAPI
    app.MapOpenApi()
        .WithOpenApi()
        .WithTags("OpenAPI")
        .WithDescription("OpenAPI documentation for CopilotAspireApp API");

    // Configure Scalar API
    // The scalar API is used for querying and manipulating data
    // It provides a flexible and efficient way to work with your data models
    app.MapScalarApiReference();

    // Only for non-persistent databases
    // For testing purposes only!
    // If you use a persistent database, remove this section
    // and use migrations 
    using var scope = app.Services.CreateScope();
    var dbContext = scope.ServiceProvider.GetRequiredService<CopilotAspireApp.Infrastructure.Data.AppDbContext>();
    dbContext.Database.EnsureCreated();
}

// Configure endpoints
app.AddEndpoints();

app.UseHttpsRedirection();

app.Run();

public partial class Program { } // This is a hack for minimal APIs. We need to add this at the end of the file to expose Program for testing
