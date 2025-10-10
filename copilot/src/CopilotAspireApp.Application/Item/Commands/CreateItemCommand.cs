using Mediator;
using CopilotAspireApp.Application.Item.Dtos;

namespace CopilotAspireApp.Application.Item.Commands;

public class CreateItemCommand(CreateItemDto item) : IRequest<ItemDto>
{
    public CreateItemDto Item { get; set; } = item;
}



