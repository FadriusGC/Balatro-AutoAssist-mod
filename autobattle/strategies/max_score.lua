-- Стратегия "Максимум очков": каждый ход играет набор карт с лучшей оценкой.
-- Не сбрасывает карты, не планирует вперёд. Основа для более умных стратегий.

local Registry = require "autobattle/strategies/registry"
local Search   = require "autobattle/core/search"

Registry.register({
    id = "max_score",
    name = "Максимум очков",
    choose = function(snapshot)
        local best = Search.best_play(snapshot)
        return { action = "play", indices = best.indices, note = best.name }
    end,
})
