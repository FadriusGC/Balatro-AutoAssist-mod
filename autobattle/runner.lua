-- Исполнитель автобоя. Вызывается каждый кадр и делает один шаг, когда игра готова:
-- проверяет готовность, выдерживает паузу, берёт снимок, спрашивает советника,
-- выполняет решение через адаптер и сообщает о нём по шине событий.

local Config  = require "autobattle/config"
local Adapter = require "autobattle/adapter"
local Advisor = require "autobattle/advisor"
local Bus     = require "autobattle/bus"

local Runner = { timer = 0 }

-- dt: время кадра в секундах. При ошибке стратегии автобой выключается.
function Runner.update(dt)
    if Config.mode ~= "auto" then Runner.timer = 0; return end
    if not Adapter.can_act() then Runner.timer = 0; return end

    Runner.timer = Runner.timer + dt
    if Runner.timer < Config.delay then return end
    Runner.timer = 0

    local snapshot = Adapter.snapshot()
    local decision, err = Advisor.recommend(snapshot)
    if not decision then
        print("[autobattle] автобой выключен из-за ошибки: " .. tostring(err))
        Config.mode = "off"
        return
    end

    Bus.emit("decision", { snapshot = snapshot, decision = decision })
    Adapter.execute(snapshot, decision)
end

return Runner
