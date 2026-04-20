-- replay_autosave.lua — автоматическое сохранение replay после GameOver.
--
-- Stratagus хранит replay как список команд + initial RNG seed — lockstep
-- делает запись почти бесплатной. Наш overlay просто цепляет hook на
-- GameOver и записывает в platform-specific папку с metadata (версия + hash
-- ассетов), чтобы `replay_load.lua` мог отказаться проигрывать несовместимую
-- версию.

require("scripts.i18n")
local VersionCheck = require("scripts.version_check")

local function replayDir()
  -- Stratagus exposes `GetUserDataDir()` (patched in engine-fork/patches/) which
  -- returns platform-specific app support dir:
  --   macOS: ~/Library/Application Support/warcraft2-friends/
  --   win:   %APPDATA%/warcraft2-friends/
  --   linux: ~/.local/share/warcraft2-friends/
  local base = (type(GetUserDataDir) == "function" and GetUserDataDir()) or "."
  return base .. "/replays"
end

local function timestamp()
  return os.date("%Y-%m-%d_%H%M")
end

function WC2F_OnGameOver(result)
  local dir = replayDir()
  -- mkdir -p (Stratagus ships MakeDirectory in Lua)
  if type(MakeDirectory) == "function" then
    MakeDirectory(dir)
  end

  local name = timestamp() .. "_" .. (result or "end") .. ".rep"
  local path = dir .. "/" .. name

  local header = {
    version = VersionCheck.LocalVersion,
    hash    = VersionCheck.LocalHash or "unknown",
    map     = (LobbyState and LobbyState.map) or "unknown",
    date    = os.date("%Y-%m-%dT%H:%M:%S"),
  }

  if type(SaveReplayTo) == "function" then
    SaveReplayTo(path, header)
  else
    ErrorPrint("SaveReplayTo not available — engine patch missing")
  end

  print("Replay saved: " .. path)
end

-- Register hook with Wargus game lifecycle. `RegisterGameOverCallback` is
-- provided by the Wargus Lua API.
if type(RegisterGameOverCallback) == "function" then
  RegisterGameOverCallback(WC2F_OnGameOver)
end
