-- Советник: общая точка принятия решения для обоих режимов.
-- Автобой выполняет совет сам, ассистент только показывает его игроку,
-- поэтому выбор стратегии, защита от ошибок и формат решения живут в одном месте.

local Config   = require "autobattle/config"
local Registry = require "autobattle/strategies/registry"

local Advisor = {}

-- Спросить выбранную стратегию. Возвращает решение, либо nil и описание ошибки.
-- Вызов защищён от ошибок: сбой стратегии не должен ронять игру.
function Advisor.recommend(snapshot)
    local strategy = Registry.get(Config.strategy)
    if not strategy then return nil, "неизвестная стратегия: " .. tostring(Config.strategy) end
    local ok, result = pcall(strategy.choose, snapshot)
    if not ok then return nil, result end
    return result
end

return Advisor
