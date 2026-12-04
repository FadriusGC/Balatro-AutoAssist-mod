-- Определение покерной комбинации и упрощённая оценка очков.
-- Чистая логика: работает с простыми таблицами карт {rank, suit, chips, debuffed}
-- и не знает про игру. Эффекты джокеров и усиления карт не учитываются.

local HandEval = {}

-- Значения комбинаций на первом уровне, если игра не передала свои.
HandEval.DEFAULT_VALUES = {
    ["High Card"]       = { chips = 5,   mult = 1 },
    ["Pair"]            = { chips = 10,  mult = 2 },
    ["Two Pair"]        = { chips = 20,  mult = 2 },
    ["Three of a Kind"] = { chips = 30,  mult = 3 },
    ["Straight"]        = { chips = 30,  mult = 4 },
    ["Flush"]           = { chips = 35,  mult = 4 },
    ["Full House"]      = { chips = 40,  mult = 4 },
    ["Four of a Kind"]  = { chips = 60,  mult = 7 },
    ["Straight Flush"]  = { chips = 100, mult = 8 },
    ["Five of a Kind"]  = { chips = 120, mult = 12 },
    ["Flush House"]     = { chips = 140, mult = 14 },
    ["Flush Five"]      = { chips = 160, mult = 16 },
}

-- Комбинации от слабой к сильной, в порядке игры.
HandEval.ORDER = {
    "High Card", "Pair", "Two Pair", "Three of a Kind", "Straight", "Flush", "Full House",
    "Four of a Kind", "Straight Flush", "Five of a Kind", "Flush House", "Flush Five",
}
local tier_of = {}
for i, name in ipairs(HandEval.ORDER) do tier_of[name] = i end

-- Сила комбинации: 1 у старшей карты, 12 у "Flush Five".
function HandEval.tier(name) return tier_of[name] end

-- Разбить карты на группы одного ранга: сначала крупные, при равенстве старший ранг.
local function group_by_rank(cards)
    local by_rank, groups = {}, {}
    for _, card in ipairs(cards) do
        local group = by_rank[card.rank]
        if not group then
            group = { rank = card.rank, cards = {} }
            by_rank[card.rank] = group
            groups[#groups + 1] = group
        end
        group.cards[#group.cards + 1] = card
    end
    table.sort(groups, function(a, b)
        if #a.cards ~= #b.cards then return #a.cards > #b.cards end
        return a.rank > b.rank
    end)
    return groups
end

-- Флеш возможен только из пяти карт одной масти.
local function is_flush(cards)
    if #cards ~= 5 then return false end
    for i = 2, 5 do
        if cards[i].suit ~= cards[1].suit then return false end
    end
    return true
end

-- Стрит это пять разных рангов подряд, туз (14) может стоять и в начале: A-2-3-4-5.
local function is_straight(groups)
    if #groups ~= 5 then return false end
    local high, low = groups[1].rank, groups[5].rank
    if high - low == 4 then return true end
    return high == 14 and groups[2].rank == 5 and low == 2
end

-- Определить комбинацию. Возвращает название (как в игре) и список очковых карт,
-- то есть тех, что входят в комбинацию и приносят фишки.
function HandEval.classify(cards)
    local groups = group_by_rank(cards)
    local top = groups[1]
    local second = groups[2]
    local flush = is_flush(cards)

    if #cards == 5 and #top.cards == 5 then
        return flush and "Flush Five" or "Five of a Kind", cards
    end
    if #cards == 5 and #top.cards == 3 and second and #second.cards == 2 then
        return flush and "Flush House" or "Full House", cards
    end
    local straight = is_straight(groups)
    if flush and straight then return "Straight Flush", cards end
    if #top.cards == 4 then return "Four of a Kind", top.cards end
    if flush then return "Flush", cards end
    if straight then return "Straight", cards end
    if #top.cards == 3 then return "Three of a Kind", top.cards end
    if #top.cards == 2 and second and #second.cards == 2 then
        local scoring = {}
        for _, c in ipairs(top.cards) do scoring[#scoring + 1] = c end
        for _, c in ipairs(second.cards) do scoring[#scoring + 1] = c end
        return "Two Pair", scoring
    end
    if #top.cards == 2 then return "Pair", top.cards end
    return "High Card", { top.cards[1] }
end

-- Оценка набора карт: (фишки комбинации + фишки очковых карт) * множитель комбинации.
-- values это таблица {название = {chips, mult}} из игры, без неё берутся значения по умолчанию.
-- Возвращает очки, название комбинации и очковые карты.
function HandEval.score(cards, values)
    local name, scoring = HandEval.classify(cards)
    local value = (values and values[name]) or HandEval.DEFAULT_VALUES[name]
    local chips = value.chips
    for _, card in ipairs(scoring) do
        if not card.debuffed then chips = chips + card.chips end
    end
    return chips * value.mult, name, scoring
end

return HandEval
