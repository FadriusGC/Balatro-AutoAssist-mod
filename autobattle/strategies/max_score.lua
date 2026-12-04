-- Стратегия "Максимум очков": каждый ход играет набор карт с лучшей оценкой.
-- Не сбрасывает и не планирует вперёд. Порядок хода другой, чем у стратегий на каркасе
-- из template.lua, поэтому она регистрируется напрямую.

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
