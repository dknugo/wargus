-- lobby_custom.lua — кастомное лобби WC2 Friends Edition.
--
-- Открывается вместо стокового multiplayer-menu Wargus. Хост создаёт комнату,
-- остальные присоединяются по Tailscale IP / hostname. Хост блокирует запуск,
-- пока все слоты не в состоянии Ready.
--
-- Зависит от:
--   * `scripts.i18n`       — словарь RU/EN
--   * `scripts.ttf_fonts`  — TTF с кириллицей
--   * Stratagus Lua API:   `RunNetworkGame`, `NetConnectSetupGame`,
--                          `DefineMenuItem`, `MenuEnter`, etc.
--   * `version_check`      — SHA-256 handshake при connect

require("scripts.i18n")
require("scripts.ttf_fonts")
local VersionCheck = require("scripts.version_check")

local LobbyState = {
  map = nil,
  speed = "fast",        -- slow / normal / fast / fastest
  resources = "medium",  -- low / medium / high
  teams = "ffa",         -- ffa / 2v2 / 1v3 / 3v1
  fog = "on",            -- on / revealed
  slots = {},            -- [1..4] = { player = "name", side = "humans"/"orcs"/"random", ready = bool, state = "open"/"closed"/"occupied" }
}

local function currentSlotIndex(playerName)
  for i, slot in ipairs(LobbyState.slots) do
    if slot.player == playerName then return i end
  end
  return nil
end

local function allReady()
  for _, slot in ipairs(LobbyState.slots) do
    if slot.state == "occupied" and not slot.ready then
      return false
    end
  end
  return true
end

-- Применить настройки к Stratagus GameSettings перед стартом.
local function applyGameSettings()
  if GameSettings then
    GameSettings.Resources =
      (LobbyState.resources == "low")    and 1 or
      (LobbyState.resources == "high")   and 3 or 2
    GameSettings.NumUnits = 1
    GameSettings.Opponents = 0  -- no AI in v1.0, SPEC §2.2
    GameSettings.Difficulty = 2
    GameSettings.Terrain = 0
    GameSettings.GameType = 0
    GameSettings.NoFogOfWar = (LobbyState.fog == "revealed")
    GameSettings.RevealMap = (LobbyState.fog == "revealed")

    -- speed → Stratagus CYCLES_PER_SECOND multiplier (wargus defaults: 30)
    local cps =
      (LobbyState.speed == "slow")    and 15 or
      (LobbyState.speed == "normal")  and 30 or
      (LobbyState.speed == "fast")    and 45 or 60
    SetVideoSyncSpeed(100)
    SetGameCycle(0)
    -- CYCLES_PER_SECOND is set engine-side; we pass intent via config:
    WC2F_SetCyclesPerSecond(cps)
  end
end

-- Применить team assignments: слоты в одной команде получают одинаковый
-- Stratagus `Team` ID. Sides назначаются по кнопке Humans/Orcs/Random.
local function applyTeamsAndSides()
  local teams = LobbyState.teams
  for i, slot in ipairs(LobbyState.slots) do
    local teamId
    if teams == "ffa"  then teamId = i
    elseif teams == "2v2" then teamId = (i <= 2) and 1 or 2
    elseif teams == "1v3" then teamId = (i == 1) and 1 or 2
    elseif teams == "3v1" then teamId = (i <= 3) and 1 or 2
    end
    if Players and Players[i] then
      Players[i].Team = teamId
      local side = slot.side
      if side == "random" then
        side = (math.random(2) == 1) and "humans" or "orcs"
      end
      Players[i].Race = (side == "orcs") and RaceOrc or RaceHuman
    end
  end
end

-- Называем публичную функцию, которую дёргает Stratagus menu callback.
function WC2F_StartMatch()
  if not allReady() then
    ErrorPrint(_T("lobby.waitingReady"))
    return
  end
  applyGameSettings()
  applyTeamsAndSides()
  VersionCheck.BroadcastStart()  -- final handshake sanity
  RunNetworkGame()
end

function WC2F_ToggleReady(slotIndex)
  local slot = LobbyState.slots[slotIndex]
  if slot and slot.state == "occupied" then
    slot.ready = not slot.ready
  end
end

function WC2F_CycleSide(slotIndex)
  local slot = LobbyState.slots[slotIndex]
  if not slot or slot.state ~= "occupied" then return end
  local order = { "humans", "orcs", "random" }
  for idx, v in ipairs(order) do
    if slot.side == v then
      slot.side = order[(idx % #order) + 1]
      return
    end
  end
  slot.side = "humans"
end

-- UI binding into Stratagus menu system.
-- Stratagus menu API: DefineMenuItem wraps UI element construction.
-- Here we only sketch the structure — actual layout work goes in patches/.
function WC2F_DrawLobby()
  local menu = {
    title = _T("lobby.heading"),
    font  = "ttf-lobby-18",
    items = {
      { label = _T("lobby.map"),
        type  = "dropdown",
        values = WC2F_ListMaps(),
        get   = function() return LobbyState.map end,
        set   = function(v) LobbyState.map = v end },
      { label = _T("lobby.speed"),
        type  = "dropdown",
        values = { "slow", "normal", "fast", "fastest" },
        get   = function() return LobbyState.speed end,
        set   = function(v) LobbyState.speed = v end },
      { label = _T("lobby.resources"),
        type  = "dropdown",
        values = { "low", "medium", "high" },
        get   = function() return LobbyState.resources end,
        set   = function(v) LobbyState.resources = v end },
      { label = _T("lobby.teams"),
        type  = "dropdown",
        values = { "ffa", "2v2", "1v3", "3v1" },
        get   = function() return LobbyState.teams end,
        set   = function(v) LobbyState.teams = v end },
      { label = _T("lobby.fog"),
        type  = "dropdown",
        values = { "on", "revealed" },
        get   = function() return LobbyState.fog end,
        set   = function(v) LobbyState.fog = v end },
    },
    slots   = LobbyState.slots,
    actions = {
      { label = _T("lobby.ready"),      call = "WC2F_ToggleReady" },
      { label = _T("lobby.startMatch"), call = "WC2F_StartMatch", hostOnly = true },
      { label = _T("lobby.leave"),      call = "WC2F_LeaveLobby" },
    },
  }
  return menu
end

function WC2F_LeaveLobby()
  NetConnectSetupGame()
  RunLobbyMenu = nil
end

return {
  State = LobbyState,
  Draw  = WC2F_DrawLobby,
}
