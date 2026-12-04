-- Стратегия "Вокруг масти": собирает флеш.
-- Выбирает самую частую масть в руке (при равенстве ту, где больше фишек) и сбрасывает
-- карты других мастей. Не гонится за флешем, если нужной масти меньше трёх карт,
-- а при пяти и более флеш уже собран и его найдёт перебор.

local Template = require "autobattle/strategies/template"
local HandEval = require "autobattle/core/hand_eval"

Template.define({
    id = "suit",
    name = "Вокруг масти",
    plan_discard = function(snapshot, best)
        if HandEval.tier(best.name) >= HandEval.tier("Flush") then return nil end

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
        if not target or count[target] < 3 or count[target] >= 5 then return nil end

        local keep = {}
        for _, card in ipairs(snapshot.cards) do
            if card.suit == target then keep[card.index] = true end
        end
        return Template.cheapest_outside(snapshot, keep)
    end,
})
