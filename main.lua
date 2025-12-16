local Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua", true))()

local Window = Luna:CreateWindow({
	Name = "KID HUB",
	Subtitle = nil,
	LogoID = "82795327169782",
	LoadingEnabled = true,
	LoadingTitle = "THANKS FOR USE",
	LoadingSubtitle = "by Nebula Softworks",

	ConfigSettings = {
		RootFolder = nil,
		ConfigFolder = "Big Hub"
	},

	KeySystem = false,
	KeySettings = {
		Title = "IS NOT KEYLESS LOL",
		Subtitle = "KEY ",
		Note = "Best Key System Ever!",
		SaveInRoot = false,
		SaveKey = false,
		Key = {"Roplox7005XD"},
		SecondAction = {
			Enabled = true,
			Type = "Link",
			Parameter = ""
		}
	}
})

-- ================= TAB COMBAT =================
local Tab = Window:CreateTab({
	Name = "Tab Example",
	Icon = "view_in_ar",
	ImageSource = "Material",
	ShowTitle = true
})

getgenv().ObservationToggle = false
getgenv().AttackToggle = false
getgenv().MetalBatToggle = false
getgenv().MetalBatRunning = false
getgenv().YutaM1Toggle = false

-- Observation
Tab:CreateButton({
	Name = "Observation Toggle",
	Callback = function()
		getgenv().ObservationToggle = not getgenv().ObservationToggle
		if getgenv().ObservationToggle then
			task.spawn(function()
				while getgenv().ObservationToggle do
					game.ReplicatedStorage.Remotes.Serverside:FireServer(
						"Server","Misc","Observation",1
					)
					task.wait(1)
				end
			end)
		end
	end
})

-- Attack
Tab:CreateButton({
	Name = "Attack Toggle",
	Description = "กดเพื่อ เปิด/ปิด การโจมตี",
	Callback = function()
		getgenv().AttackToggle = not getgenv().AttackToggle

		task.spawn(function()
			while getgenv().AttackToggle do
				game.ReplicatedStorage.Remotes.Serverside:FireServer(
					"Server","Combat","M1s","Combat",1
				)
				task.wait(0.1)
			end
		end)
	end
})

-- Metal Bat
Tab:CreateButton({
	Name = "Metal Bat Auto",
	Callback = function()
		getgenv().MetalBatToggle = not getgenv().MetalBatToggle
		if getgenv().MetalBatToggle and not getgenv().MetalBatRunning then
			getgenv().MetalBatRunning = true
			task.spawn(function()
				local player = game.Players.LocalPlayer
				while getgenv().MetalBatToggle do
					local char = player.Character
					local tool = char and char:FindFirstChildOfClass("Tool")
					if tool and tool.Name == "Metal Bat" then
						game.ReplicatedStorage.Remotes.Serverside:FireServer(
							"Server","Sword","Swing","Metal Bat"
						)
						game.ReplicatedStorage.Remotes.Serverside:FireServer(
							"Server","Sword","M1s","Metal Bat",3
						)
					end
					task.wait(0.1)
				end
				getgenv().MetalBatRunning = false
			end)
		end
	end
})

-- Yuta
Tab:CreateButton({
	Name = "Yuta M1 Toggle",
	Callback = function()
		getgenv().YutaM1Toggle = not getgenv().YutaM1Toggle
		task.spawn(function()
			while getgenv().YutaM1Toggle do
				game.ReplicatedStorage.Remotes.Serverside:FireServer(
					"Server","Sword","M1s","Yuta's Katana",1
				)
				task.wait(0.15)
			end
		end)
	end
})




























-- ==========FLY ON ANY MOB==========
local Tab = Window:CreateTab({
	Name = "Fly on any mob",
	Icon = "view_in_ar",
	ImageSource = "Material",
	ShowTitle = true -- This will determine whether the big header text in the tab will show
})

-- ================= FLY SYSTEM (NEW) =================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ===== State =====
getgenv().FlyOnBandit = false
getgenv().FlyDistance = 5

local alignPos, alignOri
local att0, att1
local flyThread
local noclipConn

-- ===== หา Bandit ตาม Path ที่กำหนด =====
local function findBandit()
    local main = workspace:FindFirstChild("Main")
    if not main then return nil end

    local charFolder = main:FindFirstChild("Character")
    if not charFolder then return nil end

    local village = charFolder:FindFirstChild("Windmill Village")
    if not village then return nil end

    for _, v in ipairs(village:GetChildren()) do
        if v:IsA("Model") and v.Name == "Bandit" and v:FindFirstChild("HumanoidRootPart") then
            return v
        end
    end

    return nil
end

-- ===== เปิด NoClip =====
local function enableNoClip()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if getgenv().FlyOnBandit and LocalPlayer.Character then
            for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.CanCollide = false
                end
            end
        end
    end)
end

-- ===== ปิด NoClip =====
local function disableNoClip()
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
end

-- ===== เริ่มบิน =====
local function startFly()
    if flyThread then return end

    flyThread = task.spawn(function()
        enableNoClip()

        while getgenv().FlyOnBandit do
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")

            local bandit = findBandit()
            if bandit then
                if not alignPos then
                    -- Attachments
                    att0 = Instance.new("Attachment", hrp)
                    att1 = Instance.new("Attachment", bandit.HumanoidRootPart)
                    att1.Position = Vector3.new(0, getgenv().FlyDistance, 0)

                    -- ===== Position =====
                    alignPos = Instance.new("AlignPosition")
                    alignPos.Attachment0 = att0
                    alignPos.Attachment1 = att1
                    alignPos.MaxForce = math.huge
                    alignPos.Responsiveness = 200
                    alignPos.RigidityEnabled = true
                    alignPos.Parent = hrp

                    -- ===== Orientation (หันหน้าลง) =====
                    alignOri = Instance.new("AlignOrientation")
                    alignOri.Attachment0 = att0
                    alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
                    alignOri.MaxTorque = math.huge
                    alignOri.Responsiveness = 200
                    alignOri.RigidityEnabled = true

                    -- 🔽 ก้มหน้าลง
                    alignOri.CFrame = CFrame.Angles(math.rad(90), 0, 0)

                    alignOri.Parent = hrp
                end
            else
                task.wait(0.5)
            end

            task.wait(0.1)
        end

        -- ===== Cleanup =====
        if alignPos then alignPos:Destroy() alignPos = nil end
        if alignOri then alignOri:Destroy() alignOri = nil end
        if att0 then att0:Destroy() att0 = nil end
        if att1 then att1:Destroy() att1 = nil end

        disableNoClip()
        flyThread = nil
    end)
end

-- ===== ปุ่ม Toggle =====
FlyTab:CreateButton({
    Name = "Fly on Bandit",
    Description = "บินไปอยู่บนหัว Bandit (หันหน้าลง)",
    Callback = function()
        getgenv().FlyOnBandit = not getgenv().FlyOnBandit

        if getgenv().FlyOnBandit then
            startFly()
            print("Fly Bandit : ON")
        else
            print("Fly Bandit : OFF")
        end
    end
})

-- ===== Slider ระยะ =====
FlyTab:CreateSlider({
    Name = "Fly Distance",
    Range = {0, 200},
    Increment = 5,
    CurrentValue = 5,
    Callback = function(v)
        getgenv().FlyDistance = v
        if att1 then
            att1.Position = Vector3.new(0, v, 0)
        end
    end
}, "FlyDistance")

-- ================= FLY BANDIT LEADER =================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ===== State =====
getgenv().FlyOnLeader = false
getgenv().FlyDistance = 5

local alignPos, alignOri
local att0, att1
local flyThread
local noclipConn

-- ===== หา Bandit Leader =====
local function findBanditLeader()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name == "Bandit Leader" then
            if v:FindFirstChild("HumanoidRootPart") then
                return v
            end
        end
    end
    return nil
end

-- ===== NoClip =====
local function enableNoClip()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if getgenv().FlyOnLeader and LocalPlayer.Character then
            for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.CanCollide = false
                end
            end
        end
    end)
end

local function disableNoClip()
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
end

-- ===== เริ่มบิน =====
local function startFlyLeader()
    if flyThread then return end

    flyThread = task.spawn(function()
        enableNoClip()

        while getgenv().FlyOnLeader do
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")

            local leader = findBanditLeader()
            if leader then
                if not alignPos then
                    -- Attachments
                    att0 = Instance.new("Attachment", hrp)
                    att1 = Instance.new("Attachment", leader.HumanoidRootPart)
                    att1.Position = Vector3.new(0, getgenv().FlyDistance, 0)

                    -- ===== Position =====
                    alignPos = Instance.new("AlignPosition")
                    alignPos.Attachment0 = att0
                    alignPos.Attachment1 = att1
                    alignPos.MaxForce = math.huge
                    alignPos.Responsiveness = 200
                    alignPos.RigidityEnabled = true
                    alignPos.Parent = hrp

                    -- ===== Orientation (หันหน้าลง) =====
                    alignOri = Instance.new("AlignOrientation")
                    alignOri.Attachment0 = att0
                    alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
                    alignOri.MaxTorque = math.huge
                    alignOri.Responsiveness = 200
                    alignOri.RigidityEnabled = true

                    -- 🔽 ก้มหน้าลง
                    alignOri.CFrame = CFrame.Angles(math.rad(90), 0, 0)

                    alignOri.Parent = hrp
                end
            else
                -- ยังไม่เจอ → รอ
                task.wait(0.5)
            end

            task.wait(0.1)
        end

        -- ===== Cleanup =====
        if alignPos then alignPos:Destroy() alignPos = nil end
        if alignOri then alignOri:Destroy() alignOri = nil end
        if att0 then att0:Destroy() att0 = nil end
        if att1 then att1:Destroy() att1 = nil end

        disableNoClip()
        flyThread = nil
    end)
end

-- ================= UI =================

FlyTab:CreateButton({
    Name = "Fly on Bandit Leader",
    Description = "บินไปอยู่บนหัว Bandit Leader (หันหน้าลง)",
    Callback = function()
        getgenv().FlyOnLeader = not getgenv().FlyOnLeader

        if getgenv().FlyOnLeader then
            startFlyLeader()
            print("Fly Leader : ON")
        else
            print("Fly Leader : OFF")
        end
    end
})

FlyTab:CreateSlider({
    Name = "Fly Distance",
    Range = {0, 200},
    Increment = 5,
    CurrentValue = 5,
    Callback = function(v)
        getgenv().FlyDistance = v
        if att1 then
            att1.Position = Vector3.new(0, v, 0)
        end
    end
}, "FlyLeaderDistance")
