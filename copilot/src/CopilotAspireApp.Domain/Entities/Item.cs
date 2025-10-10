namespace CopilotAspireApp.Domain.Entities;

public class Item : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public int Quantity { get; set; }
}
