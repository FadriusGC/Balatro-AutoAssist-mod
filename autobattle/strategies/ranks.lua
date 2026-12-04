-- Стратегия "Вокруг рангов": собирает пары, тройки и каре.
-- Оставляет карты, у которых в руке есть пара по рангу, остальные сбрасывает.
-- Если лучший розыгрыш уже тройка или сильнее, сбрасывать не нужно.

local Template = require "autobattle/strategies/template"
local HandEval = require "autobattle/core/hand_eval"

Template.define({
    id = "ranks",
    name = "Вокруг рангов",
    plan_discard = function(snapshot, best)
        if HandEval.tier(best.name) >= HandEval.tier("Three of a Kind") then return nil end

        local count = {}
        for _, card in ipairs(snapshot.cards) do
            count[card.rank] = (count[card.rank] or 0) + 1
        end
        local keep = {}
        for _, card in ipairs(snapshot.cards) do
            if count[card.rank] >= 2 then keep[card.index] = true end
        end
        return Template.cheapest_outside(snapshot, keep)
    end,
})
