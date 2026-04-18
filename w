--// GUI Setup
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local SliderBar = Instance.new("Frame")
local SliderFill = Instance.new("Frame")
local SliderButton = Instance.new("TextButton")
local SpeedText = Instance.new("TextLabel")
local FlyButton = Instance.new("TextButton")
local NoclipButton = Instance.new("TextButton")

local function round(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
end

ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "FlyNoclipHub"

-- Main Frame
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 320, 0, 220)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
MainFrame.Active = true
round(MainFrame,15)

-- Title (drag)
Title.Parent = MainFrame
Title.Size = UDim2.new(1,0,0,30)
Title.Text = "Fly + Noclip"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundTransparency = 1

-- Speed Text
SpeedText.Parent = MainFrame
SpeedText.Position = UDim2.new(0,0,0,30)
SpeedText.Size = UDim2.new(1,0,0,25)
SpeedText.Text = "Fly Speed: 50"
SpeedText.TextColor3 = Color3.new(1,1,1)
SpeedText.BackgroundTransparency = 1

-- Slider
SliderBar.Parent = MainFrame
SliderBar.Position = UDim2.new(0.1,0,0.55,0)
SliderBar.Size = UDim2.new(0.8,0,0,10)
SliderBar.BackgroundColor3 = Color3.fromRGB(50,50,50)
round(SliderBar,10)

SliderFill.Parent = SliderBar
SliderFill.Size = UDim2.new(0.3,0,1,0)
SliderFill.BackgroundColor3 = Color3.fromRGB(0,170,255)
round(SliderFill,10)

SliderButton.Parent = SliderBar
SliderButton.Size = UDim2.new(0,18,0,18)
SliderButton.Position = UDim2.new(0.3,-9,0.5,-9)
SliderButton.BackgroundColor3 = Color3.new(1,1,1)
SliderButton.Text = ""
round(SliderButton,10)

-- Buttons (mobile friendly)
FlyButton.Parent = MainFrame
FlyButton.Size = UDim2.new(0.4,0,0,35)
FlyButton.Position = UDim2.new(0.1,0,0.75,0)
FlyButton.Text = "Fly: OFF"
FlyButton.BackgroundColor3 = Color3.fromRGB(40,40,40)
FlyButton.TextColor3 = Color3.new(1,1,1)
round(FlyButton,10)

NoclipButton.Parent = MainFrame
NoclipButton.Size = UDim2.new(0.4,0,0,35)
NoclipButton.Position = UDim2.new(0.5,0,0.75,0)
NoclipButton.Text = "Noclip: OFF"
NoclipButton.BackgroundColor3 = Color3.fromRGB(40,40,40)
NoclipButton.TextColor3 = Color3.new(1,1,1)
round(NoclipButton,10)

-- Variables
local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local flySpeed = 50
local flying = false
local noclip = false
local draggingSlider = false
local bodyVel

local minSpeed = 0
local maxSpeed = 200

-- Slider
local function setSpeed(scale)
	flySpeed = math.floor(minSpeed + (maxSpeed - minSpeed) * scale)
	SpeedText.Text = "Fly Speed: "..flySpeed
end

local function updateSlider(input)
	local barPos = SliderBar.AbsolutePosition.X
	local barSize = SliderBar.AbsoluteSize.X
	local scale = math.clamp((input.Position.X - barPos)/barSize,0,1)

	SliderFill.Size = UDim2.new(scale,0,1,0)
	SliderButton.Position = UDim2.new(scale,-9,0.5,-9)
	setSpeed(scale)
end

SliderButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = true
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = false
	end
end)

UIS.InputChanged:Connect(function(input)
	if draggingSlider then
		updateSlider(input)
	end
end)

-- Fly toggle
FlyButton.MouseButton1Click:Connect(function()
	flying = not flying
	FlyButton.Text = "Fly: "..(flying and "ON" or "OFF")

	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")

	if flying then
		bodyVel = Instance.new("BodyVelocity")
		bodyVel.MaxForce = Vector3.new(999999,999999,999999)
		bodyVel.Parent = root
	else
		if bodyVel then bodyVel:Destroy() end
	end
end)

-- Noclip toggle
NoclipButton.MouseButton1Click:Connect(function()
	noclip = not noclip
	NoclipButton.Text = "Noclip: "..(noclip and "ON" or "OFF")
end)

-- Movement + noclip
RunService.RenderStepped:Connect(function()
	local char = player.Character
	if not char then return end

	-- noclip
	if noclip then
		for _,v in pairs(char:GetDescendants()) do
			if v:IsA("BasePart") then
				v.CanCollide = false
			end
		end
	end

	-- fly movement
	if flying and bodyVel then
		local cam = workspace.CurrentCamera
		local move = Vector3.zero

		if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end

		bodyVel.Velocity = move.Magnitude > 0 and move.Unit * flySpeed or Vector3.zero
	end
end)

-- DRAG (title only)
local draggingUI, dragStart, startPos, dragInput = false

Title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		draggingUI = true
		dragStart = input.Position
		startPos = MainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				draggingUI = false
			end
		end)
	end
end)

Title.InputChanged:Connect(function(input)
	dragInput = input
end)

UIS.InputChanged:Connect(function(input)
	if input == dragInput and draggingUI then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)
