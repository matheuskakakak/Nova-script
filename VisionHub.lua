--// VISION HUB
--// Menu preto/branco semi-transparente | Abas: Combate e ESP

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(0, 0, 0)

--------------------------------------------------------------------
-- CONFIG
--------------------------------------------------------------------
local Settings = {
	Aimbot = false,
	ShowFOV = false,
	FOV = 120,
	Strength = 35, -- % de grude
	IgnoreFriends = false,
	AimByESP = false,
	Tracer = false,
	Skeleton = false,
	Box = false,
}

local connections = {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local hasDrawing = (Drawing ~= nil and Drawing.new ~= nil)

--------------------------------------------------------------------
-- GUI BASE
--------------------------------------------------------------------
local function getParent()
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then return ui end
	local ok2 = pcall(function() return CoreGui.Name end)
	if ok2 then return CoreGui end
	return LP:WaitForChild("PlayerGui")
end

local old = getParent():FindFirstChild("VisionHub")
if old then old:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "VisionHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = getParent()

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
	return c
end

local function stroke(obj, transp, thick)
	local s = Instance.new("UIStroke")
	s.Color = WHITE
	s.Transparency = transp or 0.7
	s.Thickness = thick or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function label(parent, text, size, pos, sz, font, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = size
	l.Font = font or Enum.Font.GothamMedium
	l.TextColor3 = WHITE
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.Position = pos
	l.Size = sz
	l.Parent = parent
	return l
end

local W, H = 580, 340
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(W, H)
Main.Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2)
Main.BackgroundColor3 = BLACK
Main.BackgroundTransparency = 0.25
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
corner(Main, 12)
stroke(Main, 0.55, 1.5)

-- Barra de título
local Title = Instance.new("Frame")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Parent = Main

label(Title, "Vision Hub", 15, UDim2.fromOffset(16, 0), UDim2.new(0, 100, 1, 0), Enum.Font.GothamBold)
label(Title, "premium", 12, UDim2.fromOffset(100, 0), UDim2.new(0, 100, 1, 0), Enum.Font.Gotham).TextTransparency = 0.5

local Line = Instance.new("Frame")
Line.Size = UDim2.new(1, 0, 0, 1)
Line.Position = UDim2.new(0, 0, 0, 40)
Line.BackgroundColor3 = WHITE
Line.BackgroundTransparency = 0.7
Line.BorderSizePixel = 0
Line.Parent = Main

local function titleBtn(text, xOff)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(32, 28)
	b.Position = UDim2.new(1, xOff, 0.5, -14)
	b.BackgroundTransparency = 1
	b.Text = text
	b.TextColor3 = WHITE
	b.TextSize = 16
	b.Font = Enum.Font.GothamMedium
	b.AutoButtonColor = false
	b.Parent = Title
	corner(b, 6)
	connect(b.MouseEnter, function() b.BackgroundTransparency = 0.85; b.BackgroundColor3 = WHITE end)
	connect(b.MouseLeave, function() b.BackgroundTransparency = 1 end)
	return b
end

local BtnClose = titleBtn("✕", -40)
local BtnMax = titleBtn("▢", -76)
local BtnMin = titleBtn("—", -112)

-- Arrastar
do
	local dragging, startPos, startInput
	connect(Title.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = i.Position
			startInput = Main.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	connect(UserInputService.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startPos
			Main.Position = UDim2.new(startInput.X.Scale, startInput.X.Offset + d.X, startInput.Y.Scale, startInput.Y.Offset + d.Y)
		end
	end)
end

-- Corpo
local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, 0, 1, -41)
Body.Position = UDim2.new(0, 0, 0, 41)
Body.BackgroundTransparency = 1
Body.Parent = Main

-- Sidebar
local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, 170, 1, 0)
Side.BackgroundTransparency = 1
Side.Parent = Body

local Profile = Instance.new("Frame")
Profile.Size = UDim2.new(1, -20, 0, 56)
Profile.Position = UDim2.fromOffset(10, 10)
Profile.BackgroundColor3 = WHITE
Profile.BackgroundTransparency = 0.92
Profile.Parent = Side
corner(Profile, 10)
stroke(Profile, 0.8)

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.fromOffset(38, 38)
Avatar.Position = UDim2.fromOffset(9, 9)
Avatar.BackgroundColor3 = WHITE
Avatar.BackgroundTransparency = 0.8
Avatar.Parent = Profile
corner(Avatar, 19)
task.spawn(function()
	pcall(function()
		Avatar.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
end)

local pname = label(Profile, LP.DisplayName, 13, UDim2.fromOffset(54, 8), UDim2.new(1, -60, 0, 20))
pname.TextTruncate = Enum.TextTruncate.AtEnd
label(Profile, "Vision User", 11, UDim2.fromOffset(54, 28), UDim2.new(1, -60, 0, 16), Enum.Font.Gotham).TextTransparency = 0.45

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -20, 0, 32)
SearchBox.Position = UDim2.fromOffset(10, 74)
SearchBox.BackgroundColor3 = WHITE
SearchBox.BackgroundTransparency = 0.92
SearchBox.PlaceholderText = "🔍  Pesquisar..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
SearchBox.Text = ""
SearchBox.TextColor3 = WHITE
SearchBox.TextSize = 13
SearchBox.Font = Enum.Font.Gotham
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Side
corner(SearchBox, 8)
stroke(SearchBox, 0.8)

-- Conteúdo
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -180, 1, 0)
Content.Position = UDim2.fromOffset(180, 0)
Content.BackgroundTransparency = 1
Content.Parent = Body

local PageTitle = label(Content, "Combate", 26, UDim2.fromOffset(6, 4), UDim2.new(1, -20, 0, 34), Enum.Font.Gotham)

--------------------------------------------------------------------
-- PÁGINAS / COMPONENTES
--------------------------------------------------------------------
local pages, tabs, rows = {}, {}, {}
local currentPage

local function newPage(name)
	local p = Instance.new("ScrollingFrame")
	p.Size = UDim2.new(1, -10, 1, -48)
	p.Position = UDim2.fromOffset(0, 44)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 3
	p.ScrollBarImageColor3 = WHITE
	p.CanvasSize = UDim2.new()
	p.AutomaticCanvasSize = Enum.AutomaticSize.Y
	p.Visible = false
	p.Parent = Content
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.Parent = p
	local pad = Instance.new("UIPadding")
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = p
	pages[name] = p
	rows[name] = {}
	return p
end

local function newRow(pageName, text, height)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, 0, 0, height)
	r.BackgroundColor3 = WHITE
	r.BackgroundTransparency = 0.93
	r.Parent = pages[pageName]
	corner(r, 10)
	stroke(r, 0.82)
	table.insert(rows[pageName], { frame = r, name = text:lower() })
	return r
end

local function Toggle(pageName, text, key)
	local r = newRow(pageName, text, 42)
	label(r, text, 14, UDim2.fromOffset(14, 0), UDim2.new(1, -80, 1, 0))

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.fromOffset(44, 22)
	sw.AnchorPoint = Vector2.new(1, 0.5)
	sw.Position = UDim2.new(1, -12, 0.5, 0)
	sw.Text = ""
	sw.AutoButtonColor = false
	sw.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	sw.Parent = r
	corner(sw, 11)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 3, 0.5, 0)
	knob.BackgroundColor3 = WHITE
	knob.Parent = sw
	corner(knob, 8)

	local function render()
		local on = Settings[key]
		TweenService:Create(sw, TweenInfo.new(0.15), { BackgroundColor3 = on and WHITE or Color3.fromRGB(70, 70, 70) }):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = on and UDim2.new(0, 25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = on and BLACK or WHITE,
		}):Play()
	end
	connect(sw.Activated, function()
		Settings[key] = not Settings[key]
		render()
	end)
	render()
end

local function Slider(pageName, text, key, min, max, suffix)
	local r = newRow(pageName, text, 58)
	label(r, text, 14, UDim2.fromOffset(14, 4), UDim2.new(0.6, 0, 0, 28))
	local val = label(r, "", 13, UDim2.new(1, -90, 0, 4), UDim2.fromOffset(78, 28), Enum.Font.Gotham, Enum.TextXAlignment.Right)

	local track = Instance.new("TextButton")
	track.Text = ""
	track.AutoButtonColor = false
	track.Size = UDim2.new(1, -28, 0, 6)
	track.Position = UDim2.new(0, 14, 0, 40)
	track.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	track.Parent = r
	corner(track, 3)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = WHITE
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 3)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundColor3 = WHITE
	knob.Parent = track
	corner(knob, 7)

	local function setAlpha(a)
		a = math.clamp(a, 0, 1)
		Settings[key] = math.floor(min + (max - min) * a + 0.5)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		val.Text = Settings[key] .. (suffix or "")
	end
	setAlpha((Settings[key] - min) / (max - min))

	local dragging = false
	local function fromInput(i)
		setAlpha((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
	end
	connect(track.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			pages[pageName].ScrollingEnabled = false
			fromInput(i)
		end
	end)
	connect(UserInputService.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			fromInput(i)
		end
	end)
	connect(UserInputService.InputEnded, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			pages[pageName].ScrollingEnabled = true
		end
	end)
end

-- Abas
local TabList = Instance.new("Frame")
TabList.Size = UDim2.new(1, -20, 0, 100)
TabList.Position = UDim2.fromOffset(10, 114)
TabList.BackgroundTransparency = 1
TabList.Parent = Side
do
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 4)
	l.Parent = TabList
end

local function applySearch()
	local q = SearchBox.Text:lower()
	if not currentPage then return end
	for _, r in ipairs(rows[currentPage]) do
		r.frame.Visible = (q == "" or r.name:find(q, 1, true) ~= nil)
	end
end

local function selectPage(name)
	currentPage = name
	PageTitle.Text = name
	for n, p in pairs(pages) do p.Visible = (n == name) end
	for n, t in pairs(tabs) do
		local on = (n == name)
		TweenService:Create(t.btn, TweenInfo.new(0.15), { BackgroundTransparency = on and 0.88 or 1 }):Play()
		t.bar.Visible = on
	end
	applySearch()
end

local function newTab(name, icon)
	newPage(name)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 38)
	b.BackgroundColor3 = WHITE
	b.BackgroundTransparency = 1
	b.Text = ""
	b.AutoButtonColor = false
	b.Parent = TabList
	corner(b, 8)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(3, 18)
	bar.Position = UDim2.new(0, 2, 0.5, -9)
	bar.BackgroundColor3 = WHITE
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.Parent = b
	corner(bar, 2)

	label(b, icon, 16, UDim2.fromOffset(14, 0), UDim2.fromOffset(26, 38), Enum.Font.GothamMedium, Enum.TextXAlignment.Center)
	label(b, name, 14, UDim2.fromOffset(46, 0), UDim2.new(1, -50, 1, 0))

	tabs[name] = { btn = b, bar = bar }
	connect(b.Activated, function() selectPage(name) end)
end

connect(SearchBox:GetPropertyChangedSignal("Text"), applySearch)

--------------------------------------------------------------------
-- CONTEÚDO DAS ABAS
--------------------------------------------------------------------
newTab("Combate", "🎯")
newTab("ESP", "👁")

Toggle("Combate", "Aimbot", "Aimbot")
Toggle("Combate", "Mostrar FOV", "ShowFOV")
Slider("Combate", "Tamanho do FOV", "FOV", 20, 500, " px")
Slider("Combate", "Força do aimbot", "Strength", 5, 100, "%")
Toggle("Combate", "Ignorar amigos", "IgnoreFriends")
Toggle("Combate", "Aimbot por ESP (dentro da caixa)", "AimByESP")

Toggle("ESP", "ESP Tracer", "Tracer")
Toggle("ESP", "ESP Esqueleto", "Skeleton")
Toggle("ESP", "ESP Caixa (caixa + vida)", "Box")

selectPage("Combate")

-- Minimizar / Maximizar / Fechar
local minimized, maximized = false, false
connect(BtnMin.Activated, function()
	minimized = not minimized
	Body.Visible = not minimized
	Main.Size = minimized and UDim2.fromOffset(Main.Size.X.Offset, 41) or UDim2.fromOffset(Main.Size.X.Offset, maximized and 420 or H)
end)
connect(BtnMax.Activated, function()
	if minimized then return end
	maximized = not maximized
	TweenService:Create(Main, TweenInfo.new(0.2), {
		Size = maximized and UDim2.fromOffset(680, 420) or UDim2.fromOffset(W, H),
	}):Play()
end)

--------------------------------------------------------------------
-- ESP (Drawing API)
--------------------------------------------------------------------
local ESP = {}
local FOVCircle
local friendCache = {}

local function newDraw(kind, props)
	local d = Drawing.new(kind)
	for k, v in pairs(props) do d[k] = v end
	return d
end

local R15 = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local R6 = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

local function createESP(plr)
	if ESP[plr] or plr == LP then return end
	local o = {
		Tracer = newDraw("Line", { Thickness = 1, Color = WHITE, Visible = false }),
		BoxOut = newDraw("Square", { Thickness = 3, Color = BLACK, Filled = false, Visible = false }),
		Box = newDraw("Square", { Thickness = 1, Color = WHITE, Filled = false, Visible = false }),
		HBg = newDraw("Square", { Filled = true, Color = BLACK, Visible = false }),
		H = newDraw("Square", { Filled = true, Color = Color3.fromRGB(0, 255, 0), Visible = false }),
		Skel = {},
	}
	for i = 1, 14 do
		o.Skel[i] = newDraw("Line", { Thickness = 1, Color = WHITE, Visible = false })
	end
	ESP[plr] = o
end

local function removeESP(plr)
	local o = ESP[plr]
	if not o then return end
	for k, v in pairs(o) do
		if k == "Skel" then
			for _, l in ipairs(v) do pcall(function() l:Remove() end) end
		else
			pcall(function() v:Remove() end)
		end
	end
	ESP[plr] = nil
end

local function hideESP(o)
	o.Tracer.Visible = false
	o.BoxOut.Visible = false
	o.Box.Visible = false
	o.HBg.Visible = false
	o.H.Visible = false
	for _, l in ipairs(o.Skel) do l.Visible = false end
end

local function getBox(char)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local pos, on = Camera:WorldToViewportPoint(root.Position)
	if not on then return end
	local top = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2.8, 0))
	local bot = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
	local h = math.abs(bot.Y - top.Y)
	local w = h / 1.8
	return Vector2.new(pos.X - w / 2, top.Y), Vector2.new(w, h)
end

local function isAlive(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0, hum
end

local function cacheFriend(plr)
	if plr == LP then return end
	task.spawn(function()
		local ok, res = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
		friendCache[plr] = ok and res or false
	end)
end

--------------------------------------------------------------------
-- LOOP PRINCIPAL
--------------------------------------------------------------------
if hasDrawing then
	FOVCircle = newDraw("Circle", { Thickness = 1.5, Color = WHITE, NumSides = 64, Filled = false, Visible = false })
end

local function updateESP()
	for plr, o in pairs(ESP) do
		local char = plr.Character
		local alive, hum = isAlive(char)
		if not alive then
			hideESP(o)
		else
			-- Caixa + vida
			local boxPos, boxSize = getBox(char)
			if Settings.Box and boxPos then
				o.BoxOut.Position, o.BoxOut.Size, o.BoxOut.Visible = boxPos, boxSize, true
				o.Box.Position, o.Box.Size, o.Box.Visible = boxPos, boxSize, true

				local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				local barX = boxPos.X - 6
				o.HBg.Position = Vector2.new(barX - 1, boxPos.Y - 1)
				o.HBg.Size = Vector2.new(4, boxSize.Y + 2)
				o.HBg.Visible = true
				o.H.Position = Vector2.new(barX, boxPos.Y + boxSize.Y * (1 - pct))
				o.H.Size = Vector2.new(2, boxSize.Y * pct)
				o.H.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), pct)
				o.H.Visible = true
			else
				o.BoxOut.Visible, o.Box.Visible, o.HBg.Visible, o.H.Visible = false, false, false, false
			end

			-- Tracer
			local root = char:FindFirstChild("HumanoidRootPart")
			if Settings.Tracer and root then
				local p, on = Camera:WorldToViewportPoint(root.Position)
				if on then
					o.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
					o.Tracer.To = Vector2.new(p.X, p.Y)
					o.Tracer.Visible = true
				else
					o.Tracer.Visible = false
				end
			else
				o.Tracer.Visible = false
			end

			-- Esqueleto
			if Settings.Skeleton then
				local joints = hum.RigType == Enum.HumanoidRigType.R15 and R15 or R6
				for i, line in ipairs(o.Skel) do
					local pair = joints[i]
					if pair then
						local a, b = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
						if a and b then
							local pa, ona = Camera:WorldToViewportPoint(a.Position)
							local pb, onb = Camera:WorldToViewportPoint(b.Position)
							if ona and onb then
								line.From = Vector2.new(pa.X, pa.Y)
								line.To = Vector2.new(pb.X, pb.Y)
								line.Visible = true
							else
								line.Visible = false
							end
						else
							line.Visible = false
						end
					else
						line.Visible = false
					end
				end
			else
				for _, l in ipairs(o.Skel) do l.Visible = false end
			end
		end
	end
end

local function updateAimbot()
	if not Settings.Aimbot then return end
	Camera = workspace.CurrentCamera
	local center = Camera.ViewportSize / 2
	local best, bestDist

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and not (Settings.IgnoreFriends and friendCache[plr]) then
			local char = plr.Character
			local alive = isAlive(char)
			local head = char and char:FindFirstChild("Head")
			if alive and head then
				local p, on = Camera:WorldToViewportPoint(head.Position)
				if on then
					local dist = (Vector2.new(p.X, p.Y) - center).Magnitude
					local valid

					if Settings.AimByESP then
						-- só gruda se a mira estiver dentro da caixa (e ESP Caixa ativo)
						if Settings.Box then
							local bp, bs = getBox(char)
							valid = bp ~= nil
								and center.X >= bp.X and center.X <= bp.X + bs.X
								and center.Y >= bp.Y and center.Y <= bp.Y + bs.Y
						end
					else
						valid = dist <= Settings.FOV
					end

					if valid and (not bestDist or dist < bestDist) then
						best, bestDist = head, dist
					end
				end
			end
		end
	end

	if best then
		local goal = CFrame.new(Camera.CFrame.Position, best.Position)
		Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(Settings.Strength / 100, 0.05, 1))
	end
end

connect(RunService.RenderStepped, function()
	if not hasDrawing then return end
	Camera = workspace.CurrentCamera

	FOVCircle.Visible = Settings.ShowFOV and not Settings.AimByESP
	FOVCircle.Radius = Settings.FOV
	FOVCircle.Position = Camera.ViewportSize / 2

	updateESP()
	updateAimbot()
end)

for _, p in ipairs(Players:GetPlayers()) do
	cacheFriend(p)
	if hasDrawing then createESP(p) end
end
connect(Players.PlayerAdded, function(p)
	cacheFriend(p)
	if hasDrawing then createESP(p) end
end)
connect(Players.PlayerRemoving, function(p)
	friendCache[p] = nil
	removeESP(p)
end)

--------------------------------------------------------------------
-- BOTÃO FLUTUANTE (abrir / fechar o menu)
--------------------------------------------------------------------
local RED = Color3.fromRGB(220, 20, 40)

local Toggler = Instance.new("TextButton")
Toggler.Name = "VisionToggle"
Toggler.Size = UDim2.fromOffset(58, 58)
Toggler.Position = UDim2.new(0, 20, 0.5, -29)
Toggler.BackgroundColor3 = BLACK
Toggler.BackgroundTransparency = 0.08
Toggler.Text = ""
Toggler.AutoButtonColor = false
Toggler.ZIndex = 10
Toggler.Parent = Gui
corner(Toggler, 29)

local outer = Instance.new("UIStroke")
outer.Color = RED
outer.Thickness = 2.5
outer.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
outer.Parent = Toggler

-- brilho pulsando na borda
TweenService:Create(outer, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
	Thickness = 4.5,
	Transparency = 0.35,
}):Play()

-- anel interno
local ring = Instance.new("Frame")
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.Position = UDim2.fromScale(0.5, 0.5)
ring.Size = UDim2.fromOffset(48, 48)
ring.BackgroundTransparency = 1
ring.ZIndex = 11
ring.Parent = Toggler
corner(ring, 24)
do
	local s = Instance.new("UIStroke")
	s.Color = RED
	s.Transparency = 0.65
	s.Thickness = 1
	s.Parent = ring
end

-- desenho do olho
local eye = Instance.new("Frame")
eye.AnchorPoint = Vector2.new(0.5, 0.5)
eye.Position = UDim2.fromScale(0.5, 0.5)
eye.Size = UDim2.fromOffset(36, 20)
eye.BackgroundColor3 = BLACK
eye.ZIndex = 12
eye.Parent = Toggler
corner(eye, 10)
do
	local s = Instance.new("UIStroke")
	s.Color = RED
	s.Thickness = 2
	s.Parent = eye
end

local iris = Instance.new("Frame")
iris.AnchorPoint = Vector2.new(0.5, 0.5)
iris.Position = UDim2.fromScale(0.5, 0.5)
iris.Size = UDim2.fromOffset(14, 14)
iris.BackgroundColor3 = RED
iris.ZIndex = 13
iris.Parent = eye
corner(iris, 7)

local pupil = Instance.new("Frame")
pupil.AnchorPoint = Vector2.new(0.5, 0.5)
pupil.Position = UDim2.fromScale(0.5, 0.5)
pupil.Size = UDim2.fromOffset(6, 6)
pupil.BackgroundColor3 = BLACK
pupil.ZIndex = 14
pupil.Parent = iris
corner(pupil, 3)

local shine = Instance.new("Frame")
shine.Position = UDim2.fromOffset(3, 2)
shine.Size = UDim2.fromOffset(3, 3)
shine.BackgroundColor3 = WHITE
shine.ZIndex = 15
shine.Parent = iris
corner(shine, 2)

-- clique abre/fecha, arrastar move o botão
do
	local dragging, moved, startPos, origin
	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	connect(Toggler.InputBegan, function(i)
		if isPress(i) then
			dragging, moved = true, false
			startPos = i.Position
			origin = Toggler.Position
		end
	end)
	connect(UserInputService.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startPos
			if d.Magnitude > 6 then moved = true end
			if moved then
				Toggler.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
			end
		end
	end)
	connect(UserInputService.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			if not moved then Main.Visible = not Main.Visible end
		end
	end)
end

--------------------------------------------------------------------
-- FECHAR (✕ = descarrega o script por completo)
--------------------------------------------------------------------
connect(BtnClose.Activated, function()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	for p in pairs(ESP) do removeESP(p) end
	if FOVCircle then pcall(function() FOVCircle:Remove() end) end
	Gui:Destroy()
end)

if not hasDrawing then
	warn("[Vision Hub] Seu executor não suporta a Drawing API: ESP e círculo de FOV não vão aparecer.")
end
