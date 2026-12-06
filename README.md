# Tessera

A Roblox interface library with 319 hand-drawn pixel icons. Multi-column pages, every common control, themes, fonts, configs, and motion on every state change. Plain **Lua 5.1 syntax**, so it runs from an executor with `loadstring` and as a ModuleScript in Studio.

![Combat tab in the Graphite theme](docs/combat.jpg)

| Inventory, toasts | Settings in the Paper theme | Sprite gallery |
|---|---|---|
| ![Inventory](docs/farm.jpg) | ![Paper](docs/paper.jpg) | ![Gallery](docs/gallery.jpg) |

- Pages hold any number of columns. They fold to fewer columns when the window gets narrow
- Icons are single-colour pixel art that takes the theme's tint. They are drawn with merged Frames, so they work in any game with no uploaded images
- Icons can come from words: a tab called "Auto Farm" gets the wheat icon, "Aimbot" the crosshair. About 1,000 words are mapped
- 17 themes (dark, light and high contrast), accent presets, interface font and corner roundness, all changeable while the window is open
- A theme editor in Settings: change any colour live, save the result as a named theme, share it as a short code
- The player's theme, font, corners and scale are remembered between sessions
- One highlight slides between tabs; tabboxes, toggles, sliders, popups, toasts and dialogs all animate
- Configs saved to the executor's workspace folder, with autoload, built-in presets, reset to defaults and shareable config codes
- Keybinds with Toggle, Hold and Always modes, plus an on-screen keybind list
- Search across every tab
- Works with Linoria, Fluent and Rayfield style calls

## Load it

Executor:

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/LololopinkGH/tessera/main/dist/Tessera.lua"))()
```

Studio: put `dist/Tessera.lua` in a ModuleScript and `require` it from a LocalScript. The file is about 245 KB; if you set `Source` from a plugin, use `ScriptEditorService:UpdateSourceAsync`, since plain `Source` assignment stops at 200,000 characters.

## Quick start

```lua
local Window = Library:CreateWindow({
	Title = "My hub",
	Subtitle = "v1.2",
	Icon = "sword",                       -- any sprite, an rbxassetid, or "auto"
	Size = UDim2.fromOffset(760, 500),
	Theme = "Graphite",
	ToggleKey = Enum.KeyCode.RightShift,
	Folder = "MyHub",                     -- config folder name
})

local Combat = Window:AddTab({ Title = "Combat", Icon = "auto", Columns = 2 })

local Aim = Combat:AddSection({ Title = "Aim", Icon = "crosshair", Column = 1 })
Aim:AddToggle("Aimbot", { Title = "Aimbot", Default = false, Callback = function(on) end })
	:AddKeybind("AimbotKey", { Default = "Q", Mode = "Hold" })
Aim:AddSlider("Fov", { Title = "Field of view", Min = 10, Max = 360, Default = 120, Suffix = "°" })

Window:AddSettingsTab()  -- theme, accent, menu key, scale, configs, unload
```

Read values anywhere with `Library.Toggles.Aimbot.Value` and `Library.Options.Fov.Value`.

`example.lua` uses every feature.

## Window

| Option | Default | |
|---|---|---|
| `Title`, `Subtitle` | "Tessera", "" | |
| `Icon` | from the title | sprite name, asset id or `"auto"` |
| `Size` | 720 × 480 | `UDim2` or `Vector2` |
| `MinSize` | 560 × 360 | |
| `Theme` | "Graphite" | name or colour table |
| `Accent` | from the theme | `Color3` or hex string ("#4F8CFF") |
| `Font` | "Builder Sans" | name from the list below, an `Enum.Font` name or a font family path |
| `Roundness` | 1 | corner radius multiplier, 0 is square |
| `ToggleKey` | RightShift | shows and hides the window |
| `SidebarWidth` | 196 | |
| `Resizable` | true | grip in the bottom-right corner |
| `AutoScale` | true | shrinks to fit small screens |
| `Profile` | true | avatar and name at the bottom of the sidebar |
| `ConfirmClose` | true | asks before the close button unloads |
| `MobileButton` | touch only | floating button that toggles the window |
| `Folder` | "Tessera" | where configs, themes and interface settings are saved |
| `RememberInterface` | true | reapplies the player's last theme, font, corners and scale |
| `AutoLoad` | true | loads the autoload config once the script has built its elements |

Methods: `AddTab`, `AddTabGroup(title)`, `AddSettingsTab`, `SelectTab(tab or index or title)`, `SetVisible`, `Toggle`, `Minimize`, `SetSize`, `SetTitle(title, subtitle)`, `SetIcon`, `Dialog`, `Search(text)`.

## Tabs, columns and sections

```lua
local Tab = Window:AddTab({ Title = "Visuals", Icon = "eye", Description = "Shown under the title", Columns = 3 })
```

- `Columns` is how many the page wants. When a column would get narrower than `Library.MinColumnWidth` (220), the page drops a column and the extra sections flow into the remaining ones
- `Tab:AddSection({ Title, Icon, Column, Meta, Collapsible, Collapsed })`. Leave out `Column` and the section goes to the shortest column
- `Section:WhenExpanded(function(section) ... end)` builds a collapsed section's contents the first time someone opens it
- `Tab:AddLeftGroupbox(title)` and `AddRightGroupbox(title)` work as in Linoria
- `Tab:AddTabbox({ Column })` returns a card with small tabs: `local Head = box:AddTab("Head")`
- Elements added straight to a tab go into an untitled section: `Tab:AddToggle(...)`
- `Section:AddDependencyBox()` returns a container that only shows when its conditions hold:

```lua
local Box = Section:AddDependencyBox()
Box:AddSlider("TracerWidth", { Title = "Width", Min = 1, Max = 4 })
Box:SetupDependencies({ { Library.Toggles.Tracers, true } })
```

## Elements

Every element takes `(flag, options)` or just `(options)` with a `Flag` field. Common options: `Title`, `Description`, `Icon`, `Tooltip`, `Callback`, `Disabled`, `Visible`, `Save` (false keeps it out of configs).
Common methods: `:Set(v)`, `:SetValue(v)`, `:Get()`, `:OnChanged(fn)`, `:SetTitle`, `:SetDescription`, `:SetVisible`, `:SetDisabled`, `:Destroy`.

| Element | Options | Value |
|---|---|---|
| `AddToggle` | `Default`, `Style = "Switch"` or `"Checkbox"` | boolean |
| `AddCheckbox` | same as a toggle in checkbox style | boolean |
| `AddButton` | `Style` (`Secondary`, `Primary`, `Danger`, `Ghost`), `Confirm`, `Icon`. A `Description` turns it into a clickable row. `button:AddButton(...)` puts a second button beside it | |
| `AddSlider` | `Min`, `Max`, `Default`, `Step` or `Rounding`, `Prefix`, `Suffix`, `Finished(value)` on release. Click the number to type one | number |
| `AddInput` | `Default`, `Placeholder`, `Numeric`, `Finished` (only on Enter), `MaxLength`, `ClearTextOnFocus` | string |
| `AddDropdown` | `Values`, `Default` (value or index), `Multi`, `AllowNull`, `Searchable`, `MaxVisible`, `SpecialType = "Player"` or `"Team"` | string, or `{ [value] = true }` when Multi |
| `AddKeybind` | `Default = "E"`, `Mode` (`Toggle`, `Hold`, `Always`), `ChangedCallback(key)`, `HideFromList`. Right-click the key to change mode; Backspace clears it | key name |
| `AddColorPicker` | `Default` (Color3 or hex), `Transparency` (number turns on the alpha bar) | Color3 |
| `AddLabel` | text, `Color` | |
| `AddParagraph` | `Title`, `Content` (rich text) | |
| `AddProgress` | `Max`, `Default`, `Format(value, max)` | number |
| `AddSwatches` | `Colors = { "#F2B544", Color3... }`, `Default`. A row of preset colours; a ring slides to the chosen one | Color3 |
| `AddItemSlots` | `Items = { { Icon, Title, Count, Value, Description } }`, `Multi`, `SlotSize` | item value |
| `AddImage` | `Image`, `Height`, `ScaleType` | |
| `AddDivider(text)`, `AddSpace(height)` | | |

Toggles and labels take addons on the right side, and the call returns the owner so it chains:

```lua
Section:AddToggle("Esp", { Title = "Boxes" })
	:AddColorPicker("EspColor", { Default = Color3.fromRGB(242, 181, 68) })
	:AddKeybind("EspKey", { Default = "B" })
```

A keybind on a toggle drives it: Toggle mode flips it, Hold mode keeps it on while held.

## Pixel icons

![All 319 icons](docs/sprites.png)

Every icon is 16 x 16 pixels in one colour, with cut-outs for detail. They take the colour of whatever they sit in: secondary text in the sidebar, the accent on the selected tab, the notice colour in a toast. They look sharpest at 16, 32 or 48 px.

| Group | Icons |
|---|---|
| Combat (24) | arrow, axe, bomb, bow, bullet, crosshair, dagger, fist, grenade, gun, hammer, helmet, mace, rifle, scythe, shield, shuriken, spear, staff, sword, swords, target, trident, wand |
| Status (27) | alarm, bolt, bone, boom, chart, clock, fire, flag, ghost, halo, heart, heartbreak, heartplus, hourglass, levelup, poison, potion, skull, skullbones, sparkles, star, stopwatch, thermometer, tomb, warning, zombie, zzz |
| Items (30) | backpack, book, box, card, cart, cash, chest, coin, coins, crown, gem, gift, key, lock, map, medal, moneybag, percent, piggybank, ring, safe, scroll, shirt, shoppingbag, store, tag, ticket, trophy, unlock, wallet |
| Sports and games (21) | ball, baseball, basketball, beachball, bowling, cards, chess, cone, dumbbell, eightball, football, golf, joystick, podium, puzzle, racket, skateboard, soccer, tennis, volleyball, whistle |
| Nature (31) | apple, bread, cactus, carrot, cloud, clover, drop, egg, fish, flower, globe, leaf, log, meat, moon, mountain, mushroom, ore, palm, pine, planet, rain, rock, snow, sprout, storm, sun, tree, wave, wheat, wind |
| Food (10) | burger, cake, candy, cheese, coffee, cookie, donut, icecream, pizza, pumpkin |
| Tools (18) | anvil, brush, bucket, flashlight, hoe, lantern, magnet, pencil, pickaxe, rod, saw, scissors, screwdriver, shovel, toolbox, torch, wateringcan, wrench |
| Creatures (25) | alien, bat, bee, bird, bug, butterfly, cat, chicken, cow, crab, dino, dog, dragon, frog, octopus, owl, paw, pig, rabbit, robot, shark, slime, snake, spider, turtle |
| Movement (12) | anchor, boots, feather, footprints, parachute, portal, radar, rocket, run, speedometer, spring, wings |
| Travel and places (15) | bank, bicycle, boat, car, castle, door, factory, helicopter, home, plane, tent, tower, train, truck, ufo |
| People (12) | bell, belloff, chat, dislike, like, mail, sad, smile, user, useradd, userremove, users |
| Interface (34) | bulb, calendar, camera, compass, cursor, database, dice, error, eye, eyeoff, folder, gamepad, gear, hand, hashtag, headphones, image, inbox, info, layers, mic, monitor, palette, phone, pin, question, radiation, save, send, share, shieldcheck, success, video, window |
| Glyphs (60) | arrow_down, arrow_left, arrow_right, arrow_up, ban, battery, bookmark, check, chevron_down, chevron_left, chevron_right, chevron_up, chip, clipboard, close, code, copy, dot, dots, dots_vertical, download, exit, expand, external, file, filter, grid, grip, infinity, keyboard, link, list, login, maximize, menu, minus, mouse, music, mute, next, pause, play, plus, power, previous, redo, refresh, search, server, shrink, sliders, sort, stop, swap, terminal, trash, undo, upload, volume, wifi |

**Icons from words.** About 1,000 words map to icons: aimbot, esp, noclip, teleport, autofarm, killaura, codes, pets, rebirth, webhook, keybinds, obby, tycoon, sniper... `Icon = "auto"` (or leaving `Icon` out on tabs) picks one from the title, last word first. `scroll`, `skull` and `ball` are icons in their own right.

```lua
Library:ResolveIcon("Auto Farm")       --> "wheat"
Library.Icons.Alias("raid boss", "dragon")
```

**Your own icons.** One character per pixel, `.` is empty and `W` is ink. Start with an `outline` line to get an outline drawn around the shape:

```lua
Library:RegisterIcon("slimeking", [[
..W.W.W..
.WWWWWWW.
WW.WWW.WW
WWWWWWWWW
.WWWWWWW.
]])
```

Multi-colour art works too: use the palette letters (K outline, D G g W greys, M R r reds, T t n s browns and skin, Y y L o yellows and orange, F E e greens, N B b c A blues, V P p purples) and draw it with `Style = "Color"`. `Style = "Silhouette"` draws any icon as a flat shape.

Icons in your own GUIs: `Library:CreateIcon({ Parent = frame, Icon = "skull", Size = 32, ColorKey = "Accent" })`. The object has `SetIcon`, `SetColor`, `SetColorKey`, `SetVisible` and `Destroy`.

## Themes, fonts and corners

Dark: `Graphite` (default), `Ink`, `Slate`, `Ocean`, `Abyss` (near black), `Moss`, `Mint`, `Ember`, `Dune`, `Crimson`, `Rose`, `Dusk`, `Mono`. High contrast: `Contrast`. Light: `Paper`, `Frost`, `Latte`. Every theme keeps body text at 7:1 contrast or better and secondary text at 4.5:1.

```lua
Library:SetTheme("Ink")
Library:SetAccent("#78C8FF")           -- or a Color3
Library:AddTheme("Night", { Background = Color3.fromRGB(10, 10, 14), Accent = Color3.fromRGB(255, 120, 90) })
Library:SetFont("Gotham")       -- Builder Sans, Gotham, Montserrat, Nunito, Ubuntu, Roboto, Source Sans, Arimo
Library:SetRoundness(0.5)       -- half the designed corner radius
```

All of these restyle the open window in place, and the Settings tab offers them as controls.

**Saved themes.** The Settings tab has a collapsed Theme editor with a picker for every colour. Players can save the result under a name, delete it, or copy it as a code that someone else pastes into Import. The same works from code:

```lua
Library:SaveTheme("Night shift")    -- the colours on screen, stored in <Folder>/themes
local code = Library:ExportTheme()   -- text; also copied when the executor allows it
Library:ImportTheme(code, "Shared")
Library:DeleteTheme("Night shift")
Library.AccentPresets = { "#F2B544", "#46A0FF" }  -- the accent swatches in Settings
```

**Remembered interface.** When a player changes the theme, accent, font, corners, scale, motion, menu key, keybind list or watermark in Settings, it is written to `<Folder>/interface.json` and applied the next time any script using that folder opens a window. Pass `RememberInterface = false` to `CreateWindow` to turn this off.

Theme keys: Background, Sidebar, Surface, Control, ControlHover, Slot, Border, BorderStrong, Text, TextSecondary, TextMuted, Accent, AccentText, Success, Warning, Danger.

## Motion

- The sidebar highlight slides to the new tab and its accent mark stretches as it travels. Tabbox tabs share one sliding pill
- Pages fade and rise 8 px when you switch tabs. Popups grow out of the control that opened them
- Toggles slide, checkboxes pop their check, buttons press in, slider thumbs grow while held
- Toasts slide in, count down and collapse; dialogs scale in over a dimmed window; tooltips fade
- One easing curve (quint out) at three durations: 0.12 s, 0.18 s and 0.26 s
- `Library.ReducedMotion = true`, or the toggle in Settings, shortens everything and shrinks the movement

## Notifications, dialogs, overlays

```lua
Library:Notify({ Title = "Sold 4 stacks", Content = "Gold added", Icon = "moneybag", Type = "Success", Duration = 4 })
Window:Dialog({ Title = "Reset stats?", Content = "This cannot be undone.", Icon = "warning",
	Buttons = { { Title = "Cancel" }, { Title = "Reset", Style = "Danger", Callback = function() end } } })
Library:SetWatermark("My hub  {fps} fps  {ping} ms  {time}")
Library:SetKeybindListVisibility(true)
```

`Type` is Info, Success, Warning or Error. `Duration = false` keeps a toast until it is closed.

## Configs

```lua
Library:SaveConfig("farming")
Library:LoadConfig("farming")
Library:ListConfigs()
Library:DeleteConfig("farming")
Library:SetAutoload("farming")
Library:ResetConfig()                 -- every option back to its default (theme and keys stay)
local code = Library:ExportConfig()   -- text to share; also copied when the executor allows it
Library:ImportConfig(code)

-- ready-made configs that show first in the list and cannot be overwritten
Library:AddConfigPreset("Legit", { Aimbot = true, Fov = 60, Smoothing = 0.6 })
Library:AddConfigPreset("Rage", { Aimbot = true, Fov = 360, Targets = { "Players", "Mobs" } })
```

- Files go to `<Folder>/configs/<name>.json` through the executor's `writefile`. Without file functions (Studio) configs live in memory for the session
- The autoload config loads by itself right after your script builds its window, with a short toast. Values for elements your script creates later (after a `task.wait`, say) are held and applied when those elements appear, so a slow script still gets its whole config. Calling `Library:LoadAutoload()` yourself is still fine; it only runs once
- Configs hold your script's options only. Interface settings are remembered on their own (see above), so loading or sharing a config never changes anyone's theme, scale or keys
- Saving over an existing config asks for a second click
- `AddSettingsTab` gives players all of this as UI

## Executor notes

- The GUI goes into `gethui()` when there is one, then CoreGui, then PlayerGui
- Running the same script again unloads the old window with the same title first
- `Library:Unload()` disconnects everything and destroys the GUI. `Library:OnUnload(fn)` runs your cleanup. Loops can check `Library.Unloaded`
- `Library.IconRenderer = "Image"` draws sprites with one EditableImage each. It only works where the game allows EditableImage, and falls back to frames otherwise
- `Library.ReducedMotion = true` makes animations shorter and smaller

## Performance

- Icons ship as rectangles worked out at build time: the fewest that paint each icon exactly (an integer program, 11 per icon on average instead of 256 pixels). The game client does no pixel work at all; the first use builds a template and later uses are one `Clone`
- A tab's heavy content (icon grids) is drawn when the tab first opens, a few milliseconds per frame. Opening the demo's 319-icon gallery takes about 5 ms on the frame you click, down from 90 ms
- Collapsed sections can build their contents on first open (`WhenExpanded`); the Settings tab's theme editor does
- Theme and accent pickers repaint at most once per frame while you drag them
- Input runs through two global connections. Drags connect only while the pointer is down. Nothing runs every frame unless the watermark is on
- Theme, font and roundness changes restyle bound instances in place; destroyed ones are pruned, so nothing piles up over a long session

Measured in Studio with the demo: the library loads in about 18 ms and builds the demo window in about 53 ms. With every tab opened the demo has about 7,600 GUI objects, most of them the 319-icon gallery; a typical toggle, slider or dropdown row is 10 to 20.

## Building

```
python tools/gen_icons.py        # regenerates the round icons (balls, faces, status circles) from geometry
python tools/build.py            # bundles src/ into dist/Tessera.lua, checks every word alias and runs luac5.1 -p
python tools/preview_icons.py docs/sprites.png
```

Source: `src/lib/core.lua` (utilities, theme, fonts, motion, icon renderer), `window.lua` (window, tabs, columns, sections, popups), `elements.lua`, `extras.lua` (notifications, dialogs, overlays, configs, settings tab). Icons live in `src/icons/*.lua` and are centred into 16 x 16 at build time.

`tests/studio_harness.lua` is appended to `example.lua` in a Studio LocalScript and prints a PASS or FAIL line for each of its 97 checks.
