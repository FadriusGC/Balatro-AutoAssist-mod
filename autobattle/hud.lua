-- Индикатор режима в правом верхнем углу во время забега, например
-- "Режим: Авто | Максимум очков" или "Mode: Assist | Around suit".
-- Следит за настройками каждый кадр и пересоздаёт плашку только при изменении.

local Config = require "autobattle/config"
local Texts  = require "autobattle/texts"

local Hud = { box = nil, key = nil }

-- Убрать плашку, если она есть и игра не успела удалить её сама.
local function remove()
    if Hud.box and not Hud.box.REMOVED then Hud.box:remove() end
    Hud.box, Hud.key = nil, nil
end

-- Создать плашку. Рамка окрашена по режиму (оранжевая у автобоя, синяя у ассистента),
-- внутри тёмный фон, подпись приглушённая, режим цвета рамки, стратегия белая.
-- Плашка привязана к верхнему правому углу экрана, выше панелей джокеров и расходников.
local function create(key, label, mode_name, strategy_name)
    local accent = Config.mode == "auto" and G.C.ORANGE or G.C.BLUE
    local function text(value, colour)
        return {n = G.UIT.T, config = {text = value, scale = 0.3, colour = colour, shadow = true}}
    end
    local function gap() return {n = G.UIT.B, config = {w = 0.12, h = 0.1}} end

    Hud.key = key
    Hud.box = UIBox{
        definition = {n = G.UIT.ROOT, config = {align = "cm", colour = G.C.CLEAR}, nodes = {
            {n = G.UIT.R, config = {align = "cm", padding = 0.04, r = 0.12, colour = accent, emboss = 0.05}, nodes = {
                {n = G.UIT.C, config = {align = "cm", padding = 0.07, r = 0.1, colour = {0.08, 0.11, 0.15, 0.92}}, nodes = {
                    text(label, {0.7, 0.75, 0.8, 1}), gap(),
                    text(mode_name, accent), gap(),
                    text("|", {0.45, 0.5, 0.55, 1}), gap(),
                    text(strategy_name, G.C.WHITE),
                }},
            }},
        }},
        config = {align = "tri", offset = {x = 0.1, y = -0.55}, major = G.ROOM_ATTACH, bond = "Weak"},
    }
    Hud.box.states.collide.can = false
end

-- Вызывается каждый кадр. Игра сама удаляет все объекты забега при его завершении,
-- поэтому удалённая плашка создаётся заново при следующем забеге.
function Hud.update(dt)
    local label, mode_name, strategy_name
    if G and G.STAGE == G.STAGES.RUN and G.GAME then
        label, mode_name, strategy_name = Texts.hud_parts(Config.mode, Config.strategy)
    end
    local key = label and (Config.mode .. "|" .. label .. mode_name .. strategy_name) or nil

    if Hud.box and Hud.box.REMOVED then Hud.box, Hud.key = nil, nil end

    if key == Hud.key then return end
    remove()
    if key then create(key, label, mode_name, strategy_name) end
end

return Hud
