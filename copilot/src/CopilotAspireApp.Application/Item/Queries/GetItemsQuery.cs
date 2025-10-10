using Mediator;
using CopilotAspireApp.Application.Item.Dtos;

namespace CopilotAspireApp.Application.Item.Queries;

public class GetItemsQuery : IRequest<ItemDto[]>
{
    public GetItemsQuery() { }
}
