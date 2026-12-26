local function avisar(texto)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Emote Changer", Text = texto, Duration = 8})
	end)
end

local function iniciar()
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local player = Players.LocalPlayer
	local env = (getgenv and getgenv()) or _G
	if env.desfazerEmotes then env.desfazerEmotes() end

	local emotes = {}
	for _, m in ipairs(RS:WaitForChild("Items", 15):GetDescendants()) do
		local anims = m:IsA("ModuleScript") and m:FindFirstChild("Animations")
		if anims and m:GetFullName():find("Emotes") then
			table.insert(emotes, {nome = m.Name, modulo = m, anims = anims})
		end
	end
	assert(#emotes > 0, "Nenhum emote encontrado")
	table.sort(emotes, function(a, b) return a.nome < b.nome end)

	local desfazer = {}
	local function mudar(obj, chave, valor)
		pcall(function()
			local antigo = obj[chave]
			obj[chave] = valor
			table.insert(desfazer, function() obj[chave] = antigo end)
		end)
	end
	local function resetar()
		for i = #desfazer, 1, -1 do pcall(desfazer[i]) end
		table.clear(desfazer)
	end
	env.desfazerEmotes = resetar

	local function trocar(a, b)
		for _, rig in ipairs({"R6", "R15"}) do
			local pa, pb = a.anims:FindFirstChild(rig), b.anims:FindFirstChild(rig)
			if pa and pb then
				for _, nome in ipairs({"Animation", "Intro"}) do
					local x, y = pa:FindFirstChild(nome), pb:FindFirstChild(nome)
					if x and y then mudar(x, "AnimationId", y.AnimationId) end
				end
			end
		end
		local sa, sb = a.modulo:FindFirstChild("Sound"), b.modulo:FindFirstChild("Sound")
		if sa and sb then mudar(sa, "SoundId", sb.SoundId) end
		pcall(function()
			local da, db = require(a.modulo), require(b.modulo)
			mudar(da.EmoteInfo, "Sound", db.EmoteInfo.Sound)
			mudar(da.EmoteInfo, "SpeedMult", db.EmoteInfo.SpeedMult)
		end)
	end

	local gui = Instance.new("ScreenGui")
	gui.ResetOnSpawn = false
	gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
	if env.guiEmotes then env.guiEmotes:Destroy() end
	env.guiEmotes = gui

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

	local status = criar("TextLabel", frame, UDim2.fromOffset(5, 5), UDim2.new(1, -10, 0, 45), "1) Toque no emote que você tem equipado")
	local reset = criar("TextButton", frame, UDim2.fromOffset(5, 55), UDim2.new(1, -10, 0, 30), "Resetar")
	local busca = criar("TextBox", frame, UDim2.fromOffset(5, 90), UDim2.new(1, -10, 0, 28), "")
	busca.PlaceholderText = "Pesquisar..."
	busca.ClearTextOnFocus = false
	local lista = criar("ScrollingFrame", frame, UDim2.fromOffset(5, 123), UDim2.new(1, -10, 1, -128))
	lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lista.CanvasSize = UDim2.new()
	Instance.new("UIListLayout", lista)

	local original
	local botoes = {}
	for _, e in ipairs(emotes) do
		local b = criar("TextButton", lista, UDim2.new(), UDim2.new(1, -8, 0, 28), e.nome)
		botoes[b] = e.nome:lower()
		b.Activated:Connect(function()
			if not original then
				original = e
				status.Text = "2) Agora toque no substituto de " .. e.nome
			else
				trocar(original, e)
				status.Text = original.nome .. " virou " .. e.nome
				original = nil
			end
			busca.Text = ""
		end)
	end

	busca:GetPropertyChangedSignal("Text"):Connect(function()
		for b, n in pairs(botoes) do
			b.Visible = n:find(busca.Text:lower(), 1, true) ~= nil
		end
	end)

	reset.Activated:Connect(function()
		resetar()
		original = nil
		status.Text = "Resetado. 1) Toque no emote equipado"
	end)

	avisar(#emotes .. " emotes carregados")
end

local ok, erro = pcall(iniciar)
if not ok then
	warn(erro)
	avisar("Erro: " .. tostring(erro))
end
