-- version_check.lua — SHA-256 handshake при подключении клиента к хосту.
--
-- При connect клиент и хост обмениваются:
--   1. semver строкой версии клиента/лаунчера
--   2. SHA-256 хешем, вычисленным над всеми Lua-скриптами и критичными
--      data-файлами (maps, balance, UI).
--
-- Mismatch любого из двух значений → отказ в join с диагностическим
-- сообщением. Совпадение → игра продолжается с обычным lockstep-handshake.

require("scripts.i18n")

local VersionCheck = {}

VersionCheck.LocalVersion = "0.1.0"  -- bumps вместе с git tag на release
VersionCheck.LocalHash = nil          -- lazy — считается при первом вызове

-- Stratagus предоставит нам `ComputeAssetsHash()` через C++ биндинг
-- (см. engine-fork/patches/0003-pause-on-disconnect-ui.patch — тот же биндинг
-- поставляется в отдельном патче 0004-assets-hash.patch). Если функция
-- недоступна (dev-mode без патча), возвращаем "dev".
local function localHash()
  if VersionCheck.LocalHash then return VersionCheck.LocalHash end
  if type(ComputeAssetsHash) == "function" then
    VersionCheck.LocalHash = ComputeAssetsHash()
  else
    VersionCheck.LocalHash = "dev"
  end
  return VersionCheck.LocalHash
end

-- Вызывается, когда клиент присоединился к хосту и получил hostVersion/hostHash
-- через NetConnectHandshake.
function VersionCheck.OnClientHandshake(hostVersion, hostHash)
  local lv = VersionCheck.LocalVersion
  local lh = localHash()

  if hostVersion ~= lv or hostHash ~= lh then
    local msg = _T("versionCheck.mismatch") .. "\n\n"
             .. _T("versionCheck.yours") .. ": " .. lv .. " / " .. string.sub(lh or "?", 1, 12) .. "\n"
             .. _T("versionCheck.host")  .. ": " .. (hostVersion or "?") .. " / "
                                         .. string.sub(hostHash or "?", 1, 12) .. "\n\n"
             .. _T("versionCheck.updateHint")
    if type(NetDisconnect) == "function" then
      NetDisconnect(msg)
    else
      ErrorPrint(msg)
    end
    return false
  end
  return true
end

-- Хост: отправляет свои версию+хеш каждому новому клиенту до того, как
-- тот отправит player-name и присоединится к слоту.
function VersionCheck.OnHostAcceptConnection(clientId)
  local v = VersionCheck.LocalVersion
  local h = localHash()
  if type(NetSendVersionPacket) == "function" then
    NetSendVersionPacket(clientId, v, h)
  end
end

-- Перед startup: последний sanity-check что у всех подключённых игроков
-- хеши совпали. Защита от TOCTOU (клиент поменял файлы между connect и start).
function VersionCheck.BroadcastStart()
  if type(NetBroadcastAssetsHash) == "function" then
    NetBroadcastAssetsHash(localHash())
  end
end

return VersionCheck
