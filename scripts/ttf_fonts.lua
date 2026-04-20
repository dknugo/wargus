-- ttf_fonts.lua — регистрация TTF-шрифтов для UI с кириллицей.
--
-- Полагается на патч `engine-fork/patches/0001-ttf-font-backend.patch` в Stratagus:
-- он добавляет `IsTtf = true` параметр в `DefineFont{}` и раскрывает его через
-- SDL_ttf. In-game bitmap-шрифты не трогаем.

require("scripts.i18n")

local font_path = "../assets-shared/fonts/PressStart2P-cyr.ttf"

-- Шрифты, которые используются лобби и in-game чатом.
DefineFont({
  Name = "ttf-lobby-14",
  File = font_path,
  IsTtf = true,
  Size = 14,
})

DefineFont({
  Name = "ttf-lobby-18",
  File = font_path,
  IsTtf = true,
  Size = 18,
})

DefineFont({
  Name = "ttf-chat",
  File = font_path,
  IsTtf = true,
  Size = 13,
})

-- Color overrides для читаемости на тёмном фоне (alpha-blended glyphs).
DefineFontColor("ttf-white",  { 255, 255, 255 })
DefineFontColor("ttf-yellow", { 255, 210, 100 })
DefineFontColor("ttf-dim",    { 155, 160, 170 })
