-- [[ TREE HUB v17.0 - ANTI-VIP & ACÁCIA FOCUS ]]

local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

-- Configurações de Estado
local Opcoes = {
    AutoChop = false,
    AutoCollect = false,
    AutoSell = false,
    AutoRebirth = false,
    AutoNextTree = false
}

local PosicaoArvoreAlvo = nil
local BateuNaArvore = false 
local ColetouMadeira = false 

-- --- INTERFACE VISUAL ---
if game.CoreGui:FindFirstChild("TreeHub_UI") then
    game.CoreGui:FindFirstChild("TreeHub_UI"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "TreeHub_UI"
local Main = Instance.new("Frame", ScreenGui)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.Size = UDim2.new(0, 280, 0, 460)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Active = true
Main.Draggable = true 

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
local Stroke = Instance.new("UIStroke", Main)
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(0, 255, 255) 

local Header = Instance.new("TextLabel", Main)
Header.Size = UDim2.new(1, 0, 0, 50)
Header.BackgroundTransparency = 1
Header.Text = "TREE HUB v17.0 - ACÁCIA FOCUS"
Header.TextColor3 = Color3.new(1, 1, 1)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 14

local Container = Instance.new("ScrollingFrame", Main)
Container.Position = UDim2.new(0, 10, 0, 60)
Container.Size = UDim2.new(1, -20, 1, -70)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 0, 500)
Container.ScrollBarThickness = 0
local Layout = Instance.new("UIListLayout", Container)
Layout.Padding = UDim.new(0, 10)

local function CriarToggle(texto, flag)
    local Frame = Instance.new("Frame", Container)
    Frame.Size = UDim2.new(1, 0, 0, 45)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Instance.new("UICorner", Frame)
    
    local Label = Instance.new("TextLabel", Frame)
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0.05, 0, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = texto
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local Btn = Instance.new("TextButton", Frame)
    Btn.Size = UDim2.new(0, 40, 0, 20)
    Btn.Position = UDim2.new(0.8, 0, 0.3, 0)
    Btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Btn.Text = ""
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(1, 0)
    
    local Circle = Instance.new("Frame", Btn)
    Circle.Size = UDim2.new(0, 14, 0, 14)
    Circle.Position = UDim2.new(0.1, 0, 0.15, 0)
    Circle.BackgroundColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    Btn.MouseButton1Click:Connect(function()
        Opcoes[flag] = not Opcoes[flag]
        TS:Create(Btn, TweenInfo.new(0.2), {BackgroundColor3 = Opcoes[flag] and Color3.fromRGB(0, 255, 255) or Color3.fromRGB(60, 60, 60)}):Play()
        TS:Create(Circle, TweenInfo.new(0.2), {Position = Opcoes[flag] and UDim2.new(0.55, 0, 0.15, 0) or UDim2.new(0.1, 0, 0.15, 0)}):Play()
    end)
end

CriarToggle("Auto Corte", "AutoChop")
CriarToggle("Auto Coleta", "AutoCollect")
CriarToggle("Auto Venda", "AutoSell")
CriarToggle("Priorizar Acácia", "AutoNextTree")
CriarToggle("Auto Rebirth", "AutoRebirth")

-- --- MOTOR DE MOVIMENTAÇÃO E CORTE ---
task.spawn(function()
    while true do
        task.wait(0.1)
        if Opcoes.AutoChop then
            pcall(function()
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                
                local alvoFinal = nil
                local fallback = nil
                
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("ProximityPrompt") and v.ActionText == "Cortar" and v.Enabled then
                        local nomeObjeto = v.Parent.Name:lower()
                        local nomePai = (v.Parent.Parent and v.Parent.Parent.Name:lower()) or ""
                        
                        -- PULA SE FOR VIP
                        if nomeObjeto:find("vip") or nomePai:find("vip") then
                            continue
                        end

                        -- BUSCA PELA ACÁCIA
                        if nomeObjeto:find("acacia") or nomeObjeto:find("acácia") or nomePai:find("acacia") then
                            alvoFinal = v
                            break -- Encontrou a Acácia, sai do loop
                        end
                        
                        -- SE NÃO FOR VIP MAS NÃO FOR ACÁCIA, GUARDA COMO RESERVA
                        if not fallback then
                            fallback = v
                        end
                    end
                end

                -- Usa a Acácia encontrada ou a reserva (não VIP)
                local alvo = alvoFinal or fallback

                if alvo then
                    local dist = (hrp.Position - alvo.Parent.Position).Magnitude
                    
                    if Opcoes.AutoNextTree and not ColetouMadeira and dist > 10 then
                        hrp.CFrame = alvo.Parent.CFrame * CFrame.new(0, 0, 8)
                        task.wait(0.3)
                    end

                    if dist < 35 then
                        PosicaoArvoreAlvo = alvo.Parent.CFrame
                        BateuNaArvore = true 
                        fireproximityprompt(alvo)
                    end
                end
            end)
        end
    end
end)

-- --- MOTOR DE COLETA, VENDA E REBIRTH ---
task.spawn(function()
    while task.wait(0.2) do
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end

        -- Coleta
        if Opcoes.AutoCollect then
            pcall(function()
                for _, item in pairs(workspace:GetDescendants()) do
                    if item:IsA("TextLabel") and item.Text:find(LP.Name) then
                        local m = item:FindFirstAncestorWhichIsA("BasePart") or item.Parent.Parent
                        if m and m:IsA("BasePart") then
                            hrp.CFrame = m.CFrame
                            ColetouMadeira = true
                            task.wait(0.1)
                        end
                    end
                end
            end)
        end

        -- Venda
        if Opcoes.AutoSell and BateuNaArvore and ColetouMadeira then
            pcall(function()
                for _, p in pairs(workspace:GetDescendants()) do
                    if p:IsA("ProximityPrompt") and p.ActionText == "Vender" then
                        BateuNaArvore = false
                        ColetouMadeira = false
                        hrp.CFrame = p.Parent.CFrame
                        task.wait(0.5)
                        fireproximityprompt(p)
                        task.wait(1)
                        if PosicaoArvoreAlvo then hrp.CFrame = PosicaoArvoreAlvo * CFrame.new(0, 0, 8) end
                        break
                    end
                end
            end)
        end
        
        -- Rebirth
        if Opcoes.AutoRebirth then
            pcall(function()
                local gui = LP.PlayerGui:FindFirstChild("Rebirth", true) or LP.PlayerGui:FindFirstChild("Rebirths", true)
                if gui then
                    local b = gui:FindFirstChild("Comprar", true) or gui:FindFirstChild("Buy", true) or gui:FindFirstChild("Confirm", true)
                    if b and b.Visible then firesignal(b.MouseButton1Click) end
                end
            end)
        end
    end
end)
