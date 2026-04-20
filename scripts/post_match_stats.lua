-- post_match_stats.lua — экран сводной статистики после матча.
--
-- Показывается поверх GameOver-экрана Wargus. Данные собираются из
-- Stratagus Player struct'ов (Resources[], TotalUnits, KilledUnits,
-- TotalBuildings) + наш APM-счётчик, который патчится в input.cpp.
--
-- В v1.0 без персистентной статистики между матчами (SPEC §5.7).

require("scripts.i18n")
require("scripts.ttf_fonts")

-- APM: stratagus не ведёт, мы делаем свой простой счётчик в engine-патче
-- 0005-apm-counter.patch (не в нашем текущем плане, но hook уже зарезервирован)
local function apmFor(playerIdx)
  if type(GetPlayerAPM) == "function" then
    return GetPlayerAPM(playerIdx)
  end
  return 0
end

local function collectStats()
  local rows = {}
  for i = 0, 3 do
    local p = Players and Players[i]
    if p and p.Type ~= PlayerNobody then
      local totalResources =
        (p.Resources[1] or 0) +   -- Gold
        (p.Resources[2] or 0) +   -- Wood
        (p.Resources[3] or 0)     -- Oil
      rows[#rows + 1] = {
        name      = p.Name or ("Player " .. i),
        race      = (p.Race == RaceOrc) and "orcs" or "humans",
        resources = totalResources,
        units     = p.TotalUnits or 0,
        kills     = p.TotalKills or 0,
        buildings = p.TotalBuildings or 0,
        apm       = apmFor(i),
      }
    end
  end
  return rows
end

function WC2F_ShowPostMatchStats()
  local rows = collectStats()
  if not DefinePanel then return end

  DefinePanel({
    name = "post-match-stats",
    font = "ttf-lobby-14",
    title = _T("stats.heading"),
    columns = {
      _T("lobby.side"),
      _T("stats.resources"),
      _T("stats.units"),
      _T("stats.kills"),
      _T("stats.buildings"),
      _T("stats.apm"),
    },
    rows = rows,
    close_label = _T("stats.close"),
    on_close = function()
      -- вернуться в лобби для реванша
      if type(ReturnToLobby) == "function" then
        ReturnToLobby()
      end
    end,
  })
end

-- Cхвачен в lifecycle hook после replay_autosave, чтобы оба успели отработать.
if type(RegisterGameOverCallback) == "function" then
  RegisterGameOverCallback(function(_result)
    WC2F_ShowPostMatchStats()
  end)
end
