-- hotkeys_classic.lua — классические WC2 BNE горячие клавиши.
--
-- Активируется, когда launcher передаёт `-l hotkeys=classic`.
-- См. scripts/hotkeys_grid.lua для альтернативной схемы.

-- Stratagus хранит hotkey mapping в глобальных SetHotkey*() вызовах.
-- Эта схема имитирует WC2 BNE mappings — B=build, P=peasant и т.д.

-- Unit commands
SetHotkey("UnitAttack",       "a")
SetHotkey("UnitMove",         "m")
SetHotkey("UnitStop",         "s")
SetHotkey("UnitPatrol",       "p")
SetHotkey("UnitHold",         "h")

-- Peasant / peon special abilities
SetHotkey("PeasantBuild",     "b")
SetHotkey("PeasantRepair",    "r")
SetHotkey("PeasantMine",      "g")   -- Gather
SetHotkey("PeasantChop",      "c")

-- Building sub-menus (town hall / keep / castle)
SetHotkey("TrainPeasant",     "p")
SetHotkey("TrainFootman",     "f")
SetHotkey("TrainArcher",      "a")
SetHotkey("TrainKnight",      "k")
SetHotkey("TrainMage",        "m")
SetHotkey("TrainGryphon",     "g")

-- Spells
SetHotkey("SpellHeal",        "h")
SetHotkey("SpellInvisibility","i")
SetHotkey("SpellBlizzard",    "b")
SetHotkey("SpellBloodlust",   "l")
SetHotkey("SpellRunes",       "r")
SetHotkey("SpellDeathCoil",   "c")

-- Camera / UI
SetHotkey("CameraCenter",     "space")
SetHotkey("CenterOnHero",     "F1")
SetHotkey("ChatAll",          "return")
SetHotkey("ChatAllies",       "shift+return")
