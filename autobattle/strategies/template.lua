-- Каркас стратегий (паттерн "Шаблонный метод").
-- Общий порядок хода одинаков у всех стратегий со сбросами, различается только одно звено:
-- какие карты сбросить, чтобы приблизиться к своей цели.
--
-- Порядок хода:
--   1. Найти лучший розыгрыш по очкам.
--   2. Если он добивает блайнд, нет сбросов или нет рук, сыграть его.
--   3. Иначе спросить у конкретной стратегии, какие карты сбросить (plan_discard).
--   4. Если стратегия ничего не предложила, сыграть лучший розыгрыш.
--
-- Стратегия описывается таблицей {id, name, plan_discard(snapshot, best) -> номера карт или nil}.

local Registry = require "autobattle/strategies/registry"
local Search   = require "autobattle/core/search"

local Template = {}

-- Номера карт (из snapshot.cards), которых нет в множестве keep, начиная с самых дешёвых.
-- Берётся не больше limit штук (по умолчанию максимум выделяемых карт).
-- keep это таблица {[номер] = true}.
function Template.cheapest_outside(snapshot, keep, limit)
    local rest = {}
    for _, card in ipairs(snapshot.cards) do
        if not keep[card.index] then rest[#rest + 1] = card end
    end
    table.sort(rest, function(a, b)
        if a.chips ~= b.chips then return a.chips < b.chips end
        return a.index < b.index
    end)
    local result = {}
    for i = 1, math.min(limit or snapshot.max_select, #rest) do
        result[i] = rest[i].index
    end
    return result
end

-- Превратить список карт в множество их номеров.
function Template.indices_set(list)
    local set = {}
    for _, index in ipairs(list) do set[index] = true end
    return set
end

-- Создать стратегию по описанию и зарегистрировать её в реестре.
function Template.define(def)
    assert(def.plan_discard, "нужна функция plan_discard")
    Registry.register({
        id = def.id,
        name = def.name,
        choose = function(snapshot)
            local best = Search.best_play(snapshot)
            local play = { action = "play", indices = best.indices, note = best.name }

            local need = snapshot.goal - snapshot.scored
            if best.score >= need then return play end
            if snapshot.discards_left <= 0 or snapshot.hands_left <= 0 then return play end

            local discard = def.plan_discard(snapshot, best)
            if discard and #discard > 0 then
                return { action = "discard", indices = discard, note = def.name }
            end
            return play
        end,
    })
end

return Template
