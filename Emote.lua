local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local player = Players.LocalPlayer
local ARQUIVO = "emote_changer.json"

local trocas, tracks, emotes = {}, {}, {}
local original, capturando, atual, conexao

pcall(function() trocas = Http:JSONDecode(readfile(ARQUIVO)) end)
local function salvar()
	pcall(function() writefile(ARQUIVO, Http:JSONEncode(trocas)) end)
end

local vistos = {}
for _, d in ipairs(RS:GetDescendants()) do
	if d:IsA("Animation") and d.AnimationId ~= "" and not vistos[d.AnimationId]
		and d:GetFullName():lower():find("emote") then
		vistos[d.AnimationId] = true
		local n = d.Name
		if n:lower() == "animation" or n:lower() == "anim" or n:lower() == "emote" then
			n = d.Parent.Name
		end
		table.insert(emotes, {nome = n, id = d.AnimationId})
	end
end
table.sort(emotes, function(a, b) return a.nome < b.nome end)

local gui = Instance.new("ScreenGui")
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

local status = criar("TextLabel", frame, UDim2.fromOffset(5, 5), UDim2.new(1, -10, 0, 45), "")
local capturar = criar("TextButton", frame, UDim2.fromOffset(5, 55), UDim2.fromOffset(122, 30), "Capturar emote")
local reset = criar("TextButton", frame, UDim2.fromOffset(133, 55), UDim2.fromOffset(122, 30), "Resetar")
local busca = criar("TextBox", frame, UDim2.fromOffset(5, 90), UDim2.new(1, -10, 0, 28), "")
busca.PlaceholderText = "Pesquisar..."
busca.ClearTextOnFocus = false
local lista = criar("ScrollingFrame", frame, UDim2.fromOffset(5, 123), UDim2.new(1, -10, 1, -128))
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.CanvasSize = UDim2.new()
Instance.new("UIListLayout", lista)

status.Text = #emotes > 0 and (#emotes .. " emotes. Toque em Capturar.") or "Nenhum emote encontrado neste jogo."

local botoes = {}
for _, e in ipairs(emotes) do
	local b = criar("TextButton", lista, UDim2.new(), UDim2.new(1, -8, 0, 28), e.nome)
	botoes[b] = e.nome:lower()
	b.Activated:Connect(function()
		if not original then
			status.Text = "Capture o emote original primeiro."
			return
		end
		trocas[original] = e.id
		salvar()
		status.Text = "Trocado por: " .. e.nome
	end)
end

busca:GetPropertyChangedSignal("Text"):Connect(function()
	for b, n in pairs(botoes) do
		b.Visible = n:find(busca.Text:lower(), 1, true) ~= nil
	end
end)

capturar.Activated:Connect(function()
	capturando = true
	status.Text = "Fique parado e use o emote equipado."
end)

reset.Activated:Connect(function()
	trocas, original = {}, nil
	if atual then atual:Stop() end
	salvar()
	status.Text = "Tudo resetado."
end)

local function preparar(char)
	if conexao then conexao:Disconnect() end
	tracks, atual = {}, nil
	local animator = char:WaitForChild("Humanoid"):WaitForChild("Animator")

	conexao = animator.AnimationPlayed:Connect(function(track)
		local anim = track.Animation
		if not anim or anim.Name == "EC_Sub" then return end
		local id = anim.AnimationId

		if capturando then
			capturando, original = false, id
			status.Text = "Capturado! Escolha o substituto na lista."
			return
		end

		local novo = trocas[id]
		if not novo then return end

		if not tracks[novo] then
			local a = Instance.new("Animation")
			a.Name, a.AnimationId = "EC_Sub", novo
			local ok, t = pcall(animator.LoadAnimation, animator, a)
			if not ok then return end
			tracks[novo] = t
		end

		if atual then atual:Stop() end
		local sub = tracks[novo]
		atual = sub
		sub.Priority = Enum.AnimationPriority.Action4
		sub.Looped = track.Looped
		sub:Play()
		task.defer(function() track:AdjustWeight(0.001, 0) end)
		track.Stopped:Once(function() sub:Stop() end)
	end)
end

player.CharacterAdded:Connect(preparar)
if player.Character then task.spawn(preparar, player.Character) end
