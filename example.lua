--[[
	Tessera demo: every element, multi-column pages, pixel sprites, configs.
	Swap the URL for wherever you host dist/Tessera.lua.
]]

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/LololopinkGH/tessera/main/dist/Tessera.lua"))()

local Toggles = Library.Toggles
local Options = Library.Options

local Window = Library:CreateWindow({
	Title = "Tessera",
	Subtitle = "v" .. Library.Version,
	Icon = "gem",
	Size = UDim2.fromOffset(760, 500),
	Theme = "Graphite",
	ToggleKey = Enum.KeyCode.RightShift,
	Folder = "TesseraDemo",
})

Window:AddTabGroup("Main")

------------------------------------------------------------------------
-- Combat: two columns, keybind and colour addons, a tabbox
------------------------------------------------------------------------

local Combat = Window:AddTab({ Title = "Combat", Icon = "auto", Description = "Aim, aura and hitboxes", Columns = 2 })

local Aim = Combat:AddSection({ Title = "Aim", Icon = "crosshair", Column = 1 })
Aim:AddToggle("AimEnabled", {
	Title = "Aim assist",
	Description = "Eases the camera toward the nearest target",
	Default = false,
	Tooltip = "Hold the bound key in Hold mode, or tap it in Toggle mode",
	Callback = function(on) print("aim assist", on) end,
}):AddKeybind("AimKey", { Default = "Q", Mode = "Toggle" })
Aim:AddSlider("AimFov", { Title = "Field of view", Min = 10, Max = 360, Default = 120, Suffix = "°" })
Aim:AddSlider("AimSmooth", { Title = "Smoothing", Min = 0, Max = 1, Step = 0.05, Default = 0.35 })
Aim:AddDropdown("AimPart", { Title = "Target part", Values = { "Head", "Torso", "Closest" }, Default = "Head" })
Aim:AddToggle("AimTeam", { Title = "Skip teammates", Default = true, Style = "Checkbox" })
Aim:AddToggle("AimWalls", { Title = "Check walls", Default = true, Style = "Checkbox" })

local Aura = Combat:AddSection({ Title = "Kill aura", Icon = "skull", Column = 2, Meta = "beta" })
Aura:AddToggle("AuraEnabled", { Title = "Enabled", Default = false })
	:AddColorPicker("AuraColor", { Default = Color3.fromRGB(240, 100, 106), Title = "Ring colour" })
Aura:AddSlider("AuraRange", { Title = "Range", Min = 4, Max = 24, Default = 12, Suffix = " studs" })
Aura:AddSlider("AuraRate", { Title = "Swings per second", Min = 1, Max = 12, Default = 6 })
Aura:AddDropdown("AuraTargets", { Title = "Hit", Values = { "Players", "Mobs", "Bosses", "Pets" }, Multi = true, Default = { "Mobs", "Bosses" } })

local Hitbox = Combat:AddTabbox({ Column = 1 })
local HitHead = Hitbox:AddTab("Head")
HitHead:AddToggle("HeadExpand", { Title = "Expand", Default = false })
HitHead:AddSlider("HeadSize", { Title = "Size", Min = 1, Max = 10, Default = 4, Step = 0.5 })
local HitBody = Hitbox:AddTab("Body")
HitBody:AddToggle("BodyExpand", { Title = "Expand", Default = false })
HitBody:AddSlider("BodySize", { Title = "Size", Min = 1, Max = 15, Default = 6 })
local HitMisc = Hitbox:AddTab("Visual")
HitMisc:AddToggle("HitboxShow", { Title = "Show boxes", Default = true })
	:AddColorPicker("HitboxColor", { Default = Color3.fromRGB(94, 200, 240), Transparency = 0.5 })

local Weapons = Combat:AddSection({ Title = "Loadout", Icon = "sword", Column = 2 })
Weapons:AddItemSlots("Weapon", {
	Title = "Equip",
	Items = {
		{ Icon = "sword", Title = "Iron sword", Count = 1 },
		{ Icon = "axe", Title = "Battle axe" },
		{ Icon = "bow", Title = "Hunting bow" },
		{ Icon = "staff", Title = "Frost staff" },
		{ Icon = "dagger", Title = "Dagger", Count = 3 },
		{ Icon = "mace", Title = "Mace" },
		{ Icon = "gun", Title = "Flintlock", Count = 12 },
		{ Icon = "bomb", Title = "Bomb", Count = 5 },
	},
	Default = "Iron sword",
	Callback = function(value) print("equip", value) end,
})

------------------------------------------------------------------------
-- Visuals: three columns that fold to two or one on narrow windows
------------------------------------------------------------------------

local Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye", Description = "What you can see through walls", Columns = 3 })

local Esp = Visuals:AddSection({ Title = "Players", Icon = "users" })
Esp:AddToggle("EspBoxes", { Title = "Boxes", Default = true }):AddColorPicker("EspBoxColor", { Default = Color3.fromRGB(242, 181, 68) })
Esp:AddSwatches("EspPalette", {
	Title = "Quick colours", Colors = { "#F2B544", "#E5484D", "#4CC38A", "#46A0FF", "#BAA0FF", "#ECECEC" }, Default = "#F2B544", Save = false,
	Callback = function(c) Options.EspBoxColor:Set(c) end,
})
Esp:AddToggle("EspNames", { Title = "Names", Default = true })
Esp:AddToggle("EspHealth", { Title = "Health bars", Default = false })
Esp:AddToggle("EspTracers", { Title = "Tracers", Default = false })
local TracerOptions = Esp:AddDependencyBox()
TracerOptions:AddDropdown("TracerFrom", { Title = "Tracer origin", Values = { "Bottom", "Centre", "Mouse" }, Default = "Bottom" })
TracerOptions:AddSlider("TracerWidth", { Title = "Width", Min = 1, Max = 4, Default = 1 })
TracerOptions:SetupDependencies({ { Toggles.EspTracers, true } })

local World = Visuals:AddSection({ Title = "World", Icon = "globe" })
World:AddToggle("Fullbright", { Title = "Fullbright", Icon = "sun", Default = false })
World:AddToggle("NoFog", { Title = "Remove fog", Icon = "cloud", Default = false })
World:AddSlider("ClockTime", { Title = "Time of day", Min = 0, Max = 24, Step = 0.5, Default = 14, Suffix = " h" })
World:AddColorPicker("Ambient", { Title = "Ambient", Default = Color3.fromRGB(128, 128, 140) })

local Items = Visuals:AddSection({ Title = "Items", Icon = "chest" })
Items:AddToggle("ItemEsp", { Title = "Show loot", Default = true })
Items:AddDropdown("ItemRarity", { Title = "Minimum rarity", Values = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }, Default = 3 })
Items:AddInput("ItemFilter", { Title = "Name filter", Placeholder = "chest, key, gem" })

------------------------------------------------------------------------
-- Player
------------------------------------------------------------------------

local PlayerTab = Window:AddTab({ Title = "Player", Icon = "auto", Description = "Movement and character" })

local Move = PlayerTab:AddSection({ Title = "Movement", Icon = "boots", Column = 1 })
Move:AddSlider("WalkSpeed", { Title = "Walk speed", Min = 16, Max = 120, Default = 16, Callback = function(v)
	local hum = game:GetService("Players").LocalPlayer.Character and game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v end
end })
Move:AddSlider("JumpPower", { Title = "Jump power", Min = 50, Max = 200, Default = 50 })
Move:AddToggle("Fly", { Title = "Fly", Icon = "wings", Default = false }):AddKeybind("FlyKey", { Default = "F", Mode = "Hold" })
Move:AddToggle("Noclip", { Title = "Noclip", Icon = "ghost", Default = false }):AddKeybind("NoclipKey", { Default = "N" })
Move:AddToggle("InfJump", { Title = "Infinite jump", Icon = "levelup", Default = false })

local Teleport = PlayerTab:AddSection({ Title = "Teleport", Icon = "portal", Column = 2 })
Teleport:AddDropdown("TpPlayer", { Title = "Player", SpecialType = "Player", AllowNull = true, Placeholder = "Pick a player" })
Teleport:AddButton({ Title = "Go to player", Icon = "portal", Callback = function()
	Library:Notify({ Title = "Teleport", Content = "Teleported to " .. tostring(Options.TpPlayer.Value or "nobody"), Icon = "portal", Duration = 3 })
end })
Teleport:AddDivider("Waypoints")
Teleport:AddInput("WaypointName", { Title = "Waypoint name", Placeholder = "Spawn", Finished = true })
local SaveWp = Teleport:AddButton({ Title = "Save here", Icon = "pin", Callback = function()
	Library:Notify({ Title = "Waypoint saved", Content = Options.WaypointName.Value ~= "" and Options.WaypointName.Value or "Unnamed", Icon = "pin" })
end })
SaveWp:AddButton({ Title = "Clear all", Style = "Danger", Confirm = true, Callback = function() print("cleared") end })

------------------------------------------------------------------------
-- Farm: progress, inventory, multi select
------------------------------------------------------------------------

Window:AddTabGroup("Automation")

local Farm = Window:AddTab({ Title = "Auto farm", Icon = "auto", Description = "Gathering loops and inventory" })

local Loop = Farm:AddSection({ Title = "Gathering", Icon = "wheat", Column = 1 })
Loop:AddToggle("FarmOn", { Title = "Farm crops", Description = "Harvests and replants the nearest plot", Default = false })
Loop:AddToggle("MineOn", { Title = "Mine ore", Icon = "pickaxe", Default = false })
Loop:AddToggle("FishOn", { Title = "Fish", Icon = "rod", Default = false })
Loop:AddDropdown("FarmCrops", { Title = "Crops", Values = { "Wheat", "Carrot", "Apple", "Mushroom", "Flower" }, Multi = true, Default = { "Wheat", "Carrot" } })
local Bag = Loop:AddProgress("BagFull", { Title = "Backpack", Max = 40, Default = 26, Format = function(v, max) return v .. " / " .. max end })

local Inventory = Farm:AddSection({ Title = "Inventory", Icon = "backpack", Column = 2, Meta = "12 items" })
local Slots = Inventory:AddItemSlots("SellPick", {
	Multi = true,
	Items = {
		{ Icon = "wheat", Title = "Wheat", Count = 64 },
		{ Icon = "carrot", Title = "Carrot", Count = 23 },
		{ Icon = "apple", Title = "Apple", Count = 9 },
		{ Icon = "fish", Title = "Fish", Count = 4 },
		{ Icon = "ore", Title = "Iron ore", Count = 17 },
		{ Icon = "gem", Title = "Diamond", Count = 2 },
		{ Icon = "ruby", Title = "Ruby", Count = 1 },
		{ Icon = "emerald", Title = "Emerald", Count = 3 },
		{ Icon = "egg", Title = "Egg", Count = 6 },
		{ Icon = "potion", Title = "Health potion", Count = 5 },
		{ Icon = "mana", Title = "Mana potion", Count = 2 },
		{ Icon = "coins", Title = "Gold", Count = 980 },
	},
})
Inventory:AddButton({ Title = "Sell selected", Icon = "coins", Style = "Primary", Callback = function()
	local n = 0
	for _ in pairs(Options.SellPick.Value) do n = n + 1 end
	Library:Notify({ Title = "Sold " .. n .. " stacks", Content = "Gold added to your balance", Icon = "moneybag", Type = "Success" })
end })

local Timers = Farm:AddSection({ Title = "Timers", Icon = "hourglass", Column = 1 })
Timers:AddSlider("LoopDelay", { Title = "Loop delay", Min = 0, Max = 5, Step = 0.1, Default = 0.5, Suffix = " s" })
Timers:AddToggle("AntiAfk", { Title = "Anti AFK", Icon = "zzz", Default = true })
Timers:AddParagraph({ Title = "How the loop works", Content = "Each pass walks to the closest target, waits for the loop delay, then collects. Turning a toggle off stops after the current pass." })

------------------------------------------------------------------------
-- Icons: the whole sprite set, colour and mono
------------------------------------------------------------------------

local IconsTab = Window:AddTab({ Title = "Sprites", Icon = "palette", Description = #Library.Icons.List() .. " pixel sprites. Click one to copy its name", Columns = 1 })
local Words = IconsTab:AddSection({ Title = "Find a sprite", Icon = "search" })
local Preview = Words:AddLabel("Type a name or a word like aimbot, autofarm, teleport, pets")
local Gallery
Words:AddInput("IconWord", { Title = "Search", Placeholder = "skull, ball, scroll, sword", Callback = function(text)
	local shown = Gallery:Filter(text)
	local hit = Library:ResolveIcon(text)
	if text == "" then
		Preview:SetTitle("Type a name or a word like aimbot, autofarm, teleport, pets")
	elseif hit then
		Preview:SetTitle(shown .. " matching names. The word \"" .. text .. "\" maps to " .. hit)
	else
		Preview:SetTitle(shown .. " matching names")
	end
end })
local Set = IconsTab:AddSection({ Title = "Full set", Icon = "grid" })
local all = {}
for _, name in ipairs(Library.Icons.List()) do
	all[#all + 1] = { Icon = name, Title = name }
end
Gallery = Set:AddItemSlots({
	Items = all,
	Callback = function(name)
		if not name then return end
		pcall(function() setclipboard(name) end)
		Library:Notify({ Title = name, Content = "Use Icon = \"" .. name .. "\"", Icon = name, Duration = 3 })
	end,
})

------------------------------------------------------------------------
-- Settings, notifications
------------------------------------------------------------------------

Window:AddTabGroup("Other")
Window:AddSettingsTab()

-- Ready-made configs: they show first in Settings > Configs and load like saved ones.
Library:AddConfigPreset("Legit", {
	AimEnabled = true, AimFov = 60, AimSmooth = 0.6, AuraEnabled = false, AuraRange = 8,
})
Library:AddConfigPreset("Rage", {
	AimEnabled = true, AimFov = 360, AimSmooth = 0, AuraEnabled = true, AuraRange = 24, AuraTargets = { "Players", "Mobs", "Bosses" },
})

Toggles.FarmOn:OnChanged(function(on)
	Library:Notify({
		Title = on and "Farming started" or "Farming stopped",
		Content = on and "Crops: wheat, carrot" or "Stopped after the current pass",
		Icon = "wheat",
		Type = on and "Success" or "Info",
	})
end)

task.spawn(function()
	while not Library.Unloaded do
		task.wait(1.5)
		if Toggles.FarmOn and Toggles.FarmOn.Value then
			Bag:Set(math.min(Bag.Max, Bag.Value + 1))
		end
	end
end)

Library:OnUnload(function() print("Tessera demo unloaded") end)

Library:Notify({
	Title = "Tessera loaded",
	Content = "Press RightShift to hide the window",
	Icon = "gem",
	Duration = 6,
})
