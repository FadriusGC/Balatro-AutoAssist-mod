-- Защита от вылета при работе с языками, для которых в репозитории нет файла шрифта.
-- В сборке нет шрифтов китайского, японского и корейского языков. Игра строит список языков,
-- рисуя название каждого его собственным шрифтом, и при пустом шрифте вылетает с ошибкой
-- в engine/ui.lua (см. ADR-018). Здесь такие языки скрываются из списка, а их выбор игнорируется.

local Compat = require "autobattle/compat"

local Guard = {}

-- Язык недоступен, если его шрифт не загружен.
local function unavailable(lang)
    return lang.font and not lang.font.FONT
end

function Guard.install()
    -- 1. Список языков: на время построения помечаем недоступные языки как скрытые.
    --    Игра сама пропускает языки с пометкой omit, мы её ставим и сразу снимаем.
    Compat.wrap(G.UIDEF, "language_selector", "G.UIDEF.language_selector", function(original_selector)
        return function()
            local hidden = {}
            for _, lang in pairs(G.LANGUAGES) do
                if not lang.omit and unavailable(lang) then
                    lang.omit = true
                    hidden[#hidden + 1] = lang
                end
            end
            local ok, result = pcall(original_selector)
            for _, lang in ipairs(hidden) do lang.omit = nil end
            if not ok then error(result, 0) end
            return result
        end
    end)

    -- 2. Выбор языка: на случай выбора с клавиатуры или геймпада, минуя список.
    Compat.wrap(G.FUNCS, "change_lang", "G.FUNCS.change_lang", function(original_change_lang)
        return function(e)
            local lang = e and e.config and e.config.ref_table
            if lang and unavailable(lang) then
                print("[autobattle] язык \"" .. tostring(lang.key) .. "\" недоступен: в resources/fonts нет файла его шрифта")
                return
            end
            original_change_lang(e)
        end
    end)
end

return Guard
