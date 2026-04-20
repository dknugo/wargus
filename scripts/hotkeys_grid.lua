-- hotkeys_grid.lua — сеточная QWE/ASD/ZXC раскладка (SC2-style).
--
-- Активируется, когда launcher передаёт `-l hotkeys=grid`. Кнопки команд в
-- command card располагаются сеткой 3x3:
--
--    Q W E            TrainA TrainB TrainC
--    A S D    →       TrainD TrainE TrainF
--    Z X C            MiscA  MiscB  MiscC
--
-- Это значительно упрощает привязку — клавиша зависит только от позиции в
-- card, а не от названия команды.

-- Command card buttons
SetHotkey("CommandCard_1_1", "q")
SetHotkey("CommandCard_1_2", "w")
SetHotkey("CommandCard_1_3", "e")
SetHotkey("CommandCard_2_1", "a")
SetHotkey("CommandCard_2_2", "s")
SetHotkey("CommandCard_2_3", "d")
SetHotkey("CommandCard_3_1", "z")
SetHotkey("CommandCard_3_2", "x")
SetHotkey("CommandCard_3_3", "c")

-- Unit actions that don't live in the card
SetHotkey("UnitAttack",     "a")
SetHotkey("UnitMove",       "m")
SetHotkey("UnitStop",       "s")
SetHotkey("UnitPatrol",     "p")
SetHotkey("UnitHold",       "h")

-- Camera / UI (unchanged from classic)
SetHotkey("CameraCenter",   "space")
SetHotkey("CenterOnHero",   "F1")
SetHotkey("ChatAll",        "return")
SetHotkey("ChatAllies",     "shift+return")
