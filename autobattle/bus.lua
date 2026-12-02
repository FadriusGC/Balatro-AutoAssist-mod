-- Простая шина событий (шаблон "Наблюдатель").
-- Части мода не знают друг о друге: исполнитель сообщает "принято решение",
-- а журнал и интерфейс ассистента на это подписываются.

local Bus = { handlers = {} }

-- Подписаться на событие name. Обработчик получает данные события.
function Bus.on(name, handler)
    Bus.handlers[name] = Bus.handlers[name] or {}
    table.insert(Bus.handlers[name], handler)
end

-- Сообщить о событии всем подписчикам. Ошибка в одном обработчике не ломает остальных.
function Bus.emit(name, data)
    for _, handler in ipairs(Bus.handlers[name] or {}) do
        local ok, err = pcall(handler, data)
        if not ok then print("[autobattle] ошибка обработчика " .. name .. ": " .. tostring(err)) end
    end
end

return Bus
