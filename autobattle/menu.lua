-- Экран выбора режима и стратегии при запуске забега.
-- Встраивается обёртками (паттерн "Декоратор") вокруг двух путей запуска: кнопки "Играть"
-- в окне настройки забега и прямого запуска кнопкой Play в главном меню, который игра
-- использует, пока не пройдено обучение. Вместо немедленного старта показывается наш экран,
-- а его кнопка "Начать забег" вызывает исходную функцию игры с теми же аргументами.

local Config   = require "autobattle/config"
local Registry = require "autobattle/strategies/registry"
local Texts    = require "autobattle/texts"
local Compat   = require "autobattle/compat"

-- proceed это действие, которое запустит забег после выбора, а description строка
-- с описанием стратегии, которую игра сама обновляет на экране.
local Menu = {
    proceed = nil,
    state = { description = "" },
}

local MODES = { "auto", "assistant", "off" }

local function index_of(list, value)
    for i, v in ipairs(list) do if v == value then return i end end
    return 1
end

-- Идентификаторы стратегий в порядке реестра.
local function strategy_ids()
    local ids = {}
    for i, strategy in ipairs(Registry.list()) do ids[i] = strategy.id end
    return ids
end

-- Описание интерфейса экрана в формате игры (дерево узлов UI).
local function build_definition()
    local texts = Texts.get()

    local mode_names = {}
    for i, id in ipairs(MODES) do mode_names[i] = texts.modes[id] end

    local ids = strategy_ids()
    local strategy_names = {}
    for i, id in ipairs(ids) do strategy_names[i] = Texts.strategy_name(id) end

    Menu.state.description = Texts.strategy_description(Config.strategy)

    return create_UIBox_generic_options({
        back_func = "ab_start_run",
        back_label = texts.start,
        back_colour = G.C.BLUE,
        contents = {
            {n = G.UIT.R, config = {align = "cm", padding = 0.1}, nodes = {
                {n = G.UIT.T, config = {text = texts.title, scale = 0.8, colour = G.C.UI.TEXT_LIGHT, shadow = true}},
            }},
            create_option_cycle({
                label = texts.mode_label, options = mode_names, w = 5, colour = G.C.BLUE,
                current_option = index_of(MODES, Config.mode), opt_callback = "ab_change_mode",
            }),
            create_option_cycle({
                label = texts.strategy_label, options = strategy_names, w = 5, colour = G.C.RED,
                current_option = index_of(ids, Config.strategy), opt_callback = "ab_change_strategy",
            }),
            {n = G.UIT.R, config = {align = "cm", minh = 0.7, minw = 7}, nodes = {
                {n = G.UIT.T, config = {ref_table = Menu.state, ref_value = "description", scale = 0.4, colour = G.C.UI.TEXT_LIGHT}},
            }},
        },
    })
end

-- Показать экран. proceed: функция, которая запустит забег после нажатия "Начать забег".
function Menu.open(proceed)
    Menu.proceed = proceed
    if G.OVERLAY_MENU then G.FUNCS.exit_overlay_menu() end
    G.SETTINGS.paused = true
    G.FUNCS.overlay_menu({ definition = build_definition() })
end

-- Регистрирует обратные вызовы кнопок экрана (игра ищет их в таблице G.FUNCS по имени)
-- и ставит обёртки на запуск забега.
-- Вызов start_setup_run без аргумента означает быстрый перезапуск удержанием R: экран
-- там не показывается, иначе игра успела бы сбросить временные настройки забега раньше,
-- чем игрок ответит. Прямой запуск Play узнаётся по идентификатору кнопки.
function Menu.install()
    G.FUNCS.ab_change_mode = function(args)
        Config.mode = MODES[args.to_key]
    end

    G.FUNCS.ab_change_strategy = function(args)
        local id = strategy_ids()[args.to_key]
        Config.strategy = id
        Menu.state.description = Texts.strategy_description(id)
    end

    G.FUNCS.ab_start_run = function()
        local proceed = Menu.proceed
        Menu.proceed = nil
        if proceed then proceed() end
    end

    Compat.wrap(G.FUNCS, "start_setup_run", "G.FUNCS.start_setup_run", function(original_start_setup_run)
        return function(e)
            if e then
                Menu.open(function() original_start_setup_run(e) end)
            else
                original_start_setup_run(e)
            end
        end
    end)

    Compat.wrap(G.FUNCS, "start_run", "G.FUNCS.start_run", function(original_start_run)
        return function(e, args)
            if e and e.config and e.config.id == "main_menu_play" then
                Menu.open(function() original_start_run(e, args) end)
            else
                original_start_run(e, args)
            end
        end
    end)
end

return Menu
