-- 7VEN HUB | Painel estilo Fluent (preto + vermelho)
-- Foco: Roblox PvP / roleplay / troca de tiros
-- Créditos: kikobots | Discord: https://discord.gg/hC9sUpvfB
-- Funciona como LocalScript ou via loadstring(game:HttpGet("LINK_RAW"))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local meuJogador = Players.LocalPlayer
local playerGui = meuJogador:WaitForChild("PlayerGui")

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
local NOME_HUB = "7VEN HUB"
local DEV = "kikobots"
local DISCORD = "https://discord.gg/hC9sUpvfB"
local LOGO_ARQUIVO = "7ven_logo.png"
local LOGO_URL = "https://raw.githubusercontent.com/matheuskakakak/7ven-script/main/7ven_logo.png"
local LARG, ALT = 540, 310

-- fecha a versão anterior se rodar duas vezes
local ambiente = (getgenv and getgenv()) or _G
if ambiente.SEVEN_HUB_UNLOAD then pcall(ambiente.SEVEN_HUB_UNLOAD) end

------------------------------------------------------------
-- BASE: ligações, tema, estado
------------------------------------------------------------
local ativo = true
local ligacoes, aoDescarregar = {}, {}

local function conectar(sinal, fn)
	local c = sinal:Connect(fn)
	table.insert(ligacoes, c)
	return c
end

local TEMAS = {
	{ "Vermelho", Color3.fromRGB(230, 30, 40), Color3.fromRGB(105, 8, 14) },
	{ "Roxo", Color3.fromRGB(168, 85, 247), Color3.fromRGB(76, 29, 149) },
	{ "Azul", Color3.fromRGB(56, 140, 255), Color3.fromRGB(18, 56, 140) },
	{ "Verde", Color3.fromRGB(40, 210, 110), Color3.fromRGB(10, 90, 50) },
	{ "Rosa", Color3.fromRGB(255, 80, 170), Color3.fromRGB(130, 20, 80) },
}
local ACENTO, ACENTO_ESC = TEMAS[1][2], TEMAS[1][3]
local usaTema, aoTema = {}, {}

-- registra uma propriedade que acompanha a cor do tema
local function tema(inst, prop, escuro)
	table.insert(usaTema, { inst, prop, escuro })
	inst[prop] = escuro and ACENTO_ESC or ACENTO
	return inst
end

local function aplicarTema(i)
	ACENTO, ACENTO_ESC = TEMAS[i][2], TEMAS[i][3]
	for _, t in ipairs(usaTema) do
		if t[1].Parent then t[1][t[2]] = t[3] and ACENTO_ESC or ACENTO end
	end
	for _, f in ipairs(aoTema) do pcall(f) end
end

local FUNDO = Color3.fromRGB(10, 8, 10)
local LINHA_BG = Color3.fromRGB(24, 18, 21)
local BORDA = Color3.fromRGB(62, 34, 38)
local TRILHO_OFF = Color3.fromRGB(40, 32, 35)
local TEXTO = Color3.fromRGB(245, 240, 240)
local MUTE = Color3.fromRGB(165, 152, 155)
local VERDE = Color3.fromRGB(80, 225, 125)

-- configurações das funções (valor inicial de cada uma)
local S = {
	espEsq = false, espCaixa = false, espLinha = false, espNome = false,
	aim = false, mostrarFov = true, fov = 120, forca = 30, parte = 1, paredes = false,
	ignorarTime = false, corTime = false,
	vel = false, velValor = 28, pulo = false, puloValor = 70, puloInf = false, noclip = false,
	autoOtim = false, poupar = false,
	tamanho = 1,
}
local M = { fps = 60, minAtivo = false } -- funções compartilhadas entre as abas

local function arredondar(obj, raio)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, raio)
	c.Parent = obj
end

local function borda(obj, cor, transp, esp)
	local s = Instance.new("UIStroke")
	s.Color = cor
	s.Thickness = esp or 1
	s.Transparency = transp or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function bordaTema(obj, transp, esp)
	local s = borda(obj, ACENTO, transp, esp)
	table.insert(usaTema, { s, "Color", false })
	return s
end

local bloqueioArrasto = false -- true enquanto um slider/mapa está sendo usado

local function arrastar(alca, alvo, aoTocar)
	alca.Active = true
	local arrastando, inicio, posInicial, moveu = false, nil, nil, false

	alca.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			arrastando, moveu = true, false
			inicio = input.Position
			posInicial = alvo.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					arrastando = false
					if not moveu and aoTocar then aoTocar() end
				end
			end)
		end
	end)

	conectar(UserInputService.InputChanged, function(input)
		if arrastando and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - inicio
			if d.Magnitude > 6 then moveu = true end
			if moveu and not bloqueioArrasto then
				alvo.Position = UDim2.new(
					posInicial.X.Scale, posInicial.X.Offset + d.X,
					posInicial.Y.Scale, posInicial.Y.Offset + d.Y
				)
			end
		end
	end)
end

local function texto(pai, txt, tam, cor, bold, centro)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 1, 0)
	t.Text = txt
	t.TextSize = tam
	t.TextColor3 = cor
	t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	t.TextXAlignment = centro and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	t.Parent = pai
	return t
end

------------------------------------------------------------
-- TELAS
------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "7VEN_HUB"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = (gethui and gethui()) or playerGui

-- camada do ESP / círculo do FOV (fica atrás do menu)
local overlay = Instance.new("ScreenGui")
overlay.Name = "7VEN_HUB_OVERLAY"
overlay.ResetOnSpawn = false
overlay.IgnoreGuiInset = true
overlay.DisplayOrder = 0
overlay.Parent = (gethui and gethui()) or playerGui

local function descarregar()
	ativo = false
	for _, c in ipairs(ligacoes) do pcall(function() c:Disconnect() end) end
	pcall(function() RunService:UnbindFromRenderStep("7VEN_HUB_LOOP") end)
	for _, f in ipairs(aoDescarregar) do pcall(f) end
	pcall(function() gui:Destroy() end)
	pcall(function() overlay:Destroy() end)
end
ambiente.SEVEN_HUB_UNLOAD = descarregar

------------------------------------------------------------
-- JANELA (estilo Fluent: barra de título, perfil, busca, abas)
------------------------------------------------------------
local janela = Instance.new("Frame")
janela.AnchorPoint = Vector2.new(0.5, 0.5)
janela.Position = UDim2.fromScale(0.5, 0.5)
janela.Size = UDim2.fromOffset(LARG, ALT)
janela.BackgroundColor3 = Color3.new(1, 1, 1)
janela.BackgroundTransparency = 0.1
janela.BorderSizePixel = 0
janela.Parent = gui
arredondar(janela, 12)
bordaTema(janela, 0.3, 1.5)
arrastar(janela, janela)

local escalaUI = Instance.new("UIScale")
escalaUI.Parent = janela

local function ajustarEscala()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
	local base = math.clamp(math.min((vp.X - 20) / LARG, (vp.Y - 20) / ALT), 0.45, 1)
	escalaUI.Scale = base * S.tamanho
end
ajustarEscala()
if workspace.CurrentCamera then
	conectar(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), ajustarEscala)
end

local gradJanela = Instance.new("UIGradient")
gradJanela.Rotation = 90
gradJanela.Parent = janela
local function pintarGradJanela()
	gradJanela.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, FUNDO),
		ColorSequenceKeypoint.new(0.4, FUNDO),
		ColorSequenceKeypoint.new(1, ACENTO_ESC),
	})
end
pintarGradJanela()
table.insert(aoTema, pintarGradJanela)

-- barra de título
local barra = Instance.new("Frame")
barra.Size = UDim2.new(1, 0, 0, 40)
barra.BackgroundTransparency = 1
barra.Parent = janela
arrastar(barra, janela)

local logoMini = Instance.new("ImageLabel")
logoMini.Size = UDim2.fromOffset(26, 26)
logoMini.Position = UDim2.fromOffset(12, 7)
logoMini.BackgroundTransparency = 1
logoMini.Visible = false
logoMini.Parent = barra

local tituloTxt = texto(barra, "<b>" .. NOME_HUB .. "</b>  <font color=\"rgb(165,152,155)\">dev : " .. DEV .. "</font>", 15, TEXTO, false)
tituloTxt.RichText = true
tituloTxt.Position = UDim2.fromOffset(14, 0)
tituloTxt.Size = UDim2.new(1, -110, 1, 0)

local function botaoBarra(simbolo, deslocamento)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(30, 30)
	b.Position = UDim2.new(1, deslocamento, 0, 5)
	b.BackgroundTransparency = 1
	b.Text = simbolo
	b.TextColor3 = TEXTO
	b.TextSize = 16
	b.Font = Enum.Font.GothamBold
	b.Parent = barra
	return b
end
local btnMin = botaoBarra("—", -70)
local btnFechar = botaoBarra("✕", -38)

local linhaTitulo = Instance.new("Frame")
linhaTitulo.Size = UDim2.new(1, 0, 0, 1)
linhaTitulo.Position = UDim2.fromOffset(0, 40)
linhaTitulo.BorderSizePixel = 0
linhaTitulo.BackgroundTransparency = 0.45
linhaTitulo.Parent = janela
tema(linhaTitulo, "BackgroundColor3")

local corpo = Instance.new("Frame")
corpo.Size = UDim2.new(1, 0, 1, -41)
corpo.Position = UDim2.fromOffset(0, 41)
corpo.BackgroundTransparency = 1
corpo.Parent = janela

local minimizado = false
btnMin.MouseButton1Click:Connect(function()
	minimizado = not minimizado
	corpo.Visible = not minimizado
	linhaTitulo.Visible = not minimizado
	janela.Size = minimizado and UDim2.fromOffset(LARG, 41) or UDim2.fromOffset(LARG, ALT)
end)
btnFechar.MouseButton1Click:Connect(function() janela.Visible = false end)

conectar(UserInputService.InputBegan, function(input, processado)
	if not processado and input.KeyCode == Enum.KeyCode.RightShift then
		janela.Visible = not janela.Visible
	end
end)

-- barra lateral: perfil + busca + abas
local lateral = Instance.new("Frame")
lateral.Size = UDim2.new(0, 158, 1, -8)
lateral.Position = UDim2.fromOffset(8, 4)
lateral.BackgroundTransparency = 1
lateral.Parent = corpo

local perfil = Instance.new("Frame")
perfil.Size = UDim2.new(1, 0, 0, 50)
perfil.BackgroundColor3 = LINHA_BG
perfil.BackgroundTransparency = 0.2
perfil.BorderSizePixel = 0
perfil.Parent = lateral
arredondar(perfil, 8)
bordaTema(perfil, 0.6)

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.fromOffset(34, 34)
avatar.Position = UDim2.fromOffset(8, 8)
avatar.BackgroundColor3 = TRILHO_OFF
avatar.BorderSizePixel = 0
avatar.Parent = perfil
arredondar(avatar, 17)
task.spawn(function()
	local ok, img = pcall(function()
		return Players:GetUserThumbnailAsync(meuJogador.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and avatar.Parent then avatar.Image = img end
end)

local nomePerfil = texto(perfil, meuJogador.DisplayName, 13, TEXTO, true)
nomePerfil.Position = UDim2.fromOffset(48, 7)
nomePerfil.Size = UDim2.new(1, -54, 0, 18)
nomePerfil.TextTruncate = Enum.TextTruncate.AtEnd
local rankPerfil = texto(perfil, "Usuário VIP", 11, MUTE, false)
rankPerfil.Position = UDim2.fromOffset(48, 25)
rankPerfil.Size = UDim2.new(1, -54, 0, 16)

local busca = Instance.new("TextBox")
busca.Size = UDim2.new(1, 0, 0, 28)
busca.Position = UDim2.fromOffset(0, 56)
busca.BackgroundColor3 = LINHA_BG
busca.BackgroundTransparency = 0.2
busca.BorderSizePixel = 0
busca.PlaceholderText = "🔍  Pesquisar..."
busca.PlaceholderColor3 = MUTE
busca.Text = ""
busca.TextColor3 = TEXTO
busca.TextSize = 12
busca.Font = Enum.Font.Gotham
busca.TextXAlignment = Enum.TextXAlignment.Left
busca.ClearTextOnFocus = false
busca.Parent = lateral
arredondar(busca, 8)
bordaTema(busca, 0.6)
do
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 10)
	p.Parent = busca
end

local listaAbas = Instance.new("ScrollingFrame")
listaAbas.Position = UDim2.fromOffset(0, 90)
listaAbas.Size = UDim2.new(1, 0, 1, -90)
listaAbas.BackgroundTransparency = 1
listaAbas.BorderSizePixel = 0
listaAbas.ScrollBarThickness = 2
listaAbas.CanvasSize = UDim2.new(0, 0, 0, 0)
listaAbas.AutomaticCanvasSize = Enum.AutomaticSize.Y
listaAbas.ScrollingDirection = Enum.ScrollingDirection.Y
listaAbas.Parent = lateral
tema(listaAbas, "ScrollBarImageColor3")
do
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 3)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = listaAbas
end

-- área de conteúdo
local conteudo = Instance.new("Frame")
conteudo.Size = UDim2.new(1, -184, 1, -8)
conteudo.Position = UDim2.fromOffset(176, 4)
conteudo.BackgroundTransparency = 1
conteudo.Parent = corpo

------------------------------------------------------------
-- COMPONENTES (linhas das páginas)
------------------------------------------------------------
local ordens = {}
local function proximo(pai)
	ordens[pai] = (ordens[pai] or 0) + 1
	return ordens[pai]
end

local function linha(pai, alt)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -8, 0, alt or 38)
	f.BackgroundColor3 = LINHA_BG
	f.BackgroundTransparency = 0.2
	f.BorderSizePixel = 0
	f.LayoutOrder = proximo(pai)
	f.Parent = pai
	arredondar(f, 8)
	bordaTema(f, 0.62)
	return f
end

local function rotulo(f, txt, reservado)
	local l = texto(f, txt, 13, TEXTO, false)
	l.Position = UDim2.fromOffset(14, 0)
	l.Size = UDim2.new(1, -(reservado or 70), 1, 0)
	l.TextTruncate = Enum.TextTruncate.AtEnd
	return l
end

local function criarCabecalho(pai, txt)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -8, 0, 20)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 11
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = txt
	l.LayoutOrder = proximo(pai)
	l.Parent = pai
	tema(l, "TextColor3")
	return l
end

local function criarInfo(pai, txt, alt)
	local f = linha(pai, alt or 38)
	local l = texto(f, txt, 12, MUTE, false)
	l.Position = UDim2.fromOffset(14, 0)
	l.Size = UDim2.new(1, -28, 1, 0)
	l.TextWrapped = true
	return function(t) l.Text = t end, f
end

local function criarToggle(pai, nome, aoMudar, inicial)
	local f = linha(pai, 38)
	rotulo(f, nome, 70)

	local trilho = Instance.new("Frame")
	trilho.Size = UDim2.fromOffset(40, 20)
	trilho.Position = UDim2.new(1, -52, 0.5, -10)
	trilho.BackgroundColor3 = TRILHO_OFF
	trilho.BorderSizePixel = 0
	trilho.Parent = f
	arredondar(trilho, 10)
	borda(trilho, BORDA, 0)

	local bolinha = Instance.new("Frame")
	bolinha.Size = UDim2.fromOffset(14, 14)
	bolinha.Position = UDim2.new(0, 3, 0.5, -7)
	bolinha.BackgroundColor3 = MUTE
	bolinha.BorderSizePixel = 0
	bolinha.Parent = trilho
	arredondar(bolinha, 7)

	local clique = Instance.new("TextButton")
	clique.Size = UDim2.new(1, 0, 1, 0)
	clique.BackgroundTransparency = 1
	clique.Text = ""
	clique.Parent = f

	local ligado = inicial == true
	local function pintar()
		trilho.BackgroundColor3 = ligado and ACENTO or TRILHO_OFF
		bolinha.Position = ligado and UDim2.new(0, 23, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		bolinha.BackgroundColor3 = ligado and Color3.new(1, 1, 1) or MUTE
	end
	pintar()
	table.insert(aoTema, pintar)

	clique.MouseButton1Click:Connect(function()
		ligado = not ligado
		local info = TweenInfo.new(0.15)
		TweenService:Create(trilho, info, { BackgroundColor3 = ligado and ACENTO or TRILHO_OFF }):Play()
		TweenService:Create(bolinha, info, {
			Position = ligado and UDim2.new(0, 23, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
			BackgroundColor3 = ligado and Color3.new(1, 1, 1) or MUTE,
		}):Play()
		if aoMudar then aoMudar(ligado) end
	end)
	return f
end

local function criarSlider(pai, nome, minimo, maximo, inicial, sufixo, aoMudar)
	local f = linha(pai, 38)
	rotulo(f, nome, 200).Size = UDim2.fromOffset(112, 38)

	local valor = texto(f, "", 12, MUTE, false)
	valor.Position = UDim2.new(1, -58, 0, 0)
	valor.Size = UDim2.fromOffset(46, 38)
	valor.TextXAlignment = Enum.TextXAlignment.Right

	local area = Instance.new("Frame")
	area.Position = UDim2.fromOffset(130, 0)
	area.Size = UDim2.new(1, -194, 1, 0)
	area.BackgroundTransparency = 1
	area.Active = true
	area.Parent = f

	local trilho = Instance.new("Frame")
	trilho.Size = UDim2.new(1, 0, 0, 6)
	trilho.Position = UDim2.new(0, 0, 0.5, -3)
	trilho.BackgroundColor3 = TRILHO_OFF
	trilho.BorderSizePixel = 0
	trilho.Parent = area
	arredondar(trilho, 3)

	local preench = Instance.new("Frame")
	preench.BorderSizePixel = 0
	preench.Size = UDim2.new(0, 0, 1, 0)
	preench.Parent = trilho
	arredondar(preench, 3)
	tema(preench, "BackgroundColor3")

	local bola = Instance.new("Frame")
	bola.Size = UDim2.fromOffset(12, 12)
	bola.AnchorPoint = Vector2.new(0.5, 0.5)
	bola.BackgroundColor3 = Color3.new(1, 1, 1)
	bola.BorderSizePixel = 0
	bola.Parent = trilho
	arredondar(bola, 6)

	local function definir(v)
		v = math.clamp(math.floor(v + 0.5), minimo, maximo)
		local rel = (v - minimo) / (maximo - minimo)
		preench.Size = UDim2.new(rel, 0, 1, 0)
		bola.Position = UDim2.new(rel, 0, 0.5, 0)
		valor.Text = v .. sufixo
		if aoMudar then aoMudar(v) end
	end
	definir(inicial)

	local usando = false
	local function pelaPosicao(x)
		local rel = math.clamp((x - trilho.AbsolutePosition.X) / math.max(trilho.AbsoluteSize.X, 1), 0, 1)
		definir(minimo + rel * (maximo - minimo))
	end

	area.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			usando = true
			bloqueioArrasto = true
			local pagina = pai
			pagina.ScrollingEnabled = false
			pelaPosicao(input.Position.X)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					usando = false
					bloqueioArrasto = false
					pagina.ScrollingEnabled = true
				end
			end)
		end
	end)

	conectar(UserInputService.InputChanged, function(input)
		if usando and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			pelaPosicao(input.Position.X)
		end
	end)
	return f
end

local function criarBotao(pai, nome, dica, aoClicar)
	local f = linha(pai, 38)
	rotulo(f, nome, 150)

	local d = texto(f, dica or "", 11, MUTE, false)
	d.Position = UDim2.new(1, -150, 0, 0)
	d.Size = UDim2.fromOffset(118, 38)
	d.TextXAlignment = Enum.TextXAlignment.Right
	d.TextTruncate = Enum.TextTruncate.AtEnd

	local seta = texto(f, "›", 22, MUTE, true, true)
	seta.Position = UDim2.new(1, -28, 0, -2)
	seta.Size = UDim2.fromOffset(20, 38)

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 1, 0)
	b.BackgroundTransparency = 1
	b.Text = ""
	b.Parent = f
	b.MouseButton1Click:Connect(function()
		if aoClicar then aoClicar() end
	end)
	return f, function(t) d.Text = t end
end

local function criarSeletor(pai, nome, opcoes, idx, aoMudar)
	local f = linha(pai, 38)
	rotulo(f, nome, 150)

	local caixa = Instance.new("TextButton")
	caixa.Size = UDim2.fromOffset(124, 24)
	caixa.Position = UDim2.new(1, -136, 0.5, -12)
	caixa.BackgroundColor3 = Color3.fromRGB(14, 10, 12)
	caixa.BackgroundTransparency = 0.2
	caixa.BorderSizePixel = 0
	caixa.AutoButtonColor = false
	caixa.Font = Enum.Font.Gotham
	caixa.TextSize = 12
	caixa.TextColor3 = TEXTO
	caixa.TextXAlignment = Enum.TextXAlignment.Left
	caixa.TextTruncate = Enum.TextTruncate.AtEnd
	caixa.Parent = f
	arredondar(caixa, 6)
	bordaTema(caixa, 0.5)
	do
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 8)
		p.PaddingRight = UDim.new(0, 20)
		p.Parent = caixa
	end
	local seta = texto(caixa, "▾", 12, MUTE, false)
	seta.Size = UDim2.new(1, 14, 1, 0)
	seta.Position = UDim2.fromOffset(-2, 0)
	seta.TextXAlignment = Enum.TextXAlignment.Right

	caixa.Text = opcoes[idx]
	caixa.MouseButton1Click:Connect(function()
		idx = idx % #opcoes + 1
		caixa.Text = opcoes[idx]
		if aoMudar then aoMudar(idx, opcoes[idx]) end
	end)
	return f
end

local function criarTextBox(pai, nome, placeholder, aoEnter)
	local f = linha(pai, 38)
	rotulo(f, nome, 180)

	local tb = Instance.new("TextBox")
	tb.Size = UDim2.fromOffset(156, 24)
	tb.Position = UDim2.new(1, -168, 0.5, -12)
	tb.BackgroundColor3 = Color3.fromRGB(14, 10, 12)
	tb.BackgroundTransparency = 0.2
	tb.BorderSizePixel = 0
	tb.PlaceholderText = placeholder or ""
	tb.PlaceholderColor3 = MUTE
	tb.Text = ""
	tb.TextColor3 = TEXTO
	tb.TextSize = 12
	tb.Font = Enum.Font.Gotham
	tb.ClearTextOnFocus = false
	tb.Parent = f
	arredondar(tb, 6)
	bordaTema(tb, 0.5)
	tb.FocusLost:Connect(function(enter)
		if aoEnter then aoEnter(tb.Text, enter) end
	end)
	return tb
end

------------------------------------------------------------
-- PÁGINAS E ABAS
------------------------------------------------------------
local paginas, subs, entradas, abasInfo = {}, {}, {}, {}

local function status(nome, msg)
	if subs[nome] then subs[nome].Text = msg end
end

local function mostrarAba(nome)
	for n, info in pairs(abasInfo) do
		local on = (n == nome)
		info.frame.BackgroundTransparency = on and 0.45 or 1
		info.barra.Visible = on
		info.label.TextColor3 = on and TEXTO or MUTE
		info.icone.TextColor3 = on and ACENTO or MUTE
		paginas[n].Visible = on
	end
end
table.insert(aoTema, function()
	for n, info in pairs(abasInfo) do
		if paginas[n].Visible then info.icone.TextColor3 = ACENTO end
	end
end)

local contaAbas = 0
local function cabecalhoLateral(txt)
	contaAbas = contaAbas + 1
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 20)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 10
	l.TextColor3 = MUTE
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = "  " .. txt
	l.LayoutOrder = contaAbas
	l.Parent = listaAbas
	table.insert(entradas, { frame = l, nome = "", cab = true })
end

local function novaPagina(nome, icone, tituloTxtPag, subTxt)
	contaAbas = contaAbas + 1
	local f = Instance.new("TextButton")
	f.Size = UDim2.new(1, 0, 0, 34)
	f.BackgroundColor3 = ACENTO_ESC
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.AutoButtonColor = false
	f.Text = ""
	f.LayoutOrder = contaAbas
	f.Parent = listaAbas
	arredondar(f, 8)
	tema(f, "BackgroundColor3", true)

	local barraSel = Instance.new("Frame")
	barraSel.Size = UDim2.new(0, 3, 1, -14)
	barraSel.Position = UDim2.fromOffset(0, 7)
	barraSel.BorderSizePixel = 0
	barraSel.Visible = false
	barraSel.Parent = f
	arredondar(barraSel, 2)
	tema(barraSel, "BackgroundColor3")

	local ic = texto(f, icone, 14, MUTE, true, true)
	ic.Position = UDim2.fromOffset(6, 0)
	ic.Size = UDim2.fromOffset(26, 34)
	local lb = texto(f, nome, 13, MUTE, false)
	lb.Position = UDim2.fromOffset(36, 0)
	lb.Size = UDim2.new(1, -40, 1, 0)

	abasInfo[nome] = { frame = f, barra = barraSel, label = lb, icone = ic }
	table.insert(entradas, { frame = f, nome = nome:lower(), cab = false })
	f.MouseButton1Click:Connect(function() mostrarAba(nome) end)

	local raizPag = Instance.new("Frame")
	raizPag.Size = UDim2.new(1, 0, 1, 0)
	raizPag.BackgroundTransparency = 1
	raizPag.Visible = false
	raizPag.Parent = conteudo
	paginas[nome] = raizPag

	local t = texto(raizPag, tituloTxtPag or nome, 26, TEXTO, false)
	t.Size = UDim2.new(1, 0, 0, 32)
	t.Position = UDim2.fromOffset(4, 0)

	local sub = texto(raizPag, subTxt or "", 11, MUTE, false)
	sub.Position = UDim2.fromOffset(6, 32)
	sub.Size = UDim2.new(1, -8, 0, 16)
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	subs[nome] = sub

	local lista = Instance.new("ScrollingFrame")
	lista.Position = UDim2.fromOffset(0, 54)
	lista.Size = UDim2.new(1, 0, 1, -54)
	lista.BackgroundTransparency = 1
	lista.BorderSizePixel = 0
	lista.ScrollBarThickness = 3
	lista.CanvasSize = UDim2.new(0, 0, 0, 0)
	lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lista.ScrollingDirection = Enum.ScrollingDirection.Y
	lista.Parent = raizPag
	tema(lista, "ScrollBarImageColor3")
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = lista
	return lista
end

-- busca filtra as abas da lateral
busca:GetPropertyChangedSignal("Text"):Connect(function()
	local q = busca.Text:lower()
	for _, e in ipairs(entradas) do
		if q == "" then
			e.frame.Visible = true
		elseif e.cab then
			e.frame.Visible = false
		else
			e.frame.Visible = e.nome:find(q, 1, true) ~= nil
		end
	end
end)

------------------------------------------------------------
-- AJUDANTES DO JOGO
------------------------------------------------------------
local function meuRoot()
	local c = meuJogador.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return r, h
end

local function mesmoTime(plr)
	local t = meuJogador.Team
	return t ~= nil and plr.Team == t
end
local function ehAliado(plr)
	return S.ignorarTime and mesmoTime(plr)
end

local function contem(txt, palavras)
	for _, p in ipairs(palavras) do
		if txt:find(p, 1, true) then return true end
	end
	return false
end

local function textoPrompt(p)
	local pai = p.Parent
	local avo = pai and pai.Parent
	return string.lower((p.ActionText or "") .. " " .. (p.ObjectText or "") .. " "
		.. (pai and pai.Name or "") .. " " .. (avo and avo.Name or ""))
end

local function posDe(p)
	local pai = p.Parent
	if not pai then return nil end
	if pai:IsA("BasePart") then return pai.Position end
	if pai:IsA("Attachment") then return pai.WorldPosition end
	if pai:IsA("Model") then return pai:GetPivot().Position end
	local parte = pai:FindFirstChildWhichIsA("BasePart", true)
	return parte and parte.Position
end

local function ehPersonagem(inst)
	local m = inst:FindFirstAncestorOfClass("Model")
	return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function acionar(prompt)
	if not fireproximityprompt then return false end
	return (pcall(function()
		local h = prompt.HoldDuration
		prompt.HoldDuration = 0
		prompt.RequiresLineOfSight = false
		fireproximityprompt(prompt)
		prompt.HoldDuration = h
	end))
end

-- Desliza até o destino em velocidade constante (atravessando paredes só durante o trajeto)
local deslizando = 0
local function pararDeslize() deslizando = deslizando + 1 end
local function deslizarAte(destino, aoChegar)
	deslizando = deslizando + 1
	local meu = deslizando
	task.spawn(function()
		local char = meuJogador.Character
		if not char then return end
		local original = {}
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then
				original[p] = true
				p.CanCollide = false
			end
		end
		local chegou = false
		while meu == deslizando and ativo do
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then break end
			local d = destino - root.Position
			if d.Magnitude < 3 then
				chegou = true
				break
			end
			local dt = RunService.Heartbeat:Wait()
			local passo = math.min(d.Magnitude, 80 * dt)
			root.CFrame = root.CFrame + d.Unit * passo
			root.AssemblyLinearVelocity = Vector3.zero
		end
		for p in pairs(original) do
			if p.Parent then p.CanCollide = true end
		end
		if chegou and meu == deslizando and aoChegar then aoChegar() end
	end)
end

local function copiarTexto(t)
	local c = setclipboard or toclipboard
	if c then
		pcall(c, t)
		return true
	end
	return false
end

------------------------------------------------------------
-- ESP
------------------------------------------------------------
local function montarESP(lista)
	local OSSOS_R15 = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
	}
	local OSSOS_R6 = {
		{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
		{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	}
	local objetos = {}

	local function novaLinha(pai)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = pai
		return f
	end

	local function ligar(f, a, b, espessura)
		local d = b - a
		f.Size = UDim2.fromOffset(d.Magnitude, espessura)
		f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
		f.Rotation = math.deg(math.atan2(d.Y, d.X))
		f.Visible = true
	end

	local function criar(plr)
		if plr == meuJogador or objetos[plr] then return end
		local pasta = Instance.new("Folder")
		pasta.Name = plr.Name
		pasta.Parent = overlay
		local o = { pasta = pasta, ossos = {} }
		for i = 1, 14 do o.ossos[i] = novaLinha(pasta) end
		o.tracer = novaLinha(pasta)

		local caixa = Instance.new("Frame")
		caixa.BackgroundTransparency = 1
		caixa.BorderSizePixel = 0
		caixa.Visible = false
		caixa.Parent = pasta
		o.caixaBorda = borda(caixa, ACENTO, 0, 1.5)
		o.caixa = caixa

		local bg = Instance.new("Frame")
		bg.BackgroundColor3 = Color3.new(0, 0, 0)
		bg.BackgroundTransparency = 0.4
		bg.BorderSizePixel = 0
		bg.Visible = false
		bg.Parent = pasta
		o.vidaBg = bg
		local fill = Instance.new("Frame")
		fill.BorderSizePixel = 0
		fill.Visible = false
		fill.Parent = pasta
		o.vidaFill = fill

		local function rotuloEsp(w, h)
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Size = UDim2.fromOffset(w, h)
			t.TextSize = 11
			t.Font = Enum.Font.GothamBold
			t.TextStrokeTransparency = 0.3
			t.Visible = false
			t.Parent = pasta
			return t
		end
		o.vidaTxt = rotuloEsp(24, 12)
		o.vidaTxt.TextXAlignment = Enum.TextXAlignment.Right
		o.nomeTxt = rotuloEsp(140, 12)
		objetos[plr] = o
	end

	local function remover(plr)
		local o = objetos[plr]
		if o then
			o.pasta:Destroy()
			objetos[plr] = nil
		end
	end

	local function ocultar(o)
		for _, f in ipairs(o.ossos) do f.Visible = false end
		o.tracer.Visible = false
		o.caixa.Visible = false
		o.vidaBg.Visible = false
		o.vidaFill.Visible = false
		o.vidaTxt.Visible = false
		o.nomeTxt.Visible = false
	end

	for _, plr in ipairs(Players:GetPlayers()) do criar(plr) end
	conectar(Players.PlayerAdded, criar)
	conectar(Players.PlayerRemoving, remover)
	table.insert(aoDescarregar, function() objetos = {} end)

	local contador = 0
	local function desenhar(cam, vp, plr, o)
		ocultar(o)
		if ehAliado(plr) then return end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local head = char and char:FindFirstChild("Head")
		if not (hum and root and head) or hum.Health <= 0 then return end
		local cor = (S.corTime and mesmoTime(plr)) and VERDE or ACENTO

		if S.espEsq then
			local ossos = hum.RigType == Enum.HumanoidRigType.R15 and OSSOS_R15 or OSSOS_R6
			for i, par in ipairs(ossos) do
				local pa, pb = char:FindFirstChild(par[1]), char:FindFirstChild(par[2])
				if pa and pb then
					local va = cam:WorldToViewportPoint(pa.Position)
					local vb = cam:WorldToViewportPoint(pb.Position)
					if va.Z > 0 and vb.Z > 0 then
						o.ossos[i].BackgroundColor3 = cor
						ligar(o.ossos[i], Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y), 1.5)
					end
				end
			end
		end

		if S.espCaixa or S.espLinha or S.espNome then
			local topo = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.8, 0))
			local base = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
			if topo.Z > 0 and base.Z > 0 then
				local alt = base.Y - topo.Y
				local larg = alt * 0.55
				local cx = (topo.X + base.X) / 2

				if S.espCaixa and alt > 2 then
					o.caixaBorda.Color = cor
					o.caixa.Position = UDim2.fromOffset(cx - larg / 2, topo.Y)
					o.caixa.Size = UDim2.fromOffset(larg, alt)
					o.caixa.Visible = true

					local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
					local bx = cx - larg / 2 - 6
					o.vidaBg.Position = UDim2.fromOffset(bx, topo.Y)
					o.vidaBg.Size = UDim2.fromOffset(3, alt)
					o.vidaBg.Visible = true
					o.vidaFill.BackgroundColor3 = cor
					o.vidaFill.Position = UDim2.fromOffset(bx, topo.Y + alt * (1 - pct))
					o.vidaFill.Size = UDim2.fromOffset(3, alt * pct)
					o.vidaFill.Visible = true
					o.vidaTxt.TextColor3 = cor
					o.vidaTxt.Text = tostring(math.floor(hum.Health))
					o.vidaTxt.Position = UDim2.fromOffset(bx - 26, topo.Y)
					o.vidaTxt.Visible = true
				end

				if S.espNome and alt > 2 then
					local r0 = meuRoot()
					local dist = r0 and math.floor((root.Position - r0.Position).Magnitude) or 0
					o.nomeTxt.TextColor3 = Color3.new(1, 1, 1)
					o.nomeTxt.Text = plr.DisplayName .. " [" .. dist .. "m]"
					o.nomeTxt.Position = UDim2.fromOffset(cx - 70, topo.Y - 15)
					o.nomeTxt.Visible = true
				end

				if S.espLinha then
					o.tracer.BackgroundColor3 = cor
					ligar(o.tracer, Vector2.new(vp.X / 2, vp.Y), Vector2.new(cx, base.Y), 1)
				end
			end
		end
	end

	local desenhando = false
	M.esp = function(cam)
		if S.espEsq or S.espCaixa or S.espLinha or S.espNome then
			contador = contador + 1
			if S.poupar and M.fps < 20 and contador % 2 == 0 then return end
			desenhando = true
			local vp = cam.ViewportSize
			for plr, o in pairs(objetos) do desenhar(cam, vp, plr, o) end
		elseif desenhando then
			desenhando = false
			for _, o in pairs(objetos) do ocultar(o) end
		end
	end

	criarToggle(lista, "Esqueleto", function(v) S.espEsq = v end)
	criarToggle(lista, "Caixa + Vida", function(v) S.espCaixa = v end)
	criarToggle(lista, "Linha (tracer)", function(v) S.espLinha = v end)
	criarToggle(lista, "Nome + distância", function(v) S.espNome = v end)
	criarInfo(lista, "Dica: em Modo Time dá pra esconder aliados e pintar cada time de uma cor.", 38)
end

------------------------------------------------------------
-- AIM
------------------------------------------------------------
local function montarAim(lista)
	local circulo = Instance.new("Frame")
	circulo.AnchorPoint = Vector2.new(0.5, 0.5)
	circulo.BackgroundTransparency = 1
	circulo.BorderSizePixel = 0
	circulo.Visible = false
	circulo.Parent = overlay
	arredondar(circulo, 9999)
	local st = bordaTema(circulo, 0, 1.5)
	st.Parent = circulo

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local function visivel(cam, parte, char)
		local meu = meuJogador.Character
		params.FilterDescendantsInstances = meu and { meu } or {}
		local origem = cam.CFrame.Position
		local r = workspace:Raycast(origem, parte.Position - origem, params)
		if not r then return true end
		local i = r.Instance
		return i:IsDescendantOf(char) or not i.CanCollide or i.Transparency > 0.8
	end

	M.aim = function(cam)
		circulo.Visible = S.aim and S.mostrarFov
		if not S.aim then return end
		local vp = cam.ViewportSize
		local centro = Vector2.new(vp.X / 2, vp.Y / 2)
		circulo.Size = UDim2.fromOffset(S.fov * 2, S.fov * 2)
		circulo.Position = UDim2.fromOffset(centro.X, centro.Y)

		local alvoPos, melhor = nil, S.fov
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= meuJogador and plr.Character and not ehAliado(plr) then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local parte = plr.Character:FindFirstChild(S.parte == 1 and "Head" or "HumanoidRootPart")
				if hum and parte and hum.Health > 0 then
					local p = cam:WorldToViewportPoint(parte.Position)
					if p.Z > 0 then
						local dist = (Vector2.new(p.X, p.Y) - centro).Magnitude
						if dist <= melhor and (not S.paredes or visivel(cam, parte, plr.Character)) then
							melhor = dist
							alvoPos = parte.Position
						end
					end
				end
			end
		end

		if alvoPos then
			local alpha = (S.forca / 100) * 0.3
			cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, alvoPos), alpha)
		end
	end

	criarToggle(lista, "Aim FOV", function(v) S.aim = v end)
	criarToggle(lista, "Mostrar círculo do FOV", function(v) S.mostrarFov = v end, true)
	criarSlider(lista, "Tamanho do FOV", 40, 300, S.fov, "", function(v) S.fov = v end)
	criarSlider(lista, "Força", 1, 100, S.forca, "%", function(v) S.forca = v end)
	criarSeletor(lista, "Mirar em", { "Cabeça", "Tronco" }, 1, function(i) S.parte = i end)
	criarToggle(lista, "Checar parede (só visível)", function(v) S.paredes = v end)
end

------------------------------------------------------------
-- MODO TIME
------------------------------------------------------------
local function montarModoTime(lista)
	criarToggle(lista, "Ignorar meu time (ESP e Aim)", function(v)
		S.ignorarTime = v
		status("Modo Time", v and "Só inimigos no ESP e no Aim" or "Todos os jogadores")
	end)
	criarToggle(lista, "Cor por time no ESP", function(v) S.corTime = v end)
	local setInfo = criarInfo(lista, "Seu time: ...", 50)

	task.spawn(function()
		while ativo do
			task.wait(1)
			if paginas["Modo Time"].Visible then
				local t = meuJogador.Team
				if not t then
					setInfo("Este jogo não usa times (ou você está sem time).")
				else
					local aliados, inimigos = 0, 0
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= meuJogador then
							if plr.Team == t then aliados = aliados + 1 else inimigos = inimigos + 1 end
						end
					end
					setInfo("Seu time: " .. t.Name .. "\nAliados online: " .. aliados .. " | Outros: " .. inimigos)
				end
			end
		end
	end)
end

------------------------------------------------------------
-- EMOTES
------------------------------------------------------------
local function montarEmotes(lista)
	local EMOTES = {
		{ "dance", "Dança 1" }, { "dance2", "Dança 2" }, { "dance3", "Dança 3" },
		{ "wave", "Acenar" }, { "point", "Apontar" }, { "cheer", "Comemorar" },
		{ "laugh", "Rir" }, { "shrug", "Dar de ombros" }, { "salute", "Continência" },
		{ "stadium", "Torcida" }, { "tilt", "Inclinar" }, { "hello", "Olá" },
	}
	local trilhaAtual = nil

	local function pararAnimacoes()
		local _, hum = meuRoot()
		if trilhaAtual then pcall(function() trilhaAtual:Stop() end) trilhaAtual = nil end
		if hum then
			for _, t in ipairs(hum:GetPlayingAnimationTracks()) do pcall(function() t:Stop() end) end
		end
	end

	for _, e in ipairs(EMOTES) do
		criarBotao(lista, e[2], "tocar", function()
			local _, hum = meuRoot()
			if not hum then return end
			local ok, res = pcall(function() return hum:PlayEmote(e[1]) end)
			status("Emotes", (ok and res) and ("Tocando: " .. e[2]) or "Esse jogo/avatar não aceita esse emote")
		end)
	end

	local idCaixa = criarTextBox(lista, "Animação por ID", "ex: 507771019", function(t, enter)
		local id = t:match("%d+")
		if not id then return end
		local _, hum = meuRoot()
		if not hum then return end
		pararAnimacoes()
		local ok = pcall(function()
			local anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. id
			local animator = hum:FindFirstChildOfClass("Animator") or hum
			trilhaAtual = animator:LoadAnimation(anim)
			trilhaAtual:Play()
		end)
		status("Emotes", ok and ("Animação " .. id .. " tocando") or "Não consegui tocar essa animação")
	end)
	criarBotao(lista, "Parar animação", "parar", function()
		pararAnimacoes()
		status("Emotes", "Animações paradas")
	end)
end

------------------------------------------------------------
-- ANTI LAG
------------------------------------------------------------
local function montarAntiLag(lista)
	local orig = { efeitos = {}, particulas = {}, mats = {}, decals = {} }
	local conexaoNovos = nil
	local EFEITOS = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true }
	local lisosAtivo = false

	-- gráficos mínimos
	M.antiLagMin = function(on)
		M.minAtivo = on
		if on then
			pcall(function() orig.qual = settings().Rendering.QualityLevel end)
			orig.sombras = Lighting.GlobalShadows
			pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
			Lighting.GlobalShadows = false
			for _, e in ipairs(Lighting:GetChildren()) do
				if e:IsA("PostEffect") and e.Enabled then
					orig.efeitos[e] = true
					e.Enabled = false
				end
			end
		else
			if orig.qual then pcall(function() settings().Rendering.QualityLevel = orig.qual end) end
			if orig.sombras ~= nil then Lighting.GlobalShadows = orig.sombras end
			for e in pairs(orig.efeitos) do
				if e.Parent then e.Enabled = true end
			end
			orig.efeitos = {}
		end
	end

	local function desligar(d)
		if EFEITOS[d.ClassName] and d.Enabled then
			orig.particulas[d] = true
			d.Enabled = false
		end
	end
	local function efeitos(on)
		if on then
			task.spawn(function()
				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					n = n + 1
					if n % 2000 == 0 then task.wait() end
					desligar(d)
				end
			end)
			conexaoNovos = workspace.DescendantAdded:Connect(desligar)
		else
			if conexaoNovos then conexaoNovos:Disconnect() conexaoNovos = nil end
			for d in pairs(orig.particulas) do
				if d.Parent then d.Enabled = true end
			end
			orig.particulas = {}
		end
	end

	local function lisos(on)
		lisosAtivo = on
		if on then
			task.spawn(function()
				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					n = n + 1
					if n % 1500 == 0 then task.wait() end
					if not lisosAtivo then return end
					if d:IsA("BasePart") and d.ClassName ~= "Terrain" then
						if not orig.mats[d] then orig.mats[d] = { d.Material, d.Reflectance, d.CastShadow } end
						d.Material = Enum.Material.SmoothPlastic
						d.Reflectance = 0
						d.CastShadow = false
					elseif d:IsA("Decal") or d:IsA("Texture") then
						if not orig.decals[d] then orig.decals[d] = d.Transparency end
						d.Transparency = 1
					end
				end
			end)
		else
			for p, v in pairs(orig.mats) do
				if p.Parent then
					p.Material, p.Reflectance, p.CastShadow = v[1], v[2], v[3]
				end
			end
			for d, t in pairs(orig.decals) do
				if d.Parent then d.Transparency = t end
			end
			orig.mats, orig.decals = {}, {}
		end
	end

	table.insert(aoDescarregar, function()
		if M.minAtivo then M.antiLagMin(false) end
		efeitos(false)
		lisos(false)
	end)

	criarToggle(lista, "Gráficos mínimos", function(v) M.antiLagMin(v) end)
	criarToggle(lista, "Remover partículas e efeitos", efeitos)
	criarToggle(lista, "Texturas simples (liso)", lisos)
	criarToggle(lista, "Desbloquear FPS (120)", function(v)
		if setfpscap then
			setfpscap(v and 120 or 60)
			status("Anti Lag", v and "FPS liberado até 120" or "FPS limitado a 60")
		else
			status("Anti Lag", "Seu executor não tem setfpscap")
		end
	end)
	criarInfo(lista, "Tudo é desfeito ao desligar o botão ou fechar o hub.", 38)
end

------------------------------------------------------------
-- ROBLOX (ajustes do personagem)
------------------------------------------------------------
local function montarRoblox(lista)
	local velOriginal, puloOriginal = nil, nil
	local colOriginal = {}

	conectar(RunService.Heartbeat, function()
		local _, hum = meuRoot()
		if not hum then return end
		if S.vel then
			if not velOriginal then velOriginal = hum.WalkSpeed end
			hum.WalkSpeed = S.velValor
		elseif velOriginal then
			hum.WalkSpeed = velOriginal
			velOriginal = nil
		end
		if S.pulo then
			if not puloOriginal then puloOriginal = { hum.UseJumpPower, hum.JumpPower, hum.JumpHeight } end
			hum.UseJumpPower = true
			hum.JumpPower = S.puloValor
		elseif puloOriginal then
			hum.UseJumpPower, hum.JumpPower, hum.JumpHeight = puloOriginal[1], puloOriginal[2], puloOriginal[3]
			puloOriginal = nil
		end
	end)

	conectar(UserInputService.JumpRequest, function()
		if S.puloInf then
			local _, hum = meuRoot()
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
	end)

	conectar(RunService.Stepped, function()
		local char = meuJogador.Character
		if not char then return end
		if S.noclip then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then
					colOriginal[p] = true
					p.CanCollide = false
				end
			end
		elseif next(colOriginal) then
			for p in pairs(colOriginal) do
				if p.Parent then p.CanCollide = true end
			end
			colOriginal = {}
		end
	end)

	criarToggle(lista, "Velocidade", function(v) S.vel = v end)
	criarSlider(lista, "Valor da velocidade", 16, 120, S.velValor, "", function(v) S.velValor = v end)
	criarToggle(lista, "Pulo alto", function(v) S.pulo = v end)
	criarSlider(lista, "Valor do pulo", 50, 200, S.puloValor, "", function(v) S.puloValor = v end)
	criarToggle(lista, "Pulo infinito", function(v) S.puloInf = v end)
	criarToggle(lista, "Atravessar paredes", function(v) S.noclip = v end)
	criarBotao(lista, "Reiniciar personagem", "resetar", function()
		local _, hum = meuRoot()
		if hum then hum.Health = 0 end
	end)
	criarBotao(lista, "Reentrar no servidor", "rejoin", function()
		status("Roblox", "Reentrando...")
		pcall(function() TeleportService:Teleport(game.PlaceId, meuJogador) end)
	end)
	criarBotao(lista, "Copiar ID do jogo", tostring(game.PlaceId), function()
		status("Roblox", copiarTexto(tostring(game.PlaceId)) and "ID copiado" or "Seu executor não copia texto")
	end)
end

------------------------------------------------------------
-- CUSTOMIZAÇÃO (visual do hub) + CRÉDITOS
------------------------------------------------------------
local function montarCustom(lista)
	local nomesTemas = {}
	for _, t in ipairs(TEMAS) do table.insert(nomesTemas, t[1]) end

	criarSeletor(lista, "Cor do tema", nomesTemas, 1, function(i) aplicarTema(i) end)
	criarSlider(lista, "Transparência do painel", 0, 70, 10, "%", function(v)
		janela.BackgroundTransparency = v / 100
	end)
	criarSlider(lista, "Tamanho do painel", 60, 130, 100, "%", function(v)
		S.tamanho = v / 100
		ajustarEscala()
	end)
	criarCabecalho(lista, "CRÉDITOS")
	criarInfo(lista, "Criado por " .. DEV, 32)
	criarBotao(lista, "Discord", "copiar link", function()
		status("Customização", copiarTexto(DISCORD) and "Link do Discord copiado!" or "discord.gg/hC9sUpvfB")
	end)
end

------------------------------------------------------------
-- ANTI DELAY (FPS / ping / otimização automática)
------------------------------------------------------------
local function montarAntiDelay(lista)
	local function ping()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		return ok and math.floor(v) or 0
	end

	local setFps = criarInfo(lista, "FPS: ...", 30)
	local setPing = criarInfo(lista, "Ping: ...", 30)

	task.spawn(function()
		while ativo do
			task.wait(0.5)
			if paginas["Anti Delay"].Visible then
				setFps("FPS: " .. math.floor(M.fps))
				setPing("Ping: " .. ping() .. " ms")
			end
		end
	end)

	task.spawn(function()
		local baixo, alto = 0, 0
		while ativo do
			task.wait(1)
			if S.autoOtim then
				if M.fps < 25 then
					baixo, alto = baixo + 1, 0
				elseif M.fps > 45 then
					alto, baixo = alto + 1, 0
				else
					baixo, alto = 0, 0
				end
				if baixo >= 3 and not M.minAtivo and M.antiLagMin then
					M.antiLagMin(true)
					M.autoLigou = true
					status("Anti Delay", "Auto: gráficos reduzidos (FPS baixo)")
				elseif alto >= 12 and M.autoLigou and M.antiLagMin then
					M.antiLagMin(false)
					M.autoLigou = false
					status("Anti Delay", "Auto: gráficos normais de volta")
				end
			end
		end
	end)

	criarToggle(lista, "Otimizar sozinho quando travar", function(v) S.autoOtim = v end)
	criarToggle(lista, "Poupar ESP quando FPS < 20", function(v) S.poupar = v end)
	criarInfo(lista, "O ping vem do servidor e nenhum script do cliente consegue diminuir. Aqui o hub só alivia o peso no seu aparelho pra não travar.", 62)
end

------------------------------------------------------------
-- EMPREGOS (detecta empregos e remotes do jogo)
------------------------------------------------------------
local function montarEmpregos(lista)
	local JOBS = {
		{ id = "policia", name = "Polícia", icon = "🚓", desc = "Prenda criminosos e mantenha a ordem." },
		{ id = "medico", name = "Médico", icon = "🚑", desc = "Cure e reviva jogadores feridos." },
		{ id = "bombeiro", name = "Bombeiro", icon = "🚒", desc = "Apague incêndios e resgate vítimas." },
		{ id = "mecanico", name = "Mecânico", icon = "🔧", desc = "Conserte veículos dos clientes." },
		{ id = "entregador", name = "Entregador", icon = "📦", desc = "Faça entregas pela cidade." },
		{ id = "taxista", name = "Taxista", icon = "🚕", desc = "Leve passageiros com segurança." },
		{ id = "lixeiro", name = "Lixeiro", icon = "🗑️", desc = "Recolha o lixo da cidade." },
		{ id = "chef", name = "Chef", icon = "🍳", desc = "Prepare refeições no restaurante." },
		{ id = "seguranca", name = "Segurança", icon = "💼", desc = "Proteja empresas e eventos." },
		{ id = "advogado", name = "Advogado", icon = "⚖️", desc = "Defenda clientes no tribunal." },
		{ id = "jornalista", name = "Jornalista", icon = "📰", desc = "Cubra notícias da cidade." },
	}
	local nomesProvaveis = {
		"ActivateJob", "ActivateJobRemote", "TryActivateJob", "JobActivate",
		"SetJob", "GetJob", "JobRemote", "JobEvent", "SelectJob", "PickJob", "ChooseJob",
	}
	local PAL_EMP = { "emprego", "job", "trabalh", "contrat", "profiss" }

	local function ehRemote(o) return o:IsA("RemoteEvent") or o:IsA("RemoteFunction") end

	local function acharRemote()
		for _, nome in ipairs(nomesProvaveis) do
			local obj = ReplicatedStorage:FindFirstChild(nome, true)
			if obj and ehRemote(obj) then return obj end
		end
		for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
			if ehRemote(obj) then
				local n = string.lower(obj.Name)
				if n:find("job") or n:find("emprego") or n:find("trabalho") then return obj end
			end
		end
		return nil
	end

	local remote = acharRemote()
	local setRemote = criarInfo(lista, "", 38)
	local function pintarRemote()
		setRemote(remote and ("✔ Remote detectado: " .. remote.Name) or "⚠ Nenhum remote de emprego achado (use Detectar)")
	end
	pintarRemote()

	local detectados = {}   -- { nome, prompt }
	local linhasDet = {}

	local function nomeDe(p)
		local n = p.ObjectText
		if not n or n == "" then n = p.ActionText end
		if not n or n == "" then n = p.Parent and p.Parent.Name or "?" end
		return n
	end

	local function irEPegar(prompt, nome)
		local pos = posDe(prompt)
		if not pos then
			status("Empregos", "Não achei a posição de " .. nome)
			return
		end
		status("Empregos", "Indo até: " .. nome)
		deslizarAte(pos + Vector3.new(0, 3, 0), function()
			if acionar(prompt) then
				status("Empregos", "Pegou/ativou: " .. nome)
			else
				status("Empregos", "Cheguei em " .. nome .. ". Aperte o botão do prompt.")
			end
		end)
	end

	local function detectar()
		for _, l in ipairs(linhasDet) do l:Destroy() end
		linhasDet, detectados = {}, {}
		remote = acharRemote()
		pintarRemote()
		status("Empregos", "Procurando empregos...")

		task.spawn(function()
			local vistos, n, ordem = {}, 0, 10
			for _, d in ipairs(workspace:GetDescendants()) do
				n = n + 1
				if n % 1500 == 0 then task.wait() end
				if d:IsA("ProximityPrompt") and not ehPersonagem(d) and contem(textoPrompt(d), PAL_EMP) then
					local nome = nomeDe(d)
					if not vistos[nome] and #linhasDet < 25 then
						vistos[nome] = true
						table.insert(detectados, { nome, d })
						local f = criarBotao(lista, nome, "ir e pegar", function() irEPegar(d, nome) end)
						ordem = ordem + 1
						f.LayoutOrder = ordem
						table.insert(linhasDet, f)
					end
				end
			end
			-- remotes com cara de emprego (informativo)
			for _, o in ipairs(ReplicatedStorage:GetDescendants()) do
				if ehRemote(o) and contem(o.Name:lower(), { "job", "emprego", "trabalho" }) and #linhasDet < 40 then
					local f = criarBotao(lista, "Remote: " .. o.Name, "copiar caminho", function()
						copiarTexto(o:GetFullName())
						status("Empregos", "Caminho copiado")
					end)
					ordem = ordem + 1
					f.LayoutOrder = ordem
					table.insert(linhasDet, f)
				end
			end
			local qtd = #detectados
			status("Empregos", qtd > 0 and (qtd .. " emprego(s) detectado(s) no mapa") or "Nada carregado por perto. Chegue mais perto da cidade e tente de novo.")
		end)
	end

	local function ativarEmprego(job)
		local feito = false
		if remote then
			feito = pcall(function()
				if remote:IsA("RemoteEvent") then remote:FireServer(job.id) else remote:InvokeServer(job.id) end
			end)
		end
		local chave = job.name:lower()
		for _, d in ipairs(detectados) do
			if d[1]:lower():find(chave, 1, true) and d[2].Parent then
				irEPegar(d[2], d[1])
				return
			end
		end
		if feito then
			status("Empregos", "Pedido enviado: " .. job.name .. " (o servidor decide se aceita)")
		else
			status("Empregos", "Sem remote nem NPC detectado. Toque em Detectar.")
		end
	end

	local det = criarBotao(lista, "Detectar empregos do jogo", "varrer mapa", detectar)
	det.LayoutOrder = 2
	criarBotao(lista, "Listar remotes (copiar)", "copiar", function()
		local nomes = {}
		for _, o in ipairs(ReplicatedStorage:GetDescendants()) do
			if ehRemote(o) then table.insert(nomes, o:GetFullName()) end
		end
		local txt = table.concat(nomes, "\n")
		if copiarTexto(txt) then
			status("Empregos", #nomes .. " remotes copiados")
		else
			print(txt)
			status("Empregos", #nomes .. " remotes no console (F9)")
		end
	end).LayoutOrder = 3

	local cab = criarCabecalho(lista, "LISTA DE EMPREGOS")
	cab.LayoutOrder = 100
	for i, job in ipairs(JOBS) do
		local f = linha(lista, 46)
		f.LayoutOrder = 100 + i
		local nome = texto(f, job.icon .. "  " .. job.name, 13, TEXTO, true)
		nome.Position = UDim2.fromOffset(14, 5)
		nome.Size = UDim2.new(1, -100, 0, 18)
		local desc = texto(f, job.desc, 10, MUTE, false)
		desc.Position = UDim2.fromOffset(14, 24)
		desc.Size = UDim2.new(1, -100, 0, 16)
		desc.TextTruncate = Enum.TextTruncate.AtEnd
		local pilula = Instance.new("TextButton")
		pilula.Size = UDim2.fromOffset(62, 26)
		pilula.Position = UDim2.new(1, -72, 0.5, -13)
		pilula.BorderSizePixel = 0
		pilula.Text = "Ativar"
		pilula.TextColor3 = Color3.new(1, 1, 1)
		pilula.Font = Enum.Font.GothamBold
		pilula.TextSize = 12
		pilula.Parent = f
		arredondar(pilula, 6)
		tema(pilula, "BackgroundColor3")
		pilula.MouseButton1Click:Connect(function() ativarEmprego(job) end)
	end
end

------------------------------------------------------------
-- COORDENADAS
------------------------------------------------------------
local function montarCoordenadas(lista)
	local arquivo = "7VEN_coords_" .. tostring(game.PlaceId) .. ".json"
	local salvos, linhasSalvos = {}, {}

	local setCoord = criarInfo(lista, "X 0   Y 0   Z 0", 34)

	local function atual()
		local r = meuRoot()
		return r and r.Position
	end

	local function gravar()
		if not writefile then return end
		local l = {}
		for _, s in ipairs(salvos) do table.insert(l, { s.nome, s.pos.X, s.pos.Y, s.pos.Z }) end
		pcall(function() writefile(arquivo, HttpService:JSONEncode(l)) end)
	end

	local function desenharSalvos()
		for _, l in ipairs(linhasSalvos) do l:Destroy() end
		linhasSalvos = {}
		for i, s in ipairs(salvos) do
			local f = linha(lista, 38)
			f.LayoutOrder = 100 + i
			rotulo(f, s.nome .. "  (" .. math.floor(s.pos.X) .. ", " .. math.floor(s.pos.Y) .. ", " .. math.floor(s.pos.Z) .. ")", 90)
			local ir = Instance.new("TextButton")
			ir.Size = UDim2.new(1, -44, 1, 0)
			ir.BackgroundTransparency = 1
			ir.Text = ""
			ir.Parent = f
			ir.MouseButton1Click:Connect(function()
				status("Coordenadas", "Indo até " .. s.nome)
				deslizarAte(s.pos, function() status("Coordenadas", "Chegou: " .. s.nome) end)
			end)
			local x = Instance.new("TextButton")
			x.Size = UDim2.fromOffset(30, 30)
			x.Position = UDim2.new(1, -36, 0.5, -15)
			x.BackgroundTransparency = 1
			x.Text = "✕"
			x.TextColor3 = MUTE
			x.TextSize = 14
			x.Font = Enum.Font.GothamBold
			x.Parent = f
			x.MouseButton1Click:Connect(function()
				table.remove(salvos, i)
				gravar()
				desenharSalvos()
			end)
			table.insert(linhasSalvos, f)
		end
	end

	pcall(function()
		if readfile and isfile and isfile(arquivo) then
			for _, e in ipairs(HttpService:JSONDecode(readfile(arquivo))) do
				table.insert(salvos, { nome = e[1], pos = Vector3.new(e[2], e[3], e[4]) })
			end
		end
	end)

	criarBotao(lista, "Copiar minhas coordenadas", "copiar", function()
		local p = atual()
		if not p then return end
		local txt = math.floor(p.X) .. " " .. math.floor(p.Y) .. " " .. math.floor(p.Z)
		status("Coordenadas", copiarTexto(txt) and ("Copiado: " .. txt) or txt)
	end)
	criarTextBox(lista, "Ir para (X Y Z)", "ex: 100 20 -300", function(t, enter)
		local nums = {}
		for n in t:gmatch("-?%d+%.?%d*") do table.insert(nums, tonumber(n)) end
		if #nums >= 3 then
			status("Coordenadas", "Indo para " .. nums[1] .. ", " .. nums[2] .. ", " .. nums[3])
			deslizarAte(Vector3.new(nums[1], nums[2], nums[3]), function() status("Coordenadas", "Chegou") end)
		elseif t ~= "" then
			status("Coordenadas", "Digite 3 números: X Y Z")
		end
	end)
	criarBotao(lista, "Salvar posição atual", "salvar", function()
		local p = atual()
		if not p then return end
		table.insert(salvos, { nome = "Ponto " .. (#salvos + 1), pos = p })
		gravar()
		desenharSalvos()
		status("Coordenadas", "Posição salva")
	end)
	criarBotao(lista, "Parar movimento", "parar", function()
		pararDeslize()
		status("Coordenadas", "Movimento parado")
	end)
	criarCabecalho(lista, "POSIÇÕES SALVAS (toque para ir, ✕ apaga)").LayoutOrder = 99
	desenharSalvos()

	task.spawn(function()
		while ativo do
			task.wait(0.25)
			if paginas["Coordenadas"].Visible then
				local p = atual()
				if p then
					setCoord(string.format("X %d   Y %d   Z %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z)))
				end
			end
		end
	end)
end

------------------------------------------------------------
-- MONTAGEM DAS ABAS (na ordem da lista)
------------------------------------------------------------
cabecalhoLateral("PRINCIPAIS")
montarESP(novaPagina("ESP", "◉", "ESP", "Veja os jogadores pelas paredes"))
montarAim(novaPagina("AIM", "✚", "AIM", "Mira que gruda de leve dentro do FOV"))

cabecalhoLateral("NORMAL")
montarModoTime(novaPagina("Modo Time", "■", "Modo Time", "Separe aliados e inimigos"))
montarEmotes(novaPagina("Emotes", "★", "Emotes", "Danças e animações do seu personagem"))
montarAntiLag(novaPagina("Anti Lag", "▲", "Anti Lag", "Deixe o jogo mais leve"))

cabecalhoLateral("VIPS")
montarRoblox(novaPagina("Roblox", "◆", "Roblox", "Ajustes do personagem"))
montarCustom(novaPagina("Customização", "✦", "Customização", "Cores, tamanho e créditos"))
montarAntiDelay(novaPagina("Anti Delay", "○", "Anti Delay", "FPS, ping e otimização automática"))
montarEmpregos(novaPagina("Empregos", "▶", "Empregos", "Detecte e pegue os empregos do jogo"))
montarCoordenadas(novaPagina("Coordenadas", "●", "Coordenadas", "Veja, salve e vá até posições"))

mostrarAba("ESP")

------------------------------------------------------------
-- LOOP PRINCIPAL (aim + ESP, depois da câmera)
------------------------------------------------------------
RunService:BindToRenderStep("7VEN_HUB_LOOP", Enum.RenderPriority.Camera.Value + 1, function(dt)
	M.fps = M.fps * 0.9 + (1 / math.max(dt, 1 / 240)) * 0.1
	local cam = workspace.CurrentCamera
	if not cam then return end
	if M.aim then M.aim(cam) end
	if M.esp then M.esp(cam) end
end)

------------------------------------------------------------
-- BOTÃO FLUTUANTE COM A LOGO (abre/fecha, arrasta)
------------------------------------------------------------
local botao = Instance.new("Frame")
botao.Size = UDim2.fromOffset(56, 56)
botao.Position = UDim2.new(0, 40, 0.5, -28)
botao.BackgroundColor3 = Color3.new(0, 0, 0)
botao.BorderSizePixel = 0
botao.Parent = gui
arredondar(botao, 28)
bordaTema(botao, 0.1, 2)

-- logo desenhada (aparece enquanto a imagem não carrega)
local desenho = Instance.new("Frame")
desenho.Size = UDim2.new(1, 0, 1, 0)
desenho.BackgroundTransparency = 1
desenho.Parent = botao
local estrela = texto(desenho, "✺", 34, Color3.new(1, 1, 1), true, true)
tema(estrela, "TextColor3")

local imagem = Instance.new("ImageLabel")
imagem.Size = UDim2.new(1, 0, 1, 0)
imagem.BackgroundTransparency = 1
imagem.ScaleType = Enum.ScaleType.Crop
imagem.Visible = false
imagem.Parent = botao
arredondar(imagem, 28)

arrastar(botao, botao, function()
	janela.Visible = not janela.Visible
end)

-- baixa a logo do GitHub uma vez e guarda na pasta do executor
task.spawn(function()
	if not (getcustomasset and isfile and writefile) then return end
	local ok, id = pcall(function()
		if not isfile(LOGO_ARQUIVO) then
			local dados = game:HttpGet(LOGO_URL)
			if dados:sub(2, 4) ~= "PNG" then error("logo indisponível") end
			writefile(LOGO_ARQUIVO, dados)
		end
		return getcustomasset(LOGO_ARQUIVO)
	end)
	if ok and id and botao.Parent then
		imagem.Image = id
		imagem.Visible = true
		desenho.Visible = false
		logoMini.Image = id
		logoMini.Visible = true
		tituloTxt.Position = UDim2.fromOffset(44, 0)
		tituloTxt.Size = UDim2.new(1, -140, 1, 0)
	end
end)
