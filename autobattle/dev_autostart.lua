-- ТОЛЬКО ДЛЯ ОТЛАДКИ. Подключается из mod.lua, если задана переменная окружения AB_DEV.
-- Сам запускает забег и выбирает блайнд, чтобы проверять мод без кликов мышью.
--
-- Дополнительные переменные окружения:
--   AB_MODE       режим мода: auto (по умолчанию), assistant или off
--   AB_STRATEGY   идентификатор стратегии
--   AB_MENU       проверка экрана выбора: любое значение открывает его из окна настройки,
--                 значение "play" открывает его путём кнопки Play (обучение не пройдено)
--   AB_LANG       язык игры, например ru
--   AB_LANGMENU   открыть список языков
--   AB_LANGSW     переключить язык через обработчик меню, например ja

io.stdout:setvbuf("no")

local Config = require "autobattle/config"
if os.getenv("AB_STRATEGY") then Config.strategy = os.getenv("AB_STRATEGY") end
Config.mode = os.getenv("AB_MODE") or "auto"

local timer = 0
local started = false
local selected_at = -1
local original_update = Game.update

-- Сценарий по таймеру: язык, список языков, экран выбора, старт забега и выбор блайнда.
function Game:update(dt)
    original_update(self, dt)
    timer = timer + dt

    if os.getenv("AB_LANG") and timer > 1 and not self.ab_lang then
        self.ab_lang = true
        G.SETTINGS.language = os.getenv("AB_LANG")
        G:set_language()
    end

    if os.getenv("AB_LANGMENU") and timer > 8 and not self.ab_langmenu then
        self.ab_langmenu = true
        print("[dev] открываю список языков")
        G.SETTINGS.paused = true
        G.FUNCS.overlay_menu({ definition = G.UIDEF.language_selector() })
    end

    if os.getenv("AB_LANGSW") and timer > 8 and not self.ab_langsw then
        self.ab_langsw = true
        print("[dev] переключаю язык через меню: " .. os.getenv("AB_LANGSW"))
        G.FUNCS.change_lang({ config = { ref_table = G.LANGUAGES[os.getenv("AB_LANGSW")] } })
    end

    if os.getenv("AB_MENU") then
        if not started and G.STAGE == G.STAGES.MAIN_MENU and timer > 6 and not self.ab_menu_step then
            self.ab_menu_step = 1
            print("[dev] открываю экран выбора")
            G.SETTINGS.current_setup = 'New Run'
            G.forced_seed = "ABTEST"
            if os.getenv("AB_MENU") == "play" then
                G.FUNCS.start_run({ config = { id = 'main_menu_play' } }, { stake = 1, seed = "ABTEST" })
            else
                G.FUNCS.start_setup_run({ config = { id = 'dev_play' } })
            end
        elseif self.ab_menu_step == 1 and timer > 12 then
            self.ab_menu_step = 2
            print("[dev] переключаю: режим 2, стратегия 3")
            G.FUNCS.ab_change_mode({ to_key = 2 })
            G.FUNCS.ab_change_strategy({ to_key = 3 })
        elseif self.ab_menu_step == 2 and timer > 24 then
            self.ab_menu_step = 3
            started = true
            print("[dev] нажимаю Начать забег")
            G.FUNCS.ab_start_run()
        end
    elseif not started and G.STAGE == G.STAGES.MAIN_MENU and timer > 6 then
        started = true
        print("[dev] старт забега")
        G.FUNCS.start_run(nil, { stake = 1, seed = "ABTEST" })
    end

    if started and G.STATE == G.STATES.BLIND_SELECT and G.blind_select and timer - selected_at > 5 then
        selected_at = timer
        print("[dev] выбор блайнда")
        local key = G.GAME.round_resets.blind_choices[G.GAME.blind_on_deck]
        G.FUNCS.select_blind({ config = { ref_table = G.P_BLINDS[key] } })
    end
end
