-- Советник: общая точка принятия решения для обоих режимов.
-- Автобой выполняет совет сам, ассистент только показывает его игроку.
-- Так выбор стратегии, защита от ошибок и формат решения живут в одном месте.

local Config   = require "autobattle/config"
local Registry = require "autobattle/strategies/registry"

local Advisor = {}

-- Спросить выбранную стратегию. Возвращает решение или nil и описание ошибки.
-- Ошибка стратегии не должна ронять игру, поэтому вызов обёрнут в pcall.
function Advisor.recommend(snapshot)
    local strategy = Registry.get(Config.strategy)
    if not strategy then return nil, "неизвестная стратегия: " .. tostring(Config.strategy) end
    local ok, result = pcall(strategy.choose, snapshot)
    if not ok then return nil, result end
    return result
end

return Advisor
