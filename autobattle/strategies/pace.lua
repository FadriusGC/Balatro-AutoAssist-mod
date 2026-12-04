-- Стратегия "По цели": экономит сбросы и тратит их, только когда отстаёт от графика.
-- График это сколько очков нужно набирать за каждую оставшуюся руку, чтобы пройти блайнд.
-- Если лучший розыгрыш график не держит, сбрасывает карты, не входящие в него.

local Template = require "autobattle/strategies/template"

Template.define({
    id = "pace",
    name = "По цели",
    plan_discard = function(snapshot, best)
        local per_hand = (snapshot.goal - snapshot.scored) / snapshot.hands_left
        if best.score >= per_hand then return nil end

        local keep = {}
        for _, card in ipairs(best.scoring) do keep[card.index] = true end
        return Template.cheapest_outside(snapshot, keep)
    end,
})
