-- Базовая стратегия: всегда играет пять самых тяжёлых по фишкам карт, не оценивая
-- комбинацию. Служит нижней планкой для сравнения с остальными стратегиями.

local Registry = require "autobattle/strategies/registry"

Registry.register({
    id = "simple",
    name = "Простая",
    choose = function(snapshot)
        local sorted = {}
        for i, card in ipairs(snapshot.cards) do sorted[i] = card end
        table.sort(sorted, function(a, b) return a.chips > b.chips end)

        local indices = {}
        for i = 1, math.min(snapshot.max_select, #sorted) do
            indices[i] = sorted[i].index
        end
        return { action = "play", indices = indices }
    end,
})
