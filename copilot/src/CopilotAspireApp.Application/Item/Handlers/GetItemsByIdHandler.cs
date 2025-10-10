using Mediator;
using CopilotAspireApp.Application.Item.Dtos;
using CopilotAspireApp.Application.Item.Mappings;
using CopilotAspireApp.Application.Item.Queries;
using CopilotAspireApp.Domain.Interfaces;

namespace CopilotAspireApp.Application.Item.Handlers;

public class GetItemsByIdHandler(IItemRepository itemRepository, IItemMapper mapper) : IRequestHandler<GetItemsByIdQuery, ItemDto?>
{
    private readonly IItemRepository _itemRepository = itemRepository;
    private readonly IItemMapper _mapper = mapper;

    async ValueTask<ItemDto?> IRequestHandler<GetItemsByIdQuery, ItemDto?>.Handle(GetItemsByIdQuery request, CancellationToken cancellationToken)
    {
        var item = await _itemRepository.GetByIdAsync(request.Id);
        return item != null ? _mapper.ToDto(item) : null;
    }
}
