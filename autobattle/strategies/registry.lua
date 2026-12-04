-- Реестр стратегий (паттерны "Стратегия" и "Реестр").
-- Стратегия это таблица с полями:
--   id       строковый идентификатор,
--   name     название,
--   choose   функция(snapshot) -> {action = "play" | "discard", indices = {...}}.
-- Чтобы добавить стратегию, достаточно создать файл и вызвать Registry.register:
-- экран выбора строит свой список из реестра.

local Registry = { items = {}, order = {} }

function Registry.register(strategy)
    assert(strategy.id and strategy.choose, "у стратегии должны быть id и choose")
    Registry.items[strategy.id] = strategy
    table.insert(Registry.order, strategy.id)
end

function Registry.get(id)
    return Registry.items[id]
end

-- Список стратегий в порядке регистрации.
function Registry.list()
    local result = {}
    for _, id in ipairs(Registry.order) do result[#result + 1] = Registry.items[id] end
    return result
end

return Registry
