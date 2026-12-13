--!nocheck

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

---------------------------------------------------------------------
-- ICONS
---------------------------------------------------------------------
local function drive(id) return "https://drive.google.com/uc?export=download&id=" .. id end
local ICONS = {
	logo = drive("13XAP_e31DpHfl1UDIa0SH_R2Z6FAPjj5"),
	search = drive("1WxSXY_YnfI09gCBdJ_qu4jK2FcSKlzCA"),
	crown = drive("1jEPbD7YqHsltXNolcKpGeXlfc7jWwMH2"),
	success = drive("1ZPzI0qsaVPa2g7_kohLUYYx46zOc0mvb"),
	error = drive("1VxVHzf_gqYJmrBeOFMkI2aFiqgXaSOaw"),
	info = drive("1s6lvalFMVjunl2aS5dTGjZ9Wr1Bhfj3z"),
	close = drive("1q0Rr-Ql87ZRM4V2hUVA-f5VtL8cghGBR"),
	combat = drive("17AJt6Q-XNPU06yler66W6Q4GD2Ct8XZo"),
	pickaxe = drive("1iqD9iz7m_CNGQBVO1bxPPq7ypHkHi1Sk"),
	visuals = drive("1Fw0G2sFej1B0a_eS8pk9E-5YlVnWHv7e"),
	movement = drive("1RjpQUYi9gj35A0p6HhJ_sASnB0x5jdt1"),
	player = drive("1ChDJMekiN6DzYCMmMkDzBiJXxWI4MbVy"),
	wood = drive("1boX03hBdD9t9PUEVbbfZDecmYrVFwgag"),
	settings = drive("1HGHN2CzOERlgXUXV_8Uv-gXvhc2LTwGF"),
	session = drive("1U5yyON1_ulSoFOEJMlHzCJt07FCwyd9Y"),
	present = drive("1vWOLKkqmkU-FPugXIPHWZeaGPGg3C_lL"),
	copy = drive("18RmIUQkV7RItESVR7kI_fviauxpNKAaq"),
	plant = drive("1YlbLDy3-sVqtL50CY7rQn11zvp9F1t8k"),
	feather = drive("15BjjYZtoman6H_0dC9VXj76qGZXRLFj7"),
	hammer = drive("1vZl0bmIcfr38mlcEkBewjdZt0mBGLJKs"),
	lock = drive("1t5l43sjhOsBCJaPiggEb8XI-rspjxcUr"),
	eyeOpen = drive("1Fw0G2sFej1B0a_eS8pk9E-5YlVnWHv7e"),
	eyeCrossed = drive("1coVBAueONjz7e5XOH9U5qpjiHWWsR8wv"),
	unlock = drive("1xqEomFdxmu5CA-009eeeCXFNMVLQYoN4"),
	discord = "",   -- put a Discord icon link here if you have one
}
local TAB_ICON = {
	Event = "present", Combat = "combat", Resources = "pickaxe", Collection = "wood",
	Crops = "plant", Flutters = "feather", Crafting = "hammer", ["Copy Build"] = "copy",
	Premium = "crown", Movement = "movement", Player = "player", Fun = "visuals", Settings = "settings",
}

---------------------------------------------------------------------
-- Theme + helpers
---------------------------------------------------------------------
local T = {
	side = Color3.fromRGB(6, 6, 8), card = Color3.fromRGB(26, 26, 31), pill = Color3.fromRGB(34, 34, 40),
	field = Color3.fromRGB(18, 18, 22), off = Color3.fromRGB(52, 52, 60), line = Color3.fromRGB(52, 50, 57),
	text = Color3.fromRGB(246, 244, 248), sub = Color3.fromRGB(162, 158, 178), navText = Color3.fromRGB(200, 196, 214),
	red = Color3.fromRGB(226, 32, 48), redLine = Color3.fromRGB(120, 30, 40), redDeep = Color3.fromRGB(62, 12, 18),
	white = Color3.new(1, 1, 1), btn = Color3.fromRGB(24, 22, 26),
}
local Y, X = Enum.AutomaticSize.Y, Enum.AutomaticSize.X
local MW, MH, RAD, SIDE_W, PITCH = 800, 510, 20, 219, 37

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) return o end
local function stroke(o, color, th, tr)
	return make("UIStroke", { Color = color or T.line, Thickness = th or 1, Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function gradient(o, c0, c1, rot) return make("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 0 }, o) end
local function pad(o, l, r, t, b)
	make("UIPadding", { PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
		PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0) }, o)
end
local function tweenE(o, t, style, dir, props) TweenService:Create(o, TweenInfo.new(t, style, dir), props):Play() end
local function tween(o, t, props) tweenE(o, t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, props) end
local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function copyList(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for i, x in ipairs(v) do t[i] = x end
	return t
end
local function fmtNum(v, inc)
	if (inc or 1) >= 1 and math.abs(v - math.floor(v + 0.5)) < 1e-6 then return string.format("%d", math.floor(v + 0.5)) end
	local s = string.format("%.2f", v)
	if s:find("%.") then s = s:gsub("0+$", ""):gsub("%.$", "") end
	return s
end
local function fmtTime(sec)
	sec = math.max(0, math.floor(sec))
	local h, m = math.floor(sec / 3600), math.floor((sec % 3600) / 60)
	if h > 0 then return string.format("%dh %dm", h, m) end
	return string.format("%dm %ds", m, sec % 60)
end
local function press(btn, hk, pk)
	hk, pk = hk or 1.04, pk or 0.95
	local s = make("UIScale", { Scale = 1 }, btn)
	local hov = false
	btn.MouseEnter:Connect(function() hov = true tween(s, 0.14, { Scale = hk }) end)
	btn.MouseLeave:Connect(function() hov = false tween(s, 0.16, { Scale = 1 }) end)
	btn.MouseButton1Down:Connect(function() tween(s, 0.08, { Scale = pk }) end)
	btn.MouseButton1Up:Connect(function()
		tweenE(s, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = hov and hk or 1 })
	end)
end
local function borderGradient(st, rot)
	return make("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(176, 24, 40)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(86, 12, 22)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(176, 24, 40)) }), Rotation = rot or 45 }, st)
end
local function mountGui(g)
	local ok = pcall(function() g.Parent = gethui and gethui() or game:GetService("CoreGui") end)
	if not ok or not g.Parent then g.Parent = playerGui end
end
-- "Vex Hub" -> red "Vex" + white "Hub" (rich text)
local function brandOf(title)
	local first, rest = title:match("^(%S+)%s*(.*)$")
	return string.format('<font color="#E22030">%s</font> <font color="#FFFFFF">%s</font>', first or title, rest or "")
end

---------------------------------------------------------------------
-- Icon download (executor workspace)
---------------------------------------------------------------------
local ICON_DIR, iconAssets, iconTries = "VexHub", {}, {}
local function httpGet(url)
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 0 then return res end
	local req = (syn and syn.request) or request or http_request or (http and http.request)
	if req then
		local ok2, r = pcall(req, { Url = url, Method = "GET" })
		if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then return r.Body end
	end
end
local function urlHash(s)
	local h = 5381
	for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end
	return tostring(h)
end
-- a real PNG always starts with 0x89 "PNG"; anything else is an HTML error page, not an image
local function isPng(s) return type(s) == "string" and s:sub(1, 4) == "\137PNG" end

local function resolveIcon(key)
	local c = iconAssets[key]
	if c ~= nil then return c or nil end
	local url = ICONS[key]
	if type(url) ~= "string" or url == "" or not (writefile and readfile and isfile and getcustomasset) then
		iconAssets[key] = false
		return nil
	end
	local path = ICON_DIR .. "/" .. key .. "_" .. urlHash(url) .. ".png"
	local ok, asset = pcall(function()
		if makefolder and isfolder and not isfolder(ICON_DIR) then makefolder(ICON_DIR) end
		-- throw away a previously cached bad download
		if isfile(path) then
			local okr, content = pcall(readfile, path)
			if not (okr and isPng(content)) then
				if delfile then pcall(delfile, path) end
			end
		end
		if not isfile(path) then
			local body = httpGet(url)
			if not body then error("download failed") end
			if not isPng(body) then error("not a png") end
			writefile(path, body)
		end
		return getcustomasset(path)
	end)
	if ok and asset then
		iconAssets[key] = asset
		return asset
	end
	-- allow a few retries instead of failing for the whole session
	iconTries[key] = (iconTries[key] or 0) + 1
	if iconTries[key] >= 3 then iconAssets[key] = false end
	return nil
end
local function setIcon(img, key, onLoaded)
	task.spawn(function()
		local a = resolveIcon(key)
		if not a and iconAssets[key] == nil then
			task.wait(2)
			a = resolveIcon(key)
		end
		if a and img.Parent then
			img.Image = a
			if onLoaded then onLoaded() end
		end
	end)
end

---------------------------------------------------------------------
-- Toasts (bottom right)
---------------------------------------------------------------------
local toastGui, toastHolder, toastN = nil, nil, 0
local activeToasts = {}
local MAX_TOASTS = 4
local ACCENT = {
	ok = Color3.fromRGB(70, 200, 110),
	err = T.red,
	warn = Color3.fromRGB(240, 170, 40),
	info = T.red,
}
local function ensureToasts()
	if toastGui and toastGui.Parent then return toastHolder end
	toastGui = make("ScreenGui", { Name = "VexHubToasts", ResetOnSpawn = false, DisplayOrder = 2147483647,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })
	pcall(function() toastGui.OnTopOfCoreBlur = true end)
	mountGui(toastGui)
	toastHolder = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(360, 440), BackgroundTransparency = 1 }, toastGui)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom }, toastHolder)
	return toastHolder
end

local function toast(kind, title, sub, duration)
	local holder = ensureToasts()
	toastN += 1
	duration = duration or 5
	local accent = ACCENT[kind] or T.red
	local W, H = 340, 72
	local slot = make("Frame", { Size = UDim2.fromOffset(W, 0), BackgroundTransparency = 1, LayoutOrder = toastN }, holder)
	local card = make("CanvasGroup", { Position = UDim2.fromOffset(W + 60, 0), Size = UDim2.fromOffset(W, H),
		BackgroundColor3 = Color3.fromRGB(20, 18, 23), BorderSizePixel = 0, GroupTransparency = 1 }, slot)
	corner(card, 14)
	stroke(card, accent, 1, 0.55)
	make("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = accent, BorderSizePixel = 0 }, card)
	local ic = make("Frame", { Position = UDim2.fromOffset(22, 16), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = accent, BorderSizePixel = 0 }, card)
	corner(ic, 20)
	local glyph = kind == "ok" and "✓" or kind == "err" and "×" or kind == "warn" and "!" or "i"
	local fb = make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack,
		TextSize = 22, TextColor3 = T.white, Text = glyph }, ic)
	local img = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit }, ic)
	setIcon(img, kind == "ok" and "success" or kind == "err" and "error" or "info", function() fb.Visible = false end)
	make("TextLabel", { Position = UDim2.fromOffset(76, 15), Size = UDim2.new(1, -122, 0, 22), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = T.text, Text = title, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd }, card)
	make("TextLabel", { Position = UDim2.fromOffset(76, 38), Size = UDim2.new(1, -122, 0, 18), BackgroundTransparency = 1,
		Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.fromRGB(165, 160, 185), Text = sub or "",
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	local bar = make("Frame", { Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = accent,
		BackgroundTransparency = 0.35, BorderSizePixel = 0 }, card)

	local closed = false
	local function dismiss()
		if closed then return end
		closed = true
		for i, d in ipairs(activeToasts) do
			if d == dismiss then table.remove(activeToasts, i) break end
		end
		tweenE(card, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Position = UDim2.fromOffset(W + 60, 0), GroupTransparency = 1 })
		task.delay(0.2, function() if slot.Parent then tween(slot, 0.22, { Size = UDim2.fromOffset(W, 0) }) end end)
		task.delay(0.46, function() slot:Destroy() end)
	end

	-- progress bar doubles as the timer: pauses while the mouse is over the toast
	local barTween = TweenService:Create(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 3) })
	barTween:Play()
	barTween.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed then dismiss() end
	end)
	card.MouseEnter:Connect(function() if not closed then barTween:Pause() end end)
	card.MouseLeave:Connect(function() if not closed then barTween:Play() end end)

	local x = make("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -23, 0, 23), Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1, Text = "×", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.sub, AutoButtonColor = false }, card)
	press(x, 1.2, 0.85)
	x.Activated:Connect(dismiss)
	tweenE(slot, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Size = UDim2.fromOffset(W, H) })
	tweenE(card, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.fromOffset(0, 0) })
	tween(card, 0.3, { GroupTransparency = 0 })

	-- cap the stack: the oldest toast leaves when a 5th one arrives
	activeToasts[#activeToasts + 1] = dismiss
	if #activeToasts > MAX_TOASTS then
		local oldest = table.remove(activeToasts, 1)
		oldest()
	end
end

---------------------------------------------------------------------
-- Library + classes
---------------------------------------------------------------------
local Lib = { Palettes = {}, Styles = {}, Options = {}, Flags = {}, Folder = "VexHub" }
local Window = {}  Window.__index = Window
local Container = {}  Container.__index = Container
local Tab = setmetatable({}, { __index = Container })  Tab.__index = Tab
local ToggleC = setmetatable({}, { __index = Container })  ToggleC.__index = ToggleC
local SliderC, DropC, InputC, KeyC, LabelC, ParaC = {}, {}, {}, {}, {}, {}
for _, c in ipairs({ SliderC, DropC, InputC, KeyC, LabelC, ParaC }) do c.__index = c end
-- a Home tab doesn't exist in this design: everything called on it is ignored
local Dummy = setmetatable({}, { __index = function(t) return function() return t, t end end })

local counters = setmetatable({}, { __mode = "k" })

local function register(flag, obj)
	Lib.Options[flag] = obj
	Lib.Flags[flag] = obj.Value
end
local function fire(cb, ...)
	if cb then
		local ok, err = pcall(cb, ...)
		if not ok then warn("[VexUI] " .. tostring(err)) end
	end
end

---------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------
local function hostFor(self)
	if self._isToggle then
		if not self._childFrame then
			local cf = make("Frame", { Name = "Children", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y,
				BackgroundTransparency = 1, LayoutOrder = 2 }, self._group)
			make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, cf)
			-- (no indent: rows under a toggle line up with every other row)
			self._childFrame = cf
		end
		return self._childFrame, self._sec, self._entry, true
	end
	if not self._sec then self:Section("General") end
	return self._sec.card, self._sec, nil, false
end

-- builds the group (row + optional children) and the left text block
local function newRow(self, title, desc, ctlW, minH)
	local host, sec, entry, isChild = hostFor(self)
	counters[host] = (counters[host] or 0) + 1
	local group = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, BackgroundTransparency = 1,
		LayoutOrder = counters[host] }, host)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, group)
	local hasDesc = desc ~= nil and desc ~= ""
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, BackgroundTransparency = 1, LayoutOrder = 1 }, group)
	make("UISizeConstraint", { MinSize = Vector2.new(0, minH or 46) }, row)
	local div
	if isChild or sec._rows > 0 then
		div = make("Frame", { Size = UDim2.new(1, -32, 0, 1), Position = UDim2.fromOffset(16, 0), BackgroundColor3 = T.line,
			BackgroundTransparency = 0.45, BorderSizePixel = 0 }, row)
	end
	local left = make("Frame", { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -(32 + (ctlW or 0) + 12), 0, 0),
		AutomaticSize = Y, BackgroundTransparency = 1 }, row)
	make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, left)
	local pv = (minH and minH < 40) and 9 or (hasDesc and 10 or 14)
	pad(left, 0, 0, pv, pv)
	local titleLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
		TextSize = 15, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(title or ""), LayoutOrder = 1 }, left)
	local subLbl
	if desc ~= nil then
		subLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, BackgroundTransparency = 1, Font = Enum.Font.Gotham,
			TextSize = 12, TextColor3 = T.sub, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, Text = tostring(desc), LayoutOrder = 2, Visible = hasDesc }, left)
	end
	local lower = (tostring(title or "") .. " " .. tostring(desc or "")):lower()
	if isChild then
		entry.text = entry.text .. " " .. lower
	else
		sec._rows += 1
		sec.Holder.Visible = true
		entry = { group = group, div = div, text = lower }
		sec.entries[#sec.entries + 1] = entry
	end
	return { row = row, group = group, entry = entry, sec = sec, win = self._win, title = titleLbl, sub = subLbl, child = isChild }
end

local function snapTo(v, min, max, step)
	v = math.clamp(v, min, max)
	v = math.floor((v - min) / step + 0.5) * step + min
	return math.floor(math.clamp(v, min, max) * 1e6 + 0.5) / 1e6
end

---------------------------------------------------------------------
-- Elements
---------------------------------------------------------------------
function Container:Toggle(o)
	local r = newRow(self, o.Name, o.Description, 52)
	local obj = setmetatable({ Value = o.Default == true, _flag = o.Flag or o.Name, _cb = o.Callback, _isToggle = true,
		_win = r.win, _group = r.group, _entry = r.entry, _sec = r.sec }, ToggleC)
	local sw = make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(52, 28),
		BackgroundColor3 = T.off, Text = "", AutoButtonColor = false }, r.row)
	corner(sw, 14)
	local thumb = corner(make("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = T.white,
		BorderSizePixel = 0 }, sw), 11)
	obj._sw, obj._thumb = sw, thumb
	obj:_render(true)
	register(obj._flag, obj)
	sw.Activated:Connect(function() obj:Set(not obj.Value) end)
	return obj
end
function ToggleC._render(self, instant)
	local on = self.Value
	local pos = on and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3)
	if instant then
		self._sw.BackgroundColor3 = on and T.red or T.off
		self._thumb.Position = pos
	else
		tween(self._sw, 0.2, { BackgroundColor3 = on and T.red or T.off })
		tweenE(self._thumb, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = pos })
	end
end
function ToggleC.Set(self, v, silent)
	self.Value = v and true or false
	Lib.Flags[self._flag] = self.Value
	self:_render()
	if not silent then fire(self._cb, self.Value) end
end

function Container:Slider(o)
	local r = newRow(self, o.Name, o.Description, 220)
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local suffix = o.Suffix or ""
	local obj = setmetatable({ _flag = o.Flag or o.Name, _cb = o.Callback, _min = min, _max = max, _inc = inc, _suf = suffix }, SliderC)
	obj.Value = snapTo(o.Default or min, min, max, inc)
	local ctl = make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(220, 30),
		BackgroundTransparency = 1 }, r.row)
	local bar = corner(make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(112, 5),
		BackgroundColor3 = T.off, BorderSizePixel = 0 }, ctl), 3)
	obj._fill = corner(make("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.red, BorderSizePixel = 0 }, bar), 3)
	local knob = corner(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = T.white, BorderSizePixel = 0, ZIndex = 2 }, bar), 8)
	obj._knob = knob
	local badge = corner(make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(88, 26),
		BackgroundColor3 = T.pill, BorderSizePixel = 0 }, ctl), 9)
	obj._badge = make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = T.text, Text = "", TextTruncate = Enum.TextTruncate.AtEnd }, badge)
	local hit = make("TextButton", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -4, 0.5, 0), Size = UDim2.fromOffset(124, 30),
		BackgroundTransparency = 1, Text = "", ZIndex = 3 }, ctl)
	obj:_render()
	register(obj._flag, obj)

	local sliding = false
	local function fromX(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = snapTo(min + a * (max - min), min, max, inc)
		if v ~= obj.Value then obj:Set(v) end
	end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			tween(knob, 0.14, { Size = UDim2.fromOffset(21, 21) })
			fromX(i.Position.X)
		end
	end)
	r.win.track(UserInputService.InputChanged:Connect(function(i)
		if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
	end))
	r.win.track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if sliding then tweenE(knob, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Size = UDim2.fromOffset(16, 16) }) end
			sliding = false
		end
	end))
	return obj
end
function SliderC._render(self)
	local a = (self.Value - self._min) / math.max(self._max - self._min, 1e-9)
	self._fill.Size = UDim2.new(a, 0, 1, 0)
	self._knob.Position = UDim2.new(a, 0, 0.5, 0)
	self._badge.Text = fmtNum(self.Value, self._inc) .. self._suf
end
function SliderC.Set(self, v, silent)
	self.Value = snapTo(tonumber(v) or self._min, self._min, self._max, self._inc)
	Lib.Flags[self._flag] = self.Value
	self:_render()
	if not silent then fire(self._cb, self.Value) end
end

function Container:Dropdown(o)
	local r = newRow(self, o.Name, o.Description, 186)
	local obj = setmetatable({ Options = o.Options or {}, Multi = o.Multi == true, _flag = o.Flag or o.Name, _cb = o.Callback, _win = r.win }, DropC)
	local pill = make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(186, 32),
		BackgroundColor3 = T.pill, Text = "", AutoButtonColor = false }, r.row)
	corner(pill, 12)
	stroke(pill, T.line, 1, 0.6)
	obj._lbl = make("TextLabel", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -38, 1, 0), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = "" }, pill)
	local holder = make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1 }, pill)
	for _, a in ipairs({ { 3.4, 45 }, { 8.6, -45 } }) do
		corner(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(a[1], 3.5), Size = UDim2.fromOffset(7, 2),
			Rotation = a[2], BackgroundColor3 = Color3.fromRGB(214, 210, 226), BorderSizePixel = 0 }, holder), 1)
	end
	obj._pill = pill
	obj:Set(copyList(o.Default), true)
	register(obj._flag, obj)
	pill.Activated:Connect(function() r.win:_openPopup(pill, obj) end)
	return obj
end
function DropC._render(self)
	local v = self.Value
	if self.Multi then self._lbl.Text = (#v > 0) and table.concat(v, ", ") or "None"
	else self._lbl.Text = v ~= nil and tostring(v) or "None" end
end
function DropC.Set(self, v, silent)
	if self.Multi then
		local list = {}
		if type(v) == "table" then for _, x in ipairs(v) do list[#list + 1] = x end elseif v ~= nil then list[1] = v end
		self.Value = list
	else
		if type(v) == "table" then v = v[1] end
		self.Value = v
	end
	Lib.Flags[self._flag] = self.Value
	self:_render()
	if not silent then fire(self._cb, self.Value) end
end
function DropC.Refresh(self, options)
	self.Options = options or {}
	local valid = {}
	for _, n in ipairs(self.Options) do valid[n] = true end
	if self.Multi then
		local l = {}
		for _, n in ipairs(self.Value) do if valid[n] then l[#l + 1] = n end end
		self.Value = l
	elseif self.Value ~= nil and not valid[self.Value] then
		self.Value = nil
	end
	Lib.Flags[self._flag] = self.Value
	self:_render()
	if self._win._popupOwner == self._pill then self._win:_closePopup() end
end

function Container:Button(o)
	local r = newRow(self, o.Name, o.Description, 100)
	local b = make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(0, 30),
		AutomaticSize = X, BackgroundColor3 = T.pill, Text = o.ButtonText or "Run", Font = Enum.Font.GothamMedium, TextSize = 13,
		TextColor3 = T.text, AutoButtonColor = false }, r.row)
	corner(b, 11)
	stroke(b, T.line, 1, 0.5)
	pad(b, 16, 16, 0, 0)
	make("UISizeConstraint", { MinSize = Vector2.new(70, 30) }, b)
	b.MouseEnter:Connect(function() tween(b, 0.1, { BackgroundColor3 = T.redDeep }) end)
	b.MouseLeave:Connect(function() tween(b, 0.1, { BackgroundColor3 = T.pill }) end)
	b.Activated:Connect(function() fire(o.Callback) end)
	return { Button = b, Set = function() end }
end

function Container:Input(o)
	local r = newRow(self, o.Name, o.Description, 186)
	local obj = setmetatable({ Value = tostring(o.Default or ""), _flag = o.Flag or o.Name, _cb = o.Callback, _numeric = o.Numeric }, InputC)
	local frame = make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(186, 32),
		BackgroundColor3 = T.field, BorderSizePixel = 0 }, r.row)
	corner(frame, 12)
	local st = stroke(frame, T.line, 1, 0.3)
	obj._box = make("TextBox", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.text, PlaceholderText = o.Placeholder or "", PlaceholderColor3 = T.sub,
		Text = obj.Value, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true }, frame)
	obj._box.Focused:Connect(function() tween(st, 0.12, { Color = T.red, Transparency = 0.1 }) end)
	obj._box.FocusLost:Connect(function()
		tween(st, 0.12, { Color = T.line, Transparency = 0.3 })
		obj:Set(obj._box.Text)
	end)
	register(obj._flag, obj)
	return obj
end
function InputC.Set(self, v, silent)
	v = tostring(v or "")
	if self._numeric then v = v:gsub("[^%d%.%-]", "") end
	self.Value = v
	self._box.Text = v
	Lib.Flags[self._flag] = v
	if not silent then fire(self._cb, v) end
end

function Container:Keybind(o)
	local r = newRow(self, o.Name, o.Description, 110)
	local obj = setmetatable({ Value = o.Default or "K", _flag = o.Flag or o.Name, _cb = o.Callback }, KeyC)
	local b = make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(110, 32),
		BackgroundColor3 = T.pill, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.text, Text = obj.Value, AutoButtonColor = false }, r.row)
	corner(b, 11)
	stroke(b, T.line, 1, 0.5)
	obj._b = b
	register(obj._flag, obj)
	b.Activated:Connect(function()
		local win = r.win
		if win._listening then return end
		win._listening = true
		b.Text = "Press a key..."
		local c
		c = UserInputService.InputBegan:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
			c:Disconnect()
			win._listenConn = nil
			if i.KeyCode ~= Enum.KeyCode.Escape then obj:Set(i.KeyCode.Name) else b.Text = obj.Value end
			task.defer(function() win._listening = false end)
		end)
		win._listenConn = c   -- kept so Destroy() can clean it up if no key is ever pressed
	end)
	return obj
end
function KeyC.Set(self, v, silent)
	v = typeof(v) == "EnumItem" and v.Name or tostring(v)
	if not pcall(function() return Enum.KeyCode[v] end) or Enum.KeyCode[v] == nil then return end
	self.Value = v
	self._b.Text = v
	Lib.Flags[self._flag] = v
	if not silent then fire(self._cb, v) end
end

function Container:Label(text)
	local r = newRow(self, text, nil, 0, 34)
	r.title.Font = Enum.Font.GothamMedium
	r.title.TextSize = 13
	r.title.TextColor3 = T.navText
	r.title.TextWrapped = true
	r.title.TextTruncate = Enum.TextTruncate.None
	r.title.AutomaticSize = Y
	r.title.Size = UDim2.new(1, 0, 0, 0)
	return setmetatable({ _t = r.title }, LabelC)
end
function LabelC.Set(self, text) self._t.Text = tostring(text) end

function Container:Paragraph(title, text)
	local r = newRow(self, title, text or "", 0)
	r.sub.Visible = true
	r.sub.TextSize = 13
	r.sub.TextColor3 = T.navText
	return setmetatable({ _r = r }, ParaC)
end
function ParaC.Set(self, title, text)
	if text == nil then text = title title = nil end
	if title then self._r.title.Text = tostring(title) end
	self._r.sub.Text = tostring(text)
end

function Container:Stats() return Dummy end
function Container:Columns() return Dummy, Dummy end

---------------------------------------------------------------------
-- Sections / tabs
---------------------------------------------------------------------
function Tab:Section(name)
	self._n += 1
	local holder = make("Frame", { Name = "Section", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, BackgroundTransparency = 1,
		LayoutOrder = self._n, Visible = false }, self.page)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, holder)

	-- clickable header: folds / unfolds the section card
	local head = make("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false, LayoutOrder = 1 }, holder)
	local lbl = make("TextLabel", { Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
		TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, Text = tostring(name) }, head)
	pad(lbl, 2, 0, 0, 4)
	local arrow = make("TextLabel", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.sub, Text = "▾" }, head)

	local card = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Y, BackgroundColor3 = T.card, BorderSizePixel = 0, LayoutOrder = 2 }, holder)
	corner(card, 16)
	stroke(card, T.line, 1, 0.55)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)

	local sec = { Name = tostring(name), Holder = holder, label = lbl, card = card, entries = {}, _rows = 0, _open = true, _forceOpen = false }
	function sec.refresh()
		local open = sec._open or sec._forceOpen
		card.Visible = open
		arrow.Text = open and "▾" or "▸"
	end
	head.MouseEnter:Connect(function() tween(arrow, 0.12, { TextColor3 = T.white }) end)
	head.MouseLeave:Connect(function() tween(arrow, 0.12, { TextColor3 = T.sub }) end)
	head.Activated:Connect(function()
		sec._open = not sec._open
		sec.refresh()
	end)

	self.Sections[#self.Sections + 1] = sec
	self._sec = sec
	return sec
end

function Window:Tab(a, b, c)
	local name, desc
	if type(a) == "table" then name, desc = a.Name, a.Description else name, desc = a, c end
	if name == "Home" then return Dummy end
	local idx = #self.Tabs + 1
	local tab = setmetatable({ Name = name, Description = desc or "", Sections = {}, _win = self, _idx = idx, _n = 0 }, Tab)
	tab.page = make("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = T.redLine, ScrollBarImageTransparency = 0.3,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Y, Visible = false }, self._content)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tab.page)
	pad(tab.page, 4, 10, 4, 16)

	local btn = make("TextButton", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = T.white, BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false, LayoutOrder = idx }, self._list)
	corner(btn, 18)
	local ip = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(27.5, 17.5), Size = UDim2.fromOffset(23, 23), BackgroundTransparency = 1 }
	local icon = make("ImageLabel", { AnchorPoint = ip.AnchorPoint, Position = ip.Position, Size = ip.Size, BackgroundTransparency = 1,
		Image = "", ScaleType = Enum.ScaleType.Fit, ImageTransparency = 0.25 }, btn)
	local fb = make("TextLabel", { AnchorPoint = ip.AnchorPoint, Position = ip.Position, Size = ip.Size, BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = T.navText, Text = tostring(name):sub(1, 1) }, btn)
	setIcon(icon, TAB_ICON[name] or "autofarm", function() fb.Visible = false end)
	local lbl = make("TextLabel", { Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -66, 1, 0), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = T.navText, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(name) }, btn)
	tab._btn, tab._icon, tab._lbl = btn, icon, lbl
	btn.Activated:Connect(function() self:SelectTab(name) end)
	btn.MouseEnter:Connect(function()
		if self.Current ~= tab then tween(btn, 0.15, { BackgroundTransparency = 0.93 }) tween(lbl, 0.15, { Position = UDim2.fromOffset(68, 0) }) end
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, 0.15, { BackgroundTransparency = 1 })
		tween(lbl, 0.15, { Position = UDim2.fromOffset(62, 0) })
	end)
	btn.MouseButton1Down:Connect(function() tween(icon, 0.08, { Size = UDim2.fromOffset(19, 19) }) end)
	btn.MouseButton1Up:Connect(function() tweenE(icon, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Size = UDim2.fromOffset(23, 23) }) end)

	self.Tabs[idx] = tab
	self._byName[name] = tab
	self:_relayoutTabs()
	return tab
end

function Window:_selY(tab)
	for i, t in ipairs(self._sorted or {}) do if t == tab then return 2 + (i - 1) * PITCH end end
	return 2
end
function Window:_relayoutTabs()
	local list = {}
	for _, t in ipairs(self.Tabs) do list[#list + 1] = t end
	table.sort(list, function(a, b) return (a.Order or 1000 + a._idx) < (b.Order or 1000 + b._idx) end)
	self._sorted = list
	for i, t in ipairs(list) do t._btn.LayoutOrder = i end
	if self.Current and self._selector then self._selector.Position = UDim2.fromOffset(2, self:_selY(self.Current)) end
end

function Window:_setHeader(tab, fade, dir)
	local ht, hs = self._hTitle, self._hSub
	ht.Text, hs.Text = tab.Name, tab.Description or ""
	if fade then
		dir = dir or 1
		ht.TextTransparency, hs.TextTransparency = 1, 1
		ht.Position, hs.Position = UDim2.fromOffset(236 + dir * 26, 13), UDim2.fromOffset(236 + dir * 36, 46)
		tweenE(ht, 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { TextTransparency = 0, Position = UDim2.fromOffset(236, 13) })
		tweenE(hs, 0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { TextTransparency = 0, Position = UDim2.fromOffset(236, 46) })
	end
end

function Window:SelectTab(name)
	local tab = self._byName[name] or (self._sorted and self._sorted[1])
	if not tab then return end
	self:_closePopup()
	local prev = self.Current
	if prev == tab then return end
	self.Current = tab
	for _, t in ipairs(self.Tabs) do
		local on = t == tab
		tween(t._btn, 0.15, { BackgroundTransparency = 1 })
		tween(t._icon, 0.18, { ImageTransparency = on and 0 or 0.25 })
		tween(t._lbl, 0.18, { TextColor3 = on and T.white or T.navText, Position = UDim2.fromOffset(62, 0) })
		t._lbl.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	local sel = self._selector
	local y1 = self:_selY(tab)
	self._selGen += 1
	local sg = self._selGen
	if prev then
		local top = sel.Position.Y.Offset
		local nt, nb = math.min(top, y1), math.max(top + sel.Size.Y.Offset, y1 + 35)
		tween(sel, 0.13, { Position = UDim2.fromOffset(2, nt), Size = UDim2.fromOffset(200, nb - nt) })
		task.delay(0.13, function()
			if self._selGen ~= sg or not sel.Parent then return end
			tweenE(sel, 0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = UDim2.fromOffset(2, y1), Size = UDim2.fromOffset(200, 35) })
		end)
		local ic = tab._icon
		ic.Rotation = -16
		tweenE(ic, 0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Rotation = 0 })
		-- keep the selected tab in view in the scrolling sidebar
		local sb = self._sidebar
		if y1 < sb.CanvasPosition.Y then sb.CanvasPosition = Vector2.new(0, math.max(y1 - 2, 0))
		elseif y1 + 37 > sb.CanvasPosition.Y + sb.AbsoluteSize.Y / math.max(self._scale.Scale, 0.01) then
			sb.CanvasPosition = Vector2.new(0, y1 + 37 - sb.AbsoluteSize.Y / math.max(self._scale.Scale, 0.01)) end
	else
		sel.Position, sel.Size = UDim2.fromOffset(2, y1), UDim2.fromOffset(200, 35)
	end

	self._swGen += 1
	local gen = self._swGen
	local newPage = tab.page
	if not prev then
		for _, t in ipairs(self.Tabs) do t.page.Visible = (t.page == newPage) end
		self._visiblePage = newPage
		self:_setHeader(tab, false)
		return
	end
	local oldPage = self._visiblePage or prev.page
	local ip, np
	for i, t in ipairs(self._sorted) do
		if t == prev then ip = i end
		if t == tab then np = i end
	end
	local dir = (np and ip and np > ip) and 1 or -1
	for _, t in ipairs(self.Tabs) do if t.page ~= oldPage then t.page.Visible = false end end
	oldPage.Visible = true
	local cg = self._content
	tweenE(oldPage, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Position = UDim2.fromOffset(-dir * 40, 0) })
	tweenE(cg, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
	tweenE(self._hTitle, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { TextTransparency = 1, Position = UDim2.fromOffset(236 - dir * 24, 13) })
	tweenE(self._hSub, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { TextTransparency = 1, Position = UDim2.fromOffset(236 - dir * 30, 46) })
	task.delay(0.16, function()
		if self._swGen ~= gen or self.Destroyed then return end
		oldPage.Visible = false
		oldPage.Position = UDim2.fromOffset(0, 0)
		newPage.Position = UDim2.fromOffset(dir * 70, 0)
		newPage.CanvasPosition = Vector2.new(0, 0)
		newPage.Visible = true
		self._visiblePage = newPage
		self:_setHeader(tab, true, dir)
		tweenE(newPage, 0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = UDim2.fromOffset(0, 0) })
		tween(cg, 0.35, { GroupTransparency = 0 })
	end)
end

function Window:_search(q)
	self:_closePopup()
	q = trim(q):lower()
	local first, curHas
	for _, t in ipairs(self._sorted or {}) do
		local pageHas = false
		for _, sec in ipairs(t.Sections) do
			local secMatch = q ~= "" and sec.Name:lower():find(q, 1, true) ~= nil
			local anyVis, isFirst = false, true
			for _, e in ipairs(sec.entries) do
				local vis = q == "" or secMatch or e.text:find(q, 1, true) ~= nil
				e.group.Visible = vis
				if vis then
					if e.div then e.div.Visible = not isFirst end
					isFirst, anyVis = false, true
				end
			end
			sec.Holder.Visible = anyVis
			-- while searching, folded sections open so matches are never hidden
			sec._forceOpen = q ~= ""
			sec.refresh()
			pageHas = pageHas or anyVis
		end
		tween(t._lbl, 0.2, { TextTransparency = (q ~= "" and not pageHas) and 0.65 or 0 })
		if pageHas then
			first = first or t
			if t == self.Current then curHas = true end
		end
	end
	if self._empty then self._empty.Visible = q ~= "" and first == nil end
	if q ~= "" and not curHas and first then self:SelectTab(first.Name) end
end

---------------------------------------------------------------------
-- Dropdown popup (always opens right under its button)
---------------------------------------------------------------------
function Window:_closePopup()
	self._pg += 1
	local g = self._pg
	local p = self._popup
	self._popup, self._popupOwner = nil, nil
	if self._catcher then self._catcher.Visible = false end
	if p then
		pcall(function() tweenE(p, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Size = UDim2.new(p.Size.X.Scale, p.Size.X.Offset, 0, 0) }) end)
		task.delay(0.15, function()
			pcall(function() p:Destroy() end)
			if self._pg == g and self._overlay and not self._popup then self._overlay.Visible = false end
		end)
	elseif self._overlay then
		self._overlay.Visible = false
	end
end

function Window:_openPopup(pill, dd)
	if self._popup and self._popupOwner == pill then self:_closePopup() return end
	self:_closePopup()
	local overlay = self._overlay
	overlay.Visible = true
	self._catcher.Visible = true
	self._popupOwner = pill
	local wantH = math.min(#dd.Options * 30 + 10, 220)
	local function room()
		local oPos, oSize = overlay.AbsolutePosition, overlay.AbsoluteSize
		local eff = math.max(oSize.X / MW, 0.01)
		return ((oPos.Y + oSize.Y - 6) - (pill.AbsolutePosition.Y + pill.AbsoluteSize.Y)) / eff - 4
	end
	local sf = pill:FindFirstAncestorOfClass("ScrollingFrame")
	for _ = 1, 3 do
		local free = room()
		if not sf or free >= wantH then break end
		local before = sf.CanvasPosition.Y
		sf.CanvasPosition = Vector2.new(0, before + (wantH - free) + 4)
		RunService.Heartbeat:Wait()
		if self._popupOwner ~= pill then return end
		if math.abs(sf.CanvasPosition.Y - before) < 0.5 then break end
	end
	local h = math.min(wantH, math.max(room(), 60))
	local oPos, oSize, pPos, pSize = overlay.AbsolutePosition, overlay.AbsoluteSize, pill.AbsolutePosition, pill.AbsoluteSize
	local fullSize = UDim2.new(pSize.X / oSize.X, 0, 0, h)
	local popup = make("ScrollingFrame", { Position = UDim2.new((pPos.X - oPos.X) / oSize.X, 0, (pPos.Y + pSize.Y - oPos.Y) / oSize.Y, 4),
		Size = UDim2.new(fullSize.X.Scale, 0, 0, 0), BackgroundColor3 = T.pill, BorderSizePixel = 0, ScrollBarThickness = 3,
		ScrollBarImageColor3 = T.redLine, CanvasSize = UDim2.new(), AutomaticCanvasSize = Y, ZIndex = 2 }, overlay)
	self._popup = popup
	corner(popup, 12)
	stroke(popup, T.redLine, 1, 0.3)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, popup)
	pad(popup, 4, 4, 5, 5)
	tweenE(popup, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Size = fullSize })

	local refreshers = {}
	for i, name in ipairs(dd.Options) do
		local item = make("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.redDeep, BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, LayoutOrder = i, ZIndex = 2 }, popup)
		corner(item, 8)
		local box = corner(make("Frame", { Position = UDim2.new(0, 8, 0.5, -8), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = T.card,
			BorderSizePixel = 0, ZIndex = 3 }, item), 4)
		local bs = stroke(box, T.sub, 1.5, 0.25)
		local function arm(cx, cy, len, rot)
			return make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(2, len),
				Rotation = rot, BackgroundColor3 = T.white, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, box)
		end
		local a1, a2 = arm(5.2, 9.6, 5, -45), arm(9.6, 7.6, 9, 45)
		local label = make("TextLabel", { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -40, 1, 0), BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.text, ZIndex = 2, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(name), TextTransparency = 1 }, item)
		task.delay(0.06 + i * 0.02, function() if label.Parent then tween(label, 0.2, { TextTransparency = 0 }) end end)
		local function refresh()
			local on = false
			if dd.Multi then for _, v in ipairs(dd.Value) do if v == name then on = true end end else on = dd.Value == name end
			box.BackgroundColor3 = on and T.red or T.card
			bs.Color = on and T.red or T.sub
			a1.Visible, a2.Visible = on, on
			item.BackgroundTransparency = on and 0.5 or 1
			label.TextColor3 = on and T.white or Color3.fromRGB(205, 200, 214)
		end
		refreshers[#refreshers + 1] = refresh
		refresh()
		item.Activated:Connect(function()
			if dd.Multi then
				local s = {}
				for _, v in ipairs(dd.Value) do s[v] = true end
				s[name] = (not s[name]) or nil
				local list = {}
				for _, opt in ipairs(dd.Options) do if s[opt] then list[#list + 1] = opt end end
				dd:Set(list)
			else
				dd:Set(name)
			end
			for _, f in ipairs(refreshers) do f() end
			if not dd.Multi then self:_closePopup() end
		end)
	end
end

---------------------------------------------------------------------
-- Notify / config / visibility
---------------------------------------------------------------------
function Window:Notify(o)
	o = o or {}
	local k = ({ Success = "ok", Error = "err", Warning = "warn", Info = "info" })[o.Type or "Info"] or "info"
	toast(k, tostring(o.Title or self._title or "Vex Hub"), tostring(o.Content or ""), o.Duration or 5)
end
function Window:SetPalette() end

function Window:SaveConfig(name)
	if not (writefile and isfile) then return false end
	return (pcall(function()
		local dir = Lib.Folder .. "/configs"
		if makefolder and isfolder then
			if not isfolder(Lib.Folder) then makefolder(Lib.Folder) end
			if not isfolder(dir) then makefolder(dir) end
		end
		local data = {}
		for k, v in pairs(Lib.Flags) do data[k] = typeof(v) == "EnumItem" and tostring(v) or v end
		writefile(dir .. "/" .. name .. ".json", HttpService:JSONEncode(data))
	end))
end
function Window:LoadConfig(name)
	if not (readfile and isfile) then return false end
	local path = Lib.Folder .. "/configs/" .. name .. ".json"
	local ok, data = pcall(function() return isfile(path) and HttpService:JSONDecode(readfile(path)) or nil end)
	if not ok or type(data) ~= "table" then return false end
	for pass = 1, 2 do                -- values first, toggles last
		for flag, val in pairs(data) do
			local opt = Lib.Options[flag]
			if opt and (opt._isToggle == true) == (pass == 2) and (opt.Value == nil or type(val) == type(opt.Value)) then
				pcall(opt.Set, opt, val)
			end
		end
	end
	return true
end

function Window:_bounds()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local fit = math.min((vp.X - 24) / MW, (vp.Y - 24) / MH)
	local hi = math.max(0.4, math.min(1.3, fit))
	return math.min(0.6, hi), hi
end

function Window:_applyScale()
	local lo, hi = self:_bounds()
	self._k = math.clamp(self._k, lo, hi)
	self._kTarget = math.clamp(self._kTarget or self._k, lo, hi)
	self._scale.Scale = self._k * self._pop.Value
	return lo, hi
end

function Window:_show(on)
	if self._shown == on or self.Destroyed then return end
	self._shown = on
	self._gen += 1
	local g = self._gen
	local main = self._main
	if on then
		self.Visible = true
		main.Visible = true
		main.GroupTransparency = 1
		-- put the sidebar list back exactly where it was before the window was hidden
		local sb, keep = self._sidebar, self._sbPos
		if sb and keep then
			task.spawn(function()
				for _ = 1, 3 do
					RunService.Heartbeat:Wait()
					if sb.Parent then sb.CanvasPosition = keep end
				end
			end)
		end
		self._pop.Value = 0.85
		tween(main, 0.3, { GroupTransparency = 0 })
		tweenE(self._pop, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Value = 1 })
		self._stGrad.Rotation = -135
		tweenE(self._stGrad, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Rotation = 45 })
	else
		self._sbPos = self._sidebar and self._sidebar.CanvasPosition or nil     -- remember the list position
		self.Visible = false
		self:_closePopup()
		tweenE(main, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
		tweenE(self._pop, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Value = 0.92 })
		task.delay(0.22, function() if self._gen == g and not self._shown then main.Visible = false end end)
	end
end

function Window:_minimize(min)
	self._minimized = min
	self:_show(not min)
	local mini = self._mini
	if min then
		mini.Visible = true
		mini.Position = UDim2.new(0.5, 0, 0, -30)
		tweenE(mini, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 0, 10) })
	else
		tweenE(mini, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Position = UDim2.new(0.5, 0, 0, -30) })
		task.delay(0.22, function() if not self._minimized then mini.Visible = false end end)
	end
end

-- lets the hub change the key that hides / shows the window
function Window:SetMenuKey(name)
	if typeof(name) == "EnumItem" then name = name.Name end
	if type(name) == "string" and pcall(function() return Enum.KeyCode[name] end) and Enum.KeyCode[name] ~= nil then
		self._keyName = name
	end
end

function Window:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true
	self.Visible = false
	pcall(function() self:_closePopup() end)
	if self._listenConn then
		pcall(function() self._listenConn:Disconnect() end)
		self._listenConn = nil
	end
	for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
	pcall(function() self.Gui:Destroy() end)
	task.delay(6.5, function() pcall(function() if toastGui then toastGui:Destroy() toastGui = nil end end) end)
end

---------------------------------------------------------------------
-- Build the window
---------------------------------------------------------------------
local function buildGui(W, opts)
	local function track(c) W._conns[#W._conns + 1] = c return c end
	W.track = track
	local title = tostring(opts.Title or "Vex Hub")
	W._title = title
	local brandText = brandOf(title)

	local gui = make("ScreenGui", { Name = "VexHubUI", ResetOnSpawn = false, DisplayOrder = 2147483646,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })
	pcall(function() gui.OnTopOfCoreBlur = true end)      -- stays above the Roblox menu's dark blur
	W.Gui = gui
	local main = make("CanvasGroup", { Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(MW, MH), BackgroundTransparency = 1, BorderSizePixel = 0, GroupTransparency = 1 }, gui)
	corner(main, RAD)
	W._main = main
	W._scale = make("UIScale", { Scale = 1 }, main)
	W._pop = Instance.new("NumberValue")
	W._pop.Value = 1
	track(W._pop.Changed:Connect(function() W:_applyScale() end))
	W._stGrad = borderGradient(stroke(main, T.red, 2, 0), 45)

	local body = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.white, BorderSizePixel = 0 }, main)
	corner(body, RAD)
	gradient(body, Color3.fromRGB(21, 21, 25), Color3.fromRGB(15, 15, 18), 135)
	make("Frame", { Size = UDim2.fromOffset(SIDE_W, MH), BackgroundColor3 = T.side, BorderSizePixel = 0 }, body)
	make("Frame", { Position = UDim2.fromOffset(SIDE_W - 1, 0), Size = UDim2.fromOffset(2, MH), BackgroundColor3 = T.red,
		BackgroundTransparency = 0.15, BorderSizePixel = 0 }, body)

	-- header: drag area + window buttons
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1 }, body)
	local function winButton(glyph, fromRight)
		local b = make("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -(fromRight + 15), 0, 36), Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = T.btn, Text = glyph, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.text, AutoButtonColor = false }, top)
		corner(b, 9)
		stroke(b, T.line, 1, 0.3)
		b.MouseEnter:Connect(function() tween(b, 0.1, { BackgroundColor3 = T.redDeep }) end)
		b.MouseLeave:Connect(function() tween(b, 0.1, { BackgroundColor3 = T.btn }) end)
		press(b, 1.1, 0.9)
		return b
	end
	winButton("−", 52).Activated:Connect(function()
		W:_minimize(true)
		toast("info", "UI Minimized", "Press " .. tostring(W._keyName) .. " to open it again.", 3.5)
	end)
	winButton("×", 14).Activated:Connect(function()
		toast("info", "UI Closed", W._title .. " was unloaded.", 4)
		W:Destroy()
	end)
	do   -- drag
		local dragging, ds, sp
		top.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging, ds, sp = true, i.Position, main.Position
			end
		end)
		track(UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - ds
				local av = gui.AbsoluteSize
				main.Position = UDim2.new(sp.X.Scale + d.X / av.X, sp.X.Offset, sp.Y.Scale + d.Y / av.Y, sp.Y.Offset)
				if W._syncGrip then W._syncGrip() end
			end
		end))
		track(UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end))
	end

	-- logo + brand
	local logo = make("ImageLabel", { Position = UDim2.fromOffset(18, 15), Size = UDim2.fromOffset(62, 46), BackgroundTransparency = 1,
		Image = "", ScaleType = Enum.ScaleType.Fit }, body)
	setIcon(logo, "logo")
	make("TextLabel", { BackgroundTransparency = 1, RichText = true, Text = brandText, Font = Enum.Font.GothamBlack, TextSize = 22,
		Position = UDim2.fromOffset(94, 24), Size = UDim2.fromOffset(120, 30), TextXAlignment = Enum.TextXAlignment.Left }, body)

	-- search
	local sbox = corner(make("Frame", { Position = UDim2.fromOffset(9, 72), Size = UDim2.fromOffset(200, 37), BackgroundColor3 = T.field, BorderSizePixel = 0 }, body), 18)
	local sst = stroke(sbox, T.line, 1, 0.3)
	local mag = make("Frame", { Position = UDim2.fromOffset(13, 9), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1 }, sbox)
	do
		local ring = corner(make("Frame", { Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1 }, mag), 7)
		stroke(ring, T.navText, 2, 0)
		corner(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(8, 2.4), Rotation = 45,
			BackgroundColor3 = T.navText, BorderSizePixel = 0 }, mag), 1)
	end
	local simg = make("ImageLabel", { Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(21, 21), BackgroundTransparency = 1, Image = "",
		ScaleType = Enum.ScaleType.Fit }, sbox)
	setIcon(simg, "search", function() mag.Visible = false end)
	local stxt = make("TextBox", { Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = T.text, PlaceholderText = "Search", PlaceholderColor3 = T.sub, Text = "",
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, sbox)
	stxt.Focused:Connect(function() tween(sst, 0.15, { Color = T.red, Transparency = 0.1 }) end)
	stxt.FocusLost:Connect(function() tween(sst, 0.15, { Color = T.line, Transparency = 0.3 }) end)
	stxt:GetPropertyChangedSignal("Text"):Connect(function() W:_search(stxt.Text) end)

	-- page title + subtitle
	W._hTitle = make("TextLabel", { Position = UDim2.fromOffset(236, 13), Size = UDim2.fromOffset(420, 34), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 28, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, body)
	W._hSub = make("TextLabel", { Position = UDim2.fromOffset(236, 46), Size = UDim2.fromOffset(420, 16), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Color3.fromRGB(176, 172, 196), TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, body)
	W._content = make("CanvasGroup", { Position = UDim2.fromOffset(236, 72), Size = UDim2.new(1, -252, 1, -86), BackgroundTransparency = 1, BorderSizePixel = 0 }, body)

	-- "no results" message shown while searching finds nothing
	W._empty = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(300, 24),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = T.sub, Text = "No results found",
		Visible = false, ZIndex = 5 }, W._content)

	-- sidebar (scrolls when there are many tabs) with the red selector pill behind the tab buttons
	local sidebar = make("ScrollingFrame", { Position = UDim2.fromOffset(7, 118), Size = UDim2.fromOffset(204, MH - 118 - 62 - 8),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Y }, body)
	W._sidebar = sidebar
	W._selector = corner(make("Frame", { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(200, 35), BackgroundColor3 = T.white,
		BorderSizePixel = 0 }, sidebar), 18)
	gradient(W._selector, Color3.fromRGB(216, 20, 38), Color3.fromRGB(46, 8, 14), 0)
	stroke(W._selector, T.red, 1.2, 0.15)
	W._list = make("Frame", { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(200, 0), AutomaticSize = Y, BackgroundTransparency = 1 }, sidebar)
	make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, W._list)
	make("Frame", { Name = "EndPad", Size = UDim2.fromOffset(200, 6), BackgroundTransparency = 1, LayoutOrder = 100000 }, W._list)

	-- session card
	local card = corner(make("Frame", { Position = UDim2.fromOffset(9, MH - 62), Size = UDim2.fromOffset(200, 50), BackgroundColor3 = T.white,
		BorderSizePixel = 0 }, body), 14)
	gradient(card, Color3.fromRGB(22, 21, 25), Color3.fromRGB(13, 13, 16), 90)
	stroke(card, T.line, 1, 0.25)
	local sicon = make("ImageLabel", { Position = UDim2.fromOffset(14, 9), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Image = "",
		ScaleType = Enum.ScaleType.Fit }, card)
	setIcon(sicon, "session")
	make("TextLabel", { Position = UDim2.fromOffset(58, 7), Size = UDim2.new(1, -62, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
		TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Session Active" }, card)
	local clock = make("TextLabel", { Position = UDim2.fromOffset(58, 25), Size = UDim2.new(1, -62, 0, 18), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.red, TextXAlignment = Enum.TextXAlignment.Left, Text = "0m 0s" }, card)
	local acc = 0
	track(RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 1 then
			acc = 0
			local left = (shared.VexSessionExpiry or 0) - os.time()
			clock.Text = left > 0 and fmtTime(left) or fmtTime(os.clock() - W._start)
		end
	end))

	W._overlay = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 50 }, body)
	W._catcher = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 1, Visible = false }, W._overlay)
	W._catcher.Activated:Connect(function() W:_closePopup() end)

	local twin = make("Frame", { Name = "GripHost", AnchorPoint = main.AnchorPoint, Position = main.Position,
		Size = UDim2.fromOffset(MW, MH), BackgroundTransparency = 1 }, gui)
	local twinScale = make("UIScale", { Scale = 1 }, twin)
	local gbox = make("Frame", { Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(34, 34),
		BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 5 }, twin)
	local ring = make("Frame", { Position = UDim2.fromOffset(-28, -28), Size = UDim2.fromOffset(56, 56),
		BackgroundTransparency = 1, ZIndex = 5 }, gbox)
	corner(ring, 28)
	local rs = stroke(ring, T.white, 2, 0.15)
	local grip = make("TextButton", { Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(36, 36),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 6 }, twin)
	-- copies the window's position / scale onto the grip host (every frame AND right after the window moves)
	local function syncGrip()
		if not W._shown then
			-- hidden or minimized: nothing to keep in sync
			if twin.Visible then twin.Visible = false end
			return
		end
		twin.Position = main.Position
		twinScale.Scale = W._scale.Scale
		twin.Visible = not W._minimized and W._pop.Value >= 0.999
	end
	W._syncGrip = syncGrip
	grip.MouseEnter:Connect(function() tween(rs, 0.12, { Transparency = 0 }) end)
	grip.MouseLeave:Connect(function() tween(rs, 0.12, { Transparency = 0.15 }) end)
	do
		local resizing, rStart, k0 = false, nil, 1
		grip.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				resizing, rStart, k0 = true, i.Position, W._k
				W._kTarget = W._k
				W:_closePopup()
			end
		end)
		-- the mouse only chooses the TARGET size
		track(UserInputService.InputChanged:Connect(function(i)
			if resizing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - rStart
				local w, h = MW * k0, MH * k0
				local lo, hi = W:_bounds()
				W._kTarget = math.clamp(k0 * (((w + d.X) / w + (h + d.Y) / h) / 2), lo, hi)
			end
		end))
		track(UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then resizing = false end
		end))

		-- ONE per-frame step: ease toward the target, keep the top-left corner fixed, sync the grip
		local function stepTo(newK)
			local before = W._scale.Scale
			W._k = newK
			W:_applyScale()
			local ds = W._scale.Scale - before
			if ds ~= 0 then
				local pos = main.Position
				main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + MW * ds / 2, pos.Y.Scale, pos.Y.Offset + MH * ds / 2)
			end
		end
		track(RunService.RenderStepped:Connect(function(dt)
			local diff = W._kTarget - W._k
			if math.abs(diff) > 0.0005 then
				stepTo(W._k + diff * math.min(1, dt * 28))
			elseif diff ~= 0 then
				stepTo(W._kTarget)
			end
			syncGrip()
		end))
	end

	-- minimized button (top center)
	local mini = make("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -30), Size = UDim2.fromOffset(200, 40),
		BackgroundTransparency = 1, Text = "", Visible = false, AutoButtonColor = false }, gui)
	local pill = corner(make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 30, 35), BorderSizePixel = 0 }, mini), 20)
	borderGradient(stroke(pill, T.red, 1.6, 0), 45)
	local row = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pill)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local mlogo = make("ImageLabel", { Size = UDim2.fromOffset(32, 24), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit, LayoutOrder = 1 }, row)
	setIcon(mlogo, "logo")
	make("TextLabel", { BackgroundTransparency = 1, RichText = true, Text = brandText, Font = Enum.Font.GothamBlack, TextSize = 18, AutomaticSize = X,
		Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2 }, row)
	press(mini, 1.1, 0.94)
	mini.Activated:Connect(function() W:_minimize(false) end)
	W._mini = mini

	-- menu key
	track(UserInputService.InputBegan:Connect(function(i, gp)
		if gp or W._listening or W.Destroyed or UserInputService:GetFocusedTextBox() then return end
		if i.KeyCode.Name == W._keyName then W:_minimize(not W._minimized) end
	end))
	if Workspace.CurrentCamera then track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() W:_applyScale() end)) end

	-- intro animation (runs once the script has parented the ScreenGui)
	local function intro()
		if W._introDone or W.Destroyed then return end
		W._introDone, W._shown = true, false
		W:_show(true)
	end
	gui:GetPropertyChangedSignal("Parent"):Connect(function() if gui.Parent then task.defer(intro) end end)
	if gui.Parent then task.defer(intro) end
	W:_applyScale()
end

function Lib:CreateWindow(opts)
	opts = opts or {}
	Lib.Folder = opts.Folder or Lib.Folder
	pcall(function()
		local g = getgenv()
		local old = g.VexHubWindow
		if old and not old.Destroyed then old:Destroy() end
	end)
	local W = setmetatable({ Tabs = {}, _byName = {}, Destroyed = false, Visible = true, Flags = Lib.Flags, Options = Lib.Options,
		_conns = {}, _start = os.clock(), _pg = 0, _gen = 0, _swGen = 0, _selGen = 0, _k = 1, _kTarget = 1, _shown = false, _minimized = false,
		_keyName = (typeof(opts.ToggleKey) == "EnumItem" and opts.ToggleKey.Name) or "RightShift" }, Window)
	buildGui(W, opts)

	if opts.SettingsTab then
		local st = W:Tab("Settings", "settings", "Interface, config and tools")
		st.Order = 1e6
		rawset(W, "SettingsTab", st)
		-- (empty on purpose: the hub script fills this tab)
	end
	pcall(function() getgenv().VexHubWindow = W end)
	return W
end

---------------------------------------------------------------------
-- Key verification window (yields until unlocked; returns true / false)
---------------------------------------------------------------------
function Lib:KeyGate(opts)
	opts = opts or {}
	local PASSWORD = trim(opts.Password)
	local SECONDS = tonumber(opts.SessionSeconds) or 5 * 3600
	local INVITE = trim(opts.Discord)
	local TITLE = tostring(opts.Title or "Vex Hub")
	if (shared.VexSessionExpiry or 0) - os.time() > 0 then return true end   -- session still valid

	local W, H, DIV_X, RX, RW = 580, 250, 220, 238, 322
	local BLACK = Color3.fromRGB(10, 10, 12)
	local FIELD = Color3.fromRGB(20, 20, 24)
	local FIELD_BRD = Color3.fromRGB(68, 68, 76)
	local BTN_DARK = Color3.fromRGB(22, 22, 26)
	local GREEN = Color3.fromRGB(80, 220, 120)
	local brandText = brandOf(TITLE)

	local conns, result, finished = {}, false, false
	local done = Instance.new("BindableEvent")
	local function track(c) conns[#conns + 1] = c return c end

	local gui = make("ScreenGui", { Name = "VexHubLogin", ResetOnSpawn = false, DisplayOrder = 2147483646,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })
	pcall(function() gui.OnTopOfCoreBlur = true end)
	mountGui(gui)

	local win = make("CanvasGroup", { Name = "Login", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, BorderSizePixel = 0, GroupTransparency = 1 }, gui)
	corner(win, 14)
	local bg = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.white, BorderSizePixel = 0 }, win)
	corner(bg, 14)
	gradient(bg, Color3.fromRGB(17, 17, 20), BLACK, 90)
	local strokeGrad = borderGradient(stroke(win, T.red, 1.6, 0), 45)

	local uiScale = make("UIScale", {}, win)
	local pop = Instance.new("NumberValue")
	pop.Value = 0.85
	local function rescale()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		uiScale.Scale = math.clamp(math.min((vp.X - 30) / W, (vp.Y - 30) / H, 1), 0.45, 1) * pop.Value
	end
	rescale()
	track(pop.Changed:Connect(rescale))
	if Workspace.CurrentCamera then
		track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale))
	end

	local function finish(ok)
		if finished then return end
		finished = true
		tweenE(win, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
		tweenE(pop, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Value = 0.92 })
		task.delay(0.22, function()
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			pcall(function() gui:Destroy() end)
			result = ok
			done:Fire()
		end)
	end

	-- drag area + close button
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, win)
	do
		local dragging, ds, sp
		top.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging, ds, sp = true, i.Position, win.Position
			end
		end)
		track(UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - ds
				local av = gui.AbsoluteSize
				win.Position = UDim2.new(sp.X.Scale + d.X / av.X, sp.X.Offset, sp.Y.Scale + d.Y / av.Y, sp.Y.Offset)
			end
		end))
		track(UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end))
	end
	local btnClose = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(26, 26), BackgroundColor3 = BTN_DARK, Text = "X", Font = Enum.Font.GothamBold,
		TextSize = 13, TextColor3 = T.white, AutoButtonColor = false }, top)
	corner(btnClose, 6)
	stroke(btnClose, Color3.fromRGB(58, 58, 66), 1, 0.2)
	btnClose.MouseEnter:Connect(function() tween(btnClose, 0.1, { BackgroundColor3 = T.redDeep }) end)
	btnClose.MouseLeave:Connect(function() tween(btnClose, 0.1, { BackgroundColor3 = BTN_DARK }) end)
	press(btnClose, 1.12, 0.88)
	btnClose.Activated:Connect(function()
		toast("info", "UI Closed", TITLE .. " was not loaded.", 4)
		finish(false)
	end)

	-- LEFT: logo + brand, divider
	local logo = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(DIV_X / 2, 50),
		Size = UDim2.fromOffset(130, 100), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit }, win)
	setIcon(logo, "logo")
	make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(DIV_X / 2, 158),
		Size = UDim2.fromOffset(200, 40), BackgroundTransparency = 1, RichText = true, Font = Enum.Font.GothamBlack,
		TextSize = 34, Text = brandText }, win)
	make("Frame", { Position = UDim2.fromOffset(DIV_X, 36), Size = UDim2.fromOffset(1, H - 72),
		BackgroundColor3 = T.red, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, win)

	-- RIGHT section
	local right = make("Frame", { Position = UDim2.fromOffset(RX, 0), Size = UDim2.fromOffset(RW, H), BackgroundTransparency = 1 }, win)

	local function spaced(s)
		local words = {}
		for w in s:gmatch("%S+") do
			words[#words + 1] = (w:gsub("(.)", "%1 "):gsub(" $", ""))
		end
		return table.concat(words, "   ")
	end
	local heading = make("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.fromOffset(RW, 20), BackgroundTransparency = 1 }, right)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, heading)
	make("Frame", { Size = UDim2.fromOffset(26, 1), BackgroundColor3 = T.red, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = 1 }, heading)
	make("TextLabel", { Size = UDim2.fromOffset(0, 20), AutomaticSize = X, BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
		TextSize = 12, TextColor3 = T.red, Text = spaced("KEY VERIFICATION"), LayoutOrder = 2 }, heading)
	make("Frame", { Size = UDim2.fromOffset(26, 1), BackgroundColor3 = T.red, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = 3 }, heading)

	local subtitle = make("TextLabel", { Position = UDim2.fromOffset(0, 66), Size = UDim2.fromOffset(RW, 16), BackgroundTransparency = 1,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(160, 156, 170), Text = "Enter the key to access the hub." }, right)

	-- key box
	local inputFrame = make("Frame", { Position = UDim2.fromOffset(0, 96), Size = UDim2.fromOffset(RW, 40),
		BackgroundColor3 = FIELD, BorderSizePixel = 0 }, right)
	corner(inputFrame, 8)
	local inStroke = stroke(inputFrame, FIELD_BRD, 1, 0.1)
	local keyImg = make("ImageLabel", { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit }, inputFrame)
	setIcon(keyImg, "lock")
	local box = make("TextBox", { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -82, 1, 0), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = T.text, PlaceholderText = "Enter key...",
		PlaceholderColor3 = Color3.fromRGB(120, 116, 130), Text = "", TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false }, inputFrame)
	local eye = make("ImageButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit,
		AutoButtonColor = false }, inputFrame)
	press(eye, 1.12, 0.88)
	box.Focused:Connect(function() tween(inStroke, 0.12, { Color = Color3.fromRGB(150, 36, 48) }) end)
	box.FocusLost:Connect(function() tween(inStroke, 0.12, { Color = FIELD_BRD }) end)

	-- password masking (the real value is kept in `real`)
	local real, shown, updating = "", false, false
	local BULLET = "•"
	local eyeAssets = {}
	local function updateEye()
		local want = shown and eyeAssets.open or eyeAssets.crossed
		if want then
			eye.Image, eye.ImageTransparency = want, 0
		elseif eyeAssets.open then
			eye.Image, eye.ImageTransparency = eyeAssets.open, shown and 0 or 0.55
		end
	end
	task.spawn(function()
		eyeAssets.open = resolveIcon("eyeOpen")
		eyeAssets.crossed = resolveIcon("eyeCrossed")
		if eye.Parent then updateEye() end
	end)
	local function render()
		updating = true
		box.Text = shown and real or string.rep(BULLET, utf8.len(real) or 0)
		updating = false
		updateEye()
	end
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if updating then return end
		if shown then
			real = box.Text
		else
			local old, new, idx = {}, {}, 0
			for _, cp in utf8.codes(real) do old[#old + 1] = utf8.char(cp) end
			local okc = pcall(function()
				for _, cp in utf8.codes(box.Text) do
					local ch = utf8.char(cp)
					if ch == BULLET then
						idx += 1
						new[#new + 1] = old[idx] or ""
					else
						new[#new + 1] = ch
					end
				end
			end)
			if okc then real = table.concat(new) end
			render()
		end
	end)
	eye.Activated:Connect(function()
		shown = not shown
		render()
	end)
	render()

	-- Unlock button
	local unlock = make("TextButton", { Position = UDim2.fromOffset(0, 146), Size = UDim2.fromOffset(RW, 40),
		BackgroundColor3 = T.white, Text = "", AutoButtonColor = false }, right)
	corner(unlock, 8)
	gradient(unlock, Color3.fromRGB(206, 34, 50), Color3.fromRGB(128, 16, 28), 90)
	stroke(unlock, Color3.fromRGB(255, 96, 106), 1, 0.65)
	local unlockRow = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, unlock)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, unlockRow)
	make("TextLabel", { Size = UDim2.fromOffset(0, 20), AutomaticSize = X, BackgroundTransparency = 1, Text = "Unlock",
		Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.white, ZIndex = 2, LayoutOrder = 1 }, unlockRow)
	local unlockIcon = make("ImageLabel", { Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Image = "",
		ScaleType = Enum.ScaleType.Fit, Visible = false, ZIndex = 2, LayoutOrder = 2 }, unlockRow)
	setIcon(unlockIcon, "unlock", function() unlockIcon.Visible = true end)
	unlock.MouseEnter:Connect(function() tween(unlock, 0.1, { BackgroundTransparency = 0.12 }) end)
	unlock.MouseLeave:Connect(function() tween(unlock, 0.1, { BackgroundTransparency = 0 }) end)
	press(unlock, 1.03, 0.96)

	-- Discord button
	local DW = 150
	local discordPos = UDim2.fromOffset(math.floor((RW - DW) / 2), 198)
	local discord = make("TextButton", { Position = discordPos, Size = UDim2.fromOffset(DW, 28),
		BackgroundColor3 = BTN_DARK, Text = "", AutoButtonColor = false }, right)
	corner(discord, 8)
	local dStroke = stroke(discord, Color3.fromRGB(120, 28, 38), 1, 0.1)
	local discordRow = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, discord)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, discordRow)
	local discordIcon = make("ImageLabel", { Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Image = "",
		ScaleType = Enum.ScaleType.Fit, Visible = false, LayoutOrder = 1 }, discordRow)
	setIcon(discordIcon, "discord", function() discordIcon.Visible = true end)
	make("TextLabel", { Size = UDim2.fromOffset(0, 18), AutomaticSize = X, BackgroundTransparency = 1, Text = "Discord Server",
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.text, LayoutOrder = 2 }, discordRow)
	discord.MouseEnter:Connect(function()
		tween(discord, 0.1, { BackgroundColor3 = T.redDeep })
		tween(dStroke, 0.1, { Color = T.red })
	end)
	discord.MouseLeave:Connect(function()
		tween(discord, 0.1, { BackgroundColor3 = BTN_DARK })
		tween(dStroke, 0.1, { Color = Color3.fromRGB(120, 28, 38) })
	end)
	press(discord, 1.06, 0.94)

	-- opens the invite in the default browser, then the Discord app, then copies it
	local function openInvite(link)
		local opened = false
		pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(link)
			opened = true
		end)
		if opened then return "browser" end
		local helper = openurl or open_url or openbrowser
		if helper and pcall(helper, link) then return "browser" end
		local req = (syn and syn.request) or request or http_request or (http and http.request)
		local code = link:match("discord%.gg/([%w%-_]+)") or link:match("discord%.com/invite/([%w%-_]+)")
		if req and code then
			local ok, res = pcall(req, {
				Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
				Headers = { ["Content-Type"] = "application/json", ["Origin"] = "https://discord.com" },
				Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", args = { code = code }, nonce = HttpService:GenerateGUID(false) }),
			})
			if ok and type(res) == "table" and (res.Success == true or res.StatusCode == 200) then return "app" end
		end
		if setclipboard and pcall(setclipboard, link) then return "copied" end
		return "none"
	end
	discord.Activated:Connect(function()
		if INVITE == "" then
			toast("info", "Discord Server", "No invite link set.", 4)
			return
		end
		local how = openInvite(INVITE)
		if how == "browser" then
			toast("info", "Discord Server", "Opening the invite in your browser...", 4)
		elseif how == "app" then
			toast("info", "Discord Server", "Opening the invite in the Discord app...", 4)
		elseif how == "copied" then
			toast("info", "Discord Server", "Couldn't open a browser. Invite copied to your clipboard.", 5)
		else
			toast("info", "Discord Server", INVITE, 7)
		end
	end)

	local function shake()
		for _, dx in ipairs({ 8, -8, 5, -5, 0 }) do
			tween(inputFrame, 0.04, { Position = UDim2.fromOffset(dx, 96) })
			task.wait(0.045)
		end
	end
	local busy = false
	local fails, lockUntil = 0, 0
	local function submit()
		if busy or finished then return end
		-- attempt lockout
		if os.clock() < lockUntil then
			toast("warn", "Too many attempts", "Try again in " .. math.ceil(lockUntil - os.clock()) .. "s.", 3)
			return
		end
		if PASSWORD ~= "" and trim(real):lower() == PASSWORD:lower() then
			busy = true
			fails = 0
			shared.VexSessionExpiry = os.time() + SECONDS
			tween(inStroke, 0.15, { Color = GREEN })
			toast("ok", "Access Granted!", "Welcome! No password needed for " .. fmtNum(SECONDS / 3600) .. " hours.", 6)
			real = ""
			render()
			task.wait(0.35)
			finish(true)
		else
			fails += 1
			if fails >= 5 then lockUntil = os.clock() + 15 * (fails - 4) end
			inStroke.Color = Color3.fromRGB(255, 70, 80)
			toast("err", "Access Denied", "Incorrect password. Please try again.", 3.5)
			real = ""
			render()
			task.spawn(shake)
			task.delay(1, function()
				if inStroke.Parent then inStroke.Color = FIELD_BRD end
			end)
		end
	end
	unlock.Activated:Connect(submit)
	box.FocusLost:Connect(function(enter) if enter then submit() end end)

	-- open animation: fade + pop, border spin, right-hand items slide in one by one
	local function slideIn(o, delay)
		local p = o.Position
		o.Position = p + UDim2.fromOffset(30, 0)
		task.delay(delay, function()
			if o.Parent then tweenE(o, 0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = p }) end
		end)
	end
	slideIn(heading, 0.18)
	slideIn(subtitle, 0.24)
	slideIn(inputFrame, 0.30)
	slideIn(unlock, 0.36)
	slideIn(discord, 0.42)
	strokeGrad.Rotation = -135
	tweenE(strokeGrad, 1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Rotation = 45 })
	tweenE(win, 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { GroupTransparency = 0 })
	tweenE(pop, 0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Value = 1 })

	done.Event:Wait()
	done:Destroy()
	return result
end

return Lib
