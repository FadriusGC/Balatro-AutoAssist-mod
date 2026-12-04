-- Тесты ядра мода. Запуск из корня репозитория:
--   lovec.exe tests
-- Игра для них не нужна: ядро и стратегии не зависят от объектов игры.

package.path = "./?.lua;" .. package.path

local HandEval = require "autobattle/core/hand_eval"
local Combos   = require "autobattle/core/combos"
local Search   = require "autobattle/core/search"

local failed, total = 0, 0

local function check(name, condition)
    total = total + 1
    if not condition then
        failed = failed + 1
        print("ПРОВАЛ: " .. name)
    end
end

-- Короткая запись карты: ранг, масть (H, D, C, S), фишки по умолчанию как в игре.
local function card(rank, suit)
    local chips = rank == 14 and 11 or (rank > 10 and 10 or rank)
    return { rank = rank, suit = suit, chips = chips }
end

local function classify(...) return (HandEval.classify({ ... })) end

-- Определение комбинаций.
check("старшая карта", classify(card(2, "H"), card(5, "D"), card(9, "C"), card(11, "S"), card(13, "H")) == "High Card")
check("пара", classify(card(2, "H"), card(2, "D"), card(9, "C")) == "Pair")
check("две пары", classify(card(2, "H"), card(2, "D"), card(9, "C"), card(9, "S")) == "Two Pair")
check("тройка", classify(card(7, "H"), card(7, "D"), card(7, "C")) == "Three of a Kind")
check("стрит", classify(card(5, "H"), card(6, "D"), card(7, "C"), card(8, "S"), card(9, "H")) == "Straight")
check("стрит с тузом снизу", classify(card(14, "H"), card(2, "D"), card(3, "C"), card(4, "S"), card(5, "H")) == "Straight")
check("стрит с тузом сверху", classify(card(10, "H"), card(11, "D"), card(12, "C"), card(13, "S"), card(14, "H")) == "Straight")
check("нет стрита через короля", classify(card(12, "H"), card(13, "D"), card(14, "C"), card(2, "S"), card(3, "H")) == "High Card")
check("флеш", classify(card(2, "H"), card(5, "H"), card(9, "H"), card(11, "H"), card(13, "H")) == "Flush")
check("фулл-хаус", classify(card(3, "H"), card(3, "D"), card(3, "C"), card(8, "S"), card(8, "H")) == "Full House")
check("каре", classify(card(4, "H"), card(4, "D"), card(4, "C"), card(4, "S"), card(9, "H")) == "Four of a Kind")
check("стрит-флеш", classify(card(5, "H"), card(6, "H"), card(7, "H"), card(8, "H"), card(9, "H")) == "Straight Flush")
check("четыре карты одной масти не флеш", classify(card(2, "H"), card(5, "H"), card(9, "H"), card(11, "H")) == "High Card")

-- Очковые карты: у пары очки считаются только с карт пары.
local _, scoring = HandEval.classify({ card(2, "H"), card(2, "D"), card(13, "C") })
check("у пары две очковые карты", #scoring == 2)

-- Оценка: пара двоек = (10 + 2 + 2) * 2 = 28.
local score, name = HandEval.score({ card(2, "H"), card(2, "D"), card(13, "C") })
check("очки пары двоек", score == 28 and name == "Pair")

-- Игра может передать повышенный уровень комбинации.
local boosted = HandEval.score({ card(2, "H"), card(2, "D") }, { Pair = { chips = 25, mult = 4 } })
check("учёт значений из игры", boosted == (25 + 4) * 4)

-- Перебор: из 5 карт наборов размера 1..5 ровно 31.
local count = 0
Combos.each(5, 1, 5, function() count = count + 1 end)
check("число наборов из 5 карт", count == 31)

-- Досрочная остановка перебора.
local seen = 0
Combos.each(8, 1, 5, function() seen = seen + 1; return seen == 3 end)
check("досрочная остановка", seen == 3)

-- Поиск лучшего розыгрыша: из руки с парой тузов должна выбраться хотя бы пара.
local snapshot = {
    max_select = 5,
    cards = {
        { index = 1, rank = 14, suit = "H", chips = 11 },
        { index = 2, rank = 14, suit = "D", chips = 11 },
        { index = 3, rank = 3,  suit = "C", chips = 3 },
        { index = 4, rank = 8,  suit = "S", chips = 8 },
        { index = 5, rank = 9,  suit = "H", chips = 9 },
    },
}
local best = Search.best_play(snapshot)
check("лучший розыгрыш: пара тузов", best.name == "Pair" and #best.indices == 2 and best.indices[1] == 1 and best.indices[2] == 2)

-- Стратегии.
local Registry = require "autobattle/strategies/registry"
require "autobattle/strategies/max_score"
require "autobattle/strategies/suit"
require "autobattle/strategies/ranks"
require "autobattle/strategies/pace"

-- Снимок руки из списка пар {ранг, масть}. goal и сбросы задаются отдельно.
local function make_snapshot(list, opts)
    opts = opts or {}
    local cards = {}
    for i, pair in ipairs(list) do
        local c = card(pair[1], pair[2])
        c.index = i
        cards[i] = c
    end
    return {
        cards = cards, max_select = 5,
        goal = opts.goal or 100000, scored = opts.scored or 0,
        hands_left = opts.hands_left or 4, discards_left = opts.discards_left or 3,
    }
end

local function choose(id, snap) return Registry.get(id).choose(snap) end

-- "Вокруг масти": четыре червы и четыре других карты, сбрасываем не-червы (до 5).
local hearts = make_snapshot({ {2,"H"}, {5,"H"}, {9,"H"}, {12,"H"}, {3,"C"}, {7,"D"}, {8,"S"}, {10,"C"} })
local d = choose("suit", hearts)
check("масть: сброс", d.action == "discard" and #d.indices == 4)
local only_off = true
for _, i in ipairs(d.indices) do if hearts.cards[i].suit == "H" then only_off = false end end
check("масть: черви остаются", only_off)

-- Без сбросов стратегия обязана сыграть.
hearts.discards_left = 0
check("масть: без сбросов играет", choose("suit", hearts).action == "play")

-- Если розыгрыш добивает блайнд, сбрасывать не нужно.
local easy = make_snapshot({ {2,"H"}, {5,"H"}, {9,"H"}, {12,"H"}, {3,"C"}, {7,"D"}, {8,"S"}, {10,"C"} }, { goal = 10 })
check("масть: добивает блайнд", choose("suit", easy).action == "play")

-- "Вокруг рангов": пара королей остаётся, остальное сбрасывается.
local pairs_hand = make_snapshot({ {13,"H"}, {13,"D"}, {2,"C"}, {5,"S"}, {7,"H"}, {9,"D"}, {4,"C"}, {6,"S"} })
d = choose("ranks", pairs_hand)
check("ранги: сброс пяти лишних", d.action == "discard" and #d.indices == 5)
local kept_pair = true
for _, i in ipairs(d.indices) do if pairs_hand.cards[i].rank == 13 then kept_pair = false end end
check("ранги: короли остаются", kept_pair)

-- "По цели": если розыгрыш достаточен для графика, сбросов нет.
local pace_ok = make_snapshot({ {14,"H"}, {14,"D"}, {2,"C"}, {5,"S"}, {7,"H"}, {9,"D"}, {4,"C"}, {6,"S"} }, { goal = 40 })
check("по цели: идёт по графику", choose("pace", pace_ok).action == "play")
-- Цель недостижима одной рукой: сбрасываем лишнее, пару тузов оставляем.
local pace_bad = make_snapshot({ {14,"H"}, {14,"D"}, {2,"C"}, {5,"S"}, {7,"H"}, {9,"D"}, {4,"C"}, {6,"S"} }, { goal = 5000 })
d = choose("pace", pace_bad)
check("по цели: отстаёт, сбрасывает", d.action == "discard")

-- Любая стратегия возвращает допустимый набор (1..5 карт, номера в пределах руки).
for _, strategy in ipairs(Registry.list()) do
    local result = strategy.choose(pairs_hand)
    local valid = #result.indices >= 1 and #result.indices <= 5
    for _, i in ipairs(result.indices) do if i < 1 or i > #pairs_hand.cards then valid = false end end
    check("допустимый ход: " .. strategy.id, valid)
end

-- Осторожное подключение: отсутствующая функция не вызывает ошибку, существующая подменяется.
local Compat = require "autobattle/compat"
local owner = { present = function(x) return x + 1 end }
check("подмена отсутствующей функции пропускается", Compat.wrap(owner, "missing", "тестовой функции", function() error("не должно вызываться") end) == false and owner.missing == nil)
check("подмена пустого владельца пропускается", Compat.wrap(nil, "anything", "тестовой функции", function() end) == false)
check("подмена существующей функции", Compat.wrap(owner, "present", "тестовой функции", function(original) return function(x) return original(x) * 10 end end) == true and owner.present(1) == 20)

print(string.format("Тесты: %d, провалено: %d", total, failed))
love.event.quit(failed == 0 and 0 or 1)
