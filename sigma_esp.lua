local Players = game:GetService("Players")

--------------------------------------------------
-- CONFIG
--------------------------------------------------

local MAX_DISTANCE = 150
local MIN_SCALE = 0.5
local MAX_SCALE = 1.5
local MIN_TRANSPARENCY = 0.15 -- nunca desaparece completamente
local MAX_TRANSPARENCY = 0.75

--------------------------------------------------
-- HIGHLIGHT SYSTEM
--------------------------------------------------

local function applyHighlight(character, teamName)
	local highlight = Instance.new("Highlight")
	highlight.Name = "TeamHighlight"
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 1
	highlight.Parent = character
	
	if teamName == "Killers" then
		highlight.FillColor = Color3.fromRGB(255, 0, 0)
	end
end

local function updateSurvivorColor(character)
	local humanoid = character:WaitForChild("Humanoid")
	local highlight = Instance.new("Highlight")
	highlight.Name = "TeamHighlight"
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 1
	highlight.Parent = character
	
	local function update()
		local percent = humanoid.Health / humanoid.MaxHealth
		
		if percent > 0.75 then
			highlight.FillColor = Color3.fromRGB(0,255,0)
		elseif percent > 0.5 then
			highlight.FillColor = Color3.fromRGB(255,255,0)
		elseif percent > 0.25 then
			highlight.FillColor = Color3.fromRGB(255,140,0)
		else
			highlight.FillColor = Color3.fromRGB(255,0,0)
		end
	end
	
	update()
	humanoid.HealthChanged:Connect(update)
end

--------------------------------------------------
-- BILLBOARD VIDA
--------------------------------------------------

local function createHealthBillboard(character)
	local humanoid = character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart")
	
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthDisplay"
	billboard.Adornee = root
	billboard.Size = UDim2.new(4,0,1.5,0)
	billboard.StudsOffset = Vector3.new(0,3,0)
	billboard.AlwaysOnTop = true
	billboard.Parent = character
	
	local text = Instance.new("TextLabel")
	text.Name = "HealthText"
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.TextScaled = true
	text.Font = Enum.Font.GothamBold
	text.Parent = billboard
	
	local function updateText()
		local percent = humanoid.Health / humanoid.MaxHealth
		local percentNumber = math.floor(percent * 100)
		
		text.Text = percentNumber .. "%"
		
		-- Cambia color según vida
		if percent > 0.75 then
			text.TextColor3 = Color3.fromRGB(0,255,0)
		elseif percent > 0.5 then
			text.TextColor3 = Color3.fromRGB(255,255,0)
		elseif percent > 0.25 then
			text.TextColor3 = Color3.fromRGB(255,140,0)
		else
			text.TextColor3 = Color3.fromRGB(255,0,0)
		end
	end
	
	updateText()
	humanoid.HealthChanged:Connect(updateText)
end

--------------------------------------------------
-- DISTANCIA (ESCALA + TRANSPARENCIA)
--------------------------------------------------

local function updateDistanceEffects(viewer)
	while viewer.Parent do
		task.wait(0.1)
		
		if viewer.Team and viewer.Team.Name == "Killers" then
			if not viewer.Character or not viewer.Character:FindFirstChild("HumanoidRootPart") then
				continue
			end
			
			local viewerRoot = viewer.Character.HumanoidRootPart
			
			for _, player in pairs(Players:GetPlayers()) do
				if player.Team and player.Team.Name == "Survivors" and player.Character then
					
					local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
					local billboard = player.Character:FindFirstChild("HealthDisplay")
					
					if targetRoot and billboard then
						local distance = (viewerRoot.Position - targetRoot.Position).Magnitude
						local scaleFactor = math.clamp(1 - (distance / MAX_DISTANCE), 0, 1)
						
						-- Escala
						local finalScale = MIN_SCALE + (MAX_SCALE - MIN_SCALE) * scaleFactor
						billboard.Size = UDim2.new(4 * finalScale,0,1.5 * finalScale,0)
						
						-- Transparencia (pero nunca invisible)
						local text = billboard:FindFirstChild("HealthText")
						if text then
							local transparency = MAX_TRANSPARENCY - (scaleFactor * (MAX_TRANSPARENCY - MIN_TRANSPARENCY))
							text.TextTransparency = transparency
						end
					end
				end
			end
		end
	end
end

--------------------------------------------------
-- SETUP
--------------------------------------------------

local function setupCharacter(player, character)
	if player.Team.Name == "Killers" then
		applyHighlight(character, "Killers")
	elseif player.Team.Name == "Survivors" then
		updateSurvivorColor(character)
		createHealthBillboard(character)
	end
end

--------------------------------------------------
-- PLAYER EVENTS
--------------------------------------------------

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		setupCharacter(player, character)
	end)
	
	task.spawn(function()
		updateDistanceEffects(player)
	end)
end)
