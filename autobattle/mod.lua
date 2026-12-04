-- Основная часть мода: подключает модули и встраивает их в игру обёртками над её
-- функциями (паттерн "Декоратор"), поэтому файлы самой игры менять не требуется.
-- Загружается из init.lua, который защищает игру от ошибок при загрузке.

local Config = require "autobattle/config"
local Bus    = require "autobattle/bus"
local Compat = require "autobattle/compat"
require "autobattle/strategies/simple"
require "autobattle/strategies/max_score"
require "autobattle/strategies/suit"
require "autobattle/strategies/ranks"
require "autobattle/strategies/pace"
local Runner = require "autobattle/runner"
local Assistant = require "autobattle/assistant"
local Hud = require "autobattle/hud"

-- Журнал решений автобоя в консоль.
Bus.on("decision", function(event)
    if not Config.log then return end
    local d = event.decision
    print(string.format("[autobattle] %s (%s), карт: %d, руки: %d, сбросы: %d",
        d.action, tostring(d.note or "-"), #d.indices, event.snapshot.hands_left, event.snapshot.discards_left))
end)

-- Обёртка над главным циклом: игра обновляется как обычно, затем выполняется шаг мода.
Compat.wrap(Game, "update", "метода Game:update", function(original_update)
    return function(self, dt)
        original_update(self, dt)
        Runner.update(dt)
        Assistant.update(dt)
        Hud.update(dt)
    end
end)

print("[autobattle] мод загружен, режим: " .. Config.mode .. ", стратегия: " .. Config.strategy)

require("autobattle/menu").install()
require("autobattle/language_guard").install()

-- Отладочный запуск без кликов подключается только при заданной переменной окружения.
if os.getenv("AB_DEV") then require "autobattle/dev_autostart" end

return { config = Config, bus = Bus, runner = Runner }
