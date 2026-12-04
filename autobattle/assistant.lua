-- Режим ассистента: подсказывает ходы, но решение остаётся за игроком.
-- На каждую новую раздачу один раз выделяет рекомендуемые карты и показывает подсказку.
-- Пока раздача та же, ассистент не вмешивается, поэтому игрок может менять выделение.

local Config  = require "autobattle/config"
local Adapter = require "autobattle/adapter"
local Advisor = require "autobattle/advisor"
local Bus     = require "autobattle/bus"

local Assistant = { last_key = nil }

-- Вызывается каждый кадр. Вне хода игрока и вне режима ассистента подсказка убирается.
function Assistant.update(dt)
    if Config.mode ~= "assistant" then
        Assistant.last_key = nil
        Adapter.hide_hint()
        return
    end

    if not G or not G.STATES or G.STATE ~= G.STATES.SELECTING_HAND then
        Assistant.last_key = nil
        Adapter.hide_hint()
        return
    end
    if not Adapter.can_act() then return end

    local snapshot = Adapter.snapshot()
    local key = Adapter.fingerprint(snapshot)
    if key == Assistant.last_key then return end
    Assistant.last_key = key

    local decision, err = Advisor.recommend(snapshot)
    if not decision then
        print("[autobattle] ассистент: ошибка стратегии: " .. tostring(err))
        return
    end

    Adapter.highlight(snapshot, decision.indices)
    Adapter.show_hint(Adapter.describe(decision))
    Bus.emit("advice", { snapshot = snapshot, decision = decision })
end

return Assistant
