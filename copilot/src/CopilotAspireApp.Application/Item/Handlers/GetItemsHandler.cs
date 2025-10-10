using Mediator;
using CopilotAspireApp.Application.Item.Dtos;
using CopilotAspireApp.Application.Item.Mappings;
using CopilotAspireApp.Application.Item.Queries;
using CopilotAspireApp.Domain.Interfaces;

namespace CopilotAspireApp.Application.Item.Handlers;

public class GetItemsHandler(IItemRepository itemRepository, IItemMapper mapper) : IRequestHandler<GetItemsQuery, ItemDto[]>
{
    private readonly IItemRepository _itemRepository = itemRepository;
    private readonly IItemMapper _mapper = mapper;

    async ValueTask<ItemDto[]> IRequestHandler<GetItemsQuery, ItemDto[]>.Handle(GetItemsQuery request, CancellationToken cancellationToken)
    {
        var items = await _itemRepository.GetAllAsync();
        return [.. _mapper.ToDto(items)];
    }
}
