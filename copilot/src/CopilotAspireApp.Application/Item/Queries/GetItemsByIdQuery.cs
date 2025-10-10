using Mediator;
using CopilotAspireApp.Application.Item.Dtos;

namespace CopilotAspireApp.Application.Item.Queries;

public class GetItemsByIdQuery : IRequest<ItemDto>
{
    public int Id { get; }

    public GetItemsByIdQuery(int id)
    {
        Id = id;
    }
}
