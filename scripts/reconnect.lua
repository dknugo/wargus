-- reconnect.lua — UX для disconnect / reconnect (SPEC §5.6).
--
-- Heavy lifting (пауза, re-keying UDP, recovery) делается в C++-патче
-- `engine-fork/patches/0003-pause-on-disconnect-ui.patch`. Тут только overlay и
-- локализованные строки.

require("scripts.i18n")
require("scripts.ttf_fonts")

local DISCONNECT_TIMEOUT_SEC = 60   -- соответствует SPEC §5.6

local Overlay = nil

local function show(playerName, secondsLeft)
  if not DefineOverlay then return end
  Overlay = DefineOverlay({
    name = "reconnect-overlay",
    font = "ttf-lobby-18",
    lines = {
      _T("reconnect.lost",    { player = playerName }),
      _T("reconnect.waiting", { seconds = secondsLeft }),
    },
  })
end

local function hide()
  if Overlay and type(Overlay.Close) == "function" then
    Overlay:Close()
  end
  Overlay = nil
end

local function dropped(playerName)
  if DefineOverlay then
    DefineOverlay({
      name = "dropped-overlay",
      font = "ttf-lobby-14",
      lines = { _T("reconnect.dropped", { player = playerName }) },
      auto_close_sec = 4,
    })
  end
end

-- Stratagus вызывает эти хуки по событиям сети (патч выставляет их).
function WC2F_OnPlayerDisconnected(playerName)
  show(playerName, DISCONNECT_TIMEOUT_SEC)
  -- Пауза делается в engine-патче; тут только UI.
end

function WC2F_OnPlayerReconnected(_playerName)
  hide()
end

function WC2F_OnPlayerDropped(playerName)
  hide()
  dropped(playerName)
end

function WC2F_OnReconnectCountdown(playerName, secondsLeft)
  show(playerName, secondsLeft)
end

if type(RegisterNetworkCallbacks) == "function" then
  RegisterNetworkCallbacks({
    on_disconnected      = WC2F_OnPlayerDisconnected,
    on_reconnected       = WC2F_OnPlayerReconnected,
    on_dropped           = WC2F_OnPlayerDropped,
    on_reconnect_tick    = WC2F_OnReconnectCountdown,
  })
end
