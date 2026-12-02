-- Перебор наборов карт. Чистая функция, не зависит от игры.

local Combos = {}

-- Вызывает visit(indices) для каждого набора из min_size..max_size номеров карт
-- среди 1..count. Номера в наборе идут по возрастанию.
-- Если visit вернёт true, перебор прекращается досрочно.
function Combos.each(count, min_size, max_size, visit)
    local current = {}
    local stop = false

    local function build(start, size)
        if stop then return end
        if size >= min_size then
            -- Передаём копию, чтобы вызывающий мог сохранить набор.
            local copy = {}
            for i = 1, size do copy[i] = current[i] end
            if visit(copy) then stop = true; return end
        end
        if size == max_size then return end
        for i = start, count do
            current[size + 1] = i
            build(i + 1, size + 1)
            if stop then return end
        end
    end

    build(1, 0)
end

return Combos
