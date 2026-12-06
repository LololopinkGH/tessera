------------------------------------------------------------------------
-- Tooltips
------------------------------------------------------------------------

function Library:_Tooltip(gui, text)
	if not text or text == "" then return end
	local lib = self
	local token = 0
	gui.MouseEnter:Connect(function()
		token = token + 1
		local mine = token
		task.delay(0.45, function()
			if mine == token and gui.Parent then lib:_ShowTooltip(text) end
		end)
	end)
	gui.MouseLeave:Connect(function()
		token = token + 1
		lib:_HideTooltip()
	end)
end

function Library:_PlaceTooltip()
	local tip = self.TooltipFrame
	if not tip then return end
	local m = Util.ToLocal(self.Overlay, Util.Pointer()) / self.Scale
	local vp = self.Overlay.AbsoluteSize / self.Scale
	local size = tip.AbsoluteSize / self.Scale
	local x = m.X + 14
	local y = m.Y + 18
	if x + size.X > vp.X - 8 then x = m.X - size.X - 10 end
	if y + size.Y > vp.Y - 8 then y = m.Y - size.Y - 10 end
	tip.Position = UDim2.fromOffset(x, y)
end

function Library:_ShowTooltip(text)
	self:_Root()
	if not self.TooltipFrame then
		local tip = Util.Create("Frame", {
			Name = "Tooltip", Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, Theme = { BackgroundColor3 = "Control" },
			ZIndex = 100, Visible = false, Parent = self.Overlay,
		})
		Util.Corner(tip, 6)
		Util.Stroke(tip, "BorderStrong")
		Util.Padding(tip, 6, 9, 6, 9)
		self.TooltipLabel = Util.Label({
			Text = "", TextSize = 12, FontFace = Fonts.Regular, Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY,
			TextWrapped = true, ZIndex = 101, Parent = tip,
		})
		Util.Create("UISizeConstraint", { MaxSize = Vector2.new(240, 400), Parent = self.TooltipLabel })
		self.TooltipFrame = tip
	end
	self.TooltipLabel.Text = text
	local tip = self.TooltipFrame
	tip.Visible = true
	self:_PlaceTooltip()
	tip.BackgroundTransparency = 1
	self.TooltipLabel.TextTransparency = 1
	tip:FindFirstChildOfClass("UIStroke").Transparency = 1
	Motion.Tween(tip, { BackgroundTransparency = 0 }, Motion.Fast)
	Motion.Tween(self.TooltipLabel, { TextTransparency = 0 }, Motion.Fast)
	Motion.Tween(tip:FindFirstChildOfClass("UIStroke"), { Transparency = 0 }, Motion.Fast)
	if not self.TooltipConn then
		self.TooltipConn = UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement then self:_PlaceTooltip() end
		end)
	end
end

function Library:_HideTooltip()
	if self.TooltipFrame then self.TooltipFrame.Visible = false end
	if self.TooltipConn then
		self.TooltipConn:Disconnect()
		self.TooltipConn = nil
	end
end

------------------------------------------------------------------------
-- Notifications
------------------------------------------------------------------------

local NotifyIcons = { Info = "info", Success = "success", Warning = "warning", Error = "error", Danger = "error" }
local NotifyColors = { Info = "Accent", Success = "Success", Warning = "Warning", Error = "Danger", Danger = "Danger" }

function Library:Notify(opts, content, duration)
	if type(opts) == "string" then opts = { Title = opts, Content = content, Duration = duration } end
	opts = opts or {}
	local gui = self:_Root()
	if not self.ToastHolder or not self.ToastHolder.Parent then
		local h = Util.Create("Frame", {
			Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
			Size = UDim2.new(0, 320, 1, -32), ZIndex = 60, Parent = gui,
		})
		self.ToastScale = Util.Create("UIScale", { Scale = self.Scale, Parent = h })
		Util.List(h, 8, false, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
		self.ToastHolder = h
		self.Toasts = {}
	end
	self.ToastCount = (self.ToastCount or 0) + 1
	local kind = opts.Type or opts.Kind or "Info"
	local iconName = opts.Icon or opts.Image or NotifyIcons[kind] or "info"
	if iconName == "auto" then iconName = Icons.Resolve(Util.Title(opts)) or NotifyIcons[kind] end
	local canvas = self.UseCanvasGroup

	local slot = Util.Create("Frame", { Name = "Toast", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.ToastCount, Parent = self.ToastHolder })
	local card = Util.Create(canvas and "CanvasGroup" or "Frame", { Name = "Card", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = slot })
	Util.Padding(card, 1, 1, 1, 1)
	local body = Util.Create("Frame", { Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Theme = { BackgroundColor3 = "Surface" }, Parent = card })
	Util.Corner(body, 10)
	Util.Stroke(body, "BorderStrong")
	Util.Padding(body, 12, 12, 12, 12)
	-- a small tile tinted with the notice's colour, so the type reads before the words
	local tone = NotifyColors[kind] or "Accent"
	local iconSlot = Util.Create("Frame", { Name = "Slot", Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 0.86, Theme = { BackgroundColor3 = tone }, Parent = body })
	Util.Corner(iconSlot, 8)
	Icons.new({ Parent = iconSlot, Icon = iconName, Size = 16, Style = opts.IconStyle or "Mono", ColorKey = tone, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	local text = Util.Create("Frame", { Name = "Text", BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -44 - 22, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = body })
	Util.List(text, 3)
	local titleLabel = Util.Label({ Text = Util.Title(opts, "Notice"), TextSize = 13, Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1, Parent = text })
	local contentLabel = Util.Label({
		Text = opts.Content or opts.Description or "", TextSize = 12, FontFace = Fonts.Regular, RichText = true, TextWrapped = true,
		Theme = { TextColor3 = "TextSecondary" }, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, Visible = (opts.Content or opts.Description or "") ~= "", Parent = text,
	})
	if opts.SubContent then
		Util.Label({ Text = opts.SubContent, TextSize = 12, FontFace = Fonts.Mono, TextWrapped = true, Theme = { TextColor3 = "TextMuted" }, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = text })
	end
	local close = Util.Create("TextButton", { Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -2), Size = UDim2.fromOffset(20, 20), Parent = body })
	local closeIcon = Icons.new({ Parent = close, Icon = "close", Size = 16, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ColorKey = "TextMuted" })
	close.MouseEnter:Connect(function() closeIcon:SetColorKey("Text") end)
	close.MouseLeave:Connect(function() closeIcon:SetColorKey("TextMuted") end)

	local dur = opts.Duration or opts.Time or 5
	local timed = dur ~= false and dur ~= math.huge and tonumber(dur) ~= nil
	local fill
	if timed then
		Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 8, Parent = text })
		local bar = Util.Create("Frame", { Name = "Timer", Size = UDim2.new(1, 0, 0, 2), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = 9, Parent = text })
		Util.Corner(bar, 1)
		fill = Util.Create("Frame", { Size = UDim2.fromScale(1, 1), Theme = { BackgroundColor3 = NotifyColors[kind] or "Accent" }, Parent = bar })
		Util.Corner(fill, 1)
	end

	local toast = { Slot = slot, Closed = false }
	local lib = self
	function toast:Dismiss()
		if self.Closed then return end
		self.Closed = true
		for i = #lib.Toasts, 1, -1 do
			if lib.Toasts[i] == self then table.remove(lib.Toasts, i) end
		end
		local d = Motion.Offset(16)
		if canvas then Motion.Tween(card, { GroupTransparency = 1 }, Motion.Fast) end
		Motion.Tween(card, { Position = UDim2.fromOffset(d, 0) }, Motion.Fast)
		task.delay(Motion.Fast, function()
			if not slot.Parent then return end
			slot.AutomaticSize = Enum.AutomaticSize.None
			slot.Size = UDim2.new(1, 0, 0, slot.AbsoluteSize.Y / lib.Scale)
			card.Visible = false
			Motion.Tween(slot, { Size = UDim2.new(1, 0, 0, 0) }, Motion.Base)
			task.delay(Motion.Base + 0.02, function()
				slot:Destroy()
				Theme.Prune()
			end)
		end)
		Util.Fire(opts.OnClose)
	end
	function toast:SetContent(t)
		contentLabel.Text = t or ""
		contentLabel.Visible = (t or "") ~= ""
	end
	function toast:SetTitle(t)
		titleLabel.Text = t or ""
	end
	close.MouseButton1Click:Connect(function() toast:Dismiss() end)

	local d = Motion.Offset(24)
	card.Position = UDim2.fromOffset(d, 0)
	if canvas then
		card.GroupTransparency = 1
		Motion.Tween(card, { GroupTransparency = 0 }, Motion.Slow)
	end
	Motion.Tween(card, { Position = UDim2.new() }, Motion.Slow)
	if timed then
		Motion.Tween(fill, { Size = UDim2.fromScale(0, 1) }, dur, Enum.EasingStyle.Linear)
		task.delay(dur, function() toast:Dismiss() end)
	end

	self.Toasts[#self.Toasts + 1] = toast
	while #self.Toasts > (self.MaxToasts or 5) do
		self.Toasts[1]:Dismiss()
	end
	return toast
end
Library.Notification = Library.Notify

------------------------------------------------------------------------
-- Dialogs
------------------------------------------------------------------------

function WindowClass:Dialog(opts)
	opts = opts or {}
	local lib = self.Library
	if lib.OpenDialog then lib.OpenDialog:Close() end
	if not self.Visible then self:SetVisible(true) end
	local root = self.Root
	local shade = Util.Create("TextButton", {
		Name = "Shade", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1, ZIndex = 40, Parent = root,
	})
	Util.Corner(shade, 10)
	local box = Util.Create("Frame", {
		Name = "Dialog", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(opts.Width or 340, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Theme = { BackgroundColor3 = "Surface" }, ZIndex = 41, Parent = root,
	})
	Util.Corner(box, 10)
	Util.Stroke(box, "BorderStrong")
	Util.Padding(box, 20, 20, 20, 20)
	Util.List(box, 14)
	local scale = Util.Create("UIScale", { Scale = 0.96, Parent = box })

	local head = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 1, Parent = box })
	local x = 0
	if opts.Icon ~= false then
		-- Danger dialogs get a red tile; everything else the accent
		local tone = opts.Tone
		if not tone then
			tone = "Accent"
			for i = 1, #(opts.Buttons or {}) do
				if opts.Buttons[i].Style == "Danger" then tone = "Danger" end
			end
		end
		local slotF = Util.Create("Frame", { Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 0.86, Theme = { BackgroundColor3 = tone }, Parent = head })
		Util.Corner(slotF, 8)
		Icons.new({ Parent = slotF, Icon = opts.Icon or "question", Size = 16, ColorKey = tone, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		x = 48
	end
	Util.Label({ Text = Util.Title(opts, "Are you sure?"), TextSize = 16, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x, 1, 0), TextWrapped = true, Parent = head })
	if opts.Content then
		Util.Label({
			Text = opts.Content, TextSize = 13, FontFace = Fonts.Regular, RichText = true, TextWrapped = true, Theme = { TextColor3 = "TextSecondary" },
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = box,
		})
	end
	local row = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 3, Parent = box })
	Util.List(row, 8, true, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local dialog = { Open = true }
	function dialog:Close()
		if not self.Open then return end
		self.Open = false
		if lib.OpenDialog == self then lib.OpenDialog = nil end
		Motion.Tween(shade, { BackgroundTransparency = 1 }, Motion.Fast)
		Motion.Tween(scale, { Scale = 0.96 }, Motion.Fast)
		box.Visible = false
		task.delay(Motion.Fast + 0.02, function()
			shade:Destroy()
			box:Destroy()
			Theme.Prune()
		end)
	end
	shade.MouseButton1Click:Connect(function()
		if opts.Dismissable ~= false then dialog:Close() end
	end)

	local buttons = opts.Buttons or { { Title = "OK" } }
	for i = 1, #buttons do
		local b = buttons[i]
		local style = b.Style or (i == #buttons and "Primary" or "Secondary")
		local holder = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Parent = row })
		Util.Create("UISizeConstraint", { MinSize = Vector2.new(84, 32), Parent = holder })
		local btn = Util.Create("TextButton", {
			Text = Util.Title(b, "OK"), AutoButtonColor = false, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
			TextSize = 13, FontFace = Fonts.Medium, Parent = holder,
		})
		Util.Create("UISizeConstraint", { MinSize = Vector2.new(84, 32), Parent = btn })
		Util.Padding(btn, 0, 14, 0, 14)
		Util.Corner(btn, 6)
		local def = ButtonStyles[style] or ButtonStyles.Secondary
		Theme.Bind(btn, { BackgroundColor3 = def.Bg, TextColor3 = def.Text })
		local stroke = Util.Stroke(btn, def.Stroke)
		btn.MouseEnter:Connect(function()
			if def.Bg == "Accent" then Motion.Tween(btn, { BackgroundTransparency = 0.12 }, Motion.Fast) else Theme.Tween(btn, { BackgroundColor3 = def.Hover }, Motion.Fast) end
			if style == "Danger" then Theme.Tween(stroke, { Color = "Danger" }, Motion.Fast) end
		end)
		btn.MouseLeave:Connect(function()
			Motion.Tween(btn, { BackgroundTransparency = 0 }, Motion.Fast)
			Theme.Tween(btn, { BackgroundColor3 = def.Bg }, Motion.Fast)
			Theme.Tween(stroke, { Color = def.Stroke }, Motion.Fast)
		end)
		btn.MouseButton1Click:Connect(function()
			dialog:Close()
			Util.Fire(b.Callback)
		end)
	end

	Motion.Tween(shade, { BackgroundTransparency = 0.45 }, Motion.Base)
	Motion.Tween(scale, { Scale = 1 }, Motion.Slow)
	lib.OpenDialog = dialog
	return dialog
end

function Library:Dialog(opts)
	local w = self.MainWindow
	if w then return w:Dialog(opts) end
end

------------------------------------------------------------------------
-- Watermark and keybind list
------------------------------------------------------------------------

local function MakeDraggable(handle, frame)
	handle.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		local start = Util.Pointer(input)
		local startPos = frame.Position
		Util.Drag(input, function(pos)
			local d = (pos - start) / Library.Scale
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end)
	end)
end

local function TopInset()
	local ok, inset = pcall(function() return GuiService:GetGuiInset() end)
	return ok and inset.Y or 36
end

function Library:SetWatermark(text)
	self:_Root()
	if not self.Watermark then
		local w = Util.Create("Frame", {
			Name = "Watermark", Position = UDim2.fromOffset(16, (TopInset() + 10) / self.Scale), Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X, Theme = { BackgroundColor3 = "Surface" }, ZIndex = 40, Parent = self.Overlay,
		})
		Util.Corner(w, 6)
		Util.Stroke(w, "Border")
		Util.Padding(w, 0, 10, 0, 8)
		Util.List(w, 8, true, nil, Enum.VerticalAlignment.Center)
		local emblem = self.MainWindow and self.MainWindow.Emblem and self.MainWindow.Emblem.Name or "gem"
		self.WatermarkIcon = Icons.new({ Parent = w, Icon = emblem, Size = 16, ColorKey = "Accent", LayoutOrder = 1 })
		self.WatermarkLabel = Util.Label({ Text = "", TextSize = 12, FontFace = Fonts.Mono, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2, Parent = w })
		MakeDraggable(w, w)
		self.Watermark = w
		local frames, elapsed = 0, 0
		self.WatermarkConn = Util.Connect(RunService.Heartbeat, function(dt)
			frames = frames + 1
			elapsed = elapsed + dt
			if elapsed >= 0.5 then
				self.FPS = math.floor(frames / elapsed + 0.5)
				frames, elapsed = 0, 0
				if self.Watermark.Visible then self:_UpdateWatermark() end
			end
		end)
	end
	self.WatermarkText = text or self.Name
	self.Watermark.Visible = true
	self:_UpdateWatermark()
end

function Library:_UpdateWatermark()
	local text = self.WatermarkText or ""
	if string.find(text, "{", 1, true) then
		local ping = "0"
		pcall(function()
			ping = tostring(math.floor(GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5))
		end)
		text = string.gsub(text, "{fps}", tostring(self.FPS or 60))
		text = string.gsub(text, "{ping}", ping)
		text = string.gsub(text, "{time}", os.date("%H:%M:%S"))
		text = string.gsub(text, "{user}", LocalPlayer and LocalPlayer.Name or "")
	end
	self.WatermarkLabel.Text = text
end

function Library:SetWatermarkVisibility(visible)
	if self.Watermark then self.Watermark.Visible = visible end
end

function Library:SetKeybindListVisibility(visible)
	self:_Root()
	if not self.KeybindFrame then
		local f = Util.Create("Frame", {
			Name = "Keybinds", Position = UDim2.fromOffset(16, (TopInset() + 50) / self.Scale), Size = UDim2.fromOffset(210, 0),
			AutomaticSize = Enum.AutomaticSize.Y, Theme = { BackgroundColor3 = "Surface" }, ZIndex = 40, Visible = false, Parent = self.Overlay,
		})
		Util.Corner(f, 8)
		Util.Stroke(f, "Border")
		Util.Padding(f, 10, 10, 10, 10)
		Util.List(f, 6)
		local head = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 0, Parent = f })
		Icons.new({ Parent = head, Icon = "keyboard", Size = 16, ColorKey = "TextMuted" })
		Util.Label({ Text = "Keybinds", TextSize = 12, Theme = { TextColor3 = "TextSecondary" }, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0), Parent = head })
		self.KeybindRows = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = f })
		Util.List(self.KeybindRows, 4)
		MakeDraggable(f, f)
		self.KeybindFrame = f
		self.KeybindList = f
	end
	self.KeybindFrame.Visible = visible
	self:_UpdateKeybinds()
end

function Library:_UpdateKeybinds()
	if not self.KeybindFrame or not self.KeybindFrame.Visible then return end
	local rows = self.KeybindRows
	local kids = rows:GetChildren()
	for i = 1, #kids do
		if kids[i]:IsA("GuiObject") then kids[i]:Destroy() end
	end
	Theme.Prune()
	local n = 0
	for i = 1, #self.Keybinds do
		local kb = self.Keybinds[i]
		if kb.Value ~= "None" and not kb.HideFromList then
			n = n + 1
			local active = kb:GetState()
			local r = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = n, Parent = rows })
			local cap = Util.Label({
				Text = KeyNames[kb.Value] or kb.Value, TextSize = 11, FontFace = Fonts.MonoMedium, TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0,
				Theme = { BackgroundColor3 = "Control", TextColor3 = active and "Accent" or "TextMuted" }, Parent = r,
			})
			Util.Corner(cap, 4)
			Util.Padding(cap, 0, 5, 0, 5)
			Util.Create("UISizeConstraint", { MinSize = Vector2.new(24, 18), Parent = cap })
			Util.Label({
				Text = kb.Title ~= "" and kb.Title or (kb.Flag or "Keybind"), TextSize = 12, FontFace = Fonts.Regular,
				Theme = { TextColor3 = active and "Text" or "TextMuted" }, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36 - 50, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
			})
			Util.Label({
				Text = string.lower(kb.Mode), TextSize = 11, FontFace = Fonts.Mono, Theme = { TextColor3 = "TextMuted" },
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 50, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right, Parent = r,
			})
		end
	end
	if n == 0 then
		Util.Label({ Text = "No keys bound", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextMuted" }, Size = UDim2.new(1, 0, 0, 18), Parent = rows })
	end
end

------------------------------------------------------------------------
-- Key input
------------------------------------------------------------------------

function Library:_OnInput(input, processed)
	local key = InputKey(input)
	if not key then return end
	if self.Listening then
		local kb = self.Listening
		self.Listening = nil
		if key == "Escape" then
			kb:Refresh()
		else
			if key == "Backspace" or key == "Delete" then key = "None" end
			kb:SetKey(key)
		end
		return
	end
	if key == "Escape" then
		if #self.Popups > 0 then
			self:ClosePopups()
			return
		end
		if self.OpenDialog then
			self.OpenDialog:Close()
			return
		end
	end
	if UserInputService:GetFocusedTextBox() then return end
	for i = 1, #self.Windows do
		local w = self.Windows[i]
		if KeyName(w.ToggleKey) == key then w:Toggle() end
	end
	if processed then return end
	for i = 1, #self.Keybinds do
		local kb = self.Keybinds[i]
		if kb.Value == key then kb:_Press() end
	end
end

function Library:_OnInputEnded(input)
	local key = InputKey(input)
	if not key then return end
	for i = 1, #self.Keybinds do
		local kb = self.Keybinds[i]
		if kb.Mode == "Hold" and kb.Value == key then kb:_Release() end
	end
end

------------------------------------------------------------------------
-- Configs
------------------------------------------------------------------------

Library.MemoryConfigs = {}

local function HasFiles()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function CleanName(name)
	name = tostring(name or "")
	name = string.gsub(name, "[/\\:%*%?\"<>|]", "")
	name = string.gsub(name, "^%s+", "")
	name = string.gsub(name, "%s+$", "")
	return name
end

function Library:_EnsureFolders()
	if not HasFiles() then return end
	pcall(function()
		if isfolder and makefolder then
			if not isfolder(self.Folder) then makefolder(self.Folder) end
			if not isfolder(self.Folder .. "/configs") then makefolder(self.Folder .. "/configs") end
			if not isfolder(self.Folder .. "/themes") then makefolder(self.Folder .. "/themes") end
		end
	end)
end

-- Copies text where the executor allows it. Returns true when it did.
local function Clipboard(text)
	local fn = setclipboard or toclipboard
	if type(fn) ~= "function" then return false end
	return (pcall(fn, text))
end

-- Reads and decodes a JSON file (or the in-memory copy where there are no files).
function Library:_ReadJson(path, memory)
	local json = memory
	if HasFiles() then
		local ok, exists = pcall(isfile, path)
		if not ok or not exists then return nil end
		local read, content = pcall(readfile, path)
		if not read then return nil end
		json = content
	end
	if type(json) ~= "string" then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if ok then return data end
	return nil
end

function Library:_ConfigPath(name)
	return self.Folder .. "/configs/" .. name .. ".json"
end

-- Interface settings (theme, accent, font, scale, keys, overlays) are remembered on their
-- own (SaveInterface), so configs never carry them and loading one never changes them.
local function IsInterfaceFlag(flag)
	return string.sub(flag, 1, 8) == "Tessera_"
end

function Library:GetConfigData()
	local data = { version = 1, flags = {} }
	for flag, el in pairs(self.Flags) do
		if el.Save and el.Serialize and not IsInterfaceFlag(flag) then
			data.flags[flag] = { type = el.Type, value = el:Serialize() }
		end
	end
	return data
end

function Library:ApplyConfigData(data)
	if type(data) ~= "table" or type(data.flags) ~= "table" then return false, "Config file is damaged" end
	-- a new config replaces values still waiting for their elements
	self.PendingFlags = {}
	local order = {}
	for flag in pairs(data.flags) do
		if not IsInterfaceFlag(flag) then order[#order + 1] = flag end
	end
	table.sort(order)
	for i = 1, #order do
		local flag = order[i]
		local entry = data.flags[flag]
		local v = entry
		if type(entry) == "table" and entry.type ~= nil then v = entry.value end
		local el = self.Flags[flag]
		if el and el.Save and el.Deserialize then
			local ok, err = pcall(el.Deserialize, el, v)
			if not ok then warn("[Tessera] could not load " .. flag .. ": " .. tostring(err)) end
		elseif not el then
			-- applied when an element with this flag is created
			self.PendingFlags[flag] = v
		end
	end
	return true
end

function Library:SaveConfig(name)
	name = CleanName(name)
	if name == "" then return false, "Enter a config name" end
	if self.ConfigPresets[name] then return false, name .. " is a built-in preset, pick another name" end
	local ok, json = pcall(function() return HttpService:JSONEncode(self:GetConfigData()) end)
	if not ok then return false, tostring(json) end
	if HasFiles() then
		self:_EnsureFolders()
		local wrote, err = pcall(writefile, self:_ConfigPath(name), json)
		if not wrote then return false, tostring(err) end
		self:_IndexFile("configs", name, true)
	else
		self.MemoryConfigs[name] = json
	end
	return true
end

-- Executors without listfiles cannot list a folder, so saved names are also kept in an index file.
function Library:_ReadIndex(kind)
	local names = {}
	local path = self.Folder .. "/" .. kind .. "/index.txt"
	local ok, exists = pcall(isfile, path)
	if ok and exists then
		local read, content = pcall(readfile, path)
		if read and type(content) == "string" then
			for line in string.gmatch(content, "[^\r\n]+") do
				names[#names + 1] = line
			end
		end
	end
	return names
end

function Library:_IndexFile(kind, name, present)
	if type(listfiles) == "function" then return end
	local names = self:_ReadIndex(kind)
	local out = {}
	for i = 1, #names do
		if names[i] ~= name then out[#out + 1] = names[i] end
	end
	if present then out[#out + 1] = name end
	pcall(writefile, self.Folder .. "/" .. kind .. "/index.txt", table.concat(out, "\n"))
end

function Library:_ListFiles(kind, memory)
	local out = {}
	if HasFiles() and type(listfiles) == "function" then
		self:_EnsureFolders()
		local ok, files = pcall(listfiles, self.Folder .. "/" .. kind)
		if ok and type(files) == "table" then
			for i = 1, #files do
				local name = string.match(files[i], "([^/\\]+)%.json$")
				if name then out[#out + 1] = name end
			end
		end
	elseif HasFiles() then
		out = self:_ReadIndex(kind)
	else
		for name in pairs(memory) do out[#out + 1] = name end
	end
	table.sort(out)
	return out
end

function Library:LoadConfig(name)
	name = CleanName(name)
	if name == "" then return false, "Pick a config" end
	local data = self:_ReadJson(self:_ConfigPath(name), self.MemoryConfigs[name])
	if data == nil then
		if not self.ConfigPresets[name] then
			local exists = self.MemoryConfigs[name] ~= nil
			if HasFiles() then
				local ok, found = pcall(isfile, self:_ConfigPath(name))
				exists = ok and found == true
			end
			return false, exists and "Config file is damaged" or "Config not found"
		end
		data = self.ConfigPresets[name]
	end
	local ok, err = self:ApplyConfigData(data)
	if ok then self.LoadedConfig = name end
	if self._RefreshConfigList then self._RefreshConfigList() end
	return ok, err
end

function Library:DeleteConfig(name)
	name = CleanName(name)
	if name == "" then return false, "Pick a config" end
	if HasFiles() then
		if type(delfile) ~= "function" then return false, "This executor cannot delete files" end
		local path = self:_ConfigPath(name)
		local exists = true
		if type(isfile) == "function" then
			local okCheck, found = pcall(isfile, path)
			if okCheck then exists = found == true end
		end
		if not exists and self.ConfigPresets[name] then return false, "Built-in presets cannot be deleted" end
		-- a file that is already gone still leaves the list
		if exists then
			local ok, err = pcall(delfile, path)
			if not ok then return false, tostring(err) end
		end
		self:_IndexFile("configs", name, false)
	else
		if not self.MemoryConfigs[name] and self.ConfigPresets[name] then return false, "Built-in presets cannot be deleted" end
		self.MemoryConfigs[name] = nil
	end
	return true
end

function Library:ListConfigs()
	return self:_ListFiles("configs", self.MemoryConfigs)
end

Library.ConfigPresets = {}
Library.ConfigPresetOrder = {}

-- Ready-made configs a script ships with. values: { FlagName = value } in the form each
-- element saves (true, 42, "Head", { "A", "B" }, { Key = "E", Mode = "Hold" }, "#FF0000"),
-- or a table from GetConfigData. Presets load like saved configs and cannot be overwritten.
function Library:AddConfigPreset(name, values)
	if type(name) ~= "string" or type(values) ~= "table" then return end
	name = CleanName(name)
	if name == "" then return end
	local data = values
	if type(values.flags) ~= "table" then data = { version = 1, flags = values } end
	if not self.ConfigPresets[name] then
		self.ConfigPresetOrder[#self.ConfigPresetOrder + 1] = name
	end
	self.ConfigPresets[name] = data
	if self._RefreshConfigList then self._RefreshConfigList() end
end

function Library:ListConfigPresets()
	local out = {}
	for i = 1, #self.ConfigPresetOrder do out[i] = self.ConfigPresetOrder[i] end
	return out
end

-- Puts every saved element back to the value it was created with. Interface settings
-- (theme, keys, scale) are not part of configs and stay as they are.
function Library:ResetConfig()
	self.PendingFlags = {}
	for flag, el in pairs(self.Flags) do
		if el.Save and el.Deserialize and not IsInterfaceFlag(flag) then
			local v = el.DefaultValue
			if v ~= nil or el.Type == "Dropdown" or el.Type == "ItemSlots" then
				local ok, err = pcall(el.Deserialize, el, v)
				if not ok then warn("[Tessera] could not reset " .. flag .. ": " .. tostring(err)) end
			end
		end
	end
	self.LoadedConfig = nil
	if self._RefreshConfigList then self._RefreshConfigList() end
	return true
end

-- The current settings as text to share; interface choices (theme, keys, scale) are left out.
-- Returns the text and whether it was copied to the clipboard.
function Library:ExportConfig()
	local data = self:GetConfigData()
	local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then return nil, false end
	return json, Clipboard(json)
end

function Library:ImportConfig(text)
	if type(text) ~= "string" or string.gsub(text, "%s", "") == "" then return false, "Paste a config code first" end
	local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
	if not ok or type(data) ~= "table" then return false, "That is not a config code" end
	local applied, err = self:ApplyConfigData(data)
	if self._RefreshConfigList then self._RefreshConfigList() end
	return applied, err
end

function Library:SetAutoload(name)
	name = CleanName(name)
	if HasFiles() then
		self:_EnsureFolders()
		pcall(writefile, self.Folder .. "/autoload.txt", name)
	else
		self.MemoryAutoload = name
	end
	if self._RefreshConfigList then self._RefreshConfigList() end
end

function Library:GetAutoload()
	if HasFiles() then
		local path = self.Folder .. "/autoload.txt"
		local ok, exists = pcall(isfile, path)
		if ok and exists then
			local read, name = pcall(readfile, path)
			if read and name and name ~= "" then return name end
		end
		return nil
	end
	if self.MemoryAutoload == "" then return nil end
	return self.MemoryAutoload
end

-- Loads the autoload config once per session. CreateWindow calls this by itself right after
-- the script has built its elements; calling it earlier or again is harmless.
function Library:LoadAutoload(announce)
	if self.AutoloadDone then return false, "Already loaded" end
	local name = self:GetAutoload()
	if not name then return false, "No autoload set" end
	self.AutoloadDone = true
	local ok, err = self:LoadConfig(name)
	if announce then
		if ok then
			self:Notify({ Title = "Loaded " .. name, Content = "Your autoload config", Icon = "save", Type = "Success", Duration = 3 })
		else
			self:Notify({ Title = "Could not load " .. name, Content = err, Type = "Error", Duration = 4 })
		end
	end
	return ok, err
end

------------------------------------------------------------------------
-- Saved themes and remembered interface settings
------------------------------------------------------------------------

Library.MemoryThemes = {}

local function ThemeData(name)
	local t = { Name = name }
	for i = 1, #Theme.Keys do
		local k = Theme.Keys[i]
		t[k] = "#" .. Util.ToHex(Theme.Current[k])
	end
	return t
end

function Library:_ThemePath(name)
	return self.Folder .. "/themes/" .. name .. ".json"
end

function Library:ListSavedThemes()
	return self:_ListFiles("themes", self.MemoryThemes)
end

-- Adds the player's saved themes to the theme list.
function Library:LoadSavedThemes()
	local names = self:ListSavedThemes()
	for i = 1, #names do
		local data = self:_ReadJson(self:_ThemePath(names[i]), self.MemoryThemes[names[i]])
		if type(data) == "table" and not Theme.BuiltIn[names[i]] then
			data.Name = nil
			self:AddTheme(names[i], data)
		end
	end
	return names
end

-- Saves the colours on screen as a named theme and adds it to the list.
function Library:SaveTheme(name)
	name = CleanName(name)
	if name == "" then return false, "Enter a theme name" end
	if Theme.BuiltIn[name] then return false, name .. " is a built-in theme, pick another name" end
	local data = ThemeData(name)
	local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then return false, tostring(json) end
	if HasFiles() then
		self:_EnsureFolders()
		local wrote, err = pcall(writefile, self:_ThemePath(name), json)
		if not wrote then return false, tostring(err) end
		self:_IndexFile("themes", name, true)
	else
		self.MemoryThemes[name] = json
	end
	data.Name = nil
	self:AddTheme(name, data)
	Theme.Name = name
	self:_SyncThemeControls()
	self:SaveInterface()
	return true
end

function Library:DeleteTheme(name)
	name = CleanName(name)
	if Theme.BuiltIn[name] then return false, "Built-in themes cannot be deleted" end
	if not Theme.Presets[name] then return false, "Theme not found" end
	if HasFiles() then
		if type(delfile) ~= "function" then return false, "This executor cannot delete files" end
		local ok, err = pcall(delfile, self:_ThemePath(name))
		if not ok then return false, tostring(err) end
		self:_IndexFile("themes", name, false)
	else
		self.MemoryThemes[name] = nil
	end
	local current = Theme.Name == name
	Theme.Presets[name] = nil
	local i = table.find(Theme.Order, name)
	if i then table.remove(Theme.Order, i) end
	if current then self:SetTheme("Graphite") end
	local picker = self.Options.Tessera_Theme
	if picker then picker:SetValues(Theme.Order) end
	self:SaveInterface()
	return true
end

-- The colours on screen as a short text code. Returns the text and whether it was copied.
function Library:ExportTheme()
	local ok, json = pcall(function() return HttpService:JSONEncode(ThemeData(Theme.Name)) end)
	if not ok then return nil, false end
	return json, Clipboard(json)
end

-- Applies a theme code from ExportTheme and adds it to the list. Returns ok and the name used.
function Library:ImportTheme(text, name)
	if type(text) ~= "string" or string.gsub(text, "%s", "") == "" then return false, "Paste a theme code first" end
	local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
	if not ok or type(data) ~= "table" then return false, "That is not a theme code" end
	local colors, n = {}, 0
	for i = 1, #Theme.Keys do
		local k = Theme.Keys[i]
		local c = type(data[k]) == "string" and Util.FromHex(data[k]) or nil
		if c then
			colors[k] = c
			n = n + 1
		end
	end
	if n == 0 then return false, "That theme code has no colours" end
	name = CleanName(name or data.Name or "")
	if name == "" then name = "Imported" end
	if Theme.BuiltIn[name] then name = name .. " (imported)" end
	self:AddTheme(name, colors)
	self:SetTheme(name)
	self:SaveInterface()
	return true, name
end

function Library:_PrefsPath()
	return self.Folder .. "/interface.json"
end

-- Theme colours, font, corners, motion and a scale the player picked.
function Library:GetInterfaceData()
	local data = ThemeData(Theme.Name)
	local colors = {}
	for i = 1, #Theme.Keys do colors[Theme.Keys[i]] = data[Theme.Keys[i]] end
	local prefs = self.InterfacePrefs or {}
	local function opt(flag, fallback)
		local el = self.Flags[flag]
		if el then return el.Value end
		return fallback
	end
	return {
		version = 1, Theme = Theme.Name, Colors = colors, Font = Fonts.SansName,
		Roundness = self.Roundness, ReducedMotion = self.ReducedMotion,
		Scale = self.ManualScale and self.Scale or nil,
		MenuKey = opt("Tessera_MenuKey", prefs.MenuKey),
		KeybindList = opt("Tessera_KeybindList", prefs.KeybindList),
		Watermark = opt("Tessera_Watermark", prefs.Watermark),
	}
end

-- Remembers the interface settings for next time (written half a second after the last change).
function Library:SaveInterface()
	if self.RememberInterface == false or self._PrefsQueued then return end
	self._PrefsQueued = true
	task.delay(0.5, function()
		self._PrefsQueued = false
		if self.Unloaded then return end
		local ok, json = pcall(function() return HttpService:JSONEncode(self:GetInterfaceData()) end)
		if not ok then return end
		if HasFiles() then
			self:_EnsureFolders()
			pcall(writefile, self:_PrefsPath(), json)
		else
			self.MemoryPrefs = json
		end
	end)
end

-- Applies the remembered interface settings. CreateWindow calls this before drawing.
function Library:LoadInterface()
	local data = self:_ReadJson(self:_PrefsPath(), self.MemoryPrefs)
	if type(data) ~= "table" then return false end
	self.InterfacePrefs = data -- the settings tab reads the menu key and overlays from here
	if type(data.Colors) == "table" then
		local t = { Name = type(data.Theme) == "string" and data.Theme or "Custom" }
		for k, v in pairs(data.Colors) do t[k] = v end
		Theme.Set(t)
	end
	if type(data.Font) == "string" then
		local fam = Fonts.Family(data.Font, nil)
		if fam then
			Fonts.SansName = data.Font
			Fonts.Build(fam)
		end
	end
	if type(data.Roundness) == "number" then self.Roundness = Util.Clamp(data.Roundness, 0, 3) end
	if type(data.ReducedMotion) == "boolean" then self.ReducedMotion = data.ReducedMotion end
	if type(data.Scale) == "number" then
		self.ManualScale = true
		self:SetScale(Util.Clamp(data.Scale, 0.5, 1.5))
	end
	Theme.Refresh()
	return true
end

------------------------------------------------------------------------
-- Settings tab
------------------------------------------------------------------------

-- Accent colours offered as one-click presets in the settings tab.
Library.AccentPresets = {
	"#F2B544", "#F07F3C", "#E5484D", "#F080A8", "#BAA0FF", "#8A96FF",
	"#46A0FF", "#5EC8F0", "#34D3BA", "#4CC38A", "#9BD15B", "#ECECEC",
}

local EditorKeys = {
	{ "Background", "Background" }, { "Sidebar", "Sidebar" }, { "Surface", "Cards" }, { "Control", "Controls" },
	{ "ControlHover", "Controls on hover" }, { "Slot", "Item slots" }, { "Border", "Borders" }, { "BorderStrong", "Strong borders" },
	{ "Text", "Text" }, { "TextSecondary", "Secondary text" }, { "TextMuted", "Muted text" }, { "AccentText", "Text on accent" },
	{ "Success", "Success" }, { "Warning", "Warning" }, { "Danger", "Danger" },
}

function WindowClass:AddSettingsTab(opts)
	opts = opts or {}
	local lib = self.Library
	local win = self
	local tab = self:AddTab({ Title = opts.Title or "Settings", Icon = opts.Icon or "gear", Description = opts.Description or "Theme, configs and keys" })
	local function report(ok, err, done, failed)
		if ok then
			lib:Notify({ Title = done, Icon = "save", Type = "Success", Duration = 3 })
		else
			lib:Notify({ Title = failed, Content = err, Type = "Error", Duration = 4 })
		end
	end

	-- Appearance -------------------------------------------------------------
	local look = tab:AddSection({ Title = "Appearance", Icon = "palette", Column = 1 })
	look:AddDropdown("Tessera_Theme", {
		Title = "Theme", Values = Theme.Order, Default = Theme.Name, Searchable = true, MaxVisible = 8,
		Callback = function(name)
			if not name then return end
			Theme.Set(name)
			lib:_SyncThemeControls(lib.Options.Tessera_Theme)
			lib:SaveInterface()
		end,
	})
	look:AddColorPicker("Tessera_Accent", {
		Title = "Accent", Default = Theme.Current.Accent,
		Callback = function(c)
			Theme.SetColor("Accent", c, true)
			local sw = lib.Options.Tessera_AccentPresets
			if sw then sw:Set(c, true) end
			lib:SaveInterface()
		end,
	})
	look:AddSwatches("Tessera_AccentPresets", {
		Title = "Accent presets", Colors = lib.AccentPresets, Default = Theme.Current.Accent, Save = false,
		Callback = function(c)
			Theme.SetColor("Accent", c)
			local accent = lib.Options.Tessera_Accent
			if accent then accent:Set(c, nil, true) end
			lib:SaveInterface()
		end,
	})
	local fontNames = {}
	for i = 1, #Fonts.Choices do fontNames[i] = Fonts.Choices[i][1] end
	look:AddDropdown("Tessera_Font", {
		Title = "Font", Values = fontNames, Default = Fonts.SansName,
		Callback = function(name)
			lib:SetFont(name)
			lib:SaveInterface()
		end,
	})
	look:AddSlider("Tessera_Roundness", {
		Title = "Corner roundness", Min = 0, Max = 200, Step = 10, Suffix = "%", Default = math.floor(lib.Roundness * 100 + 0.5),
		Finished = function(v)
			lib:SetRoundness(v / 100)
			lib:SaveInterface()
		end,
	})
	look:AddSlider("Tessera_Scale", {
		Title = "Interface scale", Min = 50, Max = 150, Step = 5, Suffix = "%", Default = math.floor(lib.Scale * 100 + 0.5),
		Finished = function(v)
			lib.ManualScale = true
			lib:SetScale(v / 100)
			lib:SaveInterface()
		end,
	})
	look:AddToggle("Tessera_ReducedMotion", {
		Title = "Reduced motion", Description = "Shorter, smaller animations", Default = lib.ReducedMotion,
		Callback = function(v)
			lib.ReducedMotion = v
			lib:SaveInterface()
		end,
	})

	-- Theme editor -----------------------------------------------------------
	local editor = tab:AddSection({ Title = "Theme editor", Icon = "brush", Column = 1, Collapsible = true, Collapsed = true })
	-- built the first time the section is opened
	editor:WhenExpanded(function()
		editor:AddLabel({ Title = "Colours change as you pick them. Save them as a theme to keep them in the list.", Color = "TextMuted" })
		for i = 1, #EditorKeys do
			local key, title = EditorKeys[i][1], EditorKeys[i][2]
			editor:AddColorPicker("Tessera_Color_" .. key, {
				Title = title, Default = Theme.Current[key], Save = false,
				Callback = function(c)
					Theme.SetColor(key, c, true)
					lib:SaveInterface()
				end,
			})
		end
		local themeName = editor:AddInput({ Title = "Theme name", Placeholder = "my theme" })
		local saveTheme = editor:AddButton({
			Title = "Save theme", Icon = "save", Style = "Primary",
			Callback = function()
				local name = themeName.Value ~= "" and themeName.Value or Theme.Name
				local ok, err = lib:SaveTheme(name)
				report(ok, err, "Saved theme " .. name, "Could not save the theme")
			end,
		})
		saveTheme:AddButton({
			Title = "Delete", Style = "Danger", Confirm = "Click again",
			Callback = function()
				local name = themeName.Value ~= "" and themeName.Value or Theme.Name
				local ok, err = lib:DeleteTheme(name)
				report(ok, err, "Deleted theme " .. name, "Could not delete the theme")
			end,
		})
		local themeCode = editor:AddInput({ Title = "Theme code", Placeholder = "Paste a code to import it" })
		local copyTheme = editor:AddButton({
			Title = "Copy code", Icon = "copy",
			Callback = function()
				local text, copied = lib:ExportTheme()
				if copied then
					lib:Notify({ Title = "Theme code copied", Content = "Share it so others can import it", Icon = "copy", Duration = 3 })
				elseif text then
					themeCode:Set(text, true)
					lib:Notify({ Title = "Copy the code from the box", Content = "This executor cannot copy text", Duration = 4 })
				end
			end,
		})
		copyTheme:AddButton({
			Title = "Import",
			Callback = function()
				local ok, nameOrErr = lib:ImportTheme(themeCode.Value, themeName.Value ~= "" and themeName.Value or nil)
				report(ok, nameOrErr, "Imported " .. tostring(nameOrErr), "Could not import")
				if ok then themeCode:Set("", true) end
			end,
		})
	end)

	-- Configs ---------------------------------------------------------------
	local cfg = tab:AddSection({ Title = "Configs", Icon = "save", Column = 2 })
	local list = cfg:AddDropdown({ Title = "Config", Values = {}, AllowNull = true, Searchable = true, Placeholder = "Pick a config" })
	local nameBox = cfg:AddInput({ Title = "Name", Placeholder = "farming-setup" })
	local status = cfg:AddLabel({ Title = "", Color = "TextMuted" })
	local function refreshList()
		local values = {}
		local saved = lib:ListConfigs()
		for i = 1, #lib.ConfigPresetOrder do values[#values + 1] = lib.ConfigPresetOrder[i] end
		for i = 1, #saved do
			if not lib.ConfigPresets[saved[i]] then values[#values + 1] = saved[i] end
		end
		list:SetValues(values)
		local lines = { "Autoload: " .. (lib:GetAutoload() or "off") }
		if lib.LoadedConfig then lines[#lines + 1] = "Loaded: " .. lib.LoadedConfig end
		status:SetTitle(table.concat(lines, "  ·  "))
	end
	lib._RefreshConfigList = refreshList
	-- names are cleaned the same way SaveConfig cleans them, so "farm " is "farm"
	local function picked()
		if CleanName(nameBox.Value) ~= "" then return CleanName(nameBox.Value) end
		return list.Value or ""
	end
	local armed, armedAt = nil, 0
	local saveBtn = cfg:AddButton({
		Title = "Save", Icon = "save", Style = "Primary",
		Callback = function()
			local name = picked()
			-- replacing a saved config takes a second click
			if table.find(lib:ListConfigs(), name) and (armed ~= name or os.clock() - armedAt > 3) then
				armed, armedAt = name, os.clock()
				lib:Notify({ Title = "Replace " .. name .. "?", Content = "Click Save again to overwrite it", Icon = "save", Type = "Warning", Duration = 3 })
				return
			end
			armed = nil
			local ok, err = lib:SaveConfig(name)
			report(ok, err, "Saved " .. name, "Could not save")
			if ok then
				lib.LoadedConfig = name
				refreshList()
				list:Set(name, true)
				nameBox:Set("", true)
			end
		end,
	})
	saveBtn:AddButton({
		Title = "Load",
		Callback = function()
			local name = list.Value or CleanName(nameBox.Value)
			local ok, err = lib:LoadConfig(name)
			report(ok, err, "Loaded " .. name, "Could not load")
			refreshList()
		end,
	})
	local delBtn = cfg:AddButton({
		Title = "Delete", Style = "Danger", Confirm = "Click again to delete",
		Callback = function()
			local name = list.Value or ""
			local ok, err = lib:DeleteConfig(name)
			report(ok, err, "Deleted " .. name, "Could not delete")
			if ok and lib:GetAutoload() == name then lib:SetAutoload("") end
			if ok and lib.LoadedConfig == name then lib.LoadedConfig = nil end
			refreshList()
		end,
	})
	delBtn:AddButton({
		Title = "Autoload",
		Callback = function()
			local name = list.Value or ""
			if name == "" or lib:GetAutoload() == name then
				lib:SetAutoload("")
				lib:Notify({ Title = "Autoload turned off", Duration = 3 })
			else
				lib:SetAutoload(name)
				lib:Notify({ Title = "Autoload set to " .. name, Content = "It loads every time the script starts", Type = "Success", Duration = 3 })
			end
			refreshList()
		end,
	})
	local code = cfg:AddInput({ Title = "Config code", Placeholder = "Paste a code to import it" })
	local copyBtn = cfg:AddButton({
		Title = "Copy code", Icon = "copy",
		Callback = function()
			local text, copied = lib:ExportConfig()
			if copied then
				lib:Notify({ Title = "Config code copied", Content = "Interface settings are not included", Icon = "copy", Duration = 3 })
			elseif text then
				code:Set(text, true)
				lib:Notify({ Title = "Copy the code from the box", Content = "This executor cannot copy text", Duration = 4 })
			end
		end,
	})
	copyBtn:AddButton({
		Title = "Import",
		Callback = function()
			local ok, err = lib:ImportConfig(code.Value)
			report(ok, err, "Imported the config", "Could not import")
			if ok then code:Set("", true) end
		end,
	})
	cfg:AddButton({
		Title = "Reset to defaults", Style = "Ghost", Confirm = "Click again to reset",
		Callback = function()
			lib:ResetConfig()
			lib:Notify({ Title = "Settings reset", Content = "Every option is back to its default", Duration = 3 })
			refreshList()
		end,
	})
	refreshList()

	-- Keys and overlays -------------------------------------------------------
	local prefs = lib.RememberInterface ~= false and lib.InterfacePrefs or {}
	local keys = tab:AddSection({ Title = "Keys and overlays", Icon = "keyboard", Column = 2 })
	local menuKey = type(prefs.MenuKey) == "string" and prefs.MenuKey ~= "None" and prefs.MenuKey or KeyName(self.ToggleKey)
	if menuKey ~= KeyName(self.ToggleKey) then win.ToggleKey = menuKey end
	keys:AddKeybind("Tessera_MenuKey", {
		Title = "Menu key", Description = "Shows and hides this window", Default = menuKey, HideFromList = true,
		ChangedCallback = function(key)
			if key ~= "None" then win.ToggleKey = key end
			lib:SaveInterface()
		end,
	})
	local function showKeybinds(v)
		lib:SetKeybindListVisibility(v)
		lib:SaveInterface()
	end
	local function showWatermark(v)
		if v and not lib.Watermark then
			lib:SetWatermark(win.Title .. "  {fps} fps  {ping} ms")
		end
		lib:SetWatermarkVisibility(v)
		lib:SaveInterface()
	end
	keys:AddToggle("Tessera_KeybindList", { Title = "Keybind list", Default = prefs.KeybindList == true, Callback = showKeybinds })
	keys:AddToggle("Tessera_Watermark", { Title = "Watermark", Default = prefs.Watermark == true, Callback = showWatermark })
	if prefs.KeybindList == true then lib:SetKeybindListVisibility(true) end
	if prefs.Watermark == true then showWatermark(true) end

	local session = tab:AddSection({ Title = "Session", Icon = "power", Column = 2 })
	session:AddButton({
		Title = "Unload interface", Style = "Danger", Confirm = "Click again to unload",
		Callback = function() lib:Unload() end,
	})
	return tab
end

------------------------------------------------------------------------
-- Touch toggle button
------------------------------------------------------------------------

function Library:_MobileButton(window, emblem)
	if self.MobileToggle then return end
	local b = Util.Create("TextButton", {
		Name = "Toggle", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(44, 44),
		Position = UDim2.fromOffset(16, (TopInset() + 12) / self.Scale), Theme = { BackgroundColor3 = "Accent" }, ZIndex = 45, Parent = self.Overlay,
	})
	Util.Corner(b, 10)
	Util.Stroke(b, "BorderStrong")
	Icons.new({ Parent = b, Icon = emblem, Size = 16, ColorKey = "AccentText", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 45 })
	b.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		local start = Util.Pointer(input)
		local startPos = b.Position
		local moved = false
		Util.Drag(input, function(pos)
			local d = (pos - start) / self.Scale
			if d.Magnitude > 6 then moved = true end
			if moved then
				b.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			end
		end, function()
			if not moved then window:Toggle() end
		end)
	end)
	self.MobileToggle = b
end

------------------------------------------------------------------------
-- Public helpers and unload
------------------------------------------------------------------------

-- theme: a name from GetThemes() or a table of colours (Color3 or hex) with an optional Name.
function Library:SetTheme(theme)
	Theme.Set(theme)
	self:_SyncThemeControls()
end

function Library:SetAccent(color)
	Theme.SetColor("Accent", color)
	self:_SyncThemeControls()
end

-- Keeps the settings tab in step with a theme change made anywhere else.
function Library:_SyncThemeControls(skip)
	local picker = self.Options.Tessera_Theme
	if picker and picker ~= skip and picker.Value ~= Theme.Name and table.find(Theme.Order, Theme.Name) then
		picker:Set(Theme.Name, true)
	end
	local accent = self.Options.Tessera_Accent
	if accent and accent ~= skip then accent:Set(Theme.Current.Accent, nil, true) end
	local swatches = self.Options.Tessera_AccentPresets
	if swatches and swatches ~= skip then swatches:Set(Theme.Current.Accent, true) end
	for i = 1, #Theme.Keys do
		local p = self.Options["Tessera_Color_" .. Theme.Keys[i]]
		if p and p ~= skip then p:Set(Theme.Current[Theme.Keys[i]], nil, true) end
	end
end

-- name: an Enum.Font name ("Gotham"), a name from Fonts.Choices or a font family path.
function Library:SetFont(name, mono)
	local sans = Fonts.Family(name, nil)
	if not sans then
		warn("[Tessera] unknown font " .. tostring(name))
		return
	end
	Fonts.SansName = name
	Fonts.Build(sans, mono and Fonts.Family(mono, Fonts.MonoFamily) or nil)
	Theme.Refresh()
	local picker = self.Options.Tessera_Font
	if picker and picker.Value ~= name and table.find(picker.Values, name) then picker:Set(name, true) end
end

-- 1 is the designed radius, 0 is square corners, 2 is twice as round.
function Library:SetRoundness(amount)
	self.Roundness = Util.Clamp(tonumber(amount) or 1, 0, 3)
	Theme.Refresh()
end
-- colors: any theme keys as Color3 or hex; missing keys come from Graphite.
function Library:AddTheme(name, colors)
	local t = {}
	for k, v in pairs(Theme.Presets.Graphite) do t[k] = v end
	for k, v in pairs(colors) do
		if type(v) == "string" then v = Util.FromHex(v) end
		if typeof(v) == "Color3" then t[k] = v end
	end
	Theme.Presets[name] = t
	if not table.find(Theme.Order, name) then Theme.Order[#Theme.Order + 1] = name end
	local picker = self.Options.Tessera_Theme
	if picker then picker:SetValues(Theme.Order) end
	return t
end
function Library:GetThemes() return Theme.Order end
function Library:CreateIcon(opts) return Icons.new(opts) end
function Library:RegisterIcon(name, art) Icons.Register(name, art) end
function Library:ResolveIcon(text) return Icons.Resolve(text) end
function Library:OnUnload(fn) self.UnloadCallbacks[#self.UnloadCallbacks + 1] = fn end

function Library:Unload()
	if self.Unloaded then return end
	self.Unloaded = true
	for i = 1, #self.UnloadCallbacks do
		local ok, err = pcall(self.UnloadCallbacks[i])
		if not ok then warn("[Tessera] unload callback error: " .. tostring(err)) end
	end
	for i = 1, #self.Connections do
		pcall(function() self.Connections[i]:Disconnect() end)
	end
	self.Connections = {}
	self:_HideTooltip()
	if self.Gui then self.Gui:Destroy() end
	self.Gui = nil
	self.Popups = {}
	self.Keybinds = {}
	self.DependencyBoxes = {}
	self.Refreshers = {}
	self.Windows = {}
	self.MainWindow = nil
	self.Overlay = nil
	self.ToastHolder = nil
	self.Toasts = {}
	self.TooltipFrame = nil
	self.TooltipLabel = nil
	self.Watermark = nil
	self.WatermarkConn = nil
	self.KeybindFrame = nil
	self.KeybindList = nil
	self.MobileToggle = nil
	self.Listening = nil
	self.OpenDialog = nil
	self.UnloadCallbacks = {}
	self.PendingFlags = {}
	self.ConfigPresets = {}
	self.ConfigPresetOrder = {}
	self._RefreshConfigList = nil
	self.AutoloadDone = false
	self.LoadedConfig = nil
	-- emptied in place: scripts keep references to these tables
	for _, t in ipairs({ self.Flags, self.Toggles, self.Options }) do
		for k in pairs(t) do t[k] = nil end
	end
	Theme.Registry = {}
	Icons.Live = {}
	Motion.Active = {}
end

-- Running the same script again replaces its old window instead of stacking a second one.
do
	local ok, env = pcall(function() return getgenv and getgenv() end)
	if ok and type(env) == "table" then
		local original = Library.CreateWindow
		Library.CreateWindow = function(self, opts)
			local title = opts and (opts.Title or opts.Name) or "Tessera"
			env.__TesseraWindows = env.__TesseraWindows or {}
			local old = env.__TesseraWindows[title]
			if old and old ~= self and old.Unload then
				pcall(function() old:Unload() end)
			end
			env.__TesseraWindows[title] = self
			return original(self, opts)
		end
	end
end

return Library
