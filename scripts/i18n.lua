-- i18n.lua — Lua-словарь RU/EN для лобби, чата, экранов статистики и reconnect.
--
-- Использование:
--   require("scripts.i18n")
--   WC2F.SetLang("ru")
--   print(_T("lobby.startMatch"))
--
-- Исходные строки (fallback) — английские, русский словарь перекрывает выборочно.
-- Если ключ отсутствует в обоих словарях — возвращаем сам ключ в угловых скобках
-- (чтобы было видно в UI и легко искать в коде).

WC2F = WC2F or {}

local Dict = {
  en = {
    ["lobby.heading"]             = "Match setup",
    ["lobby.map"]                 = "Map",
    ["lobby.speed"]               = "Game speed",
    ["lobby.speed.slow"]          = "Slow",
    ["lobby.speed.normal"]        = "Normal",
    ["lobby.speed.fast"]          = "Fast",
    ["lobby.speed.fastest"]       = "Fastest",
    ["lobby.resources"]           = "Starting resources",
    ["lobby.resources.low"]       = "Low",
    ["lobby.resources.medium"]    = "Medium",
    ["lobby.resources.high"]      = "High",
    ["lobby.teams"]               = "Teams",
    ["lobby.teams.ffa"]           = "Free-for-all",
    ["lobby.teams.2v2"]           = "2 vs 2",
    ["lobby.teams.1v3"]           = "1 vs 3",
    ["lobby.teams.3v1"]           = "3 vs 1",
    ["lobby.fog"]                 = "Fog of war",
    ["lobby.fog.on"]              = "On",
    ["lobby.fog.revealed"]        = "Revealed map",
    ["lobby.side"]                = "Side",
    ["lobby.side.humans"]         = "Humans",
    ["lobby.side.orcs"]           = "Orcs",
    ["lobby.side.random"]         = "Random",
    ["lobby.slot.open"]           = "Open",
    ["lobby.slot.closed"]         = "Closed",
    ["lobby.slot.ready"]          = "Ready",
    ["lobby.slot.notReady"]       = "Not ready",
    ["lobby.ready"]               = "Ready",
    ["lobby.startMatch"]          = "Start match",
    ["lobby.leave"]               = "Leave",
    ["lobby.hostOnly"]            = "Only the host can start the match",
    ["lobby.waitingReady"]        = "Waiting for all players to be ready…",
    ["versionCheck.mismatch"]     = "Version mismatch — cannot join",
    ["versionCheck.yours"]        = "Your version",
    ["versionCheck.host"]         = "Host version",
    ["versionCheck.updateHint"]   = "Update the launcher and try again.",
    ["reconnect.lost"]            = "{player} lost connection",
    ["reconnect.waiting"]         = "Waiting {seconds}s for reconnect…",
    ["reconnect.dropped"]         = "{player} was dropped",
    ["chat.all"]                  = "[All] ",
    ["chat.allies"]               = "[Allies] ",
    ["stats.heading"]             = "Match summary",
    ["stats.resources"]           = "Resources gathered",
    ["stats.units"]               = "Units built",
    ["stats.kills"]               = "Kills",
    ["stats.buildings"]           = "Buildings built",
    ["stats.apm"]                 = "Actions / min",
    ["stats.close"]               = "Close",
  },
  ru = {
    ["lobby.heading"]             = "Настройка матча",
    ["lobby.map"]                 = "Карта",
    ["lobby.speed"]               = "Скорость",
    ["lobby.speed.slow"]          = "Медленная",
    ["lobby.speed.normal"]        = "Обычная",
    ["lobby.speed.fast"]          = "Быстрая",
    ["lobby.speed.fastest"]       = "Максимальная",
    ["lobby.resources"]           = "Стартовые ресурсы",
    ["lobby.resources.low"]       = "Мало",
    ["lobby.resources.medium"]    = "Средне",
    ["lobby.resources.high"]      = "Много",
    ["lobby.teams"]               = "Команды",
    ["lobby.teams.ffa"]           = "Каждый сам за себя",
    ["lobby.teams.2v2"]           = "2 на 2",
    ["lobby.teams.1v3"]           = "1 против 3",
    ["lobby.teams.3v1"]           = "3 против 1",
    ["lobby.fog"]                 = "Туман войны",
    ["lobby.fog.on"]              = "Включён",
    ["lobby.fog.revealed"]        = "Карта открыта",
    ["lobby.side"]                = "Сторона",
    ["lobby.side.humans"]         = "Люди",
    ["lobby.side.orcs"]           = "Орки",
    ["lobby.side.random"]         = "Случайно",
    ["lobby.slot.open"]           = "Открыт",
    ["lobby.slot.closed"]         = "Закрыт",
    ["lobby.slot.ready"]          = "Готов",
    ["lobby.slot.notReady"]       = "Не готов",
    ["lobby.ready"]               = "Готов",
    ["lobby.startMatch"]          = "Запустить матч",
    ["lobby.leave"]               = "Выйти",
    ["lobby.hostOnly"]            = "Запустить может только хост",
    ["lobby.waitingReady"]        = "Ждём готовность всех игроков…",
    ["versionCheck.mismatch"]     = "Версии не совпадают — нельзя присоединиться",
    ["versionCheck.yours"]        = "Ваша версия",
    ["versionCheck.host"]         = "Версия хоста",
    ["versionCheck.updateHint"]   = "Обнови лаунчер и попробуй снова.",
    ["reconnect.lost"]            = "{player} потерял соединение",
    ["reconnect.waiting"]         = "Ждём {seconds} сек…",
    ["reconnect.dropped"]         = "{player} выбыл",
    ["chat.all"]                  = "[Всем] ",
    ["chat.allies"]               = "[Союзникам] ",
    ["stats.heading"]             = "Итоги матча",
    ["stats.resources"]           = "Добыто ресурсов",
    ["stats.units"]               = "Произведено юнитов",
    ["stats.kills"]               = "Убийств",
    ["stats.buildings"]           = "Построено зданий",
    ["stats.apm"]                 = "Действий в минуту",
    ["stats.close"]               = "Закрыть",
  },
}

local currentLang = "en"

function WC2F.SetLang(lang)
  if Dict[lang] then
    currentLang = lang
  end
end

function WC2F.GetLang()
  return currentLang
end

local function interpolate(s, vars)
  if not vars then return s end
  return (s:gsub("{(%w+)}", function(k) return tostring(vars[k] or ("{" .. k .. "}")) end))
end

-- Global shortcut. `_T("lobby.map")` or `_T("reconnect.waiting", {seconds=42})`.
function _T(key, vars)
  local s = (Dict[currentLang] and Dict[currentLang][key])
         or (Dict.en and Dict.en[key])
         or ("<" .. key .. ">")
  return interpolate(s, vars)
end
