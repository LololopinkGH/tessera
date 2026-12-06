------------------------------------------------------------------------
-- Element base
------------------------------------------------------------------------

local Element = {}
Element.__index = Element
local Types = {}

local function ElementClass(name)
	local c = setmetatable({}, { __index = Element })
	c.__index = c
	Types[name] = c
	return c
end

local Toggle = ElementClass("Toggle")
local Button = ElementClass("Button")
local Slider = ElementClass("Slider")
local Input = ElementClass("Input")
local Dropdown = ElementClass("Dropdown")
local Keybind = ElementClass("Keybind")
local ColorPicker = ElementClass("ColorPicker")
local Label = ElementClass("Label")
local Paragraph = ElementClass("Paragraph")
local Progress = ElementClass("Progress")
local Swatches = ElementClass("Swatches")
local ItemSlots = ElementClass("ItemSlots")

Library.Elements = Types
Library.DependencyBoxes = {}
Library.Keybinds = {}
Library.PendingFlags = {} -- config values for flags whose elements do not exist yet

function Element.new(kind, container, flag, opts)
	local e = setmetatable({}, Types[kind] or Element)
	e.Type = kind
	e.Container = container
	e.Tab = container.Tab
	e.Window = container.Window
	e.Flag = flag
	e.Options = opts
	e.Title = Util.Title(opts)
	e.Description = opts.Description or opts.Desc
	e.Callback = opts.Callback
	e.Listeners = {}
	e.Visible = opts.Visible ~= false
	e.Disabled = opts.Disabled == true
	e.Save = flag ~= nil and opts.Save ~= false and opts.NoSave ~= true
	local section = container.Section
	if section then
		section.ItemCount = (section.ItemCount or 0) + 1
	end
	return e
end

function Element:_Register(searchText)
	if self.Flag then
		Library.Flags[self.Flag] = self
		if self.Type == "Toggle" then
			Library.Toggles[self.Flag] = self
		else
			Library.Options[self.Flag] = self
		end
		-- remembered for Library:ResetConfig
		if self.Serialize then self.DefaultValue = self:Serialize() end
	end
	if self.Tab and self.Row then
		local items = self.Tab.SearchItems
		items[#items + 1] = {
			Element = self,
			Text = string.lower(searchText or ((self.Title or "") .. " " .. (self.Description or ""))),
			Section = self.Container.Section,
			Match = true,
		}
	end
	if self.Row and self.Options.Tooltip and Library._Tooltip then
		Library:_Tooltip(self.Row, self.Options.Tooltip)
	end
	if self.Row and not self.Visible then
		self.Row.Visible = false
	end
	if self.Refresh then
		local el = self
		self._Refresher = function() el:Refresh(true) end
		Library.Refreshers[#Library.Refreshers + 1] = self._Refresher
	end
	if self.Owner then
		local list = self.Owner.Addons or {}
		list[#list + 1] = self
		self.Owner.Addons = list
		if self.Owner.Disabled then self.Disabled = true end
	end
	if self.Disabled then self:SetDisabled(true) end
	-- a config loaded before this element existed (autoload, or a script that yields) still applies
	local pending = self.Flag and Library.PendingFlags[self.Flag]
	if pending ~= nil and self.Save and self.Deserialize then
		Library.PendingFlags[self.Flag] = nil
		local ok, err = pcall(self.Deserialize, self, pending)
		if not ok then warn("[Tessera] could not load " .. self.Flag .. ": " .. tostring(err)) end
	end
end

function Element:_Emit(...)
	Util.Fire(self.Callback, ...)
	for i = 1, #self.Listeners do
		Util.Fire(self.Listeners[i], ...)
	end
	Library:_FlagChanged(self)
end

function Element:OnChanged(fn)
	self.Listeners[#self.Listeners + 1] = fn
	return self
end

function Element:Get()
	return self.Value
end

function Element:SetValue(...)
	return self:Set(...)
end

function Element:SetVisible(visible)
	self.Visible = visible
	if not self.Row then return end
	local q = self.Window and self.Window.SearchQuery or ""
	if q ~= "" and self.Tab then
		self.Tab:ApplyFilter(q)
	else
		self.Row.Visible = visible
	end
end

function Element:SetTitle(text)
	self.Title = text
	if self.TitleLabel then self.TitleLabel.Text = text end
end
Element.SetText = Element.SetTitle

function Element:SetDescription(text)
	self.Description = text
	if self.DescLabel then
		self.DescLabel.Text = text or ""
		self.DescLabel.Visible = text ~= nil and text ~= ""
	end
end

-- Disabled elements fade their text and ignore input. Colours are left alone, so a
-- red Danger button or a custom label colour comes back unchanged.
function Element:SetDisabled(disabled)
	self.Disabled = disabled == true
	local fade = self.Disabled and 0.5 or 0
	local labels = { self.TitleLabel, self.DescLabel, self.ValueBox, self.Display, self.ContentLabel }
	for i = 1, 5 do
		if labels[i] then Motion.Tween(labels[i], { TextTransparency = fade }, Motion.Fast) end
	end
	-- text boxes stop taking typing (Toggle.Box is a Frame, so check the class)
	local boxes = { self.ValueBox, self.Box }
	for i = 1, 2 do
		local b = boxes[i]
		if b and b:IsA("TextBox") then
			b.TextEditable = not self.Disabled
			if b ~= self.ValueBox then Motion.Tween(b, { TextTransparency = fade }, Motion.Fast) end
			if self.Disabled and b:IsFocused() then b:ReleaseFocus() end
		end
	end
	for i = 1, #(self.Subs or {}) do
		self.Subs[i]:SetDisabled(disabled)
	end
	for i = 1, #(self.Addons or {}) do
		self.Addons[i]:SetDisabled(disabled)
	end
	if self.Refresh then self:Refresh() end
end

local function removeFrom(list, value)
	for i = #list, 1, -1 do
		if list[i] == value then table.remove(list, i) end
	end
end

function Element:Destroy()
	for i = #(self.Addons or {}), 1, -1 do
		self.Addons[i]:Destroy()
	end
	if self.Flag and Library.Flags[self.Flag] == self then
		Library.Flags[self.Flag] = nil
		Library.Toggles[self.Flag] = nil
		Library.Options[self.Flag] = nil
	end
	if self.Tab then
		local items = self.Tab.SearchItems
		for i = #items, 1, -1 do
			if items[i].Element == self then table.remove(items, i) end
		end
	end
	removeFrom(Library.Keybinds, self)
	for i = 1, #(self.Conns or {}) do
		self.Conns[i]:Disconnect()
		removeFrom(Library.Connections, self.Conns[i])
	end
	if self._Refresher then removeFrom(Library.Refreshers, self._Refresher) end
	if Library.Listening == self then Library.Listening = nil end
	if self.Popup and self.Popup.Open then self.Popup:Close() end
	local parts = { self.Row, self.Control, self.Cap, self.Swatch }
	for i = 1, 4 do
		if parts[i] then parts[i]:Destroy() end
	end
	self.Destroyed = true
	Theme.Prune()
	Library:_FlagChanged(self)
end

function Library:_FlagChanged(el)
	for i = 1, #self.DependencyBoxes do
		self.DependencyBoxes[i]:Update()
	end
	if self._UpdateKeybinds and el and (el.Type == "Keybind" or el.Type == "Toggle") then
		self:_UpdateKeybinds()
	end
end

------------------------------------------------------------------------
-- Row helpers
------------------------------------------------------------------------

function Container:_Order()
	self.OrderCount = (self.OrderCount or 0) + 1
	return self.OrderCount
end

-- Title and description on the left, controls on the right.
function Container:_Row(e, clickable)
	local row = Util.Create(clickable and "TextButton" or "Frame", {
		Name = e.Type, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	if clickable then
		row.Text = ""
		row.AutoButtonColor = false
	end
	Util.Padding(row, 8, 0, 8, 0)
	Util.List(row, 10, true, nil, Enum.VerticalAlignment.Center)
	local text = Util.Create("Frame", { Name = "Text", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = row })
	Util.List(text, 2)
	e.TitleLabel = Util.Label({ Name = "Title", Text = e.Title, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, Parent = text })
	e.DescLabel = Util.Label({
		Name = "Description", Text = e.Description or "", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextSecondary" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2,
		Visible = e.Description ~= nil and e.Description ~= "", Parent = text,
	})
	local right = Util.Create("Frame", { Name = "Right", BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, Parent = row })
	Util.List(right, 8, true, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	if Util.Fill(text) then
		text.Size = UDim2.new(0, 0, 0, 0)
	else
		local function fit()
			local lead = e.Icon and 26 or 0
			text.Size = UDim2.new(1, -(right.AbsoluteSize.X / Library.Scale + 10 + lead), 0, 0)
		end
		right:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
	end
	if e.Options.Icon then
		local iconName = e.Options.Icon
		if iconName == true or iconName == "auto" then iconName = Icons.Resolve(e.Title) end
		e.Icon = Icons.new({ Parent = row, Icon = iconName, Size = 16, Style = e.Options.IconStyle or "Mono", ColorKey = "TextSecondary", LayoutOrder = 1 })
	end
	e.Row = row
	e.TextFrame = text
	e.Right = right
	return row, text, right
end

-- Title on top, a full-width control underneath.
function Container:_Stack(e, valueWidth)
	local row = Util.Create("Frame", {
		Name = e.Type, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	Util.Padding(row, 6, 0, 8, 0)
	Util.List(row, 6)
	local top = Util.Create("Frame", { Name = "Top", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1, Parent = row })
	local w = valueWidth or 0
	local x = 0
	if e.Options.Icon then
		local iconName = e.Options.Icon
		if iconName == true or iconName == "auto" then iconName = Icons.Resolve(e.Title) end
		e.Icon = Icons.new({ Parent = top, Icon = iconName, Size = 16, Style = e.Options.IconStyle or "Mono", ColorKey = "TextSecondary", Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) })
		x = 24
	end
	e.TitleLabel = Util.Label({ Name = "Title", Text = e.Title, TextSize = 13, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -w - x, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })
	e.DescLabel = Util.Label({
		Name = "Description", Text = e.Description or "", TextSize = 12, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextSecondary" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2,
		Visible = e.Description ~= nil and e.Description ~= "", Parent = row,
	})
	e.Row = row
	e.Top = top
	return row, top
end

local function Field(parent, height, order)
	local f = Util.Create("Frame", { Name = "Field", Size = UDim2.new(1, 0, 0, height or 30), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = order or 3, Parent = parent })
	Util.Corner(f, 6)
	local stroke = Util.Stroke(f, "Border")
	return f, stroke
end

------------------------------------------------------------------------
-- Toggle
------------------------------------------------------------------------

function Container:AddToggle(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Toggle", self, flag, opts)
	e.Value = opts.Default == true or opts.CurrentValue == true or opts.Value == true
	e.Style = opts.Style or (opts.Checkbox and "Checkbox") or Library.ToggleStyle or "Switch"
	local row, text, right = self:_Row(e, true)
	if e.Style == "Checkbox" then
		local box = Util.Create("Frame", { Name = "Checkbox", Size = UDim2.fromOffset(18, 18), LayoutOrder = 10, Theme = { BackgroundColor3 = "Control" }, Parent = right })
		Util.Corner(box, 4)
		e.BoxStroke = Util.Stroke(box, "BorderStrong")
		e.Check = Icons.new({ Parent = box, Icon = "check", Size = 16, Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ColorKey = "AccentText" })
		e.CheckScale = Util.Create("UIScale", { Parent = e.Check.Frame })
		e.Box = box
	else
		local track = Util.Create("Frame", { Name = "Switch", Size = UDim2.fromOffset(32, 18), LayoutOrder = 10, Theme = { BackgroundColor3 = "Control" }, Parent = right })
		Util.Corner(track, 5)
		e.TrackStroke = Util.Stroke(track, "BorderStrong")
		e.Knob = Util.Create("Frame", { Name = "Knob", Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Theme = { BackgroundColor3 = "TextSecondary" }, Parent = track })
		Util.Corner(e.Knob, 3)
		e.Track = track
	end
	row.MouseButton1Click:Connect(function()
		if not e.Disabled then e:Set(not e.Value) end
	end)
	row.MouseEnter:Connect(function() e.Hover = true e:Refresh() end)
	row.MouseLeave:Connect(function() e.Hover = false e:Refresh() end)
	e:Refresh(true)
	e:_Register()
	return e
end
Container.AddCheckbox = function(self, flag, opts)
	flag, opts = Util.Opts(flag, opts)
	opts.Style = "Checkbox"
	return self:AddToggle(flag, opts)
end
Container.CreateToggle = Container.AddToggle

function Toggle:Refresh(instant)
	local d = instant and 0 or Motion.Base
	local on = self.Value
	local idle = self.Hover and not self.Disabled and "ControlHover" or "Control"
	if self.Track then
		Theme.Tween(self.Track, { BackgroundColor3 = on and "Accent" or idle }, d)
		Theme.Tween(self.TrackStroke, { Color = on and "Accent" or "BorderStrong" }, d)
		Theme.Tween(self.Knob, { BackgroundColor3 = on and "AccentText" or "TextSecondary" }, d)
		Motion.Tween(self.Knob, { Position = on and UDim2.new(0, 17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, d)
	else
		Theme.Tween(self.Box, { BackgroundColor3 = on and "Accent" or idle }, d)
		Theme.Tween(self.BoxStroke, { Color = on and "Accent" or "BorderStrong" }, d)
		self.Check:SetVisible(on)
		if on and not instant then
			self.CheckScale.Scale = 0.6
			Motion.Tween(self.CheckScale, { Scale = 1 }, Motion.Base)
		end
	end
	if self.Icon then
		self.Icon:SetColorKey(on and "Text" or "TextSecondary")
	end
end

function Toggle:Set(value, silent)
	value = value == true
	if value == self.Value then return end
	self.Value = value
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(value)
	end
end

function Toggle:Serialize() return self.Value end
function Toggle:Deserialize(v)
	if type(v) == "boolean" then self:Set(v) end
end

------------------------------------------------------------------------
-- Button
------------------------------------------------------------------------

local ButtonStyles = {
	Secondary = { Bg = "Control", Hover = "ControlHover", Text = "Text", Stroke = "Border" },
	Primary = { Bg = "Accent", Hover = "Accent", Text = "AccentText", Stroke = "Accent" },
	Danger = { Bg = "Control", Hover = "ControlHover", Text = "Danger", Stroke = "Border" },
	Ghost = { Bg = "Surface", Hover = "Control", Text = "TextSecondary", Stroke = "Surface" },
}

local function MakeButton(e, parent, opts)
	local style = ButtonStyles[opts.Style or opts.Variant or "Secondary"] or ButtonStyles.Secondary
	local b = Util.Create("TextButton", {
		Name = "Button", Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0),
		Theme = { BackgroundColor3 = style.Bg }, Parent = parent,
	})
	Util.Corner(b, 6)
	local stroke = Util.Stroke(b, style.Stroke)
	local scale = Util.Create("UIScale", { Parent = b })
	local inner = Util.Create("Frame", { Name = "Inner", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = b })
	Util.List(inner, 8, true, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local icon
	if opts.Icon then
		local iconName = opts.Icon
		if iconName == true or iconName == "auto" then iconName = Icons.Resolve(Util.Title(opts)) end
		icon = Icons.new({ Parent = inner, Icon = iconName, Size = 16, Style = opts.IconStyle or "Mono", ColorKey = style.Text, LayoutOrder = 1 })
	end
	local label = Util.Label({
		Text = Util.Title(opts, "Button"), TextSize = 13, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = style.Text }, LayoutOrder = 2, Parent = inner,
	})
	local hovering = false
	b.MouseEnter:Connect(function()
		hovering = true
		if style.Bg == "Accent" then
			Motion.Tween(b, { BackgroundTransparency = 0.12 }, Motion.Fast)
		else
			Theme.Tween(b, { BackgroundColor3 = style.Hover }, Motion.Fast)
		end
		if opts.Style == "Danger" then Theme.Tween(stroke, { Color = "Danger" }, Motion.Fast) end
	end)
	b.MouseLeave:Connect(function()
		hovering = false
		Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast)
		Theme.Tween(b, { BackgroundColor3 = style.Bg }, Motion.Fast)
		Theme.Tween(stroke, { Color = style.Stroke }, Motion.Fast)
		Motion.Tween(scale, { Scale = 1 }, Motion.Fast)
	end)
	b.MouseButton1Down:Connect(function()
		Motion.Tween(scale, { Scale = 0.97 }, Motion.Fast)
	end)
	b.MouseButton1Up:Connect(function()
		Motion.Tween(scale, { Scale = 1 }, Motion.Fast)
	end)
	local armed = false
	b.MouseButton1Click:Connect(function()
		if e.Disabled then return end
		if opts.DoubleClick or opts.Confirm then
			if not armed then
				armed = true
				local original = label.Text
				label.Text = type(opts.Confirm) == "string" and opts.Confirm or "Click again to confirm"
				task.delay(2, function()
					if armed then
						armed = false
						label.Text = original
					end
				end)
				return
			end
			armed = false
			label.Text = Util.Title(opts, "Button")
		end
		Util.Fire(opts.Callback or opts.Func)
		if e.Listeners then
			for i = 1, #e.Listeners do Util.Fire(e.Listeners[i]) end
		end
	end)
	return b, label, icon
end

function Container:AddButton(opts, callback)
	if type(opts) == "string" then opts = { Title = opts, Callback = callback } end
	opts = opts or {}
	local e = Element.new("Button", self, nil, opts)
	if e.Description and e.Description ~= "" then
		-- A row that acts as a button: text on the left, a chevron on the right.
		local row, text, right = self:_Row(e, true)
		Icons.new({ Parent = right, Icon = "chevron_right", Size = 16, ColorKey = "TextMuted", LayoutOrder = 10 })
		Util.Corner(row, 6)
		Theme.Bind(row, { BackgroundColor3 = "Control" })
		row.MouseEnter:Connect(function() Motion.Tween(row, { BackgroundTransparency = 0.4 }, Motion.Fast) end)
		row.MouseLeave:Connect(function() Motion.Tween(row, { BackgroundTransparency = 1 }, Motion.Fast) end)
		row.MouseButton1Click:Connect(function()
			if not e.Disabled then
				Util.Fire(opts.Callback or opts.Func)
				for i = 1, #e.Listeners do Util.Fire(e.Listeners[i]) end
			end
		end)
		e:_Register()
		return e
	end
	local row = Util.Create("Frame", {
		Name = "Button", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	Util.Padding(row, 4, 0, 4, 0)
	local list = Util.List(row, 8, true)
	pcall(function() list.HorizontalFlex = Enum.UIFlexAlignment.Fill end)
	e.Row = row
	e.Buttons = {}
	local holder = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), LayoutOrder = 1, Parent = row })
	local b, label = MakeButton(e, holder, opts)
	e.Control = b
	e.TitleLabel = label
	e.Buttons[1] = holder
	e:_Register()
	return e
end
Container.CreateButton = Container.AddButton

-- Linoria style: another button on the same row.
function Button:AddButton(opts, callback)
	if type(opts) == "string" then opts = { Title = opts, Callback = callback } end
	if not self.Buttons then return self end
	local holder = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), LayoutOrder = #self.Buttons + 1, Parent = self.Row })
	self.Buttons[#self.Buttons + 1] = holder
	local n = #self.Buttons
	for i = 1, n do
		self.Buttons[i].Size = UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0)
	end
	local sub = setmetatable({ Type = "Button", Options = opts, Listeners = {}, Container = self.Container, Tab = self.Tab, Window = self.Window }, Button)
	local b, label = MakeButton(sub, holder, opts)
	sub.Control = holder
	sub.TitleLabel = label
	self.Subs = self.Subs or {}
	self.Subs[#self.Subs + 1] = sub
	if opts.Disabled or self.Disabled then sub:SetDisabled(true) end
	return sub
end

function Button:Fire()
	Util.Fire(self.Options.Callback or self.Options.Func)
end

------------------------------------------------------------------------
-- Slider
------------------------------------------------------------------------

function Container:AddSlider(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Slider", self, flag, opts)
	local range = opts.Range
	e.Min = opts.Min or (range and range[1]) or 0
	e.Max = opts.Max or (range and range[2]) or 100
	if e.Max <= e.Min then e.Max = e.Min + 1 end
	e.Step = opts.Increment or opts.Step or (opts.Rounding and 10 ^ (-opts.Rounding)) or 1
	-- 2.5 steps need one decimal; so does a Min of 0.5 with whole steps
	e.Decimals = opts.Rounding or math.max(Util.Decimals(e.Step), Util.Decimals(e.Min))
	e.Prefix = opts.Prefix or ""
	e.Suffix = opts.Suffix or ""
	if e.Suffix ~= "" and string.sub(e.Suffix, 1, 1) ~= " " and string.match(e.Suffix, "^%a") and #e.Suffix > 1 then
		e.Suffix = " " .. e.Suffix
	end
	local row, top = self:_Stack(e, 72)
	local valueBox = Util.Create("TextBox", {
		Name = "Value", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 72, 1, 0), Text = "", ClearTextOnFocus = false, TextSize = 12, FontFace = Fonts.Mono,
		TextXAlignment = Enum.TextXAlignment.Right, Theme = { TextColor3 = "TextSecondary" }, Parent = top,
	})
	e.ValueBox = valueBox
	local hit = Util.Create("TextButton", { Name = "Track", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 3, Parent = row })
	local rail = Util.Create("Frame", { Name = "Rail", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.new(1, -12, 0, 4), Theme = { BackgroundColor3 = "Control" }, Parent = hit })
	Util.Corner(rail, 2)
	e.Fill = Util.Create("Frame", { Name = "Fill", Size = UDim2.new(0, 0, 1, 0), Theme = { BackgroundColor3 = "Accent" }, Parent = rail })
	Util.Corner(e.Fill, 2)
	e.Thumb = Util.Create("Frame", { Name = "Thumb", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(12, 12), Theme = { BackgroundColor3 = "Text" }, Parent = rail })
	Util.Corner(e.Thumb, 3)
	e.ThumbScale = Util.Create("UIScale", { Parent = e.Thumb })
	e.Rail = rail
	e.Value = e:_Clamp(opts.Default or opts.CurrentValue or opts.Value or e.Min)

	hit.InputBegan:Connect(function(input)
		if not Util.IsPress(input) or e.Disabled then return end
		e.Dragging = true
		Motion.Tween(e.ThumbScale, { Scale = 1.2 }, Motion.Fast)
		Util.Drag(input, function(pos)
			local x0, w = rail.AbsolutePosition.X, rail.AbsoluteSize.X
			local alpha = Util.Clamp((pos.X - x0) / math.max(w, 1), 0, 1)
			e:Set(e.Min + alpha * (e.Max - e.Min))
		end, function()
			e.Dragging = false
			Motion.Tween(e.ThumbScale, { Scale = 1 }, Motion.Fast)
			if opts.Finished or opts.OnRelease then
				Util.Fire(opts.Finished or opts.OnRelease, e.Value)
			end
		end)
	end)
	hit.MouseEnter:Connect(function() Theme.Tween(rail, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
	hit.MouseLeave:Connect(function() Theme.Tween(rail, { BackgroundColor3 = "Control" }, Motion.Fast) end)
	valueBox.Focused:Connect(function()
		valueBox.Text = tostring(e.Value)
	end)
	valueBox.FocusLost:Connect(function()
		local n = tonumber((string.gsub(valueBox.Text, "[^%d%.%-]", "")))
		if n and not e.Disabled then
			e:Set(n)
			if opts.Finished or opts.OnRelease then
				Util.Fire(opts.Finished or opts.OnRelease, e.Value)
			end
		end
		e:Refresh(true)
	end)
	e:Refresh(true)
	e:_Register()
	return e
end
Container.CreateSlider = Container.AddSlider

function Slider:_Clamp(v)
	v = tonumber(v) or self.Min
	v = Util.Clamp(Util.Round(v - self.Min, self.Step) + self.Min, self.Min, self.Max)
	return tonumber(string.format("%." .. self.Decimals .. "f", v))
end

function Slider:Format(v)
	return self.Prefix .. string.format("%." .. self.Decimals .. "f", v or self.Value) .. self.Suffix
end

function Slider:Refresh(instant)
	local alpha = (self.Value - self.Min) / (self.Max - self.Min)
	local d = (instant or self.Dragging) and 0 or Motion.Base
	Motion.Tween(self.Fill, { Size = UDim2.new(alpha, 0, 1, 0) }, d)
	Motion.Tween(self.Thumb, { Position = UDim2.new(alpha, 0, 0.5, 0) }, d)
	if not self.ValueBox:IsFocused() then
		self.ValueBox.Text = self:Format()
	end
end

function Slider:Set(value, silent)
	value = self:_Clamp(value)
	if value == self.Value then return end
	self.Value = value
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(value)
	end
end

function Slider:SetMin(v) self.Min = v self:Set(self.Value) self:Refresh(true) end
function Slider:SetMax(v) self.Max = v self:Set(self.Value) self:Refresh(true) end
function Slider:Serialize() return self.Value end
function Slider:Deserialize(v)
	if type(v) ~= "number" then return end
	self:Set(v)
	-- a loaded value counts as committed, like letting go of the thumb
	local done = self.Options.Finished or self.Options.OnRelease
	if done then Util.Fire(done, self.Value) end
end

------------------------------------------------------------------------
-- Input
------------------------------------------------------------------------

function Container:AddInput(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Input", self, flag, opts)
	e.Value = tostring(opts.Default or opts.Value or opts.CurrentValue or "")
	e.Numeric = opts.Numeric == true
	e.Finished = opts.Finished == true or opts.Enter == true
	e.MaxLength = opts.MaxLength
	local row = self:_Stack(e)
	local field, stroke = Field(row, 30, 3)
	local box = Util.Create("TextBox", {
		Name = "Box", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0),
		Text = e.Value, PlaceholderText = opts.Placeholder or opts.PlaceholderText or "", ClearTextOnFocus = opts.ClearTextOnFocus == true,
		TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13, FontFace = e.Numeric and Fonts.Mono or Fonts.Regular,
		TextTruncate = Enum.TextTruncate.AtEnd, Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" }, Parent = field,
	})
	e.Box = box
	e.Control = field
	box.Focused:Connect(function() Theme.Tween(stroke, { Color = "Accent" }, Motion.Fast) end)
	box.FocusLost:Connect(function(enter)
		Theme.Tween(stroke, { Color = "Border" }, Motion.Fast)
		if e.Disabled then
			box.Text = e.Value
			return
		end
		if e.Finished then
			if enter then e:Set(box.Text, false, true) end
		elseif box.Text ~= e.Value then
			e:Set(box.Text)
		end
		if opts.RemoveTextAfterFocusLost then box.Text = "" end
	end)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local t = box.Text
		if e.Numeric then
			local clean = string.gsub(t, "[^%d%.%-]", "")
			if clean ~= t then box.Text = clean return end
		end
		if e.MaxLength and #t > e.MaxLength then
			box.Text = string.sub(t, 1, e.MaxLength)
			return
		end
		if not e.Finished and box:IsFocused() then
			e:Set(t)
		end
	end)
	e:_Register()
	return e
end
Container.AddTextbox = Container.AddInput
Container.CreateInput = Container.AddInput

function Input:Set(text, silent, force)
	text = tostring(text or "")
	if text == self.Value and not force then return end
	self.Value = text
	if self.Box.Text ~= text then self.Box.Text = text end
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Numeric and (tonumber(text) or 0) or text)
	end
end

function Input:Serialize() return self.Value end
function Input:Deserialize(v)
	if v ~= nil then self:Set(tostring(v)) end
end

------------------------------------------------------------------------
-- Dropdown
------------------------------------------------------------------------

function Container:AddDropdown(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Dropdown", self, flag, opts)
	e.Multi = opts.Multi == true or opts.MultipleOptions == true
	e.AllowNull = opts.AllowNull == true or opts.AllowNone == true or e.Multi
	e.SpecialType = opts.SpecialType
	e.Values = opts.Values or opts.Options or opts.List or {}
	e.Placeholder = opts.Placeholder or "Select"
	e.Value = e.Multi and {} or nil
	local row = self:_Stack(e)
	local field, stroke = Field(row, 30, 3)
	local hit = Util.Create("TextButton", { Name = "Hit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = field })
	e.Display = Util.Label({ Text = "", TextSize = 13, FontFace = Fonts.Regular, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = field })
	e.Chevron = Icons.new({ Parent = field, Icon = "chevron_down", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), ColorKey = "TextMuted" })
	e.Field = field
	e.Stroke = stroke
	e.Control = field
	hit.MouseEnter:Connect(function() Theme.Tween(field, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
	hit.MouseLeave:Connect(function() Theme.Tween(field, { BackgroundColor3 = "Control" }, Motion.Fast) end)
	hit.MouseButton1Click:Connect(function()
		if e.Disabled then return end
		if e.Popup and e.Popup.Open then
			e.Popup:Close()
		else
			e:Open()
		end
	end)

	if e.SpecialType == "Player" then
		local function refreshPlayers()
			local names = {}
			local list = Players:GetPlayers()
			for i = 1, #list do
				if list[i] ~= LocalPlayer or opts.IncludeLocal then
					names[#names + 1] = list[i].Name
				end
			end
			table.sort(names)
			e:SetValues(names)
		end
		refreshPlayers()
		e.Conns = {
			Util.Connect(Players.PlayerAdded, refreshPlayers),
			Util.Connect(Players.PlayerRemoving, function()
				task.defer(function()
					if not e.Destroyed then refreshPlayers() end
				end)
			end),
		}
	elseif e.SpecialType == "Team" then
		local names = {}
		local teams = GetService("Teams"):GetTeams()
		for i = 1, #teams do names[#names + 1] = teams[i].Name end
		e.Values = names
	end

	local default = opts.Default or opts.CurrentOption or opts.Value
	if default ~= nil then
		if e.Multi then
			if type(default) ~= "table" then default = { default } end
			for i = 1, #default do
				local v = default[i]
				if type(v) == "number" then v = e.Values[v] end
				if v ~= nil then e.Value[v] = true end
			end
			for k, v in pairs(default) do
				if type(k) == "string" and v == true then e.Value[k] = true end
			end
		else
			if type(default) == "table" then default = default[1] end
			if type(default) == "number" and e.Values[default] ~= nil then default = e.Values[default] end
			e.Value = default
		end
	elseif not e.AllowNull and not e.Multi then
		e.Value = e.Values[1]
	end
	e:Refresh(true)
	local search = {}
	for i = 1, #e.Values do search[#search + 1] = tostring(e.Values[i]) end
	e:_Register(string.lower(e.Title .. " " .. (e.Description or "") .. " " .. table.concat(search, " ")))
	return e
end
Container.CreateDropdown = Container.AddDropdown

function Dropdown:IsSelected(v)
	if self.Multi then return self.Value[v] == true end
	return self.Value == v
end

function Dropdown:GetText()
	if self.Multi then
		local parts = {}
		for i = 1, #self.Values do
			if self.Value[self.Values[i]] then parts[#parts + 1] = tostring(self.Values[i]) end
		end
		for k, on in pairs(self.Value) do
			if on and not table.find(self.Values, k) then parts[#parts + 1] = tostring(k) end
		end
		return table.concat(parts, ", ")
	end
	if self.Value == nil then return "" end
	return tostring(self.Value)
end

-- Dropdown:Refresh({ ... }) replaces the values, as in Rayfield.
function Dropdown:Refresh(instant)
	if type(instant) == "table" then
		return self:SetValues(instant)
	end
	local text = self:GetText()
	self.Display.Text = text ~= "" and text or self.Placeholder
	Theme.Bind(self.Display, { TextColor3 = text ~= "" and "Text" or "TextMuted" })
	if self.Items then
		for v, item in pairs(self.Items) do
			local on = self:IsSelected(v)
			Theme.Bind(item.Label, { TextColor3 = on and "Text" or "TextSecondary" })
			item.Check:SetVisible(on)
		end
	end
end

function Dropdown:Open()
	local lib = Library
	local field = self.Field
	local width = field.AbsoluteSize.X / lib.Scale
	local popup = lib:_Popup(field, width, "Left")
	self.Popup = popup
	self.Chevron:SetIcon("chevron_up")
	Theme.Tween(self.Stroke, { Color = "Accent" }, Motion.Fast)
	local el = self
	popup.OnClose = function()
		el.Items = nil
		el.Chevron:SetIcon("chevron_down")
		Theme.Tween(el.Stroke, { Color = "Border" }, Motion.Fast)
	end
	local body = popup.Body
	local useSearch = self.Options.Searchable ~= false and (#self.Values > 8 or self.Options.Searchable == true or self.Options.Search == true)
	local top = 4
	local searchBox
	if useSearch then
		local sf = Util.Create("Frame", { Name = "Search", Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 28), Theme = { BackgroundColor3 = "Control" }, Parent = body })
		Util.Corner(sf, 5)
		Icons.new({ Parent = sf, Icon = "search", Size = 16, Position = UDim2.new(0, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ColorKey = "TextMuted" })
		searchBox = Util.Create("TextBox", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), Text = "", PlaceholderText = "Search",
			ClearTextOnFocus = false, TextSize = 13, FontFace = Fonts.Regular, TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text", PlaceholderColor3 = "TextMuted" }, Parent = sf,
		})
		top = 36
	end
	local itemH, gap = 28, 2
	local visibleCount = math.max(1, math.min(#self.Values, self.Options.MaxVisible or 7))
	local listH = visibleCount * (itemH + gap) - gap + 8
	local list = Util.Create("ScrollingFrame", {
		Name = "List", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, top - 4), Size = UDim2.new(1, 0, 0, listH),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y, Theme = { ScrollBarImageColor3 = "BorderStrong" }, Parent = body,
	})
	Util.Padding(list, 4, 4, 4, 4)
	Util.List(list, gap)
	self.Items = {}
	if #self.Values == 0 then
		Util.Label({ Text = "Nothing to pick", TextSize = 13, FontFace = Fonts.Regular, Theme = { TextColor3 = "TextMuted" }, Size = UDim2.new(1, 0, 0, itemH), Position = UDim2.fromOffset(8, 0), Parent = list })
	end
	for i = 1, #self.Values do
		local v = self.Values[i]
		local b = Util.Create("TextButton", {
			Name = tostring(v), Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, itemH), BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "ControlHover" }, LayoutOrder = i, Parent = list,
		})
		Util.Corner(b, 5)
		local label = Util.Label({ Text = tostring(v), TextSize = 13, FontFace = Fonts.Regular, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
		local check = Icons.new({ Parent = b, Icon = "check", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), ColorKey = "Accent" })
		self.Items[v] = { Button = b, Label = label, Check = check, Text = string.lower(tostring(v)) }
		b.MouseEnter:Connect(function() Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Motion.Tween(b, { BackgroundTransparency = 1 }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			if el.Multi then
				el.Value[v] = not el.Value[v] or nil
				el:Refresh()
				el:_Emit(el.Value)
			else
				if el.Value == v and el.AllowNull then
					el:Set(nil)
				else
					el:Set(v)
				end
				popup:Close()
			end
		end)
	end
	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = string.lower(searchBox.Text)
			for _, item in pairs(el.Items or {}) do
				item.Button.Visible = q == "" or string.find(item.Text, q, 1, true) ~= nil
			end
		end)
	end
	self:Refresh(true)
	popup:Place(top - 4 + listH + 2)
	popup:Show()
	if searchBox and not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) then
		task.defer(function() searchBox:CaptureFocus() end)
	end
end

function Dropdown:Set(value, silent)
	if self.Multi then
		local set = {}
		if type(value) == "table" then
			for k, v in pairs(value) do
				if type(k) == "number" then set[v] = true elseif v == true then set[k] = true end
			end
		elseif value ~= nil then
			set[value] = true
		end
		self.Value = set
	else
		if type(value) == "table" then value = value[1] end
		if value == nil and not self.AllowNull then return end
		if value == self.Value then return end
		self.Value = value
	end
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Value)
	end
end

function Dropdown:SetValues(values)
	self.Values = values or {}
	local changed = false
	if self.Multi then
		for k in pairs(self.Value) do
			if not table.find(self.Values, k) then
				self.Value[k] = nil
				changed = true
			end
		end
	elseif self.Value ~= nil and not table.find(self.Values, self.Value) then
		if self.AllowNull then
			self.Value = nil
		else
			self.Value = self.Values[1]
		end
		changed = true
	end
	if self.Popup and self.Popup.Open then
		self.Popup:Close()
	end
	self:Refresh()
	-- the selection went away (a player left, say), so tell the callback
	if changed then self:_Emit(self.Value) end
end

function Dropdown:AddValue(v)
	local copy = {}
	for i = 1, #self.Values do copy[i] = self.Values[i] end
	copy[#copy + 1] = v
	self:SetValues(copy)
end

function Dropdown:RemoveValue(v)
	local copy = {}
	for i = 1, #self.Values do
		if self.Values[i] ~= v then copy[#copy + 1] = self.Values[i] end
	end
	self:SetValues(copy)
end

function Dropdown:Serialize()
	if self.Multi then
		local out = {}
		for k, on in pairs(self.Value) do
			if on then out[#out + 1] = k end
		end
		return out
	end
	return self.Value
end

function Dropdown:Deserialize(v)
	self:Set(v)
end

------------------------------------------------------------------------
-- Keybind
------------------------------------------------------------------------

local KeyNames = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backspace = "Back", CapsLock = "Caps",
	Escape = "Esc", Insert = "Ins", Delete = "Del", PageUp = "PgUp", PageDown = "PgDn",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
	Backquote = "`", Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]", Semicolon = ";",
	Quote = "'", Comma = ",", Period = ".", Slash = "/", BackSlash = "\\", None = "None",
}

local function KeyName(key)
	if typeof(key) == "EnumItem" then key = key.Name end
	key = tostring(key or "None")
	if key == "MouseButton1" then key = "MB1" end
	if key == "MouseButton2" then key = "MB2" end
	if key == "MouseButton3" then key = "MB3" end
	return key
end

local function InputKey(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
	if t == Enum.UserInputType.MouseButton1 then return "MB1" end
	if t == Enum.UserInputType.MouseButton2 then return "MB2" end
	if t == Enum.UserInputType.MouseButton3 then return "MB3" end
	if t == Enum.UserInputType.Gamepad1 and input.KeyCode ~= Enum.KeyCode.Unknown then return input.KeyCode.Name end
	return nil
end
Library.InputKey = InputKey
Library.KeyName = KeyName

local function NewKeybind(container, flag, opts)
	local e = Element.new("Keybind", container, flag, opts)
	e.Value = KeyName(opts.Default or opts.Value or opts.CurrentKeybind or "None")
	e.Mode = opts.Mode or "Toggle"
	e.State = e.Mode == "Always"
	e.ChangedCallback = opts.ChangedCallback
	e.Clicked = {}
	e.HideFromList = opts.HideFromList == true or opts.NoUI == true
	Library.Keybinds[#Library.Keybinds + 1] = e
	return e
end

function Keybind:_Build(parent, order)
	local cap = Util.Create("TextButton", {
		Name = "Keycap", Text = "", AutoButtonColor = false, Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X,
		Theme = { BackgroundColor3 = "BorderStrong" }, LayoutOrder = order, Parent = parent,
	})
	Util.Corner(cap, 5)
	Util.Create("UISizeConstraint", { MinSize = Vector2.new(28, 22), Parent = cap })
	local face = Util.Create("Frame", { Name = "Face", Size = UDim2.new(1, 0, 1, -2), Theme = { BackgroundColor3 = "Control" }, Parent = cap })
	Util.Corner(face, 5)
	self.FaceStroke = Util.Stroke(face, "Border")
	self.KeyLabel = Util.Label({
		Name = "Key", Text = "", TextSize = 12, FontFace = Fonts.MonoMedium, Size = UDim2.new(0, 0, 1, -2), AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Center, Theme = { TextColor3 = "TextSecondary" }, ZIndex = 2, Parent = cap,
	})
	Util.Padding(self.KeyLabel, 0, 7, 0, 7)
	self.Cap = cap
	self.Face = face
	local kb = self
	cap.MouseButton1Click:Connect(function()
		if kb.Disabled then return end
		kb:_Listen()
	end)
	cap.MouseButton2Click:Connect(function()
		if kb.Disabled then return end
		kb:_ModeMenu()
	end)
	cap.MouseEnter:Connect(function() Theme.Tween(face, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
	cap.MouseLeave:Connect(function() Theme.Tween(face, { BackgroundColor3 = "Control" }, Motion.Fast) end)
	self:Refresh(true)
end

function Container:AddKeybind(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewKeybind(self, flag, opts)
	self:_Row(e, false)
	e:_Build(e.Right, 10)
	e:_Register()
	return e
end
Container.AddKeyPicker = Container.AddKeybind
Container.CreateKeybind = Container.AddKeybind

-- Addon form: a keycap on a toggle or label row. Returns the owner, so calls chain.
function Element:AddKeybind(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewKeybind(self.Container, flag, opts)
	if not Util.HasTitle(opts) then e.Title = self.Title end
	e.Owner = self
	if self.Type == "Toggle" and opts.SyncToggleState ~= false then
		e.Toggle = self
	end
	e:_Build(self.Right, 5)
	e:_Register()
	return self
end
Element.AddKeyPicker = Element.AddKeybind

function Keybind:Refresh()
	if not self.KeyLabel then return end
	if Library.Listening == self then
		self.KeyLabel.Text = "..."
		Theme.Bind(self.KeyLabel, { TextColor3 = "Accent" })
		Theme.Tween(self.FaceStroke, { Color = "Accent" }, Motion.Fast)
	else
		self.KeyLabel.Text = KeyNames[self.Value] or self.Value
		Theme.Bind(self.KeyLabel, { TextColor3 = self.Value == "None" and "TextMuted" or "TextSecondary" })
		Theme.Tween(self.FaceStroke, { Color = "Border" }, Motion.Fast)
	end
end

function Keybind:_Listen()
	local prev = Library.Listening
	Library.Listening = self
	if prev and prev ~= self then prev:Refresh() end
	self:Refresh()
end

function Keybind:_ModeMenu()
	local popup = Library:_Popup(self.Cap, 132, "Right")
	local kb = self
	local modes = { "Toggle", "Hold", "Always" }
	local list = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = popup.Body })
	Util.Padding(list, 4, 4, 4, 4)
	Util.List(list, 2)
	for i = 1, #modes do
		local m = modes[i]
		local b = Util.Create("TextButton", {
			Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "ControlHover" }, LayoutOrder = i, Parent = list,
		})
		Util.Corner(b, 5)
		Util.Label({ Text = m, TextSize = 13, FontFace = Fonts.Regular, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -30, 1, 0), Theme = { TextColor3 = m == kb.Mode and "Text" or "TextSecondary" }, Parent = b })
		local check = Icons.new({ Parent = b, Icon = "check", Size = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), ColorKey = "Accent" })
		check:SetVisible(m == kb.Mode)
		b.MouseEnter:Connect(function() Motion.Tween(b, { BackgroundTransparency = 0 }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Motion.Tween(b, { BackgroundTransparency = 1 }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			kb:SetMode(m)
			popup:Close()
		end)
	end
	popup:Place(#modes * 28 - 2 + 8)
	popup:Show()
end

function Keybind:SetMode(mode)
	self.Mode = mode
	self.State = mode == "Always"
	self.Held = false
	Library:_FlagChanged(self)
end

function Keybind:SetKey(key, silent)
	self.Value = KeyName(key)
	self.Held = false
	self:Refresh()
	if not silent then
		Util.Fire(self.ChangedCallback, self.Value)
		for i = 1, #self.Listeners do Util.Fire(self.Listeners[i], self.Value) end
	end
	Library:_FlagChanged(self)
end

function Keybind:Set(key, mode)
	if type(key) == "table" then
		mode = key.Mode or key[2]
		key = key.Key or key[1]
	end
	if mode then self:SetMode(mode) end
	self:SetKey(key)
end

function Keybind:GetState()
	if self.Toggle then return self.Toggle.Value end
	if self.Mode == "Always" then return true end
	return self.State == true
end

function Keybind:OnClick(fn)
	self.Clicked[#self.Clicked + 1] = fn
	return self
end

function Keybind:_Press()
	if self.Disabled then return end
	if self.Mode == "Toggle" then
		self.State = not self.State
		if self.Toggle then self.Toggle:Set(not self.Toggle.Value) end
	elseif self.Mode == "Hold" then
		self.State = true
		self.Held = true
		if self.Toggle then self.Toggle:Set(true) end
	else
		self.State = true
	end
	Util.Fire(self.Callback, self:GetState())
	for i = 1, #self.Clicked do Util.Fire(self.Clicked[i], self:GetState()) end
	Library:_FlagChanged(self)
end

function Keybind:_Release()
	-- only a key that was actually pressed here can be released (typing in chat is ignored)
	if self.Mode ~= "Hold" or not self.Held then return end
	self.Held = false
	self.State = false
	if self.Toggle then self.Toggle:Set(false) end
	Util.Fire(self.Callback, false)
	Library:_FlagChanged(self)
end

function Keybind:Serialize() return { Key = self.Value, Mode = self.Mode } end
function Keybind:Deserialize(v)
	if type(v) == "table" then
		self:Set(v.Key or v[1], v.Mode or v[2])
	elseif type(v) == "string" then
		self:SetKey(v)
	end
end

------------------------------------------------------------------------
-- Colour picker
------------------------------------------------------------------------

local function NewColorPicker(container, flag, opts)
	local e = Element.new("ColorPicker", container, flag, opts)
	local c = opts.Default or opts.Color or opts.Value or Color3.new(1, 1, 1)
	if type(c) == "string" then c = Util.FromHex(c) or Color3.new(1, 1, 1) end
	e.Value = c
	e.Transparency = opts.Transparency
	e.H, e.S, e.V = c:ToHSV()
	return e
end

function ColorPicker:_Build(parent, order)
	local sw = Util.Create("TextButton", {
		Name = "Swatch", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(28, 18), BackgroundColor3 = self.Value,
		LayoutOrder = order, Parent = parent,
	})
	Util.Corner(sw, 4)
	Util.Stroke(sw, "BorderStrong")
	self.Swatch = sw
	local cp = self
	sw.MouseButton1Click:Connect(function()
		if cp.Disabled then return end
		if cp.Popup and cp.Popup.Open then cp.Popup:Close() else cp:Open() end
	end)
	self:Refresh(true)
end

function Container:AddColorPicker(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewColorPicker(self, flag, opts)
	self:_Row(e, false)
	e:_Build(e.Right, 10)
	e:_Register()
	return e
end
Container.AddColorpicker = Container.AddColorPicker
Container.CreateColorPicker = Container.AddColorPicker

function Element:AddColorPicker(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = NewColorPicker(self.Container, flag, opts)
	if not Util.HasTitle(opts) then e.Title = self.Title end
	e.Owner = self
	e:_Build(self.Right, 4)
	e:_Register()
	return self
end
Element.AddColorpicker = Element.AddColorPicker

function ColorPicker:Refresh(instant)
	if self.Swatch then
		self.Swatch.BackgroundColor3 = self.Value
		self.Swatch.BackgroundTransparency = self.Transparency or 0
	end
	local p = self.Parts
	if p and self.Popup and self.Popup.Open then
		p.SV.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1)
		p.SVCursor.Position = UDim2.fromScale(self.S, 1 - self.V)
		p.HueCursor.Position = UDim2.fromScale(0.5, self.H)
		if p.Alpha then
			p.Alpha.BackgroundColor3 = self.Value
			p.AlphaCursor.Position = UDim2.fromScale(1 - (self.Transparency or 0), 0.5)
		end
		if not p.Hex:IsFocused() then p.Hex.Text = "#" .. Util.ToHex(self.Value) end
		p.Preview.BackgroundColor3 = self.Value
		p.Preview.BackgroundTransparency = self.Transparency or 0
	end
end

function ColorPicker:_FromHSV(silent)
	self.Value = Color3.fromHSV(self.H, self.S, self.V)
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Value, self.Transparency)
	end
end

function ColorPicker:Set(color, transparency, silent)
	if type(color) == "string" then color = Util.FromHex(color) end
	if typeof(color) ~= "Color3" then return end
	self.Value = color
	if transparency ~= nil and self.Transparency ~= nil then self.Transparency = transparency end
	self.H, self.S, self.V = color:ToHSV()
	self:Refresh()
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(self.Value, self.Transparency)
	end
end
ColorPicker.SetValueRGB = ColorPicker.Set

function ColorPicker:Open()
	local hasAlpha = self.Transparency ~= nil
	local popup = Library:_Popup(self.Swatch, 236, "Right")
	self.Popup = popup
	local cp = self
	local body = popup.Body
	local pad = Util.Create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = body })
	Util.Padding(pad, 10, 10, 10, 10)
	local p = {}
	self.Parts = p

	local sv = Util.Create("TextButton", { Name = "SV", Text = "", AutoButtonColor = false, Size = UDim2.new(1, -24, 0, 140), BackgroundColor3 = Color3.fromHSV(self.H, 1, 1), Parent = pad })
	Util.Corner(sv, 5)
	local white = Util.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv })
	Util.Corner(white, 5)
	Util.Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = Util.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv })
	Util.Corner(black, 5)
	Util.Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	p.SVCursor = Util.Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 3, Parent = sv })
	Util.Corner(p.SVCursor, 5)
	Util.Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = p.SVCursor })
	p.SV = sv

	local hue = Util.Create("TextButton", { Name = "Hue", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 12, 0, 140), BackgroundColor3 = Color3.new(1, 1, 1), Parent = pad })
	Util.Corner(hue, 4)
	local keys = {}
	for i = 0, 6 do
		keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))
	end
	Util.Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys), Parent = hue })
	p.HueCursor = Util.Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = hue })
	Util.Corner(p.HueCursor, 2)
	Util.Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Parent = p.HueCursor })

	local y = 150
	if hasAlpha then
		local alpha = Util.Create("TextButton", { Name = "Alpha", Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = self.Value, Parent = pad })
		Util.Corner(alpha, 4)
		Util.Stroke(alpha, "Border")
		Util.Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Parent = alpha })
		p.AlphaCursor = Util.Create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 4, 1, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = alpha })
		Util.Corner(p.AlphaCursor, 2)
		Util.Create("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Parent = p.AlphaCursor })
		p.Alpha = alpha
		y = y + 22
		alpha.InputBegan:Connect(function(input)
			if not Util.IsPress(input) then return end
			Util.Drag(input, function(pos)
				local a = Util.Clamp((pos.X - alpha.AbsolutePosition.X) / alpha.AbsoluteSize.X, 0, 1)
				cp.Transparency = math.floor((1 - a) * 100 + 0.5) / 100
				cp:_FromHSV()
			end)
		end)
	end

	local bottom = Util.Create("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 28), Parent = pad })
	p.Preview = Util.Create("Frame", { Size = UDim2.fromOffset(28, 28), BackgroundColor3 = self.Value, Parent = bottom })
	Util.Corner(p.Preview, 5)
	Util.Stroke(p.Preview, "BorderStrong")
	local hexField = Util.Create("Frame", { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36 - 64, 1, 0), Theme = { BackgroundColor3 = "Control" }, Parent = bottom })
	Util.Corner(hexField, 5)
	local hexStroke = Util.Stroke(hexField, "Border")
	p.Hex = Util.Create("TextBox", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Text = "", ClearTextOnFocus = false,
		TextSize = 12, FontFace = Fonts.Mono, TextXAlignment = Enum.TextXAlignment.Left, Theme = { TextColor3 = "Text" }, Parent = hexField,
	})
	p.Hex.Focused:Connect(function() Theme.Tween(hexStroke, { Color = "Accent" }, Motion.Fast) end)
	p.Hex.FocusLost:Connect(function()
		Theme.Tween(hexStroke, { Color = "Border" }, Motion.Fast)
		local c = Util.FromHex(p.Hex.Text)
		if c then cp:Set(c) else cp:Refresh() end
	end)
	local function smallButton(icon, x, tip, fn)
		local b = Util.Create("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 0), Size = UDim2.fromOffset(28, 28), Theme = { BackgroundColor3 = "Control" }, Parent = bottom })
		Util.Corner(b, 5)
		local ic = Icons.new({ Parent = b, Icon = icon, Size = 16, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ColorKey = "TextSecondary" })
		b.MouseEnter:Connect(function() Theme.Tween(b, { BackgroundColor3 = "ControlHover" }, Motion.Fast) ic:SetColorKey("Text") end)
		b.MouseLeave:Connect(function() Theme.Tween(b, { BackgroundColor3 = "Control" }, Motion.Fast) ic:SetColorKey("TextSecondary") end)
		b.MouseButton1Click:Connect(fn)
		if Library._Tooltip then Library:_Tooltip(b, tip) end
	end
	smallButton("copy", -32, "Copy colour", function()
		Library.CopiedColor = { cp.Value, cp.Transparency }
		pcall(function() if setclipboard then setclipboard("#" .. Util.ToHex(cp.Value)) end end)
	end)
	smallButton("clipboard", 0, "Paste colour", function()
		local c = Library.CopiedColor
		if c then cp:Set(c[1], c[2]) end
	end)

	sv.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		Util.Drag(input, function(pos)
			cp.S = Util.Clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
			cp.V = 1 - Util.Clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
			cp:_FromHSV()
		end)
	end)
	hue.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then return end
		Util.Drag(input, function(pos)
			cp.H = Util.Clamp((pos.Y - hue.AbsolutePosition.Y) / hue.AbsoluteSize.Y, 0, 0.999)
			cp:_FromHSV()
		end)
	end)
	popup.OnClose = function() cp.Parts = nil end
	popup:Place(y + 28 + 20)
	self:Refresh(true)
	popup:Show()
end

function ColorPicker:Serialize()
	return { Hex = Util.ToHex(self.Value), Alpha = self.Transparency }
end

function ColorPicker:Deserialize(v)
	if type(v) == "table" and v.Hex then
		self:Set(Util.FromHex(v.Hex), v.Alpha)
	elseif type(v) == "string" then
		self:Set(Util.FromHex(v))
	end
end

------------------------------------------------------------------------
-- Text elements
------------------------------------------------------------------------

function Container:AddLabel(text, opts)
	if type(text) == "table" then
		opts = text
		text = Util.Title(opts)
	end
	opts = opts or {}
	opts.Title = text
	local e = Element.new("Label", self, nil, opts)
	self:_Row(e, false)
	e.Row.Name = "Label"
	local t = e.TitleLabel
	Theme.Bind(t, { FontFace = Fonts.Binders.Regular })
	t.TextWrapped = true
	t.TextTruncate = Enum.TextTruncate.None
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.Size = UDim2.new(1, 0, 0, 16)
	t.RichText = opts.RichText ~= false
	if typeof(opts.Color) == "Color3" then
		Theme.Unbind(t, "TextColor3")
		t.TextColor3 = opts.Color
	else
		Theme.Bind(t, { TextColor3 = opts.Color or "TextSecondary" })
	end
	e:_Register()
	return e
end
Container.CreateLabel = Container.AddLabel

function Label:Set(text)
	self:SetTitle(text)
end

function Container:AddParagraph(opts, content)
	if type(opts) == "string" then opts = { Title = opts, Content = content } end
	opts = opts or {}
	local e = Element.new("Paragraph", self, nil, opts)
	local row = Util.Create("Frame", { Name = "Paragraph", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.Padding(row, 6, 0, 8, 0)
	Util.List(row, 4)
	e.TitleLabel = Util.Label({ Text = e.Title, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Visible = e.Title ~= "", Parent = row })
	e.Content = opts.Content or opts.Body or ""
	e.ContentLabel = Util.Label({
		Text = e.Content, TextSize = 12, FontFace = Fonts.Regular, RichText = true, TextWrapped = true, Theme = { TextColor3 = "TextSecondary" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = row,
	})
	e.Row = row
	e:_Register(string.lower(e.Title .. " " .. e.Content))
	return e
end
Container.CreateParagraph = Container.AddParagraph

function Paragraph:Set(opts)
	if type(opts) == "string" then opts = { Content = opts } end
	if opts.Title then
		self.Title = opts.Title
		self.TitleLabel.Text = opts.Title
		self.TitleLabel.Visible = opts.Title ~= ""
	end
	if opts.Content then
		self.Content = opts.Content
		self.ContentLabel.Text = opts.Content
	end
end

function Paragraph:SetContent(text)
	self:Set({ Content = text })
end

function Container:AddDivider(text)
	local row = Util.Create("Frame", { Name = "Divider", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, text and 28 or 13), LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.Create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Theme = { BackgroundColor3 = "Border" }, Parent = row })
	if text then
		local l = Util.Label({
			Text = text, TextSize = 12, FontFace = Fonts.Medium, Theme = { TextColor3 = "TextMuted", BackgroundColor3 = "Surface" },
			BackgroundTransparency = 0, Size = UDim2.new(0, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = row,
		})
		Util.Padding(l, 0, 8, 0, 0)
	end
	return row
end
Container.AddSeparator = Container.AddDivider

function Container:AddSpace(height)
	return Util.Create("Frame", { Name = "Space", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 8), LayoutOrder = self:_Order(), Parent = self.Holder })
end
Container.AddBlank = Container.AddSpace

function Container:AddImage(opts)
	if type(opts) == "string" then opts = { Image = opts } end
	opts = opts or {}
	local e = Element.new("Image", self, nil, opts)
	local img = Util.Create("ImageLabel", {
		Name = "Image", Size = UDim2.new(1, 0, 0, opts.Height or 120), Image = opts.Image or "", ScaleType = opts.ScaleType or Enum.ScaleType.Crop,
		Theme = { BackgroundColor3 = "Slot" }, LayoutOrder = self:_Order(), Parent = self.Holder,
	})
	Util.Corner(img, 6)
	e.Row = img
	e.Image = img
	function e:Set(image) img.Image = image end
	return e
end

------------------------------------------------------------------------
-- Swatches: a row of preset colours; a ring slides to the chosen one
------------------------------------------------------------------------

function Container:AddSwatches(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Swatches", self, flag, opts)
	local size = opts.Size or 22
	e.Colors = {}
	for i, c in ipairs(opts.Colors or {}) do
		e.Colors[i] = type(c) == "string" and Util.FromHex(c) or c
	end
	local row = self:_Stack(e)
	local holder = Util.Create("Frame", { Name = "Swatches", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = row })
	local grid = Util.Create("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = holder })
	Util.Padding(grid, 3, 3, 3, 3)
	Util.Create("UIGridLayout", { CellSize = UDim2.fromOffset(size, size), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	e.Ring = Util.Create("Frame", { Name = "Ring", BackgroundTransparency = 1, Size = UDim2.fromOffset(size + 6, size + 6), Visible = false, ZIndex = 2, Parent = holder })
	Util.Corner(e.Ring, 8)
	Util.Stroke(e.Ring, "Text", 0, 2)
	e.Buttons = {}
	for i, c in ipairs(e.Colors) do
		local b = Util.Create("TextButton", { Name = Util.ToHex(c), Text = "", AutoButtonColor = false, BackgroundColor3 = c, LayoutOrder = i, Parent = grid })
		Util.Corner(b, 6)
		Util.Stroke(b, "Border") -- keeps a near-white or near-black swatch visible on any theme
		local scale = Util.Create("UIScale", { Parent = b })
		b.MouseEnter:Connect(function() Motion.Tween(scale, { Scale = 1.1 }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Motion.Tween(scale, { Scale = 1 }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			if not e.Disabled then e:Set(c) end
		end)
		e.Buttons[i] = b
	end
	e.Value = opts.Default and (type(opts.Default) == "string" and Util.FromHex(opts.Default) or opts.Default) or nil
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() e:_PlaceRing(true) end)
	e.Control = holder
	e:_PlaceRing(true)
	e:_Register()
	return e
end

function Swatches:_Index(color)
	if typeof(color) ~= "Color3" then return nil end
	local hex = Util.ToHex(color)
	for i = 1, #self.Colors do
		if Util.ToHex(self.Colors[i]) == hex then return i end
	end
	return nil
end

function Swatches:_PlaceRing(instant)
	local i = self:_Index(self.Value)
	local b = i and self.Buttons[i]
	if not b then
		self.Ring.Visible = false
		return
	end
	if b.AbsoluteSize.X <= 0 then return end -- not laid out yet; the size signal places it later
	local s = Library.Scale
	local rel = (b.AbsolutePosition - self.Control.AbsolutePosition) / s
	local target = UDim2.fromOffset(rel.X - 3, rel.Y - 3)
	local wasHidden = not self.Ring.Visible
	self.Ring.Visible = true
	Motion.Tween(self.Ring, { Position = target }, (instant or wasHidden) and 0 or Motion.Base)
end

-- color: Color3 or hex. A colour outside the row hides the ring.
function Swatches:Set(color, silent)
	if type(color) == "string" then color = Util.FromHex(color) end
	if typeof(color) ~= "Color3" then return end
	self.Value = color
	self:_PlaceRing(false)
	if silent then
		Library:_FlagChanged(self)
	else
		self:_Emit(color)
	end
end

function Swatches:Serialize() return self.Value and Util.ToHex(self.Value) or nil end
function Swatches:Deserialize(v)
	if v ~= nil then self:Set(v) end
end

------------------------------------------------------------------------
-- Progress
------------------------------------------------------------------------

function Container:AddProgress(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("Progress", self, flag, opts)
	e.Max = opts.Max or 100
	e.Value = opts.Default or opts.Value or 0
	e.Save = false
	local row, top = self:_Stack(e, 80)
	e.ValueLabel = Util.Label({ Text = "", TextSize = 12, FontFace = Fonts.Mono, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 80, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Theme = { TextColor3 = "TextSecondary" }, Parent = top })
	local bar = Util.Create("Frame", { Name = "Bar", Size = UDim2.new(1, 0, 0, 6), Theme = { BackgroundColor3 = "Control" }, LayoutOrder = 3, Parent = row })
	Util.Corner(bar, 3)
	e.Fill = Util.Create("Frame", { Size = UDim2.new(0, 0, 1, 0), Theme = { BackgroundColor3 = opts.Color or "Accent" }, Parent = bar })
	Util.Corner(e.Fill, 3)
	e:Refresh(true)
	e:_Register()
	return e
end

function Progress:Refresh(instant)
	local a = Util.Clamp(self.Value / math.max(self.Max, 1e-9), 0, 1)
	Motion.Tween(self.Fill, { Size = UDim2.new(a, 0, 1, 0) }, instant and 0 or Motion.Slow)
	local fmt = self.Options.Format
	if type(fmt) == "function" then
		self.ValueLabel.Text = fmt(self.Value, self.Max)
	else
		self.ValueLabel.Text = math.floor(a * 100 + 0.5) .. "%"
	end
end

function Progress:Set(value, max)
	if max then self.Max = max end
	self.Value = value
	self:Refresh()
end

------------------------------------------------------------------------
-- Item slots: an inventory grid of pixel sprites
------------------------------------------------------------------------

local function NormalizeItem(item)
	if type(item) == "string" then
		return { Icon = item, Title = item, Value = item }
	end
	item.Value = item.Value or item.Title or item.Name or item.Icon
	item.Title = item.Title or item.Name or tostring(item.Value)
	item.Icon = item.Icon or item.Title
	return item
end

function Container:AddItemSlots(flag, opts)
	flag, opts = Util.Opts(flag, opts)
	local e = Element.new("ItemSlots", self, flag, opts)
	e.Multi = opts.Multi == true
	e.SlotSize = opts.SlotSize or 44
	e.Value = e.Multi and {} or nil
	local row = Util.Create("Frame", { Name = "ItemSlots", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.Padding(row, 6, 0, 8, 0)
	Util.List(row, 8)
	if e.Title ~= "" then
		e.TitleLabel = Util.Label({ Text = e.Title, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1, Parent = row })
	end
	e.Grid = Util.Create("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = row })
	Util.Create("UIGridLayout", { CellSize = UDim2.fromOffset(e.SlotSize, e.SlotSize), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = e.Grid })
	e.Row = row
	e:SetItems(opts.Items or {})
	local default = opts.Default
	if default ~= nil then
		if e.Multi then
			if type(default) ~= "table" then default = { default } end
			for i = 1, #default do e.Value[default[i]] = true end
		else
			e.Value = default
		end
	end
	e:Refresh(true)
	local names = {}
	for i = 1, #e.Items do names[#names + 1] = e.Items[i].Title end
	e:_Register(string.lower(e.Title .. " " .. table.concat(names, " ")))
	return e
end
Container.AddInventory = Container.AddItemSlots

function ItemSlots:SetItems(items)
	for i = 1, #(self.Slots or {}) do
		self.Slots[i].Button:Destroy()
	end
	self.Items = {}
	self.Slots = {}
	local sprite = self.SlotSize >= 40 and 32 or 16
	for i = 1, #items do
		local item = NormalizeItem(items[i])
		self.Items[i] = item
		local b = Util.Create("TextButton", { Name = item.Title, Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Slot" }, LayoutOrder = i, Parent = self.Grid })
		Util.Corner(b, 6)
		local stroke = Util.Stroke(b, "Border")
		local slot = { Button = b, Stroke = stroke, Item = item }
		local function draw()
			if b.Parent then
				slot.Icon = Icons.new({ Parent = b, Icon = item.Icon, Size = sprite, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ColorKey = self:IsSelected(item.Value) and "Accent" or "TextSecondary" })
			end
		end
		if self.Tab and self.Tab._WhenShown then
			self.Tab:_WhenShown(draw)
		else
			draw()
		end
		local count
		if item.Count ~= nil then
			count = Util.Label({
				Text = tostring(item.Count), TextSize = 12, FontFace = Fonts.MonoMedium, AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -3, 1, -1), Size = UDim2.fromOffset(30, 14), TextXAlignment = Enum.TextXAlignment.Right,
				TextStrokeTransparency = 0.3, Theme = { TextColor3 = "Text", TextStrokeColor3 = "Background" }, ZIndex = 2, Parent = b,
			})
		end
		slot.Count = count
		self.Slots[i] = slot
		local el = self
		b.MouseEnter:Connect(function() Theme.Tween(b, { BackgroundColor3 = "ControlHover" }, Motion.Fast) end)
		b.MouseLeave:Connect(function() Theme.Tween(b, { BackgroundColor3 = el:IsSelected(item.Value) and "ControlHover" or "Slot" }, Motion.Fast) end)
		b.MouseButton1Click:Connect(function()
			if el.Disabled then return end
			if el.Multi then
				el.Value[item.Value] = not el.Value[item.Value] or nil
				el:Refresh()
				el:_Emit(el.Value, item)
			else
				if el.Value == item.Value then
					el:Set(nil, false, item)
				else
					el:Set(item.Value, false, item)
				end
			end
		end)
		if Library._Tooltip then
			Library:_Tooltip(b, item.Description and (item.Title .. "\n" .. item.Description) or item.Title)
		end
	end
	if self.Value ~= nil then self:Refresh(true) end
end

function ItemSlots:IsSelected(v)
	if self.Multi then return self.Value[v] == true end
	return self.Value == v
end

function ItemSlots:Refresh(instant)
	local d = instant and 0 or Motion.Fast
	for i = 1, #(self.Slots or {}) do
		local s = self.Slots[i]
		local on = self:IsSelected(s.Item.Value)
		Theme.Tween(s.Stroke, { Color = on and "Accent" or "Border" }, d)
		Theme.Tween(s.Button, { BackgroundColor3 = on and "ControlHover" or "Slot" }, d)
		if s.Icon then s.Icon:SetColorKey(on and "Accent" or "TextSecondary") end
	end
end

function ItemSlots:Set(value, silent, item)
	if self.Multi then
		local set = {}
		if type(value) == "table" then
			for k, v in pairs(value) do
				if type(k) == "number" then set[v] = true elseif v then set[k] = true end
			end
		end
		self.Value = set
	else
		self.Value = value
	end
	self:Refresh()
	if not silent then self:_Emit(self.Value, item) end
end

-- Shows only the slots whose title or value contains `text`. Returns how many are shown.
function ItemSlots:Filter(text)
	local q = string.lower(text or "")
	local shown = 0
	for i = 1, #(self.Slots or {}) do
		local item = self.Slots[i].Item
		local hay = string.lower(tostring(item.Title) .. " " .. tostring(item.Value))
		local on = q == "" or string.find(hay, q, 1, true) ~= nil
		self.Slots[i].Button.Visible = on
		if on then shown = shown + 1 end
	end
	return shown
end

function ItemSlots:SetCount(value, count)
	for i = 1, #self.Slots do
		local s = self.Slots[i]
		if s.Item.Value == value and s.Count then
			s.Count.Text = tostring(count)
			s.Item.Count = count
		end
	end
end

function ItemSlots:Serialize()
	if self.Multi then
		local out = {}
		for k, on in pairs(self.Value) do
			if on then out[#out + 1] = k end
		end
		return out
	end
	return self.Value
end

function ItemSlots:Deserialize(v)
	self:Set(v)
end

------------------------------------------------------------------------
-- Dependency boxes
------------------------------------------------------------------------

function Container:AddDependencyBox()
	local box = setmetatable({}, SectionClass)
	box.Tab = self.Tab
	box.Window = self.Window
	box.Library = Library
	box.Section = self.Section
	box.ItemCount = 0
	box.Holder = Util.Create("Frame", { Name = "Dependency", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Holder })
	Util.List(box.Holder, 2)
	box.Dependencies = {}

	function box:SetupDependencies(deps)
		self.Dependencies = deps or {}
		self:Update()
		return self
	end

	function box:Update()
		local ok = true
		for i = 1, #self.Dependencies do
			local d = self.Dependencies[i]
			local el, want = d[1], d[2]
			if type(el) == "string" then el = Library.Flags[el] end
			if el then
				local v = el.Value
				if (el.Type == "Dropdown" or el.Type == "ItemSlots") and el.Multi then
					v = el.Value[want] and want or nil
				end
				if v ~= want then ok = false end
			end
		end
		self.Holder.Visible = ok and not self.UserHidden
	end

	Library.DependencyBoxes[#Library.DependencyBoxes + 1] = box
	return box
end
