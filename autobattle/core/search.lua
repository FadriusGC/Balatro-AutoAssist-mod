-- Поиск лучшего набора карт для розыгрыша полным перебором.
-- Рука небольшая, поэтому перебор всех наборов до пяти карт укладывается в несколько
-- сотен вариантов за ход (218 для восьми карт).

local Combos   = require "autobattle/core/combos"
local HandEval = require "autobattle/core/hand_eval"

local Search = {}

-- Перебрать все наборы из 1..max_select карт и для каждого вызвать visit с таблицей
-- {indices, score, name, scoring}. Общая часть для разных стратегий.
function Search.each_play(snapshot, visit)
    local cards = snapshot.cards
    Combos.each(#cards, 1, math.min(snapshot.max_select, #cards), function(indices)
        local chosen = {}
        for i, idx in ipairs(indices) do chosen[i] = cards[idx] end
        local score, name, scoring = HandEval.score(chosen, snapshot.hand_values)
        visit({ indices = indices, score = score, name = name, scoring = scoring })
    end)
end

-- Лучший розыгрыш по очкам, при равенстве берётся набор с меньшим числом карт.
-- Необязательный filter(play) позволяет учитывать только подходящие наборы.
function Search.best_play(snapshot, filter)
    local best
    Search.each_play(snapshot, function(play)
        if filter and not filter(play) then return end
        if not best or play.score > best.score
            or (play.score == best.score and #play.indices < #best.indices) then
            best = play
        end
    end)
    return best
end

return Search
