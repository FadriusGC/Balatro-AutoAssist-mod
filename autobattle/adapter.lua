-- Адаптер к игре (шаблон "Адаптер"/"Фасад").
-- Единственный файл мода, который знает про глобальный объект игры G.
-- Ядро и стратегии работают только с простыми таблицами из snapshot().

local Texts = require "autobattle/texts"

local Adapter = {}

-- Сейчас ли игра ждёт хода игрока в бою и можно ли действовать, не ломая очередь событий.
function Adapter.can_act()
    if not G or not G.GAME or not G.hand or not G.play then return false end
    if G.SETTINGS.paused or G.OVERLAY_MENU then return false end
    if G.STATE ~= G.STATES.SELECTING_HAND or not G.STATE_COMPLETE then return false end
    if #G.hand.cards == 0 or #G.play.cards > 0 then return false end
    if not G.GAME.blind or G.GAME.blind.chips == nil then return false end
    -- Пока в очереди есть блокирующие события, игра занята анимациями.
    -- Неблокирующие (например, постоянные фоновые) не в счёт: они висят в очереди всегда.
    for _, event in ipairs(G.E_MANAGER.queues.base) do
        if event.blocking then return false end
    end
    return true
end

-- Снимок состояния боя в виде простых таблиц, без ссылок на логику игры.
-- Поле ref хранит исходную карту и нужно только адаптеру при выполнении действия.
function Adapter.snapshot()
    local cards = {}
    for i, card in ipairs(G.hand.cards) do
        cards[i] = {
            index = i,
            rank = card.base.id,        -- 2..14, туз = 14
            suit = card.base.suit,      -- "Hearts", "Diamonds", "Clubs", "Spades"
            chips = card:get_chip_bonus(),
            debuffed = card.debuff and true or false,
            ref = card,
        }
    end
    -- Текущие значения комбинаций с учётом их уровней в этом забеге.
    local hand_values = {}
    for name, hand in pairs(G.GAME.hands) do
        hand_values[name] = { chips = hand.chips, mult = hand.mult, level = hand.level }
    end
    return {
        cards = cards,
        hand_values = hand_values,
        hands_left = G.GAME.current_round.hands_left,
        discards_left = G.GAME.current_round.discards_left,
        goal = G.GAME.blind.chips,      -- сколько очков нужно набрать
        scored = G.GAME.chips,          -- сколько уже набрано
        max_select = G.hand.config.highlighted_limit,
    }
end

-- Отпечаток раздачи: меняется, когда в руке другие карты или изменилось число рук и сбросов.
-- По нему ассистент понимает, что пора дать новый совет.
function Adapter.fingerprint(snapshot)
    local parts = {}
    for i, card in ipairs(snapshot.cards) do parts[i] = tostring(card.ref.unique_val) end
    return table.concat(parts, ",") .. "|" .. snapshot.hands_left .. "|" .. snapshot.discards_left
end

-- Выделить карты с номерами indices (номера из snapshot().cards), без звука.
function Adapter.highlight(snapshot, indices)
    G.hand:unhighlight_all()
    for _, i in ipairs(indices) do
        G.hand:add_to_highlighted(snapshot.cards[i].ref, true)
    end
end

-- Текст подсказки на языке игры, например "Play Hand: Straight" или "Discard x4".
-- Названия берутся из локализации игры: в её шрифте нет кириллицы, а при выборе
-- русского языка в игре подсказка автоматически станет русской (см. ADR-013).
function Adapter.describe(decision)
    if decision.action == "play" then
        return localize('b_play_hand') .. ": " .. localize(decision.note, 'poker_hands')
    end
    return localize('b_discard') .. " x" .. #decision.indices
end

-- Показать надпись-подсказку над столом. Предыдущая подсказка убирается.
-- Оформлена как "облачко": тёмная плашка с цветной рамкой, подпись ассистента и сам совет.
function Adapter.show_hint(text)
    Adapter.hide_hint()
    G.ab_hint = UIBox{
        definition = {n = G.UIT.ROOT, config = {align = 'cm', colour = G.C.CLEAR, padding = 0.05}, nodes = {
            -- Внешний слой даёт цветную рамку.
            {n = G.UIT.R, config = {align = 'cm', padding = 0.07, r = 0.25, colour = G.C.BLUE, emboss = 0.08}, nodes = {
                -- Внутренний слой: тёмный фон облачка.
                {n = G.UIT.C, config = {align = 'cm', padding = 0.15, r = 0.2, colour = {0.08, 0.11, 0.15, 0.95}}, nodes = {
                    {n = G.UIT.R, config = {align = 'cm', padding = 0.02}, nodes = {
                        {n = G.UIT.T, config = {text = Texts.get().assistant_label, scale = 0.32, colour = G.C.BLUE, shadow = true}},
                    }},
                    {n = G.UIT.R, config = {align = 'cm', maxw = 6}, nodes = {
                        {n = G.UIT.O, config = {object = DynaText({
                            scale = 0.5, string = text, maxw = 6, colours = {G.C.WHITE},
                            float = true, shadow = true, silent = true, pop_in = 0, pop_in_rate = 6,
                        })}},
                    }},
                }},
            }},
        }},
        config = {align = 'cm', offset = {x = 0, y = -2.2}, major = G.play},
    }
    G.ab_hint.attention_text = true
    G.ab_hint.states.collide.can = false
end

-- Убрать подсказку, если она показана. Игра могла уже удалить её сама вместе с забегом.
function Adapter.hide_hint()
    if G and G.ab_hint then
        if not G.ab_hint.REMOVED then G.ab_hint:remove() end
        G.ab_hint = nil
    end
end

-- Выполнить решение стратегии: {action = "play" | "discard", indices = {...}}.
function Adapter.execute(snapshot, decision)
    Adapter.highlight(snapshot, decision.indices)
    if decision.action == "play" then
        G.FUNCS.play_cards_from_highlighted()
    else
        G.FUNCS.discard_cards_from_highlighted()
    end
end

return Adapter
