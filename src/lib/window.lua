------------------------------------------------------------------------
-- Screen root, popups
------------------------------------------------------------------------

Library.MinColumnWidth = 220
Library.SelectedIconStyle = "Mono"

-- Tween properties to theme colours and keep them bound for later theme changes.
function Theme.Tween(inst, props, duration)
	local map = Theme.Registry[inst]
	if not map then
		map = {}
		Theme.Registry[inst] = map
	end
	local target = {}
	for prop, key in pairs(props) do
		map[prop] = key
		target[prop] = Theme.Current[key]
	end
	return Motion.Tween(inst, target, duration)
end

local function ProtectGui(gui)
	local hidden
	pcall(function()
		if gethui then hidden = gethui() end
	end)
	if typeof(hidden) == "Instance" then
		gui.Parent = hidden
		return
	end
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(gui) end
	end)
	local ok = pcall(function()
		gui.Parent = GetService("CoreGui")
	end)
	if ok and gui.Parent then return end
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

function Library:_Root()
	if self.Gui and self.Gui.Parent then return self.Gui end
	local gui = Util.Create("ScreenGui", {
		Name = self.GuiName or ("T" .. string.sub(HttpService:GenerateGUID(false), 1, 8)),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 10000,
	})
	ProtectGui(gui)
	self.Gui = gui
	self.Overlay = Util.Create("Frame", {
		Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = gui,
	})
	self.OverlayScale = Util.Create("UIScale", { Scale = self.Scale, Parent = self.Overlay })

	Util.Connect(UserInputService.InputBegan, function(input, processed)
		if Util.IsPress(input) and #self.Popups > 0 then
			local pos = Util.Pointer(input)
			for i = #self.Popups, 1, -1 do
				local p = self.Popups[i]
				if p and not Util.Inside(p.Frame, pos) and not (p.Anchor and Util.Inside(p.Anchor, pos)) then
					p:Close()
				end
			end
		end
		if self._OnInput then
			self:_OnInput(input, processed)
		end
	end)
	Util.Connect(UserInputService.InputEnded, function(input, processed)
		if self._OnInputEnded then
			self:_OnInputEnded(input, processed)
		end
	end)
	return gui
end

function Library:ClosePopups(except)
	for i = #self.Popups, 1, -1 do
		local p = self.Popups[i]
		if p and p ~= except then
			p:Close()
		end
	end
end

-- A floating panel next to `anchor`. Call popup:Place(height) then popup:Show().
function Library:_Popup(anchor, width, align)
	self:_Root()
	self:ClosePopups()
	local canvas = self.UseCanvasGroup
	local frame = Util.Create(canvas and "CanvasGroup" or "Frame", {
		Name = "Popup", BackgroundTransparency = 1, Size = UDim2.fromOffset(width, 10), ZIndex = 1, Parent = self.Overlay,
	})
	local body = Util.Create("Frame", {
		Name = "Body", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2),
		Theme = { BackgroundColor3 = "Surface" }, Parent = frame,
	})
	Util.Corner(body, 8)
	Util.Stroke(body, "BorderStrong")
	local popup = { Frame = frame, Body = body, Anchor = anchor, Open = true, Up = false }
	local lib = self

	function popup:Place(height)
		local scale = lib.Scale
		local a = Util.ToLocal(lib.Overlay, anchor.AbsolutePosition) / scale
		local s = anchor.AbsoluteSize / scale
		local vp = lib.Overlay.AbsoluteSize / scale
		local x = a.X
		if align == "Right" then
			x = a.X + s.X - width
		end
		x = Util.Clamp(x, 8, math.max(8, vp.X - width - 8))
		local y = a.Y + s.Y + 6
		self.Up = false
		if y + height > vp.Y - 8 and a.Y - 6 - height > 8 then
			y = a.Y - 6 - height
			self.Up = true
		end
		frame.Size = UDim2.fromOffset(width, height + 2)
		frame.Position = UDim2.fromOffset(x, y)
	end

	function popup:Show()
		local target = frame.Position
		local d = Motion.Offset(6)
		frame.Position = target + UDim2.fromOffset(0, self.Up and d or -d)
		if canvas then
			frame.GroupTransparency = 1
			Motion.Tween(frame, { GroupTransparency = 0 }, Motion.Base)
		end
		Motion.Tween(frame, { Position = target }, Motion.Base)
	end

	function popup:Close()
		if not self.Open then return end
		self.Open = false
		for i = #lib.Popups, 1, -1 do
			if lib.Popups[i] == self then
				table.remove(lib.Popups, i)
			end
		end
		if self.OnClose then
			Util.Fire(self.OnClose)
		end
		if canvas then
			Motion.Tween(frame, { GroupTransparency = 1 }, Motion.Fast)
		end
		Motion.Tween(frame, { Position = frame.Position + UDim2.fromOffset(0, self.Up and 4 or -4) }, Motion.Fast)
		task.delay(Motion.Fast + 0.02, function()
			frame:Destroy()
			Theme.Prune()
		end)
	end

	self.Popups[#self.Popups + 1] = popup
	return popup
end

function Library:SetScale(scale)
	self.Scale = Util.Clamp(scale, 0.4, 2)
	if self.OverlayScale then self.OverlayScale.Scale = self.Scale end
	if self.ToastScale then self.ToastScale.Scale = self.Scale end
	for i = 1, #self.Windows do
		local w = self.Windows[i]
		if w.ScaleTween then w.ScaleTween:Cancel() end
		if w.UIScale then w.UIScale.Scale = self.Scale end
	end
end

------------------------------------------------------------------------
-- Classes
------------------------------------------------------------------------

local WindowClass = {}
WindowClass.__index = WindowClass

local Container = {}
Container.__index = Container

local SectionClass = setmetatable({}, { __index = Container })
SectionClass.__index = SectionClass

local TabClass = {}
TabClass.__index = function(t, k)
	local v = rawget(TabClass, k)
	if v ~= nil then return v end
	-- Elements added straight to a tab go into its default section.
	if type(Container[k]) == "function" and string.sub(k, 1, 1) ~= "_" then
		return function(self, ...)
			local section = self:_DefaultSection()
			return section[k](section, ...)
		end
	end
	return nil
end

Library.Classes = { Window = WindowClass, Tab = TabClass, Section = SectionClass, Container = Container }

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------

local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

function Library:CreateWindow(opts)
	opts = opts or {}
	-- the same Library table can build a new window after Unload (Studio caches require)
	self.Unloaded = false
	if opts.Theme then Theme.Set(opts.Theme) end
	if opts.Accent then Theme.SetColor("Accent", opts.Accent) end
	if opts.Font then
		local fam = Fonts.Family(opts.Font, nil)
		if fam then
			Fonts.SansName = opts.Font
			Fonts.Build(fam)
		end
	end
	if opts.Roundness then self.Roundness = opts.Roundness end
	-- windows that already exist pick up the new font and corners too
	if opts.Font or opts.Roundness then Theme.Refresh() end
	if opts.ReducedMotion ~= nil then self.ReducedMotion = opts.ReducedMotion end
	if opts.Folder or opts.ConfigFolder then self.Folder = opts.Folder or opts.ConfigFolder end
	-- the player's own theme, font, corners and scale from last time win over the script's defaults
	if opts.RememberInterface ~= nil then self.RememberInterface = opts.RememberInterface end
	if self.RememberInterface ~= false then
		self:LoadSavedThemes()
		self:LoadInterface()
	end
	if opts.IconRenderer then self.IconRenderer = opts.IconRenderer end
	if opts.AutoIcons ~= nil then self.AutoIcons = opts.AutoIcons end
	if opts.UseCanvasGroup ~= nil then self.UseCanvasGroup = opts.UseCanvasGroup end
	local gui = self:_Root()

	local W = setmetatable({}, WindowClass)
	W.Library = self
	W.Title = opts.Title or opts.Name or "Tessera"
	W.Subtitle = opts.Subtitle or opts.SubTitle or ""
	W.Tabs = {}
	W.TabCount = 0
	W.Visible = true
	W.SearchQuery = ""
	W.ToggleKey = opts.ToggleKey or opts.MinimizeKey or opts.Keybind or Enum.KeyCode.RightShift
	W.SidebarWidth = opts.SidebarWidth or opts.TabWidth or 196
	W.MinSize = opts.MinSize or Vector2.new(560, 360)
	W.ConfirmClose = opts.ConfirmClose ~= false
	local size = opts.Size or UDim2.fromOffset(720, 480)
	if typeof(size) == "Vector2" then size = UDim2.fromOffset(size.X, size.Y) end
	W.Size = Vector2.new(size.X.Offset, size.Y.Offset)
	local sw = W.SidebarWidth
	local emblem = opts.Icon
	if emblem == nil or emblem == "auto" or emblem == true then
		emblem = Icons.Resolve(W.Title) or "gem"
	end

	local holder = Util.Create("Frame", {
		Name = "Window", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W.Size.X, W.Size.Y), ZIndex = 10, Parent = gui,
	})
	W.Holder = holder
	W.UIScale = Util.Create("UIScale", { Scale = self.Scale, Parent = holder })
	W.Shadow = Util.Create("ImageLabel", {
		Name = "Shadow", BackgroundTransparency = 1, Image = "rbxassetid://6014261993",
		ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450), Size = UDim2.new(1, 56, 1, 56), Position = UDim2.fromOffset(-28, -22),
		ZIndex = 1, Parent = holder,
	})
	local canvas = self.UseCanvasGroup
	local root = Util.Create(canvas and "CanvasGroup" or "Frame", {
		Name = "Root", Size = UDim2.fromScale(1, 1), Theme = { BackgroundColor3 = "Background" }, ZIndex = 2, Parent = holder,
	})
	Util.Corner(root, 10)
	W.Root = root
	W.Canvas = canvas
	local outline = Util.Create("Frame", { Name = "Outline", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = holder })
	Util.Corner(outline, 10)
	Util.Stroke(outline, "Border")

	-- Sidebar ------------------------------------------------------------
	local sidebar = Util.Create("Frame", {
		Name = "Sidebar", Size = UDim2.new(0, sw, 1, 0), Theme = { BackgroundColor3 = "Sidebar" }, Parent = root,
	})
	Util.Corner(sidebar, 10)
	Util.Create("Frame", { Name = "Square", Size = UDim2.new(0, 12, 1, 0), Position = UDim2.new(1, -12, 0, 0), Theme = { BackgroundColor3 = "Sidebar" }, Parent = sidebar })
	Util.Create("Frame", { Name = "Divider", Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), Theme = { BackgroundColor3 = "Border" }, Parent = sidebar })
	W.Sidebar = sidebar

	local brand = Util.Create("Frame", { Name = "Brand", BackgroundTransparency = 1, Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 14), Parent = sidebar })
	W.Brand = brand
	local mark = Util.Create("Frame", {
		Name = "Mark", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		Theme = { BackgroundColor3 = "Accent" }, Parent = brand,
	})
	Util.Corner(mark, 8)
	W.Emblem = Icons.new({ Parent = mark, Icon = emblem, Size = 16, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ColorKey = "AccentText" })
	W.TitleLabel = Util.Label({
		Text = W.Title, TextSize = 14, Position = UDim2.fromOffset(42, W.Subtitle ~= "" and 1 or 10),
		Size = UDim2.new(1, -42, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = brand,
	})
	W.SubtitleLabel = Util.Label({
		Text = W.Subtitle, TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" },
		Position = UDim2.fromOffset(42, 19), Size = UDim2.new(1, -42, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = W.Subtitle ~= "", Parent = brand,
	})

	local search = Util.Create("Frame", { Name = "Search", Size = UDim2.new(1, -24, 0, 32), Position = UDim2.fromOffset(12, 62), Theme = { BackgroundColor3 = "Control" }, Parent = sidebar })
	Util.Corner(search, 6)
	local searchStroke = Util.Stroke(search, "Border")
	Icons.new({ Parent = search, Icon = "search", Size = 16, Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextMuted" })
	local searchBox = Util.Create("TextBox", {
		Name = "Box", BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(32, 0),
		Text = "", PlaceholderText = opts.SearchPlaceholder or "Search", ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13, FontFace = Fonts.Regular,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" }, Parent = search,
	})
	searchBox.Focused:Connect(function() Theme.Tween(searchStroke, { Color = "Accent" }, Motion.Fast) end)
	searchBox.FocusLost:Connect(function() Theme.Tween(searchStroke, { Color = "Border" }, Motion.Fast) end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function() W:Search(searchBox.Text) end)
	W.SearchBox = searchBox

	local showProfile = opts.Profile ~= false and LocalPlayer ~= nil
	local listBottom = showProfile and 66 or 8
	local tabList = Util.Create("ScrollingFrame", {
		Name = "Tabs", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 1, -(106 + listBottom)),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y, Parent = sidebar,
	})
	-- One highlight slides between tabs instead of each tab fading its own background.
	local indicator = Util.Create("Frame", {
		Name = "Indicator", Size = UDim2.new(1, -24, 0, 32), Position = UDim2.fromOffset(12, 0),
		Theme = { BackgroundColor3 = "Control" }, Visible = false, ZIndex = 1, Parent = tabList,
	})
	Util.Corner(indicator, 6)
	local pip = Util.Create("Frame", {
		Name = "Pip", Size = UDim2.fromOffset(3, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Accent" }, ZIndex = 2, Parent = indicator,
	})
	Util.Corner(pip, 2)
	W.Indicator = indicator
	W.IndicatorPip = pip
	local rows = Util.Create("Frame", {
		Name = "Rows", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 3, Parent = tabList,
	})
	Util.Padding(rows, 0, 0, 8, 0)
	Util.List(rows, 2)
	rows:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if W.ActiveTab then W:_MoveIndicator(W.ActiveTab, true) end
	end)
	W.TabScroll = tabList
	W.TabList = rows

	if showProfile then
		Util.Create("Frame", { Name = "Rule", Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, -60), Theme = { BackgroundColor3 = "Border" }, Parent = sidebar })
		local profile = Util.Create("Frame", { Name = "Profile", BackgroundTransparency = 1, Size = UDim2.new(1, -24, 0, 36), Position = UDim2.new(0, 12, 1, -48), Parent = sidebar })
		local avatar = Util.Create("ImageLabel", {
			Name = "Avatar", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
			Theme = { BackgroundColor3 = "Slot" }, Image = "", Parent = profile,
		})
		Util.Corner(avatar, 6)
		task.spawn(function()
			local ok, img = pcall(function()
				return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)
			if ok and img then avatar.Image = img end
		end)
		Util.Label({ Text = LocalPlayer.DisplayName, TextSize = 13, Position = UDim2.fromOffset(42, 1), Size = UDim2.new(1, -42, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile })
		Util.Label({ Text = "@" .. LocalPlayer.Name, TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" }, Position = UDim2.fromOffset(42, 18), Size = UDim2.new(1, -42, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile })
	end

	-- Content ------------------------------------------------------------
	local content = Util.Create("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(sw, 0), Size = UDim2.new(1, -sw, 1, 0), Parent = root })
	local header = Util.Create("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Parent = content })
	W.Header = header
	W.PageTitle = Util.Label({ Text = "", TextSize = 16, Position = UDim2.fromOffset(20, 10), Size = UDim2.new(1, -120, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = header })
	W.PageDesc = Util.Label({ Text = "", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextMuted" }, Position = UDim2.fromOffset(20, 31), Size = UDim2.new(1, -120, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = header })
	local buttons = Util.Create("Frame", { Name = "Buttons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Parent = header })
	Util.List(buttons, 4, true, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	W.HeaderButtons = buttons
	W:_HeaderButton("minus", 1, function() W:Minimize() end)
	W:_HeaderButton("close", 2, function() W:Close() end)

	local pages = Util.Create("Frame", { Name = "Pages", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -56), ClipsDescendants = true, Parent = content })
	W.Pages = pages
	W.Cover = Util.Create("Frame", { Name = "Cover", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Theme = { BackgroundColor3 = "Background" }, Parent = pages })

	local grip = Util.Create("TextButton", { Name = "Grip", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -18, 1, -18), ZIndex = 30, Parent = root })
	Icons.new({ Parent = grip, Icon = "grip", Size = 16, ColorKey = "TextMuted", ZIndex = 30 })
	W.Resizable = opts.Resizable ~= false
	grip.Visible = W.Resizable

	-- Dragging and resizing ------------------------------------------------
	local function beginDrag(input)
		if not Util.IsPress(input) then return end
		local start = Util.Pointer(input)
		if Util.Inside(buttons, start) then return end
		self:ClosePopups()
		local startCenter = Util.ToLocal(gui, holder.AbsolutePosition + holder.AbsoluteSize / 2)
		Util.Drag(input, function(pos)
			local c = startCenter + (pos - start)
			local vp = gui.AbsoluteSize
			local half = holder.AbsoluteSize / 2
			c = Vector2.new(Util.Clamp(c.X, 80 - half.X, vp.X - 80 + half.X), Util.Clamp(c.Y, half.Y - 20, vp.Y + half.Y - 48))
			holder.Position = UDim2.fromOffset(c.X, c.Y)
		end)
	end
	header.InputBegan:Connect(beginDrag)
	brand.InputBegan:Connect(beginDrag)

	grip.InputBegan:Connect(function(input)
		if not Util.IsPress(input) or not W.Resizable then return end
		local start = Util.Pointer(input)
		local startSize = W.Size
		local startCenter = Util.ToLocal(gui, holder.AbsolutePosition + holder.AbsoluteSize / 2)
		self:ClosePopups()
		Util.Drag(input, function(pos)
			local s = self.Scale
			local d = (pos - start) / s
			local vp = gui.AbsoluteSize / s
			local nw = Util.Clamp(startSize.X + d.X, W.MinSize.X, math.max(W.MinSize.X, vp.X - 16))
			local nh = Util.Clamp(startSize.Y + d.Y, W.MinSize.Y, math.max(W.MinSize.Y, vp.Y - 16))
			local c = startCenter + Vector2.new(nw - startSize.X, nh - startSize.Y) * s / 2
			holder.Position = UDim2.fromOffset(c.X, c.Y)
			W:SetSize(Vector2.new(nw, nh))
		end)
	end)

	-- Fit small screens -----------------------------------------------------
	if opts.AutoScale ~= false then
		local function fit()
			if self.ManualScale then return end
			local vp = viewport()
			-- the camera reports a tiny viewport for a moment while the game starts
			if vp.X < 300 or vp.Y < 200 then return end
			local s = math.min((vp.X - 24) / W.Size.X, (vp.Y - 24) / W.Size.Y, opts.MaxScale or 1)
			self:SetScale(math.max(s, 0.45))
		end
		local camConn
		local function hook()
			if camConn then camConn:Disconnect() end
			local cam = workspace.CurrentCamera
			if cam then
				camConn = Util.Connect(cam:GetPropertyChangedSignal("ViewportSize"), fit)
			end
			fit()
		end
		hook()
		Util.Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), hook)
	end

	self.Windows[#self.Windows + 1] = W
	self.MainWindow = self.MainWindow or W

	if (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) or opts.MobileButton == true then
		if self._MobileButton then
			self:_MobileButton(W, emblem)
		end
	end

	if canvas then
		root.GroupTransparency = 1
		Motion.Tween(root, { GroupTransparency = 0 }, Motion.Slow)
	end
	W.UIScale.Scale = self.Scale * 0.97
	W.ScaleTween = Motion.Tween(W.UIScale, { Scale = self.Scale }, Motion.Slow)
	-- the autoload config goes on once the script has built its elements; values for
	-- elements made later still apply when they appear (Library.PendingFlags)
	if opts.AutoLoad ~= false and opts.AutoLoadConfig ~= false then
		task.defer(function()
			if not self.Unloaded then self:LoadAutoload(true) end
		end)
	end
	return W
end

function WindowClass:_HeaderButton(icon, order, onClick)
	local b = Util.Create("TextButton", {
		Name = icon, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1,
		Theme = { BackgroundColor3 = "Control" }, LayoutOrder = order, Parent = self.HeaderButtons,
	})
	Util.Corner(b, 6)
	local ic = Icons.new({ Parent = b, Icon = icon, Size = 16, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ColorKey = "TextSecondary" })
	b.MouseEnter:Connect(function()
		Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast)
		ic:SetColorKey("Text")
	end)
	b.MouseLeave:Connect(function()
		Motion.Tween(b, { BackgroundTransparency = 1 }, Motion.Fast)
		ic:SetColorKey("TextSecondary")
	end)
	b.MouseButton1Click:Connect(onClick)
	return b
end

function WindowClass:SetSize(size)
	if typeof(size) == "UDim2" then size = Vector2.new(size.X.Offset, size.Y.Offset) end
	self.Size = size
	self.Holder.Size = UDim2.fromOffset(size.X, size.Y)
	if self.ActiveTab then self.ActiveTab:Reflow() end
end

function WindowClass:SetTitle(title, subtitle)
	self.Title = title or self.Title
	self.TitleLabel.Text = self.Title
	if subtitle ~= nil then
		self.Subtitle = subtitle
		self.SubtitleLabel.Text = subtitle
		self.SubtitleLabel.Visible = subtitle ~= ""
		self.TitleLabel.Position = UDim2.fromOffset(42, subtitle ~= "" and 1 or 10)
	end
end

function WindowClass:SetIcon(icon)
	self.Emblem:SetIcon(icon)
end

function WindowClass:SetVisible(visible)
	if visible == self.Visible then return end
	self.Visible = visible
	local lib = self.Library
	lib:ClosePopups()
	local holder, root = self.Holder, self.Root
	if visible then
		holder.Visible = true
		self.UIScale.Scale = lib.Scale * 0.96
		self.ScaleTween = Motion.Tween(self.UIScale, { Scale = lib.Scale }, Motion.Slow)
		if self.Canvas then
			root.GroupTransparency = 1
			Motion.Tween(root, { GroupTransparency = 0 }, Motion.Slow)
		end
		self.Shadow.ImageTransparency = 1
		Motion.Tween(self.Shadow, { ImageTransparency = 0.5 }, Motion.Slow)
	else
		self.ScaleTween = Motion.Tween(self.UIScale, { Scale = lib.Scale * 0.97 }, Motion.Fast)
		if self.Canvas then
			Motion.Tween(root, { GroupTransparency = 1 }, Motion.Fast)
		end
		Motion.Tween(self.Shadow, { ImageTransparency = 1 }, Motion.Fast)
		task.delay(Motion.Fast + 0.02, function()
			if not self.Visible then holder.Visible = false end
		end)
	end
end

function WindowClass:Toggle()
	self:SetVisible(not self.Visible)
end

function WindowClass:Minimize()
	self:SetVisible(false)
	if not self.HintShown and self.Library.Notify then
		self.HintShown = true
		local key = typeof(self.ToggleKey) == "EnumItem" and self.ToggleKey.Name or tostring(self.ToggleKey)
		local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		self.Library:Notify({
			Title = "Interface hidden",
			Content = touch and "Tap the floating button to bring it back" or ("Press " .. key .. " to bring it back"),
			Icon = "keyboard",
			Duration = 4,
		})
	end
end

function WindowClass:Close()
	local lib = self.Library
	if self.ConfirmClose and self.Dialog then
		self:Dialog({
			Title = "Close " .. self.Title .. "?",
			Content = "This unloads the interface and stops its features. Run the script again to bring it back.",
			Icon = "power",
			Buttons = {
				{ Title = "Cancel" },
				{ Title = "Close", Style = "Danger", Callback = function() lib:Unload() end },
			},
		})
	else
		lib:Unload()
	end
end

-- Slides the sidebar highlight to `tab`. The accent pip stretches while it travels.
function WindowClass:_MoveIndicator(tab, instant)
	local ind = self.Indicator
	if not ind then return end
	local scale = self.Library.Scale
	local y = (tab.Button.AbsolutePosition.Y - self.TabList.AbsolutePosition.Y) / scale
	ind.Visible = true
	local target = UDim2.fromOffset(12, math.floor(y + 0.5))
	if instant or ind.Position == target then
		Motion.Tween(ind, { Position = target }, 0)
		return
	end
	Motion.Tween(ind, { Position = target }, Motion.Slow, Enum.EasingStyle.Quint)
	local pip = self.IndicatorPip
	Motion.Tween(pip, { Size = UDim2.fromOffset(3, Motion.Offset(6) + 14) }, Motion.Fast)
	task.delay(Motion.Fast, function()
		Motion.Tween(pip, { Size = UDim2.fromOffset(3, 14) }, Motion.Base)
	end)
end

function WindowClass:SelectTab(tab)
	if type(tab) == "number" then tab = self.Tabs[tab] end
	if type(tab) == "string" then
		for i = 1, #self.Tabs do
			if self.Tabs[i].Title == tab then tab = self.Tabs[i] break end
		end
	end
	if type(tab) ~= "table" or tab == self.ActiveTab then return end
	local prev = self.ActiveTab
	self.ActiveTab = tab
	self.Library:ClosePopups()
	for i = 1, #self.Tabs do
		self.Tabs[i]:_SetSelected(self.Tabs[i] == tab)
	end
	self:_MoveIndicator(tab, prev == nil)
	self.PageTitle.Text = tab.Title
	self.PageDesc.Text = tab.Description
	self.PageDesc.Visible = tab.Description ~= ""
	self.PageTitle.Position = UDim2.fromOffset(20, tab.Description ~= "" and 10 or 18)
	if prev then prev.Page.Visible = false end
	tab.Page.Visible = true
	tab:Reflow()
	if not tab.Shown then
		tab.Shown = true
		local queue = tab.ShowQueue
		tab.ShowQueue = {}
		-- drawn a few milliseconds per frame, so a tab with hundreds of icons opens without a hitch
		task.spawn(function()
			local i = 1
			while i <= #queue do
				local start = os.clock()
				repeat
					local ok, err = pcall(queue[i])
					if not ok then warn("[Tessera] " .. tostring(err)) end
					i = i + 1
				until i > #queue or os.clock() - start > 0.004
				if i <= #queue then task.wait() end
			end
		end)
	end
	-- a tab filtered by an earlier search must be refreshed, even when the search is now empty
	if (tab.FilterQuery or "") ~= self.SearchQuery then tab:ApplyFilter(self.SearchQuery) end
	if prev then
		tab.Page.Position = UDim2.fromOffset(0, Motion.Offset(8))
		Motion.Tween(tab.Page, { Position = UDim2.new() }, Motion.Slow)
		self.Cover.BackgroundTransparency = 0
		Motion.Tween(self.Cover, { BackgroundTransparency = 1 }, Motion.Base)
	end
end

function WindowClass:AddTabGroup(title)
	self.TabCount = self.TabCount + 1
	local label = Util.Label({
		Name = "Group", Text = title, TextSize = 12, FontFace = Fonts.Medium, Theme = { TextColor3 = "TextMuted" },
		Size = UDim2.new(1, 0, 0, 30), TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = self.TabCount,
		Parent = self.TabList,
	})
	Util.Padding(label, 0, 0, 6, 10)
	return label
end
WindowClass.AddSection = WindowClass.AddTabGroup

function WindowClass:Search(query)
	query = string.lower(query or "")
	self.SearchQuery = query
	for i = 1, #self.Tabs do
		local tab = self.Tabs[i]
		local count = 0
		for j = 1, #tab.SearchItems do
			local item = tab.SearchItems[j]
			item.Match = query == "" or string.find(item.Text, query, 1, true) ~= nil
			if query ~= "" and item.Match and item.Element.Visible then
				count = count + 1
			end
		end
		tab.Count.Text = (query ~= "" and count > 0) and tostring(count) or ""
		Theme.Tween(tab.Label, { TextColor3 = (tab == self.ActiveTab or (query ~= "" and count > 0)) and "Text" or (query ~= "" and "TextMuted" or "TextSecondary") }, Motion.Fast)
		if tab == self.ActiveTab then
			tab:ApplyFilter(query)
		end
	end
	if query ~= "" and self.ActiveTab and self.ActiveTab.Count.Text == "" then
		for i = 1, #self.Tabs do
			if self.Tabs[i].Count.Text ~= "" then
				self:SelectTab(self.Tabs[i])
				break
			end
		end
	end
end

------------------------------------------------------------------------
-- Tab
------------------------------------------------------------------------

function WindowClass:AddTab(opts, icon)
	if type(opts) == "string" then opts = { Title = opts, Icon = icon } end
	opts = opts or {}
	local T = setmetatable({}, TabClass)
	T.Window = self
	T.Library = self.Library
	T.Title = Util.Title(opts, "Tab")
	T.Description = opts.Description or opts.Desc or ""
	T.Columns = math.max(1, math.floor(opts.Columns or opts.ColumnCount or 2))
	T.Sections = {}
	T.SearchItems = {}
	T.SectionCount = 0
	T.Tab = T
	T.Shown = false
	T.ShowQueue = {}
	local iconName = opts.Icon or opts.Image
	if iconName == nil or iconName == "auto" or iconName == true then
		iconName = self.Library.AutoIcons and Icons.Resolve(T.Title) or nil
	end
	self.TabCount = self.TabCount + 1

	local btn = Util.Create("TextButton", {
		Name = "Tab", Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1,
		Theme = { BackgroundColor3 = "Control" }, LayoutOrder = self.TabCount, Parent = self.TabList,
	})
	Util.Corner(btn, 6)
	T.Button = btn
	T.Icon = Icons.new({ Parent = btn, Icon = iconName, Size = 16, Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextSecondary" })
	local left = iconName and 36 or 12
	T.Label = Util.Label({
		Text = T.Title, TextSize = 13, Position = UDim2.fromOffset(left, 0), Size = UDim2.new(1, -left - 30, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "TextSecondary" }, Parent = btn,
	})
	T.Count = Util.Label({
		Text = "", TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" }, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(24, 16), TextXAlignment = Enum.TextXAlignment.Right, Parent = btn,
	})
	btn.MouseEnter:Connect(function()
		if not T.Selected then Motion.Tween(btn, { BackgroundTransparency = 0.5 }, Motion.Fast) end
	end)
	btn.MouseLeave:Connect(function()
		if not T.Selected then Motion.Tween(btn, { BackgroundTransparency = 1 }, Motion.Fast) end
	end)
	btn.MouseButton1Click:Connect(function() self:SelectTab(T) end)

	local page = Util.Create("ScrollingFrame", {
		Name = "Page", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, Theme = { ScrollBarImageColor3 = "BorderStrong" },
		Visible = false, Parent = self.Pages,
	})
	page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if #self.Library.Popups > 0 then self.Library:ClosePopups() end
	end)
	T.Page = page
	-- Padding lives on this frame: a ScrollingFrame's UIPadding does not shrink scale-sized children.
	local columns = Util.Create("Frame", {
		Name = "Columns", BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 2), Size = UDim2.new(1, -40, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = page,
	})
	Util.Padding(columns, 0, 0, 20, 0)
	Util.List(columns, 12, true)
	T.ColumnFrames = {}
	for i = 1, T.Columns do
		local col = Util.Create("Frame", {
			Name = "Column" .. i, BackgroundTransparency = 1, Size = UDim2.new(1 / T.Columns, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, Parent = columns,
		})
		Util.List(col, 12)
		T.ColumnFrames[i] = col
	end
	T.Effective = nil
	T:Reflow()

	self.Tabs[#self.Tabs + 1] = T
	if not self.ActiveTab then self:SelectTab(T) end
	return T
end
WindowClass.CreateTab = WindowClass.AddTab

function TabClass:_SetSelected(selected)
	self.Selected = selected
	-- the sliding indicator draws the selected background, so rows stay clear
	Motion.Tween(self.Button, { BackgroundTransparency = 1 }, Motion.Fast)
	Theme.Tween(self.Label, { TextColor3 = selected and "Text" or "TextSecondary" }, Motion.Fast)
	self.Icon:SetStyle(selected and self.Library.SelectedIconStyle or "Mono")
	self.Icon:SetColorKey(selected and "Accent" or "TextSecondary")
end

function TabClass:Select()
	self.Window:SelectTab(self)
end

-- Runs fn now if the tab has been opened, otherwise the first time it opens.
-- Used to put off drawing many sprites on tabs nobody has looked at yet.
function TabClass:_WhenShown(fn)
	if self.Shown then
		fn()
	else
		self.ShowQueue[#self.ShowQueue + 1] = fn
	end
end

-- Columns collapse when the window is too narrow to give each one MinColumnWidth.
function TabClass:Reflow()
	local W = self.Window
	local width = W.Size.X - W.SidebarWidth - 40
	local minW = self.Library.MinColumnWidth
	local effective = Util.Clamp(math.floor((width + 12) / (minW + 12)), 1, self.Columns)
	if effective == self.Effective then return end
	self.Effective = effective
	local gap = 12 * (effective - 1) / effective
	for i = 1, #self.ColumnFrames do
		local col = self.ColumnFrames[i]
		col.Visible = i <= effective
		col.Size = UDim2.new(1 / effective, -gap, 0, 0)
	end
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		s.Frame.Parent = self.ColumnFrames[((s.Column - 1) % effective) + 1]
	end
end

function TabClass:_ColumnWeight(index)
	local w = 0
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		if s.Column == index then
			w = w + 1.5 + (s.ItemCount or 0)
		end
	end
	return w
end

function TabClass:_ShortestColumn()
	local best, bestW = 1, math.huge
	for i = 1, self.Columns do
		local w = self:_ColumnWeight(i)
		if w < bestW then
			best, bestW = i, w
		end
	end
	return best
end

local function columnIndex(tab, value)
	if value == "Left" or value == "left" then return 1 end
	if value == "Right" or value == "right" then return math.min(2, tab.Columns) end
	if type(value) == "number" then return Util.Clamp(math.floor(value), 1, tab.Columns) end
	return tab:_ShortestColumn()
end

function TabClass:_Card(column)
	self.SectionCount = self.SectionCount + 1
	local frame = Util.Create("Frame", {
		Name = "Section", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Theme = { BackgroundColor3 = "Surface" }, LayoutOrder = self.SectionCount,
		Parent = self.ColumnFrames[((column - 1) % (self.Effective or 1)) + 1],
	})
	Util.Corner(frame, 8)
	Util.Stroke(frame, "Border")
	return frame
end

function TabClass:AddSection(opts, column)
	if type(opts) == "string" or opts == nil then opts = { Title = opts, Column = column } end
	local S = setmetatable({}, SectionClass)
	S.Tab = self
	S.Window = self.Window
	S.Library = self.Library
	S.Title = Util.Title(opts, "")
	S.Column = columnIndex(self, opts.Column or opts.Side)
	S.ItemCount = 0
	S.Section = S
	local frame = self:_Card(S.Column)
	S.Frame = frame
	Util.Padding(frame, 12, 12, 12, 12)
	Util.List(frame, 8)

	if S.Title ~= "" then
		local head = Util.Create("TextButton", {
			Name = "Header", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 0, Parent = frame,
		})
		local iconName = opts.Icon
		if iconName == "auto" or iconName == true then iconName = Icons.Resolve(S.Title) end
		local x = 0
		if iconName then
			S.Icon = Icons.new({ Parent = head, Icon = iconName, Size = 16, Style = opts.IconStyle or "Mono", Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextSecondary" })
			x = 24
		end
		S.TitleLabel = Util.Label({ Text = S.Title, TextSize = 13, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 60, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
		S.MetaLabel = Util.Label({
			Text = opts.Meta or "", TextSize = 12, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" },
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, opts.Collapsible and -22 or 0, 0, 0), Size = UDim2.new(0, 80, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right, Parent = head,
		})
		if opts.Collapsible then
			local chev = Icons.new({ Parent = head, Icon = "chevron_down", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), ColorKey = "TextMuted" })
			head.MouseButton1Click:Connect(function()
				S:SetCollapsed(not S.Collapsed)
			end)
			S.Chevron = chev
		end
		S.Header = head
	end

	S.Holder = Util.Create("Frame", { Name = "Items", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = frame })
	Util.List(S.Holder, 2)
	self.Sections[#self.Sections + 1] = S
	if opts.Collapsed then S:SetCollapsed(true) end
	return S
end
TabClass.AddGroupbox = TabClass.AddSection
TabClass.CreateSection = TabClass.AddSection

function TabClass:AddLeftGroupbox(title, opts)
	opts = opts or {}
	opts.Title = title
	opts.Column = 1
	return self:AddSection(opts)
end

function TabClass:AddRightGroupbox(title, opts)
	opts = opts or {}
	opts.Title = title
	opts.Column = 2
	return self:AddSection(opts)
end

function TabClass:_DefaultSection()
	if not self.Default then
		self.Default = self:AddSection({ Column = 1 })
	end
	return self.Default
end

function SectionClass:SetCollapsed(collapsed)
	self.Collapsed = collapsed
	self.Holder.Visible = not collapsed
	if self.Chevron then
		self.Chevron:SetIcon(collapsed and "chevron_right" or "chevron_down")
	end
	if not collapsed and self.ExpandQueue then
		local queue = self.ExpandQueue
		self.ExpandQueue = nil
		for i = 1, #queue do Util.Fire(queue[i], self) end
	end
end

-- Runs fn(section) now if the section is open, otherwise the first time it is opened.
-- Lets a collapsed section skip building its contents until someone looks.
function SectionClass:WhenExpanded(fn)
	if not self.Collapsed then
		fn(self)
	else
		self.ExpandQueue = self.ExpandQueue or {}
		self.ExpandQueue[#self.ExpandQueue + 1] = fn
	end
end

function SectionClass:SetTitle(title)
	self.Title = title
	if self.TitleLabel then self.TitleLabel.Text = title end
end

function SectionClass:SetMeta(text)
	if self.MetaLabel then self.MetaLabel.Text = text or "" end
end

function SectionClass:SetVisible(visible)
	self.UserHidden = not visible
	-- tabbox tabs and dependency boxes have no card of their own, only a holder
	if self.Frame then
		self.Frame.Visible = visible
	elseif self.Button then
		local B = self.Section
		self.Button.Visible = visible
		if not visible and B.Active == self then
			-- hand the selection to the next tab that is still shown
			self.Holder.Visible = false
			B.Active = nil
			for i = 1, #B.Tabs do
				if not B.Tabs[i].UserHidden then
					B:Select(B.Tabs[i])
					break
				end
			end
			if not B.Active then B:_PlacePill(true) end
		elseif visible and (B.Active == nil or B.Active == self) then
			B:Select(self)
		end
	elseif self.Update then
		-- dependency box: shown only while its dependencies hold
		self:Update()
	else
		self.Holder.Visible = visible
	end
end

-- Tabbox: a card whose contents switch between small tabs.
function TabClass:AddTabbox(opts, column)
	if type(opts) == "string" or opts == nil then opts = { Title = opts, Column = column } end
	local tab = self
	local B = { Tab = self, Window = self.Window, Library = self.Library, Tabs = {}, Title = Util.Title(opts, ""), ItemCount = 0 }
	B.Column = columnIndex(self, opts.Column or opts.Side)
	B.Section = B
	local frame = self:_Card(B.Column)
	B.Frame = frame
	Util.Padding(frame, 8, 8, 12, 8)
	Util.List(frame, 10)
	local strip = Util.Create("Frame", { Name = "Strip", Size = UDim2.new(1, 0, 0, 30), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = 0, Parent = frame })
	Util.Corner(strip, 6)
	-- one pill slides under the active tab
	local pill = Util.Create("Frame", {
		Name = "Pill", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(0, 0, 1, -6),
		Theme = { BackgroundColor3 = "Surface" }, ZIndex = 1, Parent = strip,
	})
	Util.Corner(pill, 4)
	local buttons = Util.Create("Frame", { Name = "Buttons", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = strip })
	Util.Padding(buttons, 3, 3, 3, 3)
	local stripList = Util.List(buttons, 2, true)
	pcall(function() stripList.HorizontalFlex = Enum.UIFlexAlignment.Fill end)

	function B:_PlacePill(instant)
		local C = self.Active
		pill.Visible = C ~= nil
		if not C then return end
		local s = Library.Scale
		local w = C.Button.AbsoluteSize.X / s
		if w <= 0 then return false end
		local x = (C.Button.AbsolutePosition.X - strip.AbsolutePosition.X) / s
		-- the first placement jumps; later ones slide
		local first = pill.Size.X.Offset == 0
		Motion.Tween(pill, { Position = UDim2.fromOffset(x, 3), Size = UDim2.new(0, w, 1, -6) }, (instant or first) and 0 or Motion.Base)
		return true
	end
	buttons:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() B:_PlacePill(true) end)

	function B:AddTab(name)
		local C = setmetatable({}, SectionClass)
		C.Tab = tab
		C.Window = tab.Window
		C.Library = tab.Library
		C.Title = name
		C.Section = B
		C.ItemCount = 0
		local btn = Util.Create("TextButton", {
			Name = name, Text = name, AutoButtonColor = false, Size = UDim2.new(0, 60, 1, 0), BackgroundTransparency = 1,
			TextSize = 12, FontFace = Fonts.Medium, Theme = { BackgroundColor3 = "Surface", TextColor3 = "TextSecondary" },
			LayoutOrder = #B.Tabs + 1, Parent = buttons,
		})
		Util.Corner(btn, 4)
		C.Button = btn
		C.Holder = Util.Create("Frame", { Name = "Items", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Visible = false, Parent = frame })
		Util.Padding(C.Holder, 0, 4, 0, 4)
		Util.List(C.Holder, 2)
		B.Tabs[#B.Tabs + 1] = C
		btn.MouseButton1Click:Connect(function() B:Select(C) end)
		-- buttons share the strip, so adding or hiding one resizes the rest
		btn:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if B.Active == C then B:_PlacePill(true) end
		end)
		if #B.Tabs == 1 then B:Select(C) end
		return C
	end

	function B:Select(C)
		self.Active = C
		for i = 1, #self.Tabs do
			local t = self.Tabs[i]
			local on = t == C
			t.Holder.Visible = on
			Theme.Tween(t.Button, { TextColor3 = on and "Text" or "TextSecondary" }, Motion.Fast)
		end
		if not self:_PlacePill(false) then
			task.defer(function() self:_PlacePill(true) end)
		end
	end

	function B:SetVisible(visible)
		self.UserHidden = not visible
		self.Frame.Visible = visible
	end

	self.Sections[#self.Sections + 1] = B
	return B
end

function TabClass:AddLeftTabbox(title)
	return self:AddTabbox({ Title = title, Column = 1 })
end

function TabClass:AddRightTabbox(title)
	return self:AddTabbox({ Title = title, Column = 2 })
end

function TabClass:ApplyFilter(query)
	query = query or ""
	self.FilterQuery = query
	local sectionVisible = {}
	local sectionTitle = {}
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		sectionTitle[s] = query ~= "" and s.Title ~= "" and string.find(string.lower(s.Title), query, 1, true) ~= nil
	end
	for i = 1, #self.SearchItems do
		local item = self.SearchItems[i]
		local el = item.Element
		local show = el.Visible and (query == "" or item.Match or sectionTitle[item.Section])
		el.Row.Visible = show
		if show then sectionVisible[item.Section] = true end
	end
	for i = 1, #self.Sections do
		local s = self.Sections[i]
		s.Frame.Visible = not s.UserHidden and (query == "" or sectionTitle[s] or sectionVisible[s] == true)
	end
end
