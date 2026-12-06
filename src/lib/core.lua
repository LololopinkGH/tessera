--[[
	Tessera UI
	A Roblox interface library with a hand-drawn pixel sprite set.

	Plain Lua 5.1 syntax, so it runs from an executor through loadstring
	and also as a ModuleScript in Studio.

		local Library = loadstring(game:HttpGet(URL))()
		local Window = Library:CreateWindow({ Title = "My hub" })
		local Tab = Window:AddTab({ Title = "Combat", Icon = "auto" })
]]

local SpriteData = {--@@SPRITES@@
}
local PaletteData = {--@@PALETTE@@
}

local cloneref = cloneref or function(o) return o end

local function GetService(name)
	return cloneref(game:GetService(name))
end

local Players = GetService("Players")
local TweenService = GetService("TweenService")
local UserInputService = GetService("UserInputService")
local RunService = GetService("RunService")
local HttpService = GetService("HttpService")
local GuiService = GetService("GuiService")
local LocalPlayer = Players.LocalPlayer

local Library = {
	Name = "Tessera",
	Version = "1.0.0",
	Flags = {},
	Toggles = {},
	Options = {},
	Windows = {},
	Connections = {},
	Refreshers = {},
	UnloadCallbacks = {},
	Popups = {},
	ReducedMotion = false,
	IconRenderer = "Frames", -- "Frames" works everywhere; "Image" uses EditableImage when the game allows it
	AutoIcons = true,
	UseCanvasGroup = true,
	Folder = "Tessera",
	Scale = 1,
	Roundness = 1,
	Unloaded = false,
}

local Util = {}
local Motion = {}
local Fonts = {}
local Theme = {}
local Icons = {}

------------------------------------------------------------------------
-- Util
------------------------------------------------------------------------

local FontRoles = { "Regular", "Medium", "SemiBold", "Mono", "MonoMedium" }

function Util.Create(class, props, children)
	local inst = Instance.new(class)
	local themeMap, parent
	if props then
		for k, v in pairs(props) do
			if k == "Theme" then
				themeMap = {}
				for prop, key in pairs(v) do
					themeMap[prop] = key
				end
			elseif k == "Parent" then
				parent = v
			else
				inst[k] = v
			end
		end
		-- Text drawn in one of the library fonts follows Library:SetFont.
		local face = props.FontFace
		if face then
			for i = 1, #FontRoles do
				if face == Fonts[FontRoles[i]] then
					themeMap = themeMap or {}
					themeMap.FontFace = Fonts.Binders[FontRoles[i]]
					break
				end
			end
		end
	end
	if inst:IsA("GuiObject") and not (props and props.BorderSizePixel) then
		inst.BorderSizePixel = 0
	end
	if themeMap then
		Theme.Bind(inst, themeMap)
	end
	if children then
		for i = 1, #children do
			children[i].Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- Corners follow Library.Roundness (1 is the designed radius, 0 is square).
function Util.Corner(parent, radius)
	radius = radius or 6
	return Util.Create("UICorner", {
		Theme = {
			CornerRadius = function()
				return UDim.new(0, math.floor(radius * Library.Roundness + 0.5))
			end,
		},
		Parent = parent,
	})
end

function Util.Stroke(parent, key, transparency, thickness)
	return Util.Create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		Theme = { Color = key or "Border" },
		Parent = parent,
	})
end

function Util.Padding(parent, top, right, bottom, left)
	return Util.Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or top or 0),
		PaddingBottom = UDim.new(0, bottom or top or 0),
		PaddingLeft = UDim.new(0, left or right or top or 0),
		Parent = parent,
	})
end

function Util.List(parent, padding, horizontal, halign, valign)
	return Util.Create("UIListLayout", {
		Padding = UDim.new(0, padding or 0),
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

-- Makes `child` take the space left over in a horizontal list.
function Util.Fill(child)
	local ok = pcall(function()
		Util.Create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = child })
	end)
	return ok
end

function Util.Label(props)
	local p = {
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextSize = 13,
		FontFace = Fonts.Medium,
		Text = "",
		RichText = false,
		Theme = { TextColor3 = "Text" },
	}
	for k, v in pairs(props) do
		p[k] = v
	end
	return Util.Create("TextLabel", p)
end

function Util.Clamp(x, a, b)
	if x < a then return a end
	if x > b then return b end
	return x
end

function Util.Round(x, step)
	if not step or step <= 0 then return x end
	return math.floor(x / step + 0.5) * step
end

-- Decimal places a number needs: 2.5 -> 1, 0.05 -> 2, 10 -> 0.
function Util.Decimals(n)
	if not n then return 0 end
	local s = string.format("%.6f", math.abs(n))
	s = string.gsub(s, "0+$", "")
	local dot = string.find(s, ".", 1, true)
	if not dot then return 0 end
	return #s - dot
end

function Util.FromHex(hex)
	hex = string.gsub(tostring(hex), "#", "")
	if #hex == 3 then
		hex = string.sub(hex, 1, 1) .. string.sub(hex, 1, 1) .. string.sub(hex, 2, 2)
			.. string.sub(hex, 2, 2) .. string.sub(hex, 3, 3) .. string.sub(hex, 3, 3)
	end
	local r = tonumber(string.sub(hex, 1, 2), 16)
	local g = tonumber(string.sub(hex, 3, 4), 16)
	local b = tonumber(string.sub(hex, 5, 6), 16)
	if not (r and g and b) then return nil end
	return Color3.fromRGB(r, g, b)
end

function Util.ToHex(c)
	return string.format("%02X%02X%02X",
		math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function Util.Luminance(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

function Util.Fire(fn, ...)
	if type(fn) ~= "function" then return end
	local args = { ... }
	local n = select("#", ...)
	task.spawn(function()
		local ok, err = pcall(fn, unpack(args, 1, n))
		if not ok then
			warn("[Tessera] callback error: " .. tostring(err))
		end
	end)
end

function Util.Connect(signal, fn)
	local c = signal:Connect(fn)
	Library.Connections[#Library.Connections + 1] = c
	return c
end

function Util.Signal()
	local handlers = {}
	local s = {}
	function s:Connect(fn)
		handlers[#handlers + 1] = fn
		return {
			Disconnect = function()
				for i = #handlers, 1, -1 do
					if handlers[i] == fn then
						table.remove(handlers, i)
					end
				end
			end,
		}
	end
	function s:Fire(...)
		for i = 1, #handlers do
			Util.Fire(handlers[i], ...)
		end
	end
	return s
end

-- Pointer position in AbsolutePosition space. In a PlayerGui, AbsolutePosition is
-- measured from below the top bar even for an IgnoreGuiInset ScreenGui, while
-- GetMouseLocation is measured from the real top of the screen. Our full-screen
-- ScreenGui's own AbsolutePosition is where the real top sits in that space
-- ((0, -58) in a PlayerGui), so this also holds under gethui() or CoreGui.
function Util.Pointer(input)
	local inset = GuiService:GetGuiInset()
	local screen
	if input and input.UserInputType == Enum.UserInputType.Touch then
		screen = Vector2.new(input.Position.X, input.Position.Y) + inset
	else
		screen = UserInputService:GetMouseLocation()
	end
	local gui = Library.Gui
	local origin = gui and gui.Parent and gui.AbsolutePosition or -inset
	return screen + origin
end

-- Converts an AbsolutePosition-space point into offsets for a child of `container`.
function Util.ToLocal(container, point)
	return point - container.AbsolutePosition
end

function Util.Inside(gui, pos)
	if not gui or not gui.Parent then return false end
	local p, s = gui.AbsolutePosition, gui.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

function Util.IsPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

function Util.IsMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Starts a pointer drag; onMove(pos, input) runs until the press ends.
function Util.Drag(input, onMove, onEnd)
	local moveConn, endConn
	moveConn = UserInputService.InputChanged:Connect(function(i)
		if Util.IsMove(i) then
			onMove(Util.Pointer(i), i)
		end
	end)
	endConn = UserInputService.InputEnded:Connect(function(i)
		if Util.IsPress(i) then
			moveConn:Disconnect()
			endConn:Disconnect()
			if onEnd then onEnd() end
		end
	end)
	onMove(Util.Pointer(input), input)
end

-- Accepts (flag, opts) or (opts) and returns flag, opts.
function Util.Opts(a, b)
	if type(a) == "table" then
		return a.Flag or a.Idx or a.Id, a
	end
	return a, b or {}
end

function Util.HasTitle(o)
	return o.Title ~= nil or o.Text ~= nil or o.Name ~= nil
end

function Util.Title(o, fallback)
	return o.Title or o.Text or o.Name or fallback or ""
end

------------------------------------------------------------------------
-- Motion
------------------------------------------------------------------------

Motion.Style = Enum.EasingStyle.Quint
Motion.Direction = Enum.EasingDirection.Out
Motion.Fast = 0.12
Motion.Base = 0.18
Motion.Slow = 0.26

-- Running tweens per instance, so a later instant change can stop an older tween
-- from finishing afterwards and painting a stale value back.
Motion.Active = {}

local function trackTween(inst, tween, props)
	local list = Motion.Active[inst]
	if not list then
		list = {}
		Motion.Active[inst] = list
	end
	list[tween] = props
	tween.Completed:Connect(function()
		list[tween] = nil
		if next(list) == nil and Motion.Active[inst] == list then
			Motion.Active[inst] = nil
		end
	end)
end

-- Stops running tweens on `inst` that animate any of the properties in `props`.
function Motion.Cancel(inst, props)
	local list = Motion.Active[inst]
	if not list then return end
	for tween, tweened in pairs(list) do
		local hit = false
		for k in pairs(props) do
			if tweened[k] ~= nil then
				hit = true
				break
			end
		end
		if hit then tween:Cancel() end
	end
end

function Motion.Tween(inst, props, duration, style, direction)
	duration = duration or Motion.Base
	if Library.ReducedMotion then
		duration = duration * 0.6
	end
	if duration <= 0 then
		Motion.Cancel(inst, props)
		for k, v in pairs(props) do
			inst[k] = v
		end
		return nil
	end
	local tween = TweenService:Create(inst, TweenInfo.new(duration, style or Motion.Style, direction or Motion.Direction), props)
	trackTween(inst, tween, props)
	tween:Play()
	return tween
end

-- Distance for small entrance offsets; calmer when reduced motion is on.
function Motion.Offset(px)
	if Library.ReducedMotion then
		return math.floor(px / 3)
	end
	return px
end

------------------------------------------------------------------------
-- Fonts
------------------------------------------------------------------------

-- Display name -> Enum.Font name, for the interface font picker.
Fonts.Choices = {
	{ "Builder Sans", "BuilderSans" }, { "Gotham", "Gotham" }, { "Montserrat", "Montserrat" },
	{ "Nunito", "Nunito" }, { "Ubuntu", "Ubuntu" }, { "Roboto", "Roboto" },
	{ "Source Sans", "SourceSansPro" }, { "Arimo", "Arimo" },
}

-- Accepts an Enum.Font name ("Gotham"), a display name from Fonts.Choices or a family path.
function Fonts.Family(name, fallback)
	if type(name) ~= "string" then return fallback end
	if string.find(name, "rbxasset", 1, true) then return name end
	for i = 1, #Fonts.Choices do
		if Fonts.Choices[i][1] == name then name = Fonts.Choices[i][2] end
	end
	local ok, fam = pcall(function()
		return Font.fromEnum(Enum.Font[name]).Family
	end)
	if ok and fam then return fam end
	return fallback
end

function Fonts.Build(sans, mono)
	Fonts.SansFamily = sans or Fonts.SansFamily
	Fonts.MonoFamily = mono or Fonts.MonoFamily
	Fonts.Regular = Font.new(Fonts.SansFamily, Enum.FontWeight.Regular)
	Fonts.Medium = Font.new(Fonts.SansFamily, Enum.FontWeight.Medium)
	Fonts.SemiBold = Font.new(Fonts.SansFamily, Enum.FontWeight.SemiBold)
	Fonts.Mono = Font.new(Fonts.MonoFamily, Enum.FontWeight.Regular)
	Fonts.MonoMedium = Font.new(Fonts.MonoFamily, Enum.FontWeight.Medium)
end

Fonts.Binders = {}
for i = 1, #FontRoles do
	local role = FontRoles[i]
	Fonts.Binders[role] = function() return Fonts[role] end
end

Fonts.SansName = "Builder Sans"
Fonts.Build(
	Fonts.Family("BuilderSans", "rbxasset://fonts/families/GothamSSm.json"),
	Fonts.Family("RobotoMono", "rbxasset://fonts/families/RobotoMono.json")
)

------------------------------------------------------------------------
-- Theme
------------------------------------------------------------------------

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

Theme.Presets = {
	Graphite = {
		Background = rgb(21, 21, 24), Sidebar = rgb(16, 16, 19), Surface = rgb(27, 27, 31),
		Control = rgb(36, 36, 41), ControlHover = rgb(45, 45, 51), Slot = rgb(32, 32, 37),
		Border = rgb(42, 42, 48), BorderStrong = rgb(60, 60, 68),
		Text = rgb(236, 236, 239), TextSecondary = rgb(161, 161, 170), TextMuted = rgb(108, 108, 118),
		Accent = rgb(242, 181, 68), AccentText = rgb(28, 21, 6),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Ink = {
		Background = rgb(15, 17, 23), Sidebar = rgb(11, 13, 18), Surface = rgb(21, 24, 32),
		Control = rgb(29, 33, 44), ControlHover = rgb(37, 42, 55), Slot = rgb(26, 30, 40),
		Border = rgb(36, 41, 54), BorderStrong = rgb(54, 61, 79),
		Text = rgb(230, 235, 244), TextSecondary = rgb(150, 160, 181), TextMuted = rgb(96, 105, 126),
		Accent = rgb(94, 200, 240), AccentText = rgb(5, 22, 31),
		Success = rgb(80, 200, 150), Warning = rgb(236, 170, 70), Danger = rgb(235, 86, 96),
	},
	Moss = {
		Background = rgb(18, 20, 18), Sidebar = rgb(13, 15, 13), Surface = rgb(25, 28, 25),
		Control = rgb(34, 38, 34), ControlHover = rgb(42, 47, 42), Slot = rgb(30, 34, 30),
		Border = rgb(40, 45, 40), BorderStrong = rgb(58, 65, 58),
		Text = rgb(232, 238, 230), TextSecondary = rgb(156, 166, 152), TextMuted = rgb(102, 112, 99),
		Accent = rgb(155, 209, 91), AccentText = rgb(15, 24, 6),
		Success = rgb(110, 205, 130), Warning = rgb(228, 170, 70), Danger = rgb(226, 86, 80),
	},
	Ember = {
		Background = rgb(22, 19, 18), Sidebar = rgb(17, 14, 13), Surface = rgb(30, 26, 24),
		Control = rgb(40, 35, 32), ControlHover = rgb(49, 43, 39), Slot = rgb(36, 31, 28),
		Border = rgb(48, 42, 38), BorderStrong = rgb(68, 60, 55),
		Text = rgb(240, 234, 230), TextSecondary = rgb(172, 160, 152), TextMuted = rgb(116, 106, 99),
		Accent = rgb(240, 127, 60), AccentText = rgb(31, 12, 2),
		Success = rgb(96, 196, 130), Warning = rgb(240, 180, 70), Danger = rgb(232, 80, 72),
	},
	Rose = {
		Background = rgb(22, 18, 21), Sidebar = rgb(17, 13, 16), Surface = rgb(30, 24, 28),
		Control = rgb(40, 32, 37), ControlHover = rgb(49, 40, 46), Slot = rgb(36, 29, 34),
		Border = rgb(48, 39, 45), BorderStrong = rgb(68, 56, 64),
		Text = rgb(242, 233, 238), TextSecondary = rgb(174, 158, 168), TextMuted = rgb(118, 104, 113),
		Accent = rgb(240, 128, 168), AccentText = rgb(36, 8, 20),
		Success = rgb(90, 196, 140), Warning = rgb(236, 174, 74), Danger = rgb(232, 80, 90),
	},
	Mono = {
		Background = rgb(18, 18, 18), Sidebar = rgb(13, 13, 13), Surface = rgb(25, 25, 25),
		Control = rgb(35, 35, 35), ControlHover = rgb(44, 44, 44), Slot = rgb(30, 30, 30),
		Border = rgb(42, 42, 42), BorderStrong = rgb(62, 62, 62),
		Text = rgb(238, 238, 238), TextSecondary = rgb(160, 160, 160), TextMuted = rgb(106, 106, 106),
		Accent = rgb(236, 236, 236), AccentText = rgb(18, 18, 18),
		Success = rgb(120, 200, 150), Warning = rgb(230, 180, 90), Danger = rgb(230, 95, 95),
	},
	Paper = {
		Background = rgb(244, 243, 240), Sidebar = rgb(235, 234, 230), Surface = rgb(255, 255, 255),
		Control = rgb(240, 239, 235), ControlHover = rgb(230, 229, 224), Slot = rgb(236, 235, 231),
		Border = rgb(222, 220, 214), BorderStrong = rgb(200, 198, 191),
		Text = rgb(28, 27, 31), TextSecondary = rgb(88, 86, 94), TextMuted = rgb(138, 136, 144),
		Accent = rgb(191, 92, 40), AccentText = rgb(255, 255, 255),
		Success = rgb(36, 150, 96), Warning = rgb(196, 128, 20), Danger = rgb(200, 50, 56),
	},
	Slate = {
		Background = rgb(18, 20, 26), Sidebar = rgb(13, 15, 21), Surface = rgb(24, 26, 32),
		Control = rgb(33, 35, 41), ControlHover = rgb(42, 44, 50), Slot = rgb(29, 31, 37),
		Border = rgb(39, 41, 47), BorderStrong = rgb(57, 59, 65),
		Text = rgb(234, 236, 240), TextSecondary = rgb(159, 161, 165), TextMuted = rgb(106, 108, 112),
		Accent = rgb(138, 150, 255), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Abyss = {
		Background = rgb(7, 8, 9), Sidebar = rgb(3, 4, 5), Surface = rgb(13, 14, 15),
		Control = rgb(22, 23, 24), ControlHover = rgb(31, 32, 33), Slot = rgb(18, 19, 20),
		Border = rgb(26, 27, 28), BorderStrong = rgb(44, 45, 46),
		Text = rgb(236, 237, 238), TextSecondary = rgb(161, 162, 163), TextMuted = rgb(108, 109, 110),
		Accent = rgb(52, 211, 186), AccentText = rgb(16, 16, 18),
		Success = rgb(70, 210, 140), Warning = rgb(240, 170, 60), Danger = rgb(240, 80, 86),
	},
	Dusk = {
		Background = rgb(24, 19, 28), Sidebar = rgb(19, 14, 23), Surface = rgb(30, 25, 34),
		Control = rgb(39, 34, 43), ControlHover = rgb(48, 43, 52), Slot = rgb(35, 30, 39),
		Border = rgb(45, 40, 49), BorderStrong = rgb(63, 58, 67),
		Text = rgb(238, 234, 241), TextSecondary = rgb(163, 159, 166), TextMuted = rgb(110, 106, 113),
		Accent = rgb(186, 160, 255), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Ocean = {
		Background = rgb(12, 19, 30), Sidebar = rgb(7, 14, 25), Surface = rgb(18, 25, 36),
		Control = rgb(27, 34, 45), ControlHover = rgb(36, 43, 54), Slot = rgb(23, 30, 41),
		Border = rgb(33, 40, 51), BorderStrong = rgb(51, 58, 69),
		Text = rgb(230, 236, 242), TextSecondary = rgb(155, 161, 167), TextMuted = rgb(102, 108, 114),
		Accent = rgb(70, 160, 255), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Crimson = {
		Background = rgb(24, 20, 20), Sidebar = rgb(19, 15, 15), Surface = rgb(30, 26, 26),
		Control = rgb(39, 35, 35), ControlHover = rgb(48, 44, 44), Slot = rgb(35, 31, 31),
		Border = rgb(45, 41, 41), BorderStrong = rgb(63, 59, 59),
		Text = rgb(239, 235, 235), TextSecondary = rgb(164, 160, 160), TextMuted = rgb(111, 107, 107),
		Accent = rgb(236, 72, 96), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(236, 166, 64), Danger = rgb(255, 118, 86),
	},
	Mint = {
		Background = rgb(18, 23, 21), Sidebar = rgb(13, 18, 16), Surface = rgb(24, 29, 27),
		Control = rgb(33, 38, 36), ControlHover = rgb(42, 47, 45), Slot = rgb(29, 34, 32),
		Border = rgb(39, 44, 42), BorderStrong = rgb(57, 62, 60),
		Text = rgb(234, 238, 236), TextSecondary = rgb(159, 163, 161), TextMuted = rgb(106, 110, 108),
		Accent = rgb(96, 226, 170), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Dune = {
		Background = rgb(25, 23, 18), Sidebar = rgb(20, 18, 13), Surface = rgb(31, 29, 24),
		Control = rgb(40, 38, 33), ControlHover = rgb(49, 47, 42), Slot = rgb(36, 34, 29),
		Border = rgb(46, 44, 39), BorderStrong = rgb(64, 62, 57),
		Text = rgb(240, 238, 233), TextSecondary = rgb(165, 163, 158), TextMuted = rgb(112, 110, 105),
		Accent = rgb(226, 190, 124), AccentText = rgb(16, 16, 18),
		Success = rgb(76, 195, 138), Warning = rgb(232, 163, 61), Danger = rgb(229, 72, 77),
	},
	Frost = {
		Background = rgb(240, 243, 247), Sidebar = rgb(230, 234, 240), Surface = rgb(255, 255, 255),
		Control = rgb(234, 238, 244), ControlHover = rgb(223, 228, 236), Slot = rgb(231, 235, 241),
		Border = rgb(216, 222, 231), BorderStrong = rgb(188, 196, 209),
		Text = rgb(19, 24, 33), TextSecondary = rgb(74, 84, 101), TextMuted = rgb(116, 126, 143),
		Accent = rgb(37, 99, 235), AccentText = rgb(255, 255, 255),
		Success = rgb(22, 150, 92), Warning = rgb(196, 124, 10), Danger = rgb(214, 48, 64),
	},
	Latte = {
		Background = rgb(246, 241, 232), Sidebar = rgb(238, 231, 219), Surface = rgb(252, 249, 243),
		Control = rgb(240, 234, 223), ControlHover = rgb(230, 222, 208), Slot = rgb(236, 229, 217),
		Border = rgb(224, 215, 200), BorderStrong = rgb(196, 184, 164),
		Text = rgb(38, 31, 24), TextSecondary = rgb(94, 82, 68), TextMuted = rgb(132, 119, 102),
		Accent = rgb(88, 120, 50), AccentText = rgb(255, 255, 255),
		Success = rgb(36, 140, 88), Warning = rgb(190, 120, 20), Danger = rgb(196, 52, 52),
	},
	Contrast = {
		Background = rgb(0, 0, 0), Sidebar = rgb(0, 0, 0), Surface = rgb(10, 10, 10),
		Control = rgb(28, 28, 28), ControlHover = rgb(44, 44, 44), Slot = rgb(20, 20, 20),
		Border = rgb(84, 84, 84), BorderStrong = rgb(140, 140, 140),
		Text = rgb(255, 255, 255), TextSecondary = rgb(214, 214, 214), TextMuted = rgb(168, 168, 168),
		Accent = rgb(255, 214, 10), AccentText = rgb(0, 0, 0),
		Success = rgb(64, 224, 128), Warning = rgb(255, 170, 0), Danger = rgb(255, 86, 86),
	},
}

Theme.Keys = {
	"Background", "Sidebar", "Surface", "Control", "ControlHover", "Slot", "Border", "BorderStrong",
	"Text", "TextSecondary", "TextMuted", "Accent", "AccentText", "Success", "Warning", "Danger",
}
Theme.BuiltIn = {}
for name in pairs(Theme.Presets) do Theme.BuiltIn[name] = true end

Theme.Order = {
	"Graphite", "Ink", "Slate", "Ocean", "Abyss", "Moss", "Mint", "Ember", "Dune", "Crimson", "Rose", "Dusk",
	"Mono", "Contrast", "Paper", "Frost", "Latte",
}
Theme.Name = "Graphite"
Theme.Current = {}
-- Strong keys on purpose: Roblox can drop a weak-table entry for an Instance that is
-- still on screen once Lua holds no other reference to it. Destroyed ones are pruned.
Theme.Registry = {}
Theme.Changed = Util.Signal()

for k, v in pairs(Theme.Presets.Graphite) do
	Theme.Current[k] = v
end

function Theme.Apply(inst, map)
	local cur = Theme.Current
	if Motion.Active[inst] then
		Motion.Cancel(inst, map)
	end
	for prop, key in pairs(map) do
		local v
		if type(key) == "function" then
			v = key(cur)
		else
			v = cur[key]
		end
		if v ~= nil then
			inst[prop] = v
		end
	end
end

function Theme.Bind(inst, map)
	local existing = Theme.Registry[inst]
	if existing then
		for k, v in pairs(map) do
			existing[k] = v
		end
	else
		Theme.Registry[inst] = map
	end
	Theme.Apply(inst, map)
end

function Theme.Unbind(inst, prop)
	local map = Theme.Registry[inst]
	if map then
		if prop then
			map[prop] = nil
		else
			Theme.Registry[inst] = nil
		end
	end
end

function Theme.Set(theme)
	local base = Theme.Presets.Graphite
	local src
	if type(theme) == "string" then
		src = Theme.Presets[theme]
		if not src then
			warn("[Tessera] unknown theme " .. theme)
			return
		end
		Theme.Name = theme
	elseif type(theme) == "table" then
		src = theme
		Theme.Name = theme.Name or "Custom"
	else
		return
	end
	if Theme.Presets[Theme.Name] and src ~= Theme.Presets[Theme.Name] then
		base = Theme.Presets[Theme.Name]
	end
	for k, v in pairs(base) do
		Theme.Current[k] = v
	end
	for k, v in pairs(src) do
		if type(v) == "string" and k ~= "Name" then v = Util.FromHex(v) end
		if typeof(v) == "Color3" then
			Theme.Current[k] = v
		end
	end
	Theme.Refresh()
end

-- color: a Color3 or a hex string ("#4F8CFF"). batched: repaint once at the end of the
-- frame, for colour pickers that change a key many times a second.
function Theme.SetColor(key, color, batched)
	if type(color) == "string" then color = Util.FromHex(color) end
	if typeof(color) ~= "Color3" then
		warn("[Tessera] " .. tostring(key) .. " needs a Color3 or hex string")
		return
	end
	Theme.Current[key] = color
	if not batched then
		Theme.Refresh()
	elseif not Theme.RefreshQueued then
		Theme.RefreshQueued = true
		task.defer(function()
			Theme.RefreshQueued = false
			Theme.Refresh()
		end)
	end
end

-- Forgets instances and icons that have been destroyed.
function Theme.Prune()
	for inst in pairs(Theme.Registry) do
		if inst.Parent == nil then Theme.Registry[inst] = nil end
	end
	for icon in pairs(Icons.Live) do
		if icon.Frame.Parent == nil then Icons.Live[icon] = nil end
	end
end

function Theme.Refresh()
	Theme.Prune()
	for inst, map in pairs(Theme.Registry) do
		Theme.Apply(inst, map)
	end
	for icon in pairs(Icons.Live) do
		icon:Recolor()
	end
	for i = 1, #Library.Refreshers do
		local ok, err = pcall(Library.Refreshers[i], true)
		if not ok then warn("[Tessera] refresh error: " .. tostring(err)) end
	end
	Theme.Changed:Fire(Theme.Name)
end

------------------------------------------------------------------------
-- Icons
------------------------------------------------------------------------

Icons.Palette = {}
Icons.Sprites = {}
Icons.RectCache = {}
Icons.TemplateCache = {}
Icons.ImageCache = {}
Icons.Live = {} -- every icon on screen, so theme changes can recolour it

for ch, hex in pairs(PaletteData) do
	Icons.Palette[ch] = Util.FromHex(hex)
end

-- A glyph is drawn in white only (arrows, check, menu...). Glyphs take a tint even in
-- colour mode, otherwise they would vanish on a light theme.
local function isGlyph(data)
	return string.find(data, "[^%.W]") == nil
end

-- Built-in sprites ship as "@" plus four hex digits per rectangle (x, y, w-1, h-1).
-- The build works out the fewest rectangles, so drawing one needs no pixel work here.
local function decodeRects(packed)
	local rects = {}
	for i = 2, #packed - 3, 4 do
		rects[#rects + 1] = {
			tonumber(string.sub(packed, i, i), 16) + 1,
			tonumber(string.sub(packed, i + 1, i + 1), 16) + 1,
			tonumber(string.sub(packed, i + 2, i + 2), 16) + 1,
			tonumber(string.sub(packed, i + 3, i + 3), 16) + 1,
			1,
		}
	end
	return rects
end

for name, data in pairs(SpriteData) do
	if string.sub(data, 1, 1) == "@" then
		Icons.Sprites[name] = { W = 16, H = 16, Packed = data, Glyph = true }
	else
		Icons.Sprites[name] = { W = 16, H = 16, Data = data, Glyph = isGlyph(data) }
	end
end

-- Pixel string for a sprite (only the image renderer and colour styles need it).
function Icons.Data(sp)
	if not sp.Data then
		local W = sp.W
		local cells = {}
		for i = 1, W * sp.H do cells[i] = "." end
		local rects = decodeRects(sp.Packed)
		for r = 1, #rects do
			local q = rects[r]
			for y = q[2], q[2] + q[4] - 1 do
				for x = q[1], q[1] + q[3] - 1 do
					cells[(y - 1) * W + x] = "W"
				end
			end
		end
		sp.Data = table.concat(cells)
	end
	return sp.Data
end

Icons.Aliases = {
	-- combat
	combat = "swords", fight = "swords", pvp = "swords", battle = "swords", duel = "swords", war = "swords",
	attack = "sword", weapon = "sword", weapons = "sword", melee = "sword", blade = "sword", katana = "sword",
	knife = "dagger", stab = "dagger", assassin = "dagger",
	kill = "skull", killaura = "skull", aura = "skull", death = "skull", dead = "skull", die = "skull", deaths = "skull",
	aim = "crosshair", aimbot = "crosshair", silentaim = "crosshair", triggerbot = "crosshair", aimlock = "crosshair",
	hitbox = "target", hitboxes = "target", lockon = "target", targeting = "target",
	esp = "eye", visual = "eye", visuals = "eye", wallhack = "eye", chams = "eye", tracers = "eye", render = "eye",
	view = "eye", spectate = "eye", see = "eye", hide = "eyeoff", hidden = "eyeoff", invisible = "eyeoff",
	defense = "shield", defence = "shield", armor = "shield", armour = "shield", protect = "shield",
	protection = "shield", block = "shield", parry = "shield", antikick = "shield", antiban = "shield",
	godmode = "halo", god = "halo", invincible = "halo", immortal = "halo", heaven = "halo",
	gun = "gun", guns = "gun", shoot = "gun", shooting = "gun", pistol = "gun", rifle = "gun", ammo = "gun",
	ranged = "bow", archery = "bow", archer = "bow", arrows = "arrow", lance = "spear",
	explode = "boom", explosion = "boom", damage = "boom", dmg = "boom", crit = "boom", nuke = "bomb",
	explosive = "bomb", explosives = "bomb", reaper = "scythe", wizard = "staff", mage = "staff",
	magic = "wand", spell = "wand", spells = "wand", enchant = "wand", enchanting = "wand",
	-- player and movement
	player = "user", me = "user", self = "user", character = "user", avatar = "user",
	profile = "user", account = "user", humanoid = "user",
	players = "users", team = "users", teams = "users", friends = "users", social = "users", party = "users",
	fly = "wings", flight = "wings", flying = "wings", wing = "wings",
	speed = "boots", walkspeed = "boots", sprint = "boots", run = "boots", walk = "boots", movement = "boots", move = "boots",
	jump = "levelup", jumppower = "levelup", infjump = "levelup", highjump = "levelup",
	noclip = "ghost", phase = "ghost", spirit = "ghost",
	float = "feather", glide = "feather", gravity = "feather", light = "feather",
	teleport = "portal", teleports = "portal", tp = "portal", warp = "portal", travel = "portal",
	waypoint = "pin", waypoints = "pin", location = "pin", locations = "pin", place = "pin", places = "pin",
	tracker = "radar", tracking = "radar", nearby = "radar", scan = "radar", scanner = "radar", detect = "radar",
	boost = "rocket", launch = "rocket", fast = "rocket", turbo = "rocket",
	-- stats and status
	health = "heart", hp = "heart", heal = "heart", healing = "heart", life = "heart", lives = "heart", love = "heart",
	energy = "bolt", stamina = "bolt", lightning = "bolt", electric = "bolt", charge = "bolt",
	mana = "potion", elixir = "potion", potions = "potion", buff = "potion", buffs = "potion", effects = "potion",
	poison = "poison", toxic = "poison", debuff = "poison", venom = "poison",
	xp = "levelup", exp = "levelup", level = "levelup", levels = "levelup", upgrade = "levelup",
	upgrades = "levelup", rebirth = "levelup", prestige = "levelup",
	stats = "chart", statistics = "chart", analytics = "chart", graph = "chart", data = "chart",
	fire = "fire", burn = "fire", flame = "fire", hot = "fire",
	time = "clock", clock = "clock", timer = "clock", schedule = "clock",
	cooldown = "hourglass", wait = "hourglass", delay = "hourglass", loading = "hourglass",
	afk = "zzz", antiafk = "zzz", idle = "zzz", sleep = "zzz",
	-- economy and items
	shop = "cart", store = "cart", buy = "cart", sell = "cart", merchant = "cart", market = "cart", purchase = "cart",
	price = "tag", prices = "tag", sale = "tag", deal = "tag", deals = "tag",
	codes = "ticket", redeem = "ticket", promo = "ticket", tickets = "ticket", pass = "ticket",
	money = "moneybag", cash = "cash", currency = "coins", coin = "coin", gold = "coin", bank = "moneybag",
	gems = "gem", diamond = "gem", diamonds = "gem", crystal = "gem", crystals = "gem", rare = "gem",
	rubies = "ruby", emeralds = "emerald",
	loot = "chest", treasure = "chest", rewards = "chest", crate = "chest", crates = "chest", chests = "chest",
	daily = "gift", gift = "gift", gifts = "gift", free = "gift", reward = "gift", present = "gift",
	inventory = "backpack", bag = "backpack", items = "backpack", item = "backpack", storage = "backpack",
	trade = "swap", trading = "swap", exchange = "swap", switch = "swap",
	vip = "crown", premium = "crown", owner = "crown", admin = "crown", king = "crown", royal = "crown", boss = "crown",
	rank = "trophy", ranks = "trophy", leaderboard = "podium", win = "trophy", wins = "trophy", champion = "trophy",
	achievement = "medal", achievements = "medal", badge = "medal", badges = "medal",
	quest = "scroll", quests = "scroll", mission = "scroll", missions = "scroll", task = "scroll", tasks = "scroll",
	lore = "scroll", story = "scroll", contract = "scroll", contracts = "scroll",
	raid = "flag", raids = "flag", capture = "flag", ctf = "flag", checkpoint = "flag", goal = "flag",
	dungeon = "tomb", grave = "tomb", graveyard = "tomb", respawn = "tomb", cemetery = "tomb",
	event = "star", events = "star", favorite = "star", favorites = "star", fav = "star", featured = "star",
	-- gathering and world
	farm = "wheat", farming = "wheat", autofarm = "wheat", harvest = "wheat", crops = "wheat", crop = "wheat",
	mine = "pickaxe", mining = "pickaxe", miner = "pickaxe", ores = "ore", minerals = "ore",
	chop = "axe", lumber = "axe", woodcutting = "axe", wood = "log",
	fishing = "rod", fisher = "rod", dig = "shovel", digging = "shovel",
	craft = "anvil", crafting = "anvil", forge = "anvil", smith = "anvil", smithing = "anvil",
	build = "hammer", building = "hammer", repair = "wrench",
	tools = "wrench", tool = "wrench", utility = "wrench", utilities = "wrench", fix = "wrench",
	world = "globe", earth = "globe", global = "globe", region = "globe",
	maps = "map", minimap = "map", compass = "compass", navigation = "compass", direction = "compass",
	climb = "mountain", mountains = "mountain", stone = "rock", rocks = "rock",
	nature = "tree", trees = "tree", forest = "pine", plants = "flower", garden = "flower", flowers = "flower",
	food = "apple", eat = "apple", hunger = "apple", fruit = "apple", fruits = "apple",
	cook = "meat", cooking = "meat", meal = "meat",
	water = "drop", swim = "drop", ocean = "drop", sea = "drop", liquid = "drop",
	night = "moon", dark = "moon", darkmode = "moon",
	day = "sun", fullbright = "sun", brightness = "sun", lighting = "sun", bright = "sun",
	weather = "cloud", sky = "cloud", rainy = "rain", storm = "rain",
	snow = "snow", winter = "snow", ice = "snow", freeze = "snow", frozen = "snow", cold = "snow",
	-- creatures
	pets = "paw", pet = "paw", animals = "paw", animal = "paw", companion = "paw",
	eggs = "egg", hatch = "egg", hatching = "egg", spawn = "egg",
	monster = "slime", monsters = "slime", mobs = "slime", mob = "slime", enemies = "slime", enemy = "slime",
	npc = "robot", npcs = "robot", bot = "robot", bots = "robot", auto = "robot", automation = "robot", ai = "robot",
	zombies = "zombie", undead = "zombie", aliens = "alien", ufo = "alien",
	dragons = "dragon", spiders = "spider", bats = "bat", vampire = "bat",
	birds = "bird", cats = "cat", dogs = "dog", bugs = "bug", debug = "bug", debugging = "bug",
	snakes = "snake", frogs = "frog", bees = "bee", honey = "bee",
	bones = "bone", skeleton = "skullbones", pirate = "skullbones", pirates = "skullbones",
	-- interface
	home = "home", main = "home", dashboard = "home", hub = "home", general = "home", start = "home", overview = "home",
	settings = "gear", setting = "gear", config = "gear", configuration = "gear", options = "gear",
	preferences = "gear", setup = "gear", manage = "gear", system = "gear",
	theme = "palette", themes = "palette", colors = "palette", colours = "palette", appearance = "palette",
	ui = "palette", customize = "palette", customise = "palette", style = "palette", skins = "palette", skin = "palette",
	save = "save", saves = "save", configs = "save", profiles = "save", presets = "save",
	files = "folder", folders = "folder", directory = "folder",
	credits = "info", about = "info", info = "info", details = "info", changelog = "info",
	help = "question", faq = "question", support = "question",
	notifications = "bell", notification = "bell", alerts = "bell", alert = "bell", notify = "bell",
	chat = "chat", discord = "chat", messages = "chat", message = "chat", community = "chat", say = "chat",
	mail = "mail", inbox = "mail", email = "mail",
	webhook = "link", webhooks = "link", links = "link", url = "link",
	script = "code", scripts = "code", executor = "code", lua = "code", luau = "code", source = "code",
	console = "terminal", commands = "terminal", cmds = "terminal", cmd = "terminal", logs = "terminal", output = "terminal",
	keybinds = "keyboard", keybind = "keyboard", controls = "keyboard", hotkeys = "keyboard", binds = "keyboard",
	clicker = "mouse", autoclicker = "mouse", click = "mouse", clicks = "mouse",
	game = "gamepad", games = "gamepad", gaming = "gamepad", minigames = "gamepad",
	camera = "camera", cam = "camera", fov = "camera", freecam = "camera", zoom = "camera",
	music = "music", audio = "music", sound = "music", sounds = "music", songs = "music", radio = "music",
	images = "image", screenshot = "image", screenshots = "image", gallery = "image", decals = "image",
	security = "lock", locked = "lock", private = "lock", keysystem = "key", license = "key", whitelist = "key",
	unlocked = "unlock", public = "unlock",
	danger = "warning", risky = "warning", caution = "warning", unsafe = "warning", warn = "warning",
	fail = "error", failed = "error", success = "success", done = "success", complete = "success", ok = "success",
	delete = "trash", remove = "trash", clear = "trash", trash = "trash", wipe = "trash",
	edit = "pencil", rename = "pencil", write = "pencil", draw = "brush", paint = "brush",
	find = "search", lookup = "search",
	adjust = "sliders", tune = "sliders", tweaks = "sliders", tweak = "sliders", modifiers = "sliders",
	destroy = "power", unload = "power", shutdown = "power", toggle = "power",
	leave = "exit", quit = "exit", logout = "exit", kick = "exit",
	network = "wifi", ping = "wifi", connection = "wifi", internet = "wifi",
	fps = "chip", cpu = "chip", performance = "chip", optimize = "chip", optimization = "chip", lag = "chip", hardware = "chip",
	random = "dice", luck = "clover", gamble = "dice", gambling = "dice", roll = "dice", rng = "dice", casino = "dice",
	server = "server", servers = "server", serverhop = "server", hop = "server", hosting = "server",
	rejoin = "refresh", reset = "refresh", reload = "refresh", restart = "refresh", refresh = "refresh",
	misc = "dots", miscellaneous = "dots", other = "dots", extra = "dots", extras = "dots", more = "dots",
	library = "book", books = "book", docs = "book", wiki = "book", tutorial = "book", guide = "book", manual = "book",
	calendar = "calendar", date = "calendar", dates = "calendar",
	ideas = "bulb", idea = "bulb", tips = "bulb", tip = "bulb", hint = "bulb", hints = "bulb",
	cursor = "cursor", pointer = "cursor", select = "cursor",
	bookmark = "bookmark", bookmarks = "bookmark", saved = "bookmark",
	share = "link", copy = "copy", paste = "clipboard", clipboard = "clipboard",
	download = "download", downloads = "download", import = "download", upload = "upload", export = "upload",
	list = "list", lists = "list", grid = "grid", layout = "grid", filters = "filter", sort = "filter",
	media = "play", stream = "play",

	-- Icons added with the solid set. Later keys win, so some words above are re-pointed here.
	ruby = "gem", rubies = "gem", emerald = "gem", emeralds = "gem", sapphire = "gem", jewel = "gem", jewels = "gem",
	sniper = "rifle", snipers = "rifle", rifles = "rifle", ammo = "bullet", bullets = "bullet", projectile = "bullet",
	grenades = "grenade", ninja = "shuriken", throwing = "shuriken", trident = "trident", punch = "fist",
	punches = "fist", brawl = "fist", boxing = "fist", strength = "fist", strong = "fist",
	regen = "heartplus", regeneration = "heartplus", heal = "heartplus", healing = "heartplus", medkit = "heartplus",
	temperature = "thermometer", heat = "thermometer", temp = "thermometer",
	speedrun = "stopwatch", stopwatch = "stopwatch", timer = "stopwatch", race = "stopwatch",
	alarm = "alarm", reminder = "alarm", reminders = "alarm", wake = "alarm",
	wallet = "wallet", balance = "wallet", store = "store", stores = "store", stand = "store",
	box = "box", boxes = "box", package = "box", packages = "box", delivery = "box", crate = "box", crates = "box",
	safe = "safe", vault = "safe", savings = "piggybank", piggy = "piggybank", bag = "shoppingbag",
	discount = "percent", percent = "percent", chance = "percent", odds = "percent",
	card = "card", credit = "card", payment = "card", pay = "card",
	-- sports and games
	ball = "ball", balls = "ball", sport = "ball", sports = "ball", orb = "ball", orbs = "ball",
	soccer = "soccer", futbol = "soccer",
	basketball = "basketball", hoops = "basketball", dunk = "basketball",
	baseball = "baseball", tennis = "tennis", volleyball = "volleyball", bowling = "bowling",
	golf = "golf", pool = "eightball", billiards = "eightball", beach = "beachball",
	racket = "racket", badminton = "racket", whistle = "whistle", referee = "whistle",
	cards = "cards", poker = "cards", blackjack = "cards", deck = "cards",
	chess = "chess", strategy = "chess", puzzle = "puzzle", puzzles = "puzzle", quiz = "puzzle",
	arcade = "joystick", joystick = "joystick", skate = "skateboard", skateboard = "skateboard",
	obby = "cone", parkour = "cone", obstacle = "cone", obstacles = "cone",
	-- world
	thunder = "storm", lightningstorm = "storm", wind = "wind", air = "wind", breeze = "wind",
	desert = "cactus", tropical = "palm", island = "palm", islands = "palm",
	surf = "wave", ocean = "wave", sea = "wave", waves = "wave", tide = "wave",
	space = "planet", galaxy = "planet", universe = "planet", planets = "planet", orbit = "planet",
	seed = "sprout", seeds = "sprout", grow = "sprout", growing = "sprout", plant = "sprout", sapling = "sprout",
	-- food
	cake = "cake", birthday = "cake", pizza = "pizza", burger = "burger", burgers = "burger",
	dessert = "icecream", icecream = "icecream", cookie = "cookie", cookies = "cookie",
	candy = "candy", sweets = "candy", sugar = "candy", coffee = "coffee", drink = "coffee",
	drinks = "coffee", cafe = "coffee", donut = "donut", donuts = "donut", cheese = "cheese",
	-- tools
	saw = "saw", sawing = "saw", screwdriver = "screwdriver", toolbox = "toolbox", kit = "toolbox",
	lantern = "lantern", lamp = "lantern", flashlight = "flashlight", torchlight = "flashlight",
	hoe = "hoe", till = "hoe", tilling = "hoe", watering = "wateringcan", sprinkler = "wateringcan",
	-- creatures
	rabbit = "rabbit", rabbits = "rabbit", bunny = "rabbit", bunnies = "rabbit", pig = "pig", pigs = "pig",
	cow = "cow", cows = "cow", cattle = "cow", chicken = "chicken", chickens = "chicken", hen = "chicken",
	owl = "owl", owls = "owl", butterfly = "butterfly", butterflies = "butterfly",
	turtle = "turtle", turtles = "turtle", crab = "crab", crabs = "crab", octopus = "octopus",
	kraken = "octopus", shark = "shark", sharks = "shark", dino = "dino", dinosaur = "dino",
	dinosaurs = "dino", trex = "dino",
	-- movement
	speed = "speedometer", velocity = "speedometer", run = "run", running = "run", sprint = "run",
	bounce = "spring", trampoline = "spring", footprints = "footprints", steps = "footprints", trail = "footprints",
	anchor = "anchor", dock = "anchor", harbor = "anchor", anchored = "anchor",
	parachute = "parachute", skydive = "parachute", fall = "parachute", nofall = "parachute",
	-- travel and places
	car = "car", cars = "car", vehicle = "car", vehicles = "car", drive = "car", driving = "car",
	bike = "bicycle", bicycle = "bicycle", cycling = "bicycle", plane = "plane", planes = "plane",
	airplane = "plane", airport = "plane", jet = "plane", boat = "boat", boats = "boat", ship = "boat",
	ships = "boat", sail = "boat", sailing = "boat", train = "train", trains = "train", rail = "train",
	truck = "truck", trucks = "truck", helicopter = "helicopter", heli = "helicopter",
	castle = "castle", castles = "castle", kingdom = "castle", fortress = "castle", base = "castle",
	tent = "tent", camp = "tent", camping = "tent", door = "door", doors = "door", enter = "door",
	bank = "bank", banks = "bank", factory = "factory", factories = "factory", industry = "factory",
	production = "factory", tycoon = "factory", tower = "tower", towers = "tower", lighthouse = "tower",
	-- people
	invite = "useradd", addfriend = "useradd", recruit = "useradd", unfriend = "userremove", kickplayer = "userremove",
	mutenotifications = "belloff", silent = "belloff", dnd = "belloff",
	like = "like", likes = "like", upvote = "like", thumbsup = "like", dislike = "dislike", downvote = "dislike",
	smile = "smile", happy = "smile", emote = "smile", emotes = "smile", emoji = "smile", mood = "smile",
	sad = "sad", unhappy = "sad",
	-- interface
	database = "database", db = "database", datastore = "database", layers = "layers", layer = "layers",
	monitor = "monitor", screen = "monitor", display = "monitor", pc = "monitor", desktop = "monitor",
	phone = "phone", mobile = "phone", device = "phone", headphones = "headphones", headset = "headphones",
	mic = "mic", microphone = "mic", voice = "mic", voicechat = "mic",
	video = "video", videos = "video", record = "video", recording = "video", replay = "video",
	send = "send", sent = "send", inbox = "inbox", hashtag = "hashtag", tags = "hashtag", trending = "hashtag",
	window = "window", windows = "window", app = "window", apps = "window",
	verified = "shieldcheck", antiban = "shieldcheck", anticheat = "shieldcheck", bypass = "shieldcheck",
	undo = "undo", redo = "redo", external = "external", open = "external", next = "next", skip = "next",
	previous = "previous", back = "previous", fullscreen = "expand", expand = "expand", shrink = "shrink",
	collapse = "shrink", sort = "sort", login = "login", join = "login", signin = "login",
	sparkle = "sparkles", shiny = "sparkles", glow = "sparkles", particles = "sparkles", glitter = "sparkles", twinkle = "sparkles",
	lucky = "clover", fourleaf = "clover", shamrock = "clover", fortune = "clover",
	interact = "hand", grab = "hand", tap = "hand", press = "hand", touch = "hand", poke = "hand",
	banned = "ban", unban = "ban", forbidden = "ban", prohibited = "ban", denied = "ban", blacklist = "ban",
	gym = "dumbbell", muscle = "dumbbell", lift = "dumbbell", workout = "dumbbell", weights = "dumbbell", fitness = "dumbbell",
	ranking = "podium", rankings = "podium", winners = "podium", placement = "podium", standings = "podium",
	infinite = "infinity", unlimited = "infinity", endless = "infinity", inf = "infinity", forever = "infinity",
	tshirt = "shirt", clothing = "shirt", clothes = "shirt", outfit = "shirt", cosmetic = "shirt", apparel = "shirt",
	halloween = "pumpkin", jackolantern = "pumpkin", spooky = "pumpkin", autumn = "pumpkin",
	knight = "helmet", headgear = "helmet", spartan = "helmet", warrior = "helmet", helm = "helmet",
}

function Icons.Exists(name)
	return Icons.Sprites[name] ~= nil
end

local function lookup(word)
	if Icons.Sprites[word] then return word end
	local a = Icons.Aliases[word]
	if a and Icons.Sprites[a] then return a end
	return nil
end

-- Turns a sprite name, alias or free text ("Auto Farm") into a sprite name.
function Icons.Resolve(text)
	if type(text) ~= "string" or text == "" then return nil end
	local key = string.lower(text)
	local hit = lookup(key)
	if hit then return hit end
	local squashed = string.gsub(key, "[%s%-_]", "")
	hit = lookup(squashed)
	if hit then return hit end
	local words = {}
	for w in string.gmatch(key, "%a+") do
		words[#words + 1] = w
	end
	for i = #words, 1, -1 do
		local w = words[i]
		hit = lookup(w)
		if not hit and #w > 3 and string.sub(w, -1) == "s" then
			hit = lookup(string.sub(w, 1, -2))
		end
		if hit then return hit end
	end
	return nil
end

function Icons.IsAsset(name)
	if type(name) == "number" then return true end
	if type(name) ~= "string" then return false end
	return string.find(name, "rbxassetid://", 1, true) ~= nil or string.find(name, "rbxasset://", 1, true) ~= nil
		or string.find(name, "http", 1, true) == 1 or string.match(name, "^%d+$") ~= nil
end

local function outlineRows(rows)
	local w = 0
	for i = 1, #rows do
		if #rows[i] > w then w = #rows[i] end
	end
	w = w + 2
	local grid = {}
	grid[1] = string.rep(".", w)
	for i = 1, #rows do
		grid[#grid + 1] = "." .. rows[i] .. string.rep(".", w - 1 - #rows[i] - 1) .. "."
	end
	grid[#grid + 1] = string.rep(".", w)
	local out = {}
	for y = 1, #grid do
		local line = {}
		for x = 1, w do
			local ch = string.sub(grid[y], x, x)
			if ch == "." then
				local function filled(xx, yy)
					if yy < 1 or yy > #grid or xx < 1 or xx > w then return false end
					local c = string.sub(grid[yy], xx, xx)
					return c ~= "." and c ~= "K"
				end
				if filled(x + 1, y) or filled(x - 1, y) or filled(x, y + 1) or filled(x, y - 1) then
					ch = "K"
				end
			end
			line[x] = ch
		end
		out[y] = table.concat(line)
	end
	return out
end

-- Adds a sprite at runtime. `art` is rows of palette characters ("." is empty),
-- one row per line; start with an "outline" line to get a drawn outline.
function Icons.Register(name, art)
	local rows = {}
	for line in string.gmatch(art, "[^\r\n]+") do
		line = string.gsub(line, "%s", "")
		if line ~= "" then
			rows[#rows + 1] = string.gsub(line, "_", ".")
		end
	end
	if rows[1] == "outline" then
		table.remove(rows, 1)
		rows = outlineRows(rows)
	end
	local w = 0
	for i = 1, #rows do
		if #rows[i] > w then w = #rows[i] end
	end
	for i = 1, #rows do
		rows[i] = rows[i] .. string.rep(".", w - #rows[i])
	end
	name = string.lower(name)
	local data = table.concat(rows)
	Icons.Sprites[name] = { W = w, H = #rows, Data = data, Glyph = isGlyph(data) }
	for k in pairs(Icons.RectCache) do
		if string.find(k, name .. "\0", 1, true) == 1 then
			Icons.RectCache[k] = nil
			Icons.TemplateCache[k] = nil
		end
	end
end

function Icons.Alias(word, name)
	Icons.Aliases[string.lower(word)] = name
end

function Icons.SetPaletteColor(ch, color)
	Icons.Palette[ch] = typeof(color) == "Color3" and color or Util.FromHex(color)
	Icons.RectCache = {}
	Icons.TemplateCache = {}
	Icons.ImageCache = {}
	for icon in pairs(Icons.Live) do
		icon:SetIcon(icon.Name)
	end
end

function Icons.List()
	local names = {}
	for name in pairs(Icons.Sprites) do
		names[#names + 1] = name
	end
	table.sort(names)
	return names
end

-- Mono keeps the sprite's light and shade as opacity, so one tint colours it.
local function pixelKey(col, style, maxL)
	if style == "Color" then
		return col
	elseif style == "Silhouette" then
		return 1
	end
	local a = 0.2 + 0.8 * (Util.Luminance(col) / maxL)
	return math.floor(a * 20 + 0.5) / 20
end

-- Covers every `must` cell with rectangles that stay inside `allowed`, growing each
-- rectangle right-then-down and down-then-right and keeping whichever covers more.
local function coverRects(W, H, must, allowed, rects, key)
	local covered = {}
	for y = 1, H do
		for x = 1, W do
			local i = (y - 1) * W + x
			if must[i] and not covered[i] then
				local bestGain, bx2, by2 = -1, x, y
				for pass = 1, 2 do
					local x2, y2 = x, y
					local grow = true
					if pass == 1 then
						while x2 < W and allowed[(y - 1) * W + x2 + 1] do x2 = x2 + 1 end
						while grow and y2 < H do
							for xx = x, x2 do
								if not allowed[y2 * W + xx] then
									grow = false
									break
								end
							end
							if grow then y2 = y2 + 1 end
						end
					else
						while y2 < H and allowed[y2 * W + x] do y2 = y2 + 1 end
						while grow and x2 < W do
							for yy = y, y2 do
								if not allowed[(yy - 1) * W + x2 + 1] then
									grow = false
									break
								end
							end
							if grow then x2 = x2 + 1 end
						end
					end
					local gain = 0
					for yy = y, y2 do
						for xx = x, x2 do
							local j = (yy - 1) * W + xx
							if must[j] and not covered[j] then gain = gain + 1 end
						end
					end
					if gain > bestGain then
						bestGain, bx2, by2 = gain, x2, y2
					end
				end
				for yy = y, by2 do
					for xx = x, bx2 do
						covered[(yy - 1) * W + xx] = true
					end
				end
				rects[#rects + 1] = { x, y, bx2 - x + 1, by2 - y + 1, key }
			end
		end
	end
end

-- Opaque sprites are painted colour by colour, most common first. A rectangle may
-- run over pixels of colours painted later, since those get painted over it.
-- About a third fewer frames than merging each colour on its own.
local function painterRects(W, H, data, palette)
	local counts, chars = {}, {}
	for i = 1, W * H do
		local ch = string.sub(data, i, i)
		if palette[ch] then
			if not counts[ch] then
				counts[ch] = 0
				chars[#chars + 1] = ch
			end
			counts[ch] = counts[ch] + 1
		end
	end
	local byCount = {}
	local outlineFirst = {}
	for i = 1, #chars do
		byCount[i] = chars[i]
		outlineFirst[i] = chars[i]
	end
	table.sort(byCount, function(a, b)
		if counts[a] ~= counts[b] then return counts[a] > counts[b] end
		return a < b
	end)
	table.sort(outlineFirst, function(a, b)
		if (a == "K") ~= (b == "K") then return a == "K" end
		if counts[a] ~= counts[b] then return counts[a] > counts[b] end
		return a < b
	end)
	local best
	local orders = { byCount, outlineFirst }
	for o = 1, 2 do
		local order = orders[o]
		local rects = {}
		for oi = 1, #order do
			local ch = order[oi]
			local later = {}
			for j = oi + 1, #order do
				later[order[j]] = true
			end
			local must, allowed = {}, {}
			for i = 1, W * H do
				local c = string.sub(data, i, i)
				if c == ch then
					must[i] = true
					allowed[i] = true
				elseif later[c] then
					allowed[i] = true
				end
			end
			coverRects(W, H, must, allowed, rects, palette[ch])
		end
		if not best or #rects < #best then best = rects end
	end
	return best
end

-- Rectangles for a sprite: one Frame per merged block instead of one per pixel.
function Icons.Rects(name, style)
	local cacheKey = name .. "\0" .. style
	local cached = Icons.RectCache[cacheKey]
	if cached then return cached end
	local sp = Icons.Sprites[name]
	if not sp then return nil end
	if sp.Packed then
		local rects = decodeRects(sp.Packed)
		if style == "Color" then
			for i = 1, #rects do rects[i][5] = Icons.Palette.W end
		end
		local result = { W = sp.W, H = sp.H, Rects = rects }
		Icons.RectCache[cacheKey] = result
		return result
	end
	local W, H, data = sp.W, sp.H, Icons.Data(sp)
	local palette = Icons.Palette
	if style == "Color" then
		local painted = { W = W, H = H, Rects = painterRects(W, H, data, palette) }
		Icons.RectCache[cacheKey] = painted
		return painted
	end
	local maxL = 0
	for i = 1, W * H do
		local col = palette[string.sub(data, i, i)]
		if col then
			local l = Util.Luminance(col)
			if l > maxL then maxL = l end
		end
	end
	if maxL <= 0 then maxL = 1 end
	-- Semi-transparent levels must not overlap, so each level is covered on its own.
	local groups, order = {}, {}
	for i = 1, W * H do
		local col = palette[string.sub(data, i, i)]
		if col then
			local k = pixelKey(col, style, maxL)
			local g = groups[k]
			if not g then
				g = {}
				groups[k] = g
				order[#order + 1] = k
			end
			g[i] = true
		end
	end
	local rects = {}
	for i = 1, #order do
		local g = groups[order[i]]
		coverRects(W, H, g, g, rects, order[i])
	end
	local result = { W = W, H = H, Rects = rects }
	Icons.RectCache[cacheKey] = result
	return result
end

function Icons.Template(name, style)
	local cacheKey = name .. "\0" .. style
	local tpl = Icons.TemplateCache[cacheKey]
	if tpl then return tpl end
	local r = Icons.Rects(name, style)
	if not r then return nil end
	tpl = Instance.new("Frame")
	tpl.Name = "Sprite"
	tpl.BackgroundTransparency = 1
	tpl.BorderSizePixel = 0
	tpl.Size = UDim2.fromScale(1, 1)
	local white = Color3.new(1, 1, 1)
	for i = 1, #r.Rects do
		local q = r.Rects[i]
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.Position = UDim2.fromScale((q[1] - 1) / r.W, (q[2] - 1) / r.H)
		f.Size = UDim2.fromScale(q[3] / r.W, q[4] / r.H)
		if style == "Color" then
			f.BackgroundColor3 = q[5]
			f.BackgroundTransparency = 0
		elseif style == "Silhouette" then
			f.BackgroundColor3 = white
			f.BackgroundTransparency = 0
		else
			f.BackgroundColor3 = white
			f.BackgroundTransparency = 1 - q[5]
		end
		f.Parent = tpl
	end
	Icons.TemplateCache[cacheKey] = tpl
	return tpl
end

-- Optional renderer: one EditableImage per sprite. Only used when Library.IconRenderer == "Image".
function Icons.ImageContent(name, style)
	local cacheKey = name .. "\0" .. style
	local hit = Icons.ImageCache[cacheKey]
	if hit ~= nil then return hit or nil end
	local ok, content = pcall(function()
		local sp = Icons.Sprites[name]
		local W, H = sp.W, sp.H
		local maxL = 0
		for i = 1, W * H do
			local col = Icons.Palette[string.sub(Icons.Data(sp), i, i)]
			if col and Util.Luminance(col) > maxL then maxL = Util.Luminance(col) end
		end
		if maxL <= 0 then maxL = 1 end
		local img = GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(W, H) })
		local buf = buffer.create(W * H * 4)
		for i = 1, W * H do
			local col = Icons.Palette[string.sub(Icons.Data(sp), i, i)]
			local o = (i - 1) * 4
			if col then
				local a = 1
				if style == "Color" then
					buffer.writeu8(buf, o, math.floor(col.R * 255 + 0.5))
					buffer.writeu8(buf, o + 1, math.floor(col.G * 255 + 0.5))
					buffer.writeu8(buf, o + 2, math.floor(col.B * 255 + 0.5))
				else
					buffer.writeu8(buf, o, 255)
					buffer.writeu8(buf, o + 1, 255)
					buffer.writeu8(buf, o + 2, 255)
					if style ~= "Silhouette" then a = pixelKey(col, style, maxL) end
				end
				buffer.writeu8(buf, o + 3, math.floor(a * 255 + 0.5))
			end
		end
		img:WritePixelsBuffer(Vector2.zero, Vector2.new(W, H), buf)
		return Content.fromObject(img)
	end)
	if not ok then
		Icons.ImageCache[cacheKey] = false
		if Library.IconRenderer == "Image" then
			warn("[Tessera] EditableImage is not available here, drawing icons with frames: " .. tostring(content))
			Library.IconRenderer = "Frames"
		end
		return nil
	end
	Icons.ImageCache[cacheKey] = content
	return content
end

local IconObject = {}
IconObject.__index = IconObject

-- opts: Parent, Icon, Size (px, best as a multiple of the sprite size), Style ("Mono", "Color",
-- "Silhouette"), Color (Color3) or ColorKey (theme key), Position, AnchorPoint, ZIndex
function Icons.new(opts)
	local self = setmetatable({}, IconObject)
	local size = opts.Size or 16
	self.Style = opts.Style or "Mono"
	self.Color = opts.Color
	self.ColorKey = opts.ColorKey or (opts.Color == nil and "TextSecondary" or nil)
	self.Frame = Util.Create("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
		Position = opts.Position or UDim2.new(),
		AnchorPoint = opts.AnchorPoint or Vector2.new(),
		ZIndex = opts.ZIndex or 1,
		LayoutOrder = opts.LayoutOrder or 0,
		Parent = opts.Parent,
	})
	Icons.Live[self] = true
	self:SetIcon(opts.Icon)
	return self
end

function IconObject:SetIcon(name)
	if self.Sprite then
		self.Sprite:Destroy()
		self.Sprite = nil
	end
	self.Name = name
	self.Resolved = nil
	self.DrawStyle = nil
	if name == nil or name == false or name == "" then
		self.Frame.Visible = false
		return
	end
	self.Frame.Visible = not self.Hidden
	if Icons.IsAsset(name) then
		local image = name
		if type(image) == "number" or string.match(image, "^%d+$") then
			image = "rbxassetid://" .. tostring(image)
		end
		self.Sprite = Util.Create("ImageLabel", {
			Name = "Sprite",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = self.Frame.ZIndex,
			Parent = self.Frame,
		})
		self.IsImage = true
		self:Recolor()
		return
	end
	self.IsImage = false
	local resolved = Icons.Resolve(name)
	self.Resolved = resolved
	if not resolved then
		self.Frame.Visible = false
		return
	end
	local style = self.Style
	if style == "Color" and Icons.Sprites[resolved].Glyph then
		style = "Mono"
	end
	self.DrawStyle = style
	if Library.IconRenderer == "Image" then
		local content = Icons.ImageContent(resolved, style)
		if content then
			local label = Instance.new("ImageLabel")
			label.Name = "Sprite"
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.ResampleMode = Enum.ResamplerMode.Pixelated
			label.ZIndex = self.Frame.ZIndex
			label.ImageContent = content
			label.Parent = self.Frame
			self.Sprite = label
			self.IsImage = true
			self:Recolor()
			return
		end
	end
	local tpl = Icons.Template(resolved, style)
	if tpl then
		self.Sprite = tpl:Clone()
		local z = self.Frame.ZIndex
		if z ~= 1 then
			self.Sprite.ZIndex = z
			local kids = self.Sprite:GetChildren()
			for i = 1, #kids do
				kids[i].ZIndex = z
			end
		end
		self.Sprite.Parent = self.Frame
	end
	self:Recolor()
end

function IconObject:CurrentColor()
	if self.Color then return self.Color end
	if self.ColorKey then return Theme.Current[self.ColorKey] end
	return Color3.new(1, 1, 1)
end

function IconObject:Recolor()
	if not self.Sprite then return end
	local draw = self.DrawStyle or self.Style
	local tint
	if draw == "Color" then
		tint = Color3.new(1, 1, 1)
	elseif self.Style == "Color" and not self.Color then
		tint = Theme.Current.Text -- a glyph asked for in colour mode
	else
		tint = self:CurrentColor()
	end
	if self.IsImage then
		self.Sprite.ImageColor3 = tint
		return
	end
	if draw == "Color" then return end
	local kids = self.Sprite:GetChildren()
	for i = 1, #kids do
		kids[i].BackgroundColor3 = tint
	end
end

function IconObject:SetColor(color)
	self.Color = color
	self.ColorKey = nil
	self:Recolor()
end

function IconObject:SetColorKey(key)
	self.ColorKey = key
	self.Color = nil
	self:Recolor()
end

function IconObject:SetStyle(style)
	if style == self.Style then return end
	self.Style = style
	self:SetIcon(self.Name)
end

function IconObject:SetSize(px)
	self.Frame.Size = UDim2.fromOffset(px, px)
end

-- Hides or shows the icon; SetIcon and palette changes keep this choice.
function IconObject:SetVisible(visible)
	self.Hidden = not visible
	self.Frame.Visible = visible and self.Sprite ~= nil
end

function IconObject:Destroy()
	Icons.Live[self] = nil
	self.Frame:Destroy()
end

Library.Icons = Icons
Library.Theme = Theme
Library.Util = Util
Library.Motion = Motion
Library.Fonts = Fonts
