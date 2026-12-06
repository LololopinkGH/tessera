--[[
	Studio harness. Append this to example.lua (after the demo builds its window) in a
	LocalScript and press Play. It drives the API and prints one PASS or FAIL line per check.
	Uses the demo's locals: Library, Window, Toggles, Options, TracerOptions.
]]

local results = {}
local function check(name, ok, detail)
	local line = (ok and "PASS " or "FAIL ") .. name
	if detail ~= nil then line = line .. " (" .. tostring(detail) .. ")" end
	results[#results + 1] = line
end
local function settle() task.wait(0.1) end

task.wait(2) -- tweens do not step for the first moment of a Studio play session

-- Toggle
local fired = 0
Toggles.MineOn:OnChanged(function() fired = fired + 1 end)
Toggles.MineOn:Set(true)
settle()
check("toggle set", Toggles.MineOn.Value == true)
check("toggle listener fired once", fired == 1, fired)
Toggles.MineOn:Set(true)
settle()
check("same value does not fire again", fired == 1, fired)

-- Slider
Options.AimFov:Set(1000)
check("slider clamps to max", Options.AimFov.Value == 360, Options.AimFov.Value)
Options.AimSmooth:Set(0.333)
check("slider rounds to its step", math.abs(Options.AimSmooth.Value - 0.35) < 1e-9, Options.AimSmooth.Value)
check("slider shows the value", Options.AimSmooth.ValueBox.Text == "0.35", Options.AimSmooth.ValueBox.Text)

-- Dropdown
Options.AimPart:Set("Torso")
check("dropdown single", Options.AimPart.Value == "Torso")
Options.AimPart:Refresh({ "Head", "Closest" })
check("refresh drops a value that is gone", Options.AimPart.Value == "Head", Options.AimPart.Value)
Options.AuraTargets:Set({ "Players" })
check("dropdown multi", Options.AuraTargets.Value.Players == true and Options.AuraTargets.Value.Mobs == nil)
check("dropdown multi text", Options.AuraTargets:GetText() == "Players", Options.AuraTargets:GetText())

-- Input
Options.ItemFilter:Set("gem")
check("input set", Options.ItemFilter.Value == "gem" and Options.ItemFilter.Box.Text == "gem")

-- Keybinds
local aim = Toggles.AimEnabled
local was = aim.Value
Options.AimKey:_Press()
settle()
check("toggle-mode key flips its toggle", aim.Value == not was)
Options.AimKey:_Press()
settle()
check("pressing again flips it back", aim.Value == was)
Options.FlyKey:_Press()
settle()
check("hold-mode key turns on while held", Toggles.Fly.Value == true)
Options.FlyKey:_Release()
settle()
check("hold-mode key turns off on release", Toggles.Fly.Value == false)

-- Colour picker
Options.AuraColor:Set("#00FF00")
check("colour from hex", Options.AuraColor.Value == Color3.fromRGB(0, 255, 0))

-- Dependency box
Toggles.EspTracers:Set(true)
settle()
check("dependency box shows", TracerOptions.Holder.Visible == true)
Toggles.EspTracers:Set(false)
settle()
check("dependency box hides", TracerOptions.Holder.Visible == false)

-- Configs (Studio has no writefile, so this uses the in-memory store)
Toggles.NoFog:Set(true)
Options.WalkSpeed:Set(42)
Options.AuraTargets:Set({ "Mobs", "Bosses" })
Options.AimKey:Set({ Key = "E", Mode = "Hold" })
local ok, err = Library:SaveConfig("harness")
check("save config", ok, err)
Toggles.NoFog:Set(false)
Options.WalkSpeed:Set(16)
Options.AuraTargets:Set({})
Options.AimKey:Set({ Key = "Q", Mode = "Toggle" })
ok, err = Library:LoadConfig("harness")
check("load config", ok, err)
check("loaded toggle", Toggles.NoFog.Value == true)
check("loaded slider", Options.WalkSpeed.Value == 42, Options.WalkSpeed.Value)
check("loaded multi dropdown", Options.AuraTargets.Value.Mobs == true and Options.AuraTargets.Value.Bosses == true, Options.AuraTargets:GetText())
check("loaded keybind", Options.AimKey.Value == "E" and Options.AimKey.Mode == "Hold", Options.AimKey.Value .. " " .. Options.AimKey.Mode)
check("config listed", table.find(Library:ListConfigs(), "harness") ~= nil)

-- Search
Window:Search("noclip")
check("search counts matches", Window.Tabs[3].Count.Text == "1", Window.Tabs[3].Count.Text)
Window:Search("")
check("clearing search resets", Window.Tabs[3].Count.Text == "")
Window:SelectTab(1)
check("other tabs come back after a search", Window.Tabs[1].Sections[1].Frame.Visible == true and Toggles.AimEnabled.Row.Visible == true)

-- Icons
check("words resolve to sprites", Library:ResolveIcon("Auto Farm") == "wheat", Library:ResolveIcon("Auto Farm"))
check("aliases resolve", Library:ResolveIcon("aimbot") == "crosshair", Library:ResolveIcon("aimbot"))
Library:RegisterIcon("tiny", "outline\nRR\nRR")
local tiny = Library.Icons.Sprites.tiny
check("runtime sprite with outline", tiny ~= nil and tiny.W == 4 and tiny.H == 4, tiny and (tiny.W .. "x" .. tiny.H))

-- Window visibility
Window:SetVisible(false)
task.wait(0.3)
check("window hides", Window.Holder.Visible == false)
Window:SetVisible(true)
task.wait(0.3)
check("window shows", Window.Holder.Visible == true)

-- Notifications
local toast = Library:Notify({ Title = "Harness", Content = "Short one", Duration = 0.2 })
task.wait(0.7)
check("toast dismisses itself", toast.Closed == true)

-- Theme registry does not grow from popups
local function count(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end
local before = count(Library.Theme.Registry)
Options.ItemRarity:Open()
task.wait(0.25)
Library:ClosePopups()
task.wait(0.4)
local after = count(Library.Theme.Registry)
check("registry pruned after a popup", after <= before, before .. " -> " .. after)

-- Fixes from the code review --------------------------------------------

-- a Hold key released without being pressed (typing in chat) must not switch its toggle off
Toggles.Fly:Set(true)
Options.FlyKey:_Release()
settle()
check("hold release without a press is ignored", Toggles.Fly.Value == true)
Toggles.Fly:Set(false)

-- loading a mode resets the key's state
Options.AimKey:SetMode("Always")
Options.AimKey:Set({ Key = "Q", Mode = "Toggle" })
check("Set with a mode resets the state", Options.AimKey:GetState() == Toggles.AimEnabled.Value)

local Lab = Window.Tabs[1]:AddSection({ Title = "Harness", Column = 1 })
local half = Lab:AddSlider("HarnessHalf", { Title = "Step 2.5", Min = 0, Max = 10, Step = 2.5, Default = 0 })
half:Set(7.4)
check("step 2.5 keeps its decimal", half.Value == 7.5 and half.ValueBox.Text == "7.5", half.ValueBox.Text)
local offset = Lab:AddSlider("HarnessOffset", { Title = "Min 0.5", Min = 0.5, Max = 5, Default = 1 })
offset:Set(1.5)
check("a decimal Min keeps its decimal", offset.Value == 1.5 and offset.ValueBox.Text == "1.5", offset.ValueBox.Text)

local values, emits = { "Red", "Blue" }, 0
local pick = Lab:AddDropdown("HarnessPick", { Title = "Pick", Values = values, Default = "Blue", Callback = function() emits = emits + 1 end })
pick:SetValues({ "Red" })
settle()
check("a vanished value is replaced and reported", pick.Value == "Red" and emits == 1, tostring(pick.Value) .. " / " .. emits)

local doomed = Lab:AddToggle("HarnessDoomed", { Title = "Doomed" }):AddKeybind("HarnessDoomedKey", { Default = "J" })
local kbBefore = #Library.Keybinds
doomed:Destroy()
check("destroying a toggle removes its keybind", #Library.Keybinds == kbBefore - 1 and Library.Options.HarnessDoomedKey == nil)

local ok1 = pcall(function() HitHead:SetVisible(false) HitHead:SetVisible(true) end)
check("tabbox tabs can be hidden", ok1)
local ok2 = pcall(function() TracerOptions:SetVisible(true) end)
check("dependency boxes can be hidden", ok2)

Library:SetAutoload("")
check("autoload off reads as nil", Library:GetAutoload() == nil)

Library:SetTheme("Ink")
check("SetTheme updates the settings dropdown", Library.Options.Tessera_Theme.Value == "Ink")
Library:SetTheme("Graphite")

-- Customisation ----------------------------------------------------------

Library:SetFont("Gotham")
check("SetFont changes existing text", string.find(Toggles.AimEnabled.TitleLabel.FontFace.Family, "Gotham", 1, true) ~= nil, Toggles.AimEnabled.TitleLabel.FontFace.Family)
Library:SetFont("Builder Sans")
Library:SetRoundness(0)
local corner = Window.Root:FindFirstChildOfClass("UICorner")
check("SetRoundness squares corners", corner.CornerRadius.Offset == 0, corner.CornerRadius.Offset)
Library:SetRoundness(1)
check("roundness 1 restores the design", corner.CornerRadius.Offset == 10, corner.CornerRadius.Offset)

check("sprites draw in one colour", Library.Icons.Sprites.skull.Glyph == true)

-- Fixes from the second review --------------------------------------------

local note = Lab:AddLabel("Plain text")
Library:SetTheme("Ink")
Library:SetTheme("Graphite")
check("labels keep the regular weight after a theme change", note.TitleLabel.FontFace.Weight == Enum.FontWeight.Regular, tostring(note.TitleLabel.FontFace.Weight))

local locked = Lab:AddSlider("HarnessLocked", { Title = "Locked", Min = 0, Max = 10, Default = 3, Disabled = true })
local lockedInput = Lab:AddInput("HarnessLockedInput", { Title = "Locked input", Disabled = true })
task.wait(0.3)
check("disabled slider box takes no typing", locked.ValueBox.TextEditable == false)
check("disabled input takes no typing", lockedInput.Box.TextEditable == false)
check("Disabled = true fades at creation", locked.TitleLabel.TextTransparency > 0.4, locked.TitleLabel.TextTransparency)
locked:SetDisabled(false)
check("enabling again restores typing", locked.ValueBox.TextEditable == true)

local parentBtn = Lab:AddButton({ Title = "Parent", Disabled = true })
local subBtn = parentBtn:AddButton("Sub")
check("sub-buttons inherit Disabled", subBtn.Disabled == true)

local who = Lab:AddDropdown("HarnessPlayers", { Title = "Player", SpecialType = "Player" })
local conns = who.Conns
who:Destroy()
check("player dropdown disconnects on destroy", conns ~= nil and conns[1].Connected == false and conns[2].Connected == false)

Toggles.EspTracers:Set(false)
TracerOptions:SetVisible(false)
TracerOptions:SetVisible(true)
check("showing a dependency box keeps its dependencies", TracerOptions.Holder.Visible == false)

local strip = HitHead.Section
strip:Select(HitHead)
HitHead:SetVisible(false)
check("hiding the active tabbox tab selects the next", strip.Active == HitBody and HitBody.Holder.Visible == true)
HitBody:SetVisible(false)
HitMisc:SetVisible(false)
HitHead:SetVisible(true)
check("showing a tab when none is active selects it", strip.Active == HitHead and HitHead.Holder.Visible == true)
HitBody:SetVisible(true)
HitMisc:SetVisible(true)

local accentBefore = Library.Theme.Current.Accent
Library:SetAccent("#FF8800")
check("hex accent strings work", Library.Theme.Current.Accent == Color3.fromRGB(255, 136, 0))
Library:SetAccent(accentBefore)

-- a second copy of the library: unload must clear flags and old unload callbacks
local copy = game:GetService("ReplicatedStorage"):WaitForChild("Tessera"):Clone()
local Lib2 = require(copy)
local calls = 0
local W2 = Lib2:CreateWindow({ Title = "Harness copy", Accent = "#33AA55" })
W2:AddTab({ Title = "One" }):AddToggle("CopyFlag", { Title = "Flag" })
Lib2:OnUnload(function() calls = calls + 1 end)
check("hex Accent option works", Lib2.Theme.Current.Accent == Color3.fromRGB(51, 170, 85))
Lib2:Unload()
check("unload clears flags", Lib2.Toggles.CopyFlag == nil and next(Lib2.Flags) == nil)
local W3 = Lib2:CreateWindow({ Title = "Harness copy" })
Lib2:Unload()
check("unload callbacks run once", calls == 1, calls)
copy:Destroy()

-- Themes, presets, configs and speed ------------------------------------------

check("17 or more themes", #Library:GetThemes() >= 17, #Library:GetThemes())
Library:SetTheme("Contrast")
check("Contrast theme applies", Library.Theme.Current.Background == Color3.new(0, 0, 0) and Library.Options.Tessera_Theme.Value == "Contrast")
Library:SetTheme("Graphite")

local swatches = Library.Options.Tessera_AccentPresets
swatches:Set("#46A0FF")
check("accent preset sets the accent", Library.Theme.Current.Accent == Color3.fromRGB(70, 160, 255))
check("accent picker follows the preset", Library.Options.Tessera_Accent.Value == Color3.fromRGB(70, 160, 255))
Library:SetTheme("Graphite")
check("presets ring follows a theme change", swatches.Value == Library.Theme.Current.Accent)

Library.Theme.SetColor("Surface", "#202830")
local okTheme = Library:SaveTheme("Harness theme")
check("save a custom theme", okTheme and table.find(Library:GetThemes(), "Harness theme") ~= nil)
Library:SetTheme("Ink")
Library:SetTheme("Harness theme")
check("custom theme keeps its colours", Library.Theme.Current.Surface == Color3.fromRGB(32, 40, 48))
local themeCode = Library:ExportTheme()
Library:DeleteTheme("Harness theme")
check("delete a custom theme", table.find(Library:GetThemes(), "Harness theme") == nil and Library.Theme.Name == "Graphite")
check("built-in themes cannot be deleted", (Library:DeleteTheme("Ink")) == false)
local okImport, importedName = Library:ImportTheme(themeCode, "Harness import")
check("import a theme code", okImport and Library.Theme.Name == "Harness import" and Library.Theme.Current.Surface == Color3.fromRGB(32, 40, 48), importedName)
Library:DeleteTheme("Harness import")
Library:SetTheme("Graphite")

Library:AddConfigPreset("HarnessPreset", { NoFog = true, WalkSpeed = 30, AuraTargets = { "Pets" } })
Toggles.NoFog:Set(false)
local okPreset = Library:LoadConfig("HarnessPreset")
check("config preset loads", okPreset and Toggles.NoFog.Value == true and Options.WalkSpeed.Value == 30 and Options.AuraTargets.Value.Pets == true)
check("presets cannot be overwritten", (Library:SaveConfig("HarnessPreset")) == false)
check("presets show in the config list", table.find(Library:ListConfigPresets(), "HarnessPreset") ~= nil)

Options.WalkSpeed:Set(77)
Library:ResetConfig()
check("reset puts defaults back", Options.WalkSpeed.Value == 16 and Toggles.NoFog.Value == false, Options.WalkSpeed.Value)
check("reset leaves the theme alone", Library.Theme.Name == "Graphite")

Toggles.NoFog:Set(true)
local cfgCode = Library:ExportConfig()
check("config code leaves interface settings out", cfgCode ~= nil and string.find(cfgCode, "Tessera_", 1, true) == nil)
Toggles.NoFog:Set(false)
local okCfg = Library:ImportConfig(cfgCode)
check("import a config code", okCfg and Toggles.NoFog.Value == true)
check("bad config codes are refused", (Library:ImportConfig("not json")) == false)
Toggles.NoFog:Set(false)

local hasInterface = false
for flag in pairs(Library:GetConfigData().flags) do
	if string.sub(flag, 1, 8) == "Tessera_" then hasInterface = true end
end
check("configs leave interface settings out", not hasInterface)
Library:ApplyConfigData({ flags = { Tessera_Theme = "Ink", NoFog = true } })
check("an old config with a theme in it keeps the current theme", Library.Theme.Name == "Graphite" and Toggles.NoFog.Value == true)
Toggles.NoFog:Set(false)
Library:AddConfigPreset("PvP: Rage", { NoFog = true })
check("preset names with odd characters load", (Library:LoadConfig("PvP: Rage")) == true and Toggles.NoFog.Value == true)
Toggles.NoFog:Set(false)
Library:ApplyConfigData({ flags = { HarnessHeld = true } })
Library:ApplyConfigData({ flags = { NoFog = false } })
local held = Lab:AddToggle("HarnessHeld", { Title = "Held", Default = false })
check("a newer config drops values held for missing elements", held.Value == false)

Library:ApplyConfigData({ flags = { HarnessLate = true } })
local late = Lab:AddToggle("HarnessLate", { Title = "Made after the load", Default = false })
check("a config applies to elements made later", late.Value == true)

-- autoload runs by itself after the script builds, once
local copy3 = game:GetService("ReplicatedStorage"):WaitForChild("Tessera"):Clone()
local Lib3 = require(copy3)
Lib3.MemoryConfigs.start = game:GetService("HttpService"):JSONEncode({ version = 1, flags = { AutoFlag = true } })
Lib3.MemoryAutoload = "start"
Lib3.MemoryPrefs = game:GetService("HttpService"):JSONEncode({ Theme = "Ocean", Colors = { Accent = "#FF0000" }, Roundness = 0.5, MenuKey = "K", Watermark = true })
local W4 = Lib3:CreateWindow({ Title = "Harness autoload" })
W4:AddSettingsTab()
check("remembered menu key and watermark apply", W4.ToggleKey == "K" and Lib3.Options.Tessera_MenuKey.Value == "K" and Lib3.Watermark ~= nil and Lib3.Watermark.Visible == true)
check("remembered interface applies at start", Lib3.Theme.Name == "Ocean" and Lib3.Theme.Current.Accent == Color3.fromRGB(255, 0, 0) and Lib3.Roundness == 0.5)
local autoToggle = W4:AddTab({ Title = "One" }):AddToggle("AutoFlag", { Title = "Auto", Default = false })
task.wait(0.2)
check("autoload applies after the script builds", autoToggle.Value == true)
check("autoload runs once", (Lib3:LoadAutoload()) == false)
Lib3:SetRoundness(1)
Lib3:SaveInterface()
task.wait(0.8)
check("interface settings are remembered", type(Lib3.MemoryPrefs) == "string" and string.find(Lib3.MemoryPrefs, '"Roundness":1', 1, true) ~= nil, Lib3.MemoryPrefs)
Lib3:Unload()
copy3:Destroy()

-- icons ship as rectangles and big tabs draw over several frames
check("built-in icons ship as rectangles", string.sub(Library.Icons.Sprites.skull.Packed or "", 1, 1) == "@")
local spritesTab
for i = 1, #Window.Tabs do
	if Window.Tabs[i].Title == "Sprites" then spritesTab = Window.Tabs[i] end
end
local t0 = os.clock()
Window:SelectTab(spritesTab)
local openMs = (os.clock() - t0) * 1000
check("the icon gallery tab opens without a long frame", openMs < 15, string.format("%.1f ms", openMs))
task.wait(2)
local drawn = 0
for i = 1, #Gallery.Slots do
	if Gallery.Slots[i].Icon then drawn = drawn + 1 end
end
check("every gallery icon is drawn soon after", drawn == #Gallery.Slots, drawn .. " / " .. #Gallery.Slots)
Window:SelectTab(1)

-- the theme editor is built the first time it is opened, then follows theme changes
local editorSection
for _, t in ipairs(Window.Tabs) do
	for _, s in ipairs(t.Sections) do
		if s.Title == "Theme editor" then editorSection = s end
	end
end
check("theme editor waits until opened", Library.Options.Tessera_Color_Background == nil)
editorSection:SetCollapsed(false)
task.wait(0.1)
check("theme editor builds when opened", Library.Options.Tessera_Color_Background ~= nil)
Library:SetTheme("Ink")
check("editor pickers follow the theme", Library.Options.Tessera_Color_Background.Value == Library.Theme.Current.Background)
Library:SetTheme("Graphite")
editorSection:SetCollapsed(true)

Lab:SetVisible(false)

local pass, fail = 0, 0
for i = 1, #results do
	if string.sub(results[i], 1, 4) == "PASS" then pass = pass + 1 else fail = fail + 1 end
	print("[harness] " .. results[i])
end
print("[harness] " .. pass .. " passed, " .. fail .. " failed")
