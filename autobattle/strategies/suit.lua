-- Стратегия "Вокруг масти": собирает флеш.
-- Выбирает самую частую масть в руке и сбрасывает карты других мастей.

local Template = require "autobattle/strategies/template"
local HandEval = require "autobattle/core/hand_eval"

Template.define({
    id = "suit",
    name = "Вокруг масти",
    plan_discard = function(snapshot, best)
        -- Уже есть флеш или сильнее: сбрасывать нечего.
        if HandEval.tier(best.name) >= HandEval.tier("Flush") then return nil end

        -- Считаем карты каждой масти, при равенстве выигрывает масть с большей суммой фишек.
        local count, sum = {}, {}
        for _, card in ipairs(snapshot.cards) do
            count[card.suit] = (count[card.suit] or 0) + 1
            sum[card.suit] = (sum[card.suit] or 0) + card.chips
        end
        local target
        for suit in pairs(count) do
            if not target or count[suit] > count[target]
                or (count[suit] == count[target] and sum[suit] > sum[target]) then
                target = suit
            end
        end

        -- Меньше трёх карт масти: гнаться за флешем бессмысленно.
        -- Пять и больше: флеш уже собран, его найдёт перебор.
        if not target or count[target] < 3 or count[target] >= 5 then return nil end

        local keep = {}
        for _, card in ipairs(snapshot.cards) do
            if card.suit == target then keep[card.index] = true end
        end
        return Template.cheapest_outside(snapshot, keep)
    end,
})
