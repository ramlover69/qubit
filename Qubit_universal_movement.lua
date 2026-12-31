--!nocheck
-- Qubit: silent intro, key system and menu
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local function clamp(v, lo, hi)
	return math.max(lo, math.min(hi, v))
end

local VALID_KEYS = {}
for _, key in ipairs({
	"YIELD-7KX9-MP4R-2VNW", "YIELD-3FJ8-XR6P-9KWD", "YIELD-8NQ2-LV5C-7HMX",
	"YIELD-4RZ6-WP9K-3JNF", "YIELD-2YV7-KM8D-5XQP", "YIELD-9HLC-4TWN-6R2K",
	"YIELD-5MPX-8JQ3-VN7L", "YIELD-6WKR-2FZ9-CX4P", "YIELD-1NVD-7KQ5-M8RJ",
	"YIELD-3XLP-9W4C-H6TN", "YIELD-8QRM-5XK2-P7VD", "YIELD-4NWP-6JZ9-L3FC",
	"YIELD-2KHV-8R5M-X9QP", "YIELD-7FNC-3WJ6-M4ZT", "YIELD-9XDK-2P8R-V5LN",
	"2027-6MNL-XGPH-F67M", "2027-W3GX-VHVJ-UCYT", "2027-LFHV-VC2C-AA68",
	"2027-8YN4-8F4V-Z9WV", "2027-UT5V-4HZG-W9Z7", "2027-4CCD-BYSD-SH6A",
	"2027-A77Q-4BDK-H2RD",

}) do
	VALID_KEYS[key] = true
end

-- Put whatever should happen after a correct key in here
local function onActivated()
	print("Qubit activated")
end

local BG = Color3.fromRGB(11, 11, 20)
local CYAN = Color3.fromRGB(34, 211, 238)
local VIOLET = Color3.fromRGB(139, 92, 246)
local WHITE = Color3.fromRGB(244, 245, 255)
local BOX = Color3.fromRGB(21, 21, 42)

---------------------------------------------------------------- helpers
local function new(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end

local function round(obj, radius)
	new("UICorner", { CornerRadius = radius or UDim.new(1, 0) }, obj)
end

local function frame(parent, x, y, w, h, color, z)
	return new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = z or 1,
	}, parent)
end

local function dot(parent, x, y, d, color, z)
	local f = frame(parent, x, y, d, d, color, z)
	round(f)
	return f
end

local function setLine(f, x1, y1, x2, y2, width)
	local dx, dy = x2 - x1, y2 - y1
	f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
	f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), width)
	f.Rotation = math.deg(math.atan2(dy, dx))
end

local function line(parent, x1, y1, x2, y2, width, color, z, caps)
	local f = frame(parent, 0, 0, 0, 0, color, z)
	setLine(f, x1, y1, x2, y2, width)
	local parts = { f }
	if caps then
		table.insert(parts, dot(parent, x1, y1, width, color, z))
		table.insert(parts, dot(parent, x2, y2, width, color, z))
	end
	return parts
end

local function shade(x, y)
	return CYAN:Lerp(VIOLET, clamp(((x - 110) + (y - 110)) / 620, 0, 1))
end

-- A line with the cyan to violet gradient, built from short pieces
local function gradientLine(parent, x1, y1, x2, y2, width, z)
	for i = 0, 11 do
		local a, b = i / 12, (i + 1) / 12
		local ax, ay = x1 + (x2 - x1) * a, y1 + (y2 - y1) * a
		local bx, by = x1 + (x2 - x1) * b, y1 + (y2 - y1) * b
		line(parent, ax, ay, bx, by, width, shade((ax + bx) / 2, (ay + by) / 2), z, true)
	end
end

local function holder(parent, x, y, w, h, scale)
	local f = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
	}, parent)
	local s = new("UIScale", { Scale = scale or 1 }, f)
	return f, s
end

local function label(parent, text, x, y, w, h, size, color)
	return new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = text,
		TextSize = size,
		TextColor3 = color or WHITE,
	}, parent)
end

---------------------------------------------------------------- screen
local parentGui = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
local old = parentGui:FindFirstChild("QubitKeySystem")
if old then
	old:Destroy()
end

local gui = new("ScreenGui", {
	Name = "QubitKeySystem",
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

local root = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	Active = true,
}, gui)

local stage, stageScale = holder(root, 0, 0, 960, 540)
stage.Position = UDim2.fromScale(0.5, 0.5)

local function fit()
	local size = root.AbsoluteSize
	if size.X > 0 then
		stageScale.Scale = math.min(size.X / 960, size.Y / 540)
	end
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

local cover = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	ZIndex = 10,
}, root)

local function fadeCover(transparency, time)
	local tween = TweenService:Create(cover, TweenInfo.new(time), { BackgroundTransparency = transparency })
	tween:Play()
	tween.Completed:Wait()
end

---------------------------------------------------------------- the Qubit logo
-- For the exact image: upload "Qubit logo.png" to Roblox and paste its image id here,
-- for example "rbxassetid://123456". Left empty, the logo is drawn in code.
local LOGO_ID = ""

local function drawLogo(parent, x, y, size, z)
	if LOGO_ID ~= "" then
		return new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = LOGO_ID, ZIndex = z,
		}, parent)
	end
	local logo = holder(parent, x, y, 512, 512, size / 470)
	logo.ZIndex = z
	local ca, sa = math.cos(math.rad(-28)), math.sin(math.rad(-28))
	local function orbit(a)
		local ox, oy = 214 * math.cos(a), 78 * math.sin(a)
		return 256 + ox * ca - oy * sa, 256 + ox * sa + oy * ca
	end
	for i = 1, 48 do
		local x1, y1 = orbit((i - 1) / 48 * math.pi * 2)
		local x2, y2 = orbit(i / 48 * math.pi * 2)
		line(logo, x1, y1, x2, y2, 9, BG:Lerp(VIOLET, 0.55), 1, true)
	end
	for _, layer in ipairs({ { 80, 2 }, { 52, 3 } }) do
		for i = 1, 60 do
			local a, b = math.rad((i - 1) * 6), math.rad(i * 6)
			local x1, y1 = 256 + 126 * math.cos(a), 256 + 126 * math.sin(a)
			local x2, y2 = 256 + 126 * math.cos(b), 256 + 126 * math.sin(b)
			line(logo, x1, y1, x2, y2, layer[1], layer[2] == 2 and BG or shade(x1, y1), layer[2], true)
		end
	end
	line(logo, 292, 292, 404, 404, 82, BG, 4)
	local tail = line(logo, 282, 282, 418, 418, 52, WHITE, 5)[1]
	new("UIGradient", { Color = ColorSequence.new(shade(282, 282), shade(418, 418)) }, tail)
	line(logo, 212, 214, 254, 256, 28, WHITE, 6, true)
	line(logo, 254, 256, 212, 298, 28, WHITE, 6, true)
	dot(logo, 445, 156, 34, CYAN, 7)
	return logo
end

---------------------------------------------------------------- intro
local function playIntro()
	local intro = holder(stage, 480, 270, 960, 540)
	local logo, logoScale = holder(intro, 480, 270, 512, 512, 0.8)

	local ca, sa = math.cos(math.rad(-28)), math.sin(math.rad(-28))
	local function orbit(a)
		local x, y = 214 * math.cos(a), 78 * math.sin(a)
		return 256 + x * ca - y * sa, 256 + x * sa + y * ca
	end

	local orbitParts = {}
	for i = 1, 72 do
		local x1, y1 = orbit((i - 1) / 72 * math.pi * 2)
		local x2, y2 = orbit(i / 72 * math.pi * 2)
		orbitParts[i] = line(logo, x1, y1, x2, y2, 5, BG:Lerp(VIOLET, 0.45), 1)[1]
		orbitParts[i].Visible = false
	end

	local ring = {}
	for i = 1, 90 do
		local a = math.rad(45 + (i - 1) * 4)
		local b = math.rad(45 + i * 4)
		local x1, y1 = 256 + 126 * math.cos(a), 256 + 126 * math.sin(a)
		local x2, y2 = 256 + 126 * math.cos(b), 256 + 126 * math.sin(b)
		local parts = line(logo, x1, y1, x2, y2, 80, BG, 2, true)
		for _, p in ipairs(line(logo, x1, y1, x2, y2, 52, shade((x1 + x2) / 2, (y1 + y2) / 2), 3, true)) do
			table.insert(parts, p)
		end
		for _, p in ipairs(parts) do
			p.Visible = false
		end
		ring[i] = parts
	end

	local tailGap = frame(logo, 0, 0, 0, 0, BG, 4)
	local tail = frame(logo, 0, 0, 0, 0, WHITE, 5)
	new("UIGradient", { Color = ColorSequence.new(shade(282, 282), shade(418, 418)) }, tail)

	local chevron, chevronScale = holder(logo, 233, 256, 512, 512, 0)
	chevron.ZIndex = 6
	line(chevron, 235, 214, 277, 256, 28, WHITE, 1, true)
	line(chevron, 277, 256, 235, 298, 28, WHITE, 1, true)

	local orb = dot(logo, 0, 0, 34, CYAN, 7)

	local clip = new("Frame", {
		Position = UDim2.fromOffset(410, 180),
		Size = UDim2.fromOffset(0, 180),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, intro)
	local word = label(clip, "Qubit", 200, 90, 400, 180, 130)

	local function p(t, a, b)
		return clamp((t - a) / (b - a), 0, 1)
	end
	local function easeOut(x)
		return 1 - (1 - x) ^ 3
	end
	local function smooth(x)
		return x * x * (3 - 2 * x)
	end

	local start = os.clock()
	cover.BackgroundTransparency = 1
	repeat
		local t = os.clock() - start

		local drawn = math.floor(72 * easeOut(p(t, 0.15, 1.5)))
		for i = 1, 72 do
			orbitParts[i].Visible = i <= drawn
		end
		local swept = math.floor(90 * smooth(p(t, 0.45, 1.5)))
		for i = 1, 90 do
			for _, part in ipairs(ring[i]) do
				part.Visible = i <= swept
			end
		end

		local grow = easeOut(p(t, 1.4, 1.75))
		tail.Visible, tailGap.Visible = grow > 0, grow > 0
		setLine(tailGap, 292, 292, 292 + 112 * grow, 292 + 112 * grow, 82)
		setLine(tail, 282, 282, 282 + 136 * grow, 282 + 136 * grow, 52)

		local c = p(t, 1.65, 2.1)
		chevron.Visible = c > 0
		chevronScale.Scale = math.max(0.01, 1 + 2.7 * (c - 1) ^ 3 + 1.7 * (c - 1) ^ 2)

		local ox, oy = orbit(-math.pi * 3 * (1 - easeOut(p(t, 0.15, 3.4))))
		orb.Position = UDim2.fromOffset(ox, oy)

		local shift = smooth(p(t, 2.1, 2.9))
		logo.Position = UDim2.fromOffset(480 - 200 * shift, 270)
		logoScale.Scale = 0.8 - 0.275 * shift

		local wipe = easeOut(p(t, 2.45, 3.25))
		clip.Size = UDim2.fromOffset(420 * wipe, 180)
		word.TextTransparency = 1 - wipe

		RunService.RenderStepped:Wait()
	until t >= 4.8

	fadeCover(0, 0.45)
	intro:Destroy()
end

---------------------------------------------------------------- shared UI
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local player = Players.LocalPlayer

local DISCORD = "https://discord.gg/qhxXbrrTH"
local SOUND_ID = "rbxassetid://94688738"

local connections = {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local stopFly = function() end
local music

gui.Destroying:Connect(function()
	stopFly()
	for _, c in ipairs(connections) do
		c:Disconnect()
	end
	if music then
		music:Destroy()
	end
end)

local function tween(obj, time, props)
	TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quad), props):Play()
end

local function draggable(handle, target)
	local dragging, startInput, startPos = false, nil, nil
	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, startInput, startPos = true, input.Position, target.Position
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - startInput
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Drifting particles and two circling dots behind a window
local function animatedBackground(window, w, h)
	local specks = {}
	for i = 1, 28 do
		local size = math.random(2, 5)
		local color = (i % 2 == 0) and CYAN or VIOLET
		local d = dot(window, math.random(10, w - 10), math.random(10, h - 10), size, color, 1)
		d.BackgroundTransparency = 0.45
		specks[i] = { obj = d, x = d.Position.X.Offset, y = d.Position.Y.Offset, speed = math.random(8, 28), phase = math.random() * 6 }
	end
	local a = dot(window, 0, 0, 90, CYAN, 1)
	local b = dot(window, 0, 0, 120, VIOLET, 1)
	a.BackgroundTransparency, b.BackgroundTransparency = 0.92, 0.9
	connect(RunService.RenderStepped, function(dt)
		if not window.Parent then return end
		local t = os.clock()
		for _, s in ipairs(specks) do
			s.y = s.y - s.speed * dt
			if s.y < 0 then
				s.y = h
			end
			s.obj.Position = UDim2.fromOffset(s.x + math.sin(t + s.phase) * 8, s.y)
		end
		a.Position = UDim2.fromOffset(w / 2 + math.cos(t * 0.6) * w * 0.4, h / 2 + math.sin(t * 0.6) * h * 0.35)
		b.Position = UDim2.fromOffset(w / 2 + math.cos(t * 0.45 + 3) * w * 0.4, h / 2 + math.sin(t * 0.45 + 3) * h * 0.35)
	end)
end

local function makeWindow(w, h, handleHeight)
	local window = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = BG,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
	}, gui)
	round(window, UDim.new(0, 14))
	local stroke = new("UIStroke", { Color = WHITE, Thickness = 2 }, window)
	local glow = new("UIGradient", { Color = ColorSequence.new(CYAN, VIOLET) }, stroke)
	connect(RunService.RenderStepped, function()
		if not window.Parent then return end
		glow.Rotation = (os.clock() * 60) % 360
	end)
	local view = workspace.CurrentCamera.ViewportSize
	new("UIScale", { Scale = math.min(1, view.X / (w + 30), view.Y / (h + 90)) }, window)
	animatedBackground(window, w, h)
	local handle = window
	if handleHeight then
		handle = new("Frame", { Size = UDim2.new(1, 0, 0, handleHeight), BackgroundTransparency = 1, Active = true, ZIndex = 2 }, window)
	end
	draggable(handle, window)
	return window
end

local function button(parent, text, x, y, w, h)
	local b = new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
	}, parent)
	round(b, UDim.new(0, 10))
	new("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(14, 116, 144), Color3.fromRGB(109, 40, 217)),
	}, b)
	local edge = new("UIStroke", { Color = CYAN, Thickness = 1, Transparency = 0.6 }, b)
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local caption = label(b, text, w / 2, h / 2, w, h, 16)
	caption.ZIndex = 4
	local scale = new("UIScale", {}, b)
	connect(b.MouseEnter, function()
		tween(scale, 0.12, { Scale = 1.05 })
		tween(edge, 0.12, { Transparency = 0 })
	end)
	connect(b.MouseLeave, function()
		tween(scale, 0.12, { Scale = 1 })
		tween(edge, 0.12, { Transparency = 0.6 })
	end)
	connect(b.MouseButton1Down, function()
		tween(scale, 0.07, { Scale = 0.95 })
	end)
	connect(b.MouseButton1Up, function()
		tween(scale, 0.1, { Scale = 1.05 })
	end)
	return b, caption
end

local function copyDiscord()
	if setclipboard then
		setclipboard(DISCORD)
		return "Discord invite copied. Paste it in your browser."
	end
	return "Join at discord.gg/qhxXbrrTH"
end

---------------------------------------------------------------- fly (client-side, Infinite Yield-inspired controller)
local flying = false
local flySpeed = 50
local flyVelocity, flyGyro, flyLoop, flyHumanoid

local function stopFly()
	flying = false
	if flyLoop then
		flyLoop:Disconnect()
		flyLoop = nil
	end
	if flyVelocity then
		flyVelocity:Destroy()
		flyVelocity = nil
	end
	if flyGyro then
		flyGyro:Destroy()
		flyGyro = nil
	end
	if flyHumanoid and flyHumanoid.Parent then
		flyHumanoid.PlatformStand = false
		flyHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	flyHumanoid = nil
end

local function startFly()
	stopFly()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum and hum.Health > 0) then
		return false
	end

	-- Body movers are used here to match the classic Infinite Yield-style fly feel.
	flyVelocity = new("BodyVelocity", {
		Name = "QubitFlyVelocity",
		Velocity = Vector3.zero,
		MaxForce = Vector3.new(9e9, 9e9, 9e9),
		P = 1250,
	}, hrp)
	flyGyro = new("BodyGyro", {
		Name = "QubitFlyGyro",
		CFrame = hrp.CFrame,
		MaxTorque = Vector3.new(9e9, 9e9, 9e9),
		P = 9e4,
	}, hrp)
	flyHumanoid = hum
	hum.PlatformStand = true
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	flying = true

	flyLoop = RunService.RenderStepped:Connect(function()
		if not flying or not hrp.Parent or hum.Health <= 0 or not workspace.CurrentCamera then
			stopFly()
			return
		end

		local cameraCFrame = workspace.CurrentCamera.CFrame
		local direction = Vector3.zero
		local typing = UserInputService:GetFocusedTextBox() ~= nil
		local function down(key)
			return not typing and UserInputService:IsKeyDown(key)
		end
		if down(Enum.KeyCode.W) then direction += cameraCFrame.LookVector end
		if down(Enum.KeyCode.S) then direction -= cameraCFrame.LookVector end
		if down(Enum.KeyCode.D) then direction += cameraCFrame.RightVector end
		if down(Enum.KeyCode.A) then direction -= cameraCFrame.RightVector end
		if down(Enum.KeyCode.Space) or down(Enum.KeyCode.E) then direction += Vector3.yAxis end
		if down(Enum.KeyCode.LeftControl) or down(Enum.KeyCode.Q) then direction -= Vector3.yAxis end

		-- Touch thumbstick movement is available when no keyboard direction is pressed.
		if direction.Magnitude == 0 and hum.MoveDirection.Magnitude > 0 then
			direction = hum.MoveDirection
		end
		flyVelocity.Velocity = direction.Magnitude > 0 and direction.Unit * flySpeed or Vector3.zero
		flyGyro.CFrame = cameraCFrame
	end)
	return true
end

---------------------------------------------------------------- scripts
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local Stats = game:GetService("Stats")

local RGB = Color3.fromRGB
local toast = function() end
local hud -- on-screen extras live here
local cleanups = {}
local tabOrder, library = {}, {}

local function add(tab, item)
	if not library[tab] then
		library[tab] = {}
		table.insert(tabOrder, tab)
	end
	item.tab = tab
	table.insert(library[tab], item)
end
local function action(tab, name, run, own)
	add(tab, { name = name, run = run, own = own })
end
local function toggle(tab, name, on, off, own, char)
	add(tab, { name = name, on = on, off = off, own = own, char = char })
end

local function character()
	local c = player.Character
	return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
end
local function camera()
	return workspace.CurrentCamera
end

-- loops that can be switched off again
local function looped(tab, name, step, finish, own)
	local c
	toggle(tab, name, function()
		c = RunService.RenderStepped:Connect(step)
	end, function()
		if c then c:Disconnect() end
		c = nil
		if finish then finish() end
	end, own)
end

local function lighting(props)
	for k, v in pairs(props) do
		Lighting[k] = v
	end
end

-- Movement: client-side movement controls (server rules may override them)
for _, v in ipairs({ 16, 24, 32, 50, 75, 100, 150 }) do
	action("Movement", "Walk speed " .. v, function()
		local _, hum = character()
		if hum then hum.WalkSpeed = v end
	end)
end
for _, v in ipairs({ 50, 75, 100, 150, 200 }) do
	action("Movement", "Jump power " .. v, function()
		local _, hum = character()
		if hum then hum.UseJumpPower = true; hum.JumpPower = v end
	end)
end
for _, g in ipairs({ { "Moon", 32 }, { "Mars", 74 }, { "Normal", 196.2 }, { "Heavy", 350 } }) do
	action("Movement", g[1] .. " gravity", function() workspace.Gravity = g[2] end)
end
toggle("Movement", "Fly", function() startFly() end, function() stopFly() end)
for _, v in ipairs({ 25, 50, 100, 200 }) do
	action("Movement", "Fly speed " .. v, function() flySpeed = v end)
end
local jumpConnection
toggle("Movement", "Infinite jump", function()
	jumpConnection = UserInputService.JumpRequest:Connect(function()
		local _, hum = character()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end)
end, function()
	if jumpConnection then jumpConnection:Disconnect() end
end)

-- Time of day (only you see it)
for hour = 0, 23 do
	action("Time", string.format("%02d:00", hour), function() Lighting.ClockTime = hour end)
end

-- Sky and fog
local fogs = {
	{ "Clear", RGB(192, 192, 192), 100000 }, { "Morning mist", RGB(200, 215, 230), 500 },
	{ "Thick fog", RGB(160, 165, 170), 150 }, { "Toxic", RGB(110, 200, 80), 300 },
	{ "Blood", RGB(140, 20, 30), 350 }, { "Ocean", RGB(20, 90, 160), 250 },
	{ "Candy", RGB(255, 170, 220), 450 }, { "Sandstorm", RGB(210, 170, 100), 180 },
	{ "Void", RGB(0, 0, 0), 200 }, { "Violet haze", RGB(139, 92, 246), 400 },
	{ "Cyan haze", RGB(34, 211, 238), 400 }, { "Sunset haze", RGB(255, 130, 60), 600 },
}
for _, f in ipairs(fogs) do
	action("Sky", f[1], function() lighting({ FogColor = f[2], FogStart = 0, FogEnd = f[3] }) end)
end

-- Colour filters and screen effects
local function effect(class, props)
	local e = new(class, props, camera())
	e.Name = "QubitEffect"
	return e
end
local function effectToggle(tab, name, class, props)
	local e
	toggle(tab, name, function() e = effect(class, props) end, function()
		if e then e:Destroy() end
	end)
end
local filters = {
	{ "Vivid", 0, 0.15, 0.5, RGB(255, 255, 255) }, { "Noir", 0, 0.25, -1, RGB(255, 255, 255) },
	{ "Washed", 0.05, -0.2, -0.4, RGB(255, 255, 255) }, { "Warm", 0, 0.05, 0.1, RGB(255, 225, 190) },
	{ "Cool", 0, 0.05, 0.1, RGB(190, 220, 255) }, { "Rose", 0, 0, 0, RGB(255, 190, 215) },
	{ "Lime", 0, 0, 0, RGB(205, 255, 190) }, { "Amber", 0, 0.1, 0, RGB(255, 200, 110) },
	{ "Violet", 0, 0.1, 0.1, RGB(205, 180, 255) }, { "Cyan", 0, 0.1, 0.1, RGB(170, 250, 255) },
	{ "Red alert", 0, 0.2, 0, RGB(255, 130, 130) }, { "Night vision", 0.12, 0.3, -0.6, RGB(120, 255, 140) },
	{ "Deep contrast", -0.05, 0.45, 0.15, RGB(255, 255, 255) }, { "Dim", -0.18, 0, 0, RGB(255, 255, 255) },
	{ "Bright", 0.14, 0, 0, RGB(255, 255, 255) }, { "Comic", 0.02, 0.6, 0.9, RGB(255, 255, 255) },
}
for _, f in ipairs(filters) do
	effectToggle("Filters", f[1], "ColorCorrectionEffect", { Brightness = f[2], Contrast = f[3], Saturation = f[4], TintColor = f[5] })
end
for _, v in ipairs({ 4, 10, 24 }) do
	effectToggle("Effects", "Blur " .. v, "BlurEffect", { Size = v })
end
for _, v in ipairs({ 0.4, 1, 2 }) do
	effectToggle("Effects", "Bloom " .. v, "BloomEffect", { Intensity = v, Size = 32, Threshold = 1 })
end
for _, v in ipairs({ 0.1, 0.25, 0.5 }) do
	effectToggle("Effects", "Sun rays " .. v, "SunRaysEffect", { Intensity = v, Spread = 1 })
end
effectToggle("Effects", "Depth of field", "DepthOfFieldEffect", { FocusDistance = 20, InFocusRadius = 15, FarIntensity = 0.6 })

-- Camera
for _, v in ipairs({ 30, 50, 70, 80, 90, 100, 110, 120 }) do
	action("Camera", "Field of view " .. v, function() camera().FieldOfView = v end)
end
for _, v in ipairs({ 15, 50, 128, 500 }) do
	action("Camera", "Max zoom " .. v, function() player.CameraMaxZoomDistance = v end)
end
action("Camera", "First person", function() player.CameraMode = Enum.CameraMode.LockFirstPerson end)
action("Camera", "Third person", function() player.CameraMode = Enum.CameraMode.Classic end)
looped("Camera", "Breathing zoom", function()
	camera().FieldOfView = 70 + math.sin(os.clock() * 2) * 6
end, function() camera().FieldOfView = 70 end)

-- Character looks (only you see them)
local function attach(tab, name, make)
	local made = {}
	toggle(tab, name, function()
		local _, _, hrp = character()
		if hrp then made = make(hrp) end
	end, function()
		for _, o in ipairs(made) do o:Destroy() end
		made = {}
	end, false, true)
end
local colors = {
	{ "Cyan", CYAN }, { "Violet", VIOLET }, { "Red", RGB(248, 80, 80) }, { "Green", RGB(80, 230, 130) },
	{ "Gold", RGB(255, 200, 60) }, { "Pink", RGB(255, 110, 200) }, { "White", WHITE },
}
for _, c in ipairs(colors) do
	attach("Character", c[1] .. " trail", function(hrp)
		local a = new("Attachment", { Position = Vector3.new(0, 1, 0) }, hrp)
		local b = new("Attachment", { Position = Vector3.new(0, -1, 0) }, hrp)
		local t = new("Trail", { Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(c[2]), Lifetime = 0.8 }, hrp)
		return { t, a, b }
	end)
	attach("Character", c[1] .. " aura", function(hrp)
		return { new("PointLight", { Color = c[2], Range = 18, Brightness = 3 }, hrp) }
	end)
	attach("Character", c[1] .. " sparkles", function(hrp)
		return { new("Sparkles", { SparkleColor = c[2] }, hrp) }
	end)
end
attach("Character", "Fire", function(hrp) return { new("Fire", {}, hrp) } end)
attach("Character", "Smoke", function(hrp) return { new("Smoke", { Opacity = 0.2 }, hrp) } end)
attach("Character", "Force field", function(hrp) return { new("ForceField", {}, hrp.Parent) } end)

-- On-screen tools
local function hudText(tab, name, y, read)
	local box, c
	toggle(tab, name, function()
		box = new("TextLabel", {
			Position = UDim2.new(0, 12, 0.35, y), Size = UDim2.fromOffset(210, 28),
			BackgroundColor3 = BG, BackgroundTransparency = 0.25, Font = Enum.Font.GothamBold,
			TextColor3 = CYAN, TextSize = 14, Text = "",
		}, hud)
		round(box, UDim.new(0, 8))
		c = RunService.RenderStepped:Connect(function(dt) box.Text = read(dt) end)
	end, function()
		if c then c:Disconnect() end
		if box then box:Destroy() end
	end)
end
local fps, started = 60, os.clock()
hudText("HUD", "FPS counter", 0, function(dt)
	fps = fps + (1 / math.max(dt, 0.001) - fps) * 0.05
	return "FPS: " .. math.floor(fps)
end)
hudText("HUD", "Clock", 34, function() return os.date("%I:%M:%S %p") end)
hudText("HUD", "Session timer", 68, function()
	local s = math.floor(os.clock() - started)
	return string.format("Session: %02d:%02d", math.floor(s / 60), s % 60)
end)
hudText("HUD", "Position", 102, function()
	local _, _, hrp = character()
	if not hrp then return "Position: -" end
	local p = hrp.Position
	return string.format("XYZ: %d, %d, %d", p.X, p.Y, p.Z)
end)
hudText("HUD", "Speed meter", 136, function()
	local _, _, hrp = character()
	return "Speed: " .. (hrp and math.floor(hrp.AssemblyLinearVelocity.Magnitude) or 0)
end)
hudText("HUD", "Memory", 170, function() return "Memory: " .. math.floor(Stats:GetTotalMemoryUsageMb()) .. " MB" end)
hudText("HUD", "Player count", 204, function() return "Players: " .. #Players:GetPlayers() end)

local function crosshair(name, parts, color)
	local made = {}
	toggle("Crosshair", name, function()
		for _, p in ipairs(parts) do
			local f = frame(hud, 0, 0, p[3], p[4], color, 2)
			f.Position = UDim2.new(0.5, p[1], 0.5, p[2])
			if p[5] then round(f) end
			table.insert(made, f)
		end
	end, function()
		for _, f in ipairs(made) do f:Destroy() end
		made = {}
	end)
end
local shapes = {
	{ "dot", { { 0, 0, 6, 6, true } } },
	{ "cross", { { 0, 0, 18, 2 }, { 0, 0, 2, 18 } } },
	{ "gap cross", { { -9, 0, 8, 2 }, { 9, 0, 8, 2 }, { 0, -9, 2, 8 }, { 0, 9, 2, 8 } } },
}
for _, c in ipairs({ { "Cyan", CYAN }, { "Violet", VIOLET }, { "White", WHITE }, { "Green", RGB(80, 255, 120) } }) do
	for _, s in ipairs(shapes) do
		crosshair(c[1] .. " " .. s[1], s[2], c[2])
	end
end

-- Fun weather and particles (screen only)
local function weather(name, color, w, h, speed, sway)
	local bits, c = {}, nil
	toggle("Fun", name, function()
		for i = 1, 60 do
			local f = frame(hud, 0, 0, w, h, color or Color3.fromHSV(math.random(), 0.8, 1), 1)
			round(f)
			bits[i] = { f = f, x = math.random(), y = math.random(), s = speed * (0.6 + math.random()), p = math.random() * 6 }
		end
		c = RunService.RenderStepped:Connect(function(dt)
			for _, b in ipairs(bits) do
				b.y = (b.y + b.s * dt) % 1
				b.f.Position = UDim2.new(b.x, math.sin(os.clock() + b.p) * sway, b.y, 0)
			end
		end)
	end, function()
		if c then c:Disconnect() end
		for _, b in ipairs(bits) do b.f:Destroy() end
		bits = {}
	end)
end
weather("Snow", WHITE, 5, 5, 0.1, 20)
weather("Rain", RGB(150, 190, 255), 2, 18, 0.9, 0)
weather("Confetti", nil, 8, 8, 0.2, 35)
weather("Rising embers", RGB(255, 140, 50), 4, 4, -0.12, 25)
weather("Fireflies", RGB(220, 255, 120), 5, 5, 0.02, 60)
weather("Bubbles", CYAN, 14, 14, -0.1, 18)
looped("Fun", "Disco ambient", function()
	Lighting.Ambient = Color3.fromHSV(os.clock() * 0.3 % 1, 0.8, 1)
end, function() Lighting.Ambient = RGB(70, 70, 70) end)
looped("Fun", "Rainbow fog", function()
	lighting({ FogColor = Color3.fromHSV(os.clock() * 0.15 % 1, 0.7, 1), FogEnd = 500 })
end, function() Lighting.FogEnd = 100000 end)
looped("Fun", "Fast day cycle", function(dt)
	Lighting.ClockTime = (Lighting.ClockTime + dt * 2) % 24
end)

-- Performance
action("Performance", "Shadows off", function() Lighting.GlobalShadows = false end)
action("Performance", "Shadows on", function() Lighting.GlobalShadows = true end)
action("Performance", "Fullbright", function()
	lighting({ Brightness = 2, ClockTime = 14, GlobalShadows = false, OutdoorAmbient = RGB(180, 180, 180), FogEnd = 100000 })
end)
local function hideClass(name, className)
	local hidden = {}
	toggle("Performance", name, function()
		for _, o in ipairs(workspace:GetDescendants()) do
			if o:IsA(className) and o.Enabled then
				o.Enabled = false
				table.insert(hidden, o)
			end
		end
	end, function()
		for _, o in ipairs(hidden) do o.Enabled = true end
		hidden = {}
	end)
end
hideClass("Hide particles", "ParticleEmitter")
hideClass("Hide trails", "Trail")
hideClass("Hide smoke", "Smoke")
hideClass("Hide fire", "Fire")
local function hideCore(name, kind)
	toggle("Performance", "Hide " .. name,
		function() StarterGui:SetCoreGuiEnabled(kind, false) end,
		function() StarterGui:SetCoreGuiEnabled(kind, true) end)
end
hideCore("chat", Enum.CoreGuiType.Chat)
hideCore("player list", Enum.CoreGuiType.PlayerList)
hideCore("backpack", Enum.CoreGuiType.Backpack)
hideCore("health bar", Enum.CoreGuiType.Health)

---------------------------------------------------------------- colour packs
local extra = {
	{ "Orange", RGB(255, 140, 40) }, { "Yellow", RGB(255, 235, 60) }, { "Lime", RGB(170, 255, 50) },
	{ "Mint", RGB(150, 255, 200) }, { "Teal", RGB(20, 184, 166) }, { "Sky", RGB(125, 200, 255) },
	{ "Blue", RGB(60, 110, 255) }, { "Navy", RGB(40, 50, 150) }, { "Indigo", RGB(100, 90, 240) },
	{ "Magenta", RGB(235, 40, 220) }, { "Rose", RGB(255, 90, 140) }, { "Crimson", RGB(200, 20, 50) },
	{ "Coral", RGB(255, 120, 100) }, { "Peach", RGB(255, 190, 150) }, { "Lavender", RGB(200, 170, 255) },
	{ "Silver", RGB(195, 200, 215) }, { "Bronze", RGB(190, 125, 70) },
}
local everyColor = {}
for _, c in ipairs(colors) do table.insert(everyColor, c) end
for _, c in ipairs(extra) do table.insert(everyColor, c) end

for _, c in ipairs(extra) do
	attach("Character", c[1] .. " trail", function(hrp)
		local a = new("Attachment", { Position = Vector3.new(0, 1, 0) }, hrp)
		local b = new("Attachment", { Position = Vector3.new(0, -1, 0) }, hrp)
		local t = new("Trail", { Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(c[2]), Lifetime = 0.8 }, hrp)
		return { t, a, b }
	end)
	attach("Character", c[1] .. " aura", function(hrp)
		return { new("PointLight", { Color = c[2], Range = 18, Brightness = 3 }, hrp) }
	end)
	attach("Character", c[1] .. " sparkles", function(hrp)
		return { new("Sparkles", { SparkleColor = c[2] }, hrp) }
	end)
	for _, s in ipairs(shapes) do
		crosshair(c[1] .. " " .. s[1], s[2], c[2])
	end
end

for _, c in ipairs(everyColor) do
	effectToggle("Filters", c[1] .. " tint", "ColorCorrectionEffect", { TintColor = c[2]:Lerp(WHITE, 0.45) })
	action("Ambient", c[1] .. " ambient", function()
		lighting({ Ambient = c[2], OutdoorAmbient = c[2] })
	end)
	action("Sky", c[1] .. " fog", function()
		lighting({ FogColor = c[2], FogStart = 0, FogEnd = 500 })
	end)
	weather(c[1] .. " snowfall", c[2], 6, 6, 0.12, 24)
end

for hour = 0, 23 do
	action("Time", string.format("%02d:30", hour), function() Lighting.ClockTime = hour + 0.5 end)
end
for _, v in ipairs({ -2, -1.5, -1, -0.5, 0, 0.5, 1, 1.5, 2 }) do
	action("Ambient", "Exposure " .. v, function() Lighting.ExposureCompensation = v end)
end

---------------------------------------------------------------- palette packs
local hueNames = {
	"Red", "Vermilion", "Orange", "Amber", "Gold", "Yellow", "Citron", "Lime", "Leaf", "Green", "Emerald", "Mint",
	"Aqua", "Cyan", "Sky", "Azure", "Cobalt", "Blue", "Indigo", "Violet", "Purple", "Magenta", "Pink", "Rose",
}
local shadesList = { { "Pale", 0.25, 1 }, { "Soft", 0.5, 1 }, { "Bright", 0.9, 1 }, { "Deep", 1, 0.7 }, { "Dark", 0.9, 0.4 } }
for _, s in ipairs(shadesList) do
	for i, hue in ipairs(hueNames) do
		local name = s[1] .. " " .. hue:lower()
		local color = Color3.fromHSV((i - 1) / #hueNames, s[2], s[3])
		attach("Character", name .. " trail", function(hrp)
			local a = new("Attachment", { Position = Vector3.new(0, 1, 0) }, hrp)
			local b = new("Attachment", { Position = Vector3.new(0, -1, 0) }, hrp)
			local t = new("Trail", { Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(color), Lifetime = 0.8 }, hrp)
			return { t, a, b }
		end)
		attach("Character", name .. " aura", function(hrp)
			return { new("PointLight", { Color = color, Range = 18, Brightness = 3 }, hrp) }
		end)
		attach("Character", name .. " sparkles", function(hrp)
			return { new("Sparkles", { SparkleColor = color }, hrp) }
		end)
		for _, shape in ipairs(shapes) do
			crosshair(name .. " " .. shape[1], shape[2], color)
		end
		effectToggle("Filters", name .. " tint", "ColorCorrectionEffect", { TintColor = color:Lerp(WHITE, 0.45) })
		action("Ambient", name .. " ambient", function() lighting({ Ambient = color, OutdoorAmbient = color }) end)
		action("Sky", name .. " fog", function() lighting({ FogColor = color, FogStart = 0, FogEnd = 500 }) end)
		weather(name .. " snowfall", color, 6, 6, 0.12, 24)
	end
end
for minute = 0, 1439 do
	if minute % 30 ~= 0 then
		local hours = math.floor(minute / 60)
		action("Time", string.format("%02d:%02d", hours, minute % 60), function() Lighting.ClockTime = minute / 60 end)
	end
end
for v = 30, 120 do
	if v % 10 ~= 0 then
		action("Camera", "Field of view " .. v, function() camera().FieldOfView = v end)
	end
end

---------------------------------------------------------------- main menu
local function buildMenu()
	local window = makeWindow(640, 420, 60)
	local glow = window:FindFirstChildOfClass("UIStroke"):FindFirstChildOfClass("UIGradient")

	hud = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)

	local oldMusic = SoundService:FindFirstChild("QubitMusic")
	if oldMusic then oldMusic:Destroy() end
	music = new("Sound", { Name = "QubitMusic", SoundId = SOUND_ID, Looped = true, Volume = 0.5 }, SoundService)
	music:Play()
	local volume, muted = 0.5, false
	local function applyVolume()
		music.Volume = muted and 0 or volume
	end

	-- remember the look of the game so it can be put back
	local saved = {}
	for _, k in ipairs({ "ClockTime", "Brightness", "GlobalShadows", "Ambient", "OutdoorAmbient", "FogColor", "FogStart", "FogEnd", "ExposureCompensation" }) do
		saved[k] = Lighting[k]
	end
	local savedFov, savedGravity = camera().FieldOfView, workspace.Gravity
	local savedZoom, savedMode = player.CameraMaxZoomDistance, player.CameraMode

	local active = {}
	local function resetAll()
		for item, paint in pairs(active) do
			item.off()
			paint(false)
		end
		active = {}
		lighting(saved)
		camera().FieldOfView = savedFov
		player.CameraMaxZoomDistance, player.CameraMode = savedZoom, savedMode
		workspace.Gravity = savedGravity
		local _, hum = character()
		if hum then
			hum.WalkSpeed = 16
			hum.UseJumpPower = true
			hum.JumpPower = 50
		end
	end
	gui.Destroying:Connect(resetAll)

	-- header
	drawLogo(window, 32, 30, 56, 3)
	local title = label(window, "Qubit", 112, 30, 100, 34, 24)
	title.ZIndex = 3
	local search = new("TextBox", {
		Position = UDim2.fromOffset(190, 14), Size = UDim2.fromOffset(340, 32),
		BackgroundColor3 = BOX, Font = Enum.Font.Gotham, Text = "", PlaceholderText = "Search scripts",
		TextColor3 = WHITE, TextSize = 14, ClearTextOnFocus = false, ZIndex = 3,
	}, window)
	round(search, UDim.new(0, 10))
	new("UIStroke", { Color = VIOLET, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, search)
	local hide = button(window, "-", 570, 30, 32, 32)
	local exit = button(window, "X", 610, 30, 32, 32)
	frame(window, 320, 60, 616, 1, VIOLET, 3).BackgroundTransparency = 0.6

	local function scroller(x, y, w, h)
		return new("ScrollingFrame", {
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
			ScrollBarImageColor3 = VIOLET, CanvasSize = UDim2.new(), ZIndex = 3,
		}, window)
	end
	local side = scroller(10, 70, 140, 312)
	local content = scroller(160, 70, 470, 280)

	-- page buttons
	local page, pageCount = 1, 1
	local back = button(window, "<", 300, 367, 60, 26)
	local pageText = label(window, "", 395, 367, 120, 26, 13)
	pageText.ZIndex = 3
	local forward = button(window, ">", 490, 367, 60, 26)

	-- executor tab
	local runner = new("Frame", { Position = UDim2.fromOffset(160, 70), Size = UDim2.fromOffset(470, 312), BackgroundTransparency = 1, Visible = false, ZIndex = 3 }, window)
	local codeScroll = new("ScrollingFrame", {
		Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(454, 252), BackgroundColor3 = BOX,
		BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, runner)
	local code = new("TextBox", {
		Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -18, 0, 240), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 14, TextColor3 = WHITE,
		PlaceholderText = "Write code here (temporary executor)", Text = "", MultiLine = true, TextWrapped = true,
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	}, codeScroll)
	local clear = button(runner, "Clear", 118, 284, 210, 34)
	local execute = button(runner, "Execute", 344, 284, 210, 34)
	local footer = label(window, "", 320, 402, 620, 22, 13, CYAN)
	footer.ZIndex = 3
	local toastId = 0
	toast = function(text)
		toastId = toastId + 1
		local mine = toastId
		footer.Text = text
		task.delay(3, function()
			if toastId == mine and footer.Parent then footer.Text = "" end
		end)
	end

	local current = "Home"
	local tabButtons = {}
	local render

	local function card(item, index)
		local col, row = (index - 1) % 2, math.floor((index - 1) / 2)
		local c = new("TextButton", {
			Position = UDim2.fromOffset(4 + col * 229, 4 + row * 50), Size = UDim2.fromOffset(221, 42),
			BackgroundColor3 = BOX, BackgroundTransparency = 0.1, AutoButtonColor = false, Text = "", ZIndex = 3,
		}, content)
		round(c, UDim.new(0, 10))
		local edge = new("UIStroke", { Color = VIOLET, Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, c)
		local name = label(c, item.name, 87, 21, 150, 42, 13)
		name.TextXAlignment = Enum.TextXAlignment.Left
		local paint
		if item.on then
			local track = frame(c, 193, 21, 36, 18, RGB(55, 55, 85), 2)
			round(track)
			local knob = dot(track, 9, 9, 14, WHITE, 2)
			paint = function(state)
				if not track.Parent then return end
				track.BackgroundColor3 = state and CYAN or RGB(55, 55, 85)
				tween(knob, 0.15, { Position = UDim2.fromOffset(state and 27 or 9, 9) })
			end
			paint(active[item] ~= nil)
			if active[item] then active[item] = paint end
		else
			label(c, ">", 198, 21, 20, 20, 18, CYAN)
		end
		c.MouseEnter:Connect(function() edge.Transparency, edge.Color = 0, CYAN end)
		c.MouseLeave:Connect(function() edge.Transparency, edge.Color = 0.7, VIOLET end)
		local function press()
			if item.on then
				if active[item] then
					item.off()
					active[item] = nil
					paint(false)
					toast(item.name .. " off")
				else
					item.on()
					active[item] = paint
					paint(true)
					toast(item.name .. " on")
				end
			else
				item.run()
				toast(item.name)
			end
		end
		c.Activated:Connect(function()
			local ok, err = pcall(press)
			if not ok then
				warn("Qubit: " .. item.name .. ": " .. tostring(err))
				toast(item.name .. " failed: " .. tostring(err))
			end
		end)
	end

	render = function()
		content:ClearAllChildren()
		content.CanvasPosition = Vector2.new()
		local query = search.Text:lower()
		local list = {}
		local executing = query == "" and current == "Executor"
		runner.Visible = executing
		content.Visible = not executing
		back.Visible, forward.Visible, pageText.Visible = not executing, not executing, not executing
		if query ~= "" then
			for _, tab in ipairs(tabOrder) do
				for _, item in ipairs(library[tab]) do
					if (item.name .. " " .. tab):lower():find(query, 1, true) then
						table.insert(list, item)
					end
				end
			end
		else
			list = library[current]
		end
		pageCount = math.max(1, math.ceil(#list / 40))
		page = clamp(page, 1, pageCount)
		local shown = 0
		for i = (page - 1) * 40 + 1, math.min(page * 40, #list) do
			shown = shown + 1
			card(list[i], shown)
		end
		content.CanvasSize = UDim2.fromOffset(0, math.ceil(shown / 2) * 50 + 8)
		pageText.Text = page .. " / " .. pageCount
		for name, caption in pairs(tabButtons) do
			caption.TextTransparency = (name == current) and 0 or 0.5
		end
	end

	-- Home and Settings tabs
	action("Home", "Copy Discord invite", function() task.defer(toast, copyDiscord()) end)
	action("Home", "Reset everything", resetAll)
	action("Home", "Say welcome", function() task.defer(toast, "Welcome, " .. player.DisplayName) end)
	action("Settings", "Mute or unmute (M)", function() muted = not muted; applyVolume() end)
	for _, v in ipairs({ 10, 25, 50, 75, 100 }) do
		action("Settings", "Volume " .. v .. "%", function() volume, muted = v / 100, false; applyVolume() end)
	end
	for _, v in ipairs({ 0.75, 1, 1.25 }) do
		action("Settings", "Music speed " .. v, function() music.PlaybackSpeed = v end)
	end
	for _, t in ipairs({
		{ "Qubit", CYAN, VIOLET }, { "Ice", WHITE, CYAN }, { "Lava", RGB(255, 200, 60), RGB(248, 60, 60) },
		{ "Toxic", RGB(190, 255, 80), RGB(20, 180, 120) }, { "Candy", RGB(255, 140, 210), VIOLET },
		{ "Gold", RGB(255, 235, 150), RGB(210, 140, 30) },
	}) do
		action("Settings", t[1] .. " border", function() glow.Color = ColorSequence.new(t[2], t[3]) end)
	end

	for i = #tabOrder, 1, -1 do
		if tabOrder[i] == "Home" then table.remove(tabOrder, i) end
	end
	table.insert(tabOrder, 1, "Home")
	library.Executor = {}
	table.insert(tabOrder, 2, "Executor")
	for i, name in ipairs(tabOrder) do
		local b, caption = button(side, name, 66, 20 + (i - 1) * 38, 122, 32)
		tabButtons[name] = caption
		connect(b.Activated, function()
			current = name
			page = 1
			search.Text = ""
			render()
		end)
	end
	side.CanvasSize = UDim2.fromOffset(0, #tabOrder * 38 + 8)
	connect(search:GetPropertyChangedSignal("Text"), function()
		page = 1
		render()
	end)
	connect(back.Activated, function() page = page - 1; render() end)
	connect(forward.Activated, function() page = page + 1; render() end)
	connect(clear.Activated, function() code.Text = "" end)
	connect(execute.Activated, function()
		if not loadstring then
			toast("This executor has no loadstring, so it can't run code.")
			return
		end
		-- phones often type curly quotes, which Lua can't read
		local source = code.Text:gsub("\226\128[\156\157]", "\""):gsub("\226\128[\152\153]", "'")
		local fn, problem = loadstring(source)
		if not fn then
			toast("Error: " .. tostring(problem))
			return
		end
		task.spawn(function()
			local ok, err = pcall(fn)
			toast(ok and "Executed. Anything printed is in the F9 console." or ("Error: " .. tostring(err)))
		end)
	end)
	render()

	local total = 0
	for _, items in pairs(library) do total = total + #items end
	toast(total .. " scripts loaded. " .. copyDiscord())

	connect(player.CharacterAdded, function(c)
		c:WaitForChild("HumanoidRootPart")
		stopFly()
		for item, paint in pairs(active) do
			if item.char then
				item.off()
				item.on()
			elseif item.name == "Fly" then
				active[item] = nil
				paint(false)
			end
		end
	end)

	-- button at the top of the screen
	local open = button(gui, "      Qubit", 0, 0, 120, 38)
	open.Position = UDim2.new(0.5, 0, 0, 70)
	drawLogo(open, 24, 19, 34, 4)
	local function setVisible(v) window.Visible = v end
	connect(open.Activated, function() setVisible(not window.Visible) end)
	connect(hide.Activated, function() setVisible(false) end)
	connect(exit.Activated, function() gui:Destroy() end)
	connect(UserInputService.InputBegan, function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() then return end
		if input.KeyCode == Enum.KeyCode.M then
			muted = not muted
			applyVolume()
			toast(muted and "Music muted" or "Music on")
		end
	end)
end

---------------------------------------------------------------- key window
local function buildKeyWindow()
	local window = makeWindow(360, 300)

	local key = holder(window, 180, 66, 512, 512, 0.24)
	key.ZIndex = 2
	for i = 1, 60 do
		local a, b = math.rad((i - 1) * 6), math.rad(i * 6)
		local x1, y1 = 200 + 102 * math.cos(a), 200 + 102 * math.sin(a)
		local x2, y2 = 200 + 102 * math.cos(b), 200 + 102 * math.sin(b)
		line(key, x1, y1, x2, y2, 48, shade(x1, y1), 1, true)
	end
	gradientLine(key, 272, 272, 424, 424, 42, 2)
	gradientLine(key, 360, 360, 318, 402, 42, 2)
	gradientLine(key, 412, 412, 378, 446, 42, 2)
	line(key, 180, 164, 216, 200, 26, WHITE, 3, true)
	line(key, 216, 200, 180, 236, 26, WHITE, 3, true)
	local orb = dot(key, 344, 112, 30, CYAN, 3)

	-- the key icon floats, pulses and has a dot circling its head
	local keyScale = key:FindFirstChildOfClass("UIScale")
	connect(RunService.RenderStepped, function()
		if not key.Parent then
			return
		end
		local t = os.clock()
		key.Position = UDim2.fromOffset(180, 66 + math.sin(t * 2) * 6)
		keyScale.Scale = 0.24 + math.sin(t * 3) * 0.008
		orb.Position = UDim2.fromOffset(200 + math.cos(t * 2.5) * 170, 200 + math.sin(t * 2.5) * 170)
	end)

	label(window, "Qubit", 180, 144, 200, 36, 30).ZIndex = 2

	local box = frame(window, 180, 188, 310, 40, BOX, 2)
	round(box, UDim.new(0, 10))
	local stroke = new("UIStroke", { Color = VIOLET, Thickness = 2 }, box)
	local input = new("TextBox", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "",
		PlaceholderText = "",
		TextSize = 15,
		TextColor3 = WHITE,
		ClearTextOnFocus = false,
	}, box)

	local activate = button(window, "Activate", 102, 240, 154, 36)
	local discord = button(window, "Discord", 258, 240, 154, 36)
	local close = button(window, "X", 336, 22, 28, 28)
	drawLogo(window, 32, 30, 50, 3)
	local status = label(window, "", 180, 278, 340, 24, 13, CYAN)
	status.ZIndex = 2

	local done = false
	local function check()
		if done then
			return
		end
		local entered = input.Text:gsub("%s", ""):upper()
		if VALID_KEYS[entered] then
			done = true
			stroke.Color = CYAN
			status.TextColor3 = CYAN
			status.Text = "Key accepted!"
			task.wait(0.8)
			if not gui.Parent then
				return
			end
			window:Destroy()
			buildMenu()
			onActivated()
		else
			stroke.Color = Color3.fromRGB(248, 113, 113)
			status.TextColor3 = stroke.Color
			status.Text = "Invalid key. Try again."
		end
	end

	connect(activate.Activated, check)
	connect(input.FocusLost, function(enterPressed)
		if enterPressed then
			check()
		end
	end)
	connect(discord.Activated, function()
		status.TextColor3 = CYAN
		status.Text = copyDiscord()
	end)
	connect(close.Activated, function()
		gui:Destroy()
	end)
end

playIntro()
root:Destroy()
buildKeyWindow()
