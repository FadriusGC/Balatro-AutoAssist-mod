-- Точка входа мода. Подключается одной строкой из main.lua игры:
--   require "autobattle/init"
-- Сам мод лежит в mod.lua, а здесь он загружается под защитой: если при загрузке что-то
-- пойдёт не так (например, другая версия игры), игра всё равно запустится, а причина
-- будет выведена в консоль (см. ADR-019).

local ok, result = pcall(require, "autobattle/mod")
if not ok then
    print("[autobattle] мод не загружен из-за ошибки: " .. tostring(result))
    return nil
end

return result
