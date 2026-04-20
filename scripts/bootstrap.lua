-- bootstrap.lua — единая точка подключения всех overlay-скриптов.
--
-- Stratagus launcher передаёт `-l lang=ru` / `-l hotkeys=classic`. Мы
-- парсим эти hint'ы и загружаем нужные модули.

local function parseCliHints()
  local hints = {}
  -- Stratagus кладёт `-l key=value` пары в global `LauncherHints` (патч
  -- engine-fork/patches/0006-launcher-hints.patch). Fallback на пустую таблицу.
  if type(LauncherHints) == "table" then
    for k, v in pairs(LauncherHints) do hints[k] = v end
  end
  return hints
end

local hints = parseCliHints()

require("scripts.i18n")
WC2F.SetLang(hints.lang or "en")

require("scripts.ttf_fonts")
require("scripts.version_check")
require("scripts.lobby_custom")
require("scripts.replay_autosave")
require("scripts.post_match_stats")
require("scripts.reconnect")

-- Hotkeys
if hints.hotkeys == "grid" then
  require("scripts.hotkeys_grid")
else
  require("scripts.hotkeys_classic")
end

print(string.format(
  "WC2 Friends Edition overlays loaded (lang=%s, hotkeys=%s)",
  hints.lang or "en",
  hints.hotkeys or "classic"
))
