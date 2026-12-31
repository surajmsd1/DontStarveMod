# Custom fonts

`tools/make_font.py font.ttf fonts/name.zip` makes one with a black outline. The zip holds:
- `font.fnt`: BMFont as XML. `scaleW`/`scaleH` are the texture's size; `y` counts from the top of the unflipped picture.
- `font.tex`: `KTEX`, flags `0xFFF02220` (DXT5, 1 mip), width, height, 0 (u16 each), data size (u32), data. **Stored upside down.**
The outline is part of the picture: `SetColour` tints the white and leaves the black.

```lua
Assets = { Asset("FONT", MODROOT.."fonts/kalam.zip") }
AddSimPostInit(function()
    GLOBAL.TheSim:UnloadFont("lookout_kalam")   -- fonts survive a reload
    GLOBAL.TheSim:LoadFont(MODROOT.."fonts/kalam.zip", "lookout_kalam")
    GLOBAL.TheSim:SetupFontFallbacks("lookout_kalam", GLOBAL.DEFAULT_FALLBACK_TABLE_OUTLINE) -- letters it lacks
end)
```
Kalam is under the SIL Open Font License (`fonts/OFL.txt` must travel with it).
