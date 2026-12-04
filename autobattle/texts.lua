-- Тексты интерфейса мода на двух языках (русский и английский).
-- Для русского языка игры показывается русский вариант, для остальных английский:
-- в шрифте игры по умолчанию нет кириллицы, и русский текст виден только после
-- переключения игры на русский язык, когда она подгружает свой шрифт.

local Texts = {}

local data = {
    en = {
        title = "Autobattle",
        assistant_label = "Assistant:",
        hud_label = "Mode:",
        hud_auto = "Auto",
        hud_assist = "Assist",
        mode_label = "Mode",
        strategy_label = "Strategy",
        start = "Start run",
        modes = {
            auto = "Autobattle",
            assistant = "Assistant",
            off = "Manual",
        },
        strategies = {
            simple = "Baseline",
            max_score = "Max score",
            suit = "Around suit",
            ranks = "Around ranks",
            pace = "By target",
        },
        descriptions = {
            simple = "Plays the five heaviest cards",
            max_score = "Plays the best scoring hand every turn",
            suit = "Builds flushes, discards off-suit cards",
            ranks = "Builds pairs and sets, discards singles",
            pace = "Discards only when behind the target pace",
        },
    },
    ru = {
        title = "Автобой",
        assistant_label = "Ассистент:",
        hud_label = "Режим:",
        hud_auto = "Авто",
        hud_assist = "Помощь",
        mode_label = "Режим",
        strategy_label = "Стратегия",
        start = "Начать забег",
        modes = {
            auto = "Автобой",
            assistant = "Ассистент",
            off = "Вручную",
        },
        strategies = {
            simple = "Базовая",
            max_score = "Максимум очков",
            suit = "Вокруг масти",
            ranks = "Вокруг рангов",
            pace = "По цели",
        },
        descriptions = {
            simple = "Играет пять самых тяжёлых карт",
            max_score = "Каждый ход играет лучшую руку",
            suit = "Собирает флеш, сбрасывает чужие масти",
            ranks = "Собирает пары и тройки, сбрасывает одиночки",
            pace = "Сбрасывает, только если отстаёт от цели",
        },
    },
}

-- Язык интерфейса: русский, если игра переключена на русский, иначе английский.
function Texts.get()
    local lang = (G and G.SETTINGS and G.SETTINGS.language == "ru") and "ru" or "en"
    return data[lang]
end

-- Название стратегии для списка. Для неизвестной стратегии возвращается её идентификатор.
function Texts.strategy_name(id)
    return Texts.get().strategies[id] or id
end

-- Части надписи индикатора в углу экрана: подпись, название режима, название стратегии.
-- Для режима "off" индикатора нет, возвращается nil.
function Texts.hud_parts(mode, strategy_id)
    local texts = Texts.get()
    local mode_name = (mode == "auto" and texts.hud_auto) or (mode == "assistant" and texts.hud_assist)
    if not mode_name then return nil end
    return texts.hud_label, mode_name, Texts.strategy_name(strategy_id)
end

-- Краткое описание стратегии для экрана выбора.
function Texts.strategy_description(id)
    return Texts.get().descriptions[id] or ""
end

return Texts
