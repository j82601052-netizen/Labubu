local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "CopiarSkin"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(220, 120)
frame.Position = UDim2.new(0.5, -110, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Active = true
frame.Draggable = true

local function criar(classe, y, texto)
	local o = Instance.new(classe, frame)
	o.Size = UDim2.new(1, -20, 0, 30)
	o.Position = UDim2.fromOffset(10, y)
	o.Text = texto
	o.TextScaled = true
	o.TextColor3 = Color3.new(1, 1, 1)
	o.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	return o
end

local caixa = criar("TextBox", 10, "")
caixa.PlaceholderText = "Nome de usuário"
caixa.ClearTextOnFocus = false
local botao = criar("TextButton", 45, "Copiar skin")
local status = criar("TextLabel", 80, "")

local function acharAttachment(char, nome)
	for _, parte in ipairs(char:GetChildren()) do
		if parte:IsA("BasePart") then
			local a = parte:FindFirstChild(nome)
			if a and a:IsA("Attachment") then return a end
		end
	end
end

local function colocarAcessorio(char, acc)
	local handle = acc:FindFirstChild("Handle")
	if not handle then return end
	local velho = handle:FindFirstChild("AccessoryWeld")
	if velho then velho:Destroy() end
	handle.CanCollide = false
	handle.Massless = true
	handle.Anchored = false

	local a0 = handle:FindFirstChildOfClass("Attachment")
	local a1 = a0 and acharAttachment(char, a0.Name)
	local alvo = a1 and a1.Parent or char:FindFirstChild("Head")
	if not alvo then return end

	local weld = Instance.new("Weld")
	weld.Name = "AccessoryWeld"
	weld.Part0 = handle
	weld.Part1 = alvo
	if a1 then
		weld.C0 = a0.CFrame
		weld.C1 = a1.CFrame
	end
	acc.Parent = char
	weld.Parent = handle
end

local function copiar(nome)
	local char = player.Character
	if not char then return end

	local modelo = Players:GetCharacterAppearanceAsync(Players:GetUserIdFromNameAsync(nome))

	for _, o in ipairs(char:GetChildren()) do
		if o:IsA("Accessory") or o:IsA("Shirt") or o:IsA("Pants")
			or o:IsA("ShirtGraphic") or o:IsA("BodyColors") or o:IsA("CharacterMesh") then
			o:Destroy()
		end
	end

	local head = char:FindFirstChild("Head")
	for _, o in ipairs(modelo:GetDescendants()) do
		if o:IsA("Decal") and o.Name == "face" and head then
			local antiga = head:FindFirstChild("face")
			if antiga then antiga:Destroy() end
			o.Parent = head
		end
	end

	for _, o in ipairs(modelo:GetChildren()) do
		if o:IsA("Accessory") then
			colocarAcessorio(char, o)
		elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic")
			or o:IsA("BodyColors") or o:IsA("CharacterMesh") then
			o.Parent = char
		end
	end
	modelo:Destroy()
end

botao.Activated:Connect(function()
	status.Text = "Copiando..."
	local ok, erro = pcall(copiar, caixa.Text)
	status.Text = ok and "Pronto!" or "Erro (veja o console)"
	if not ok then warn(erro) end
end)
