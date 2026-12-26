local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local emotes = {}
for _, m in ipairs(RS:WaitForChild("Items"):GetDescendants()) do
	local anims = m:IsA("ModuleScript") and m:FindFirstChild("Animations")
	if anims and m:GetFullName():find("Emotes") then
		local nome = m.Name
		local ok, dados = pcall(require, m)
		if ok and type(dados) == "table" and dados.AppearanceInfo then
			nome = dados.AppearanceInfo.Name or nome
		end
		table.insert(emotes, {nome = nome, anims = anims, som = m:FindFirstChild("Sound")})
	end
end
table.sort(emotes, function(a, b) return a.nome < b.nome end)

local gui = Instance.new("ScreenGui")
gui.Name = "EmoteChanger"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local function criar(classe, pai, pos, tam, texto)
	local o = Instance.new(classe)
	o.Position, o.Size = pos, tam
	o.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	if classe:find("Text") then
		o.Text, o.TextColor3, o.TextSize = texto, Color3.new(1, 1, 1), 14
		o.TextWrapped = true
	end
	o.Parent = pai
	return o
end

local abrir = criar("TextButton", gui, UDim2.new(0, 10, 0.3, 0), UDim2.fromOffset(70, 30), "Emotes")
local frame = criar("Frame", gui, UDim2.new(0.5, -130, 0.5, -150), UDim2.fromOffset(260, 300))
frame.Active, frame.Draggable = true, true
abrir.Activated:Connect(function() frame.Visible = not frame.Visible end)

local status = criar("TextLabel", frame, UDim2.fromOffset(5, 5), UDim2.new(1, -10, 0, 45), #emotes .. " emotes carregados")
local parar = criar("TextButton", frame, UDim2.fromOffset(5, 55), UDim2.new(1, -10, 0, 30), "Parar emote")
local busca = criar("TextBox", frame, UDim2.fromOffset(5, 90), UDim2.new(1, -10, 0, 28), "")
busca.PlaceholderText = "Pesquisar..."
busca.ClearTextOnFocus = false
local lista = criar("ScrollingFrame", frame, UDim2.fromOffset(5, 123), UDim2.new(1, -10, 1, -128))
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.CanvasSize = UDim2.new()
Instance.new("UIListLayout", lista)

local track, som

local function pararTudo()
	if track then track:Stop() track = nil end
	if som then som:Destroy() som = nil end
end

local function tocar(e)
	pararTudo()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	assert(hum, "Personagem não carregou")
	local pasta = e.anims:FindFirstChild(hum.RigType.Name)
	local anim = pasta and pasta:FindFirstChild("Animation")
	assert(anim and anim.AnimationId ~= "", "Sem animação para " .. hum.RigType.Name)
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action4
	track.Looped = true
	track:Play()
	local raiz = char:FindFirstChild("HumanoidRootPart")
	if e.som and raiz then
		som = e.som:Clone()
		som.Looped = true
		som.Parent = raiz
		som:Play()
	end
end

local botoes = {}
for _, e in ipairs(emotes) do
	local b = criar("TextButton", lista, UDim2.new(), UDim2.new(1, -8, 0, 28), e.nome)
	botoes[b] = e.nome:lower()
	b.Activated:Connect(function()
		local ok, erro = pcall(tocar, e)
		status.Text = ok and ("Tocando: " .. e.nome) or tostring(erro)
	end)
end

busca:GetPropertyChangedSignal("Text"):Connect(function()
	for b, n in pairs(botoes) do
		b.Visible = n:find(busca.Text:lower(), 1, true) ~= nil
	end
end)

parar.Activated:Connect(function()
	pararTudo()
	status.Text = "Parado"
end)

player.CharacterAdded:Connect(pararTudo)
