local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- STATES
local fly = false
local noclip = false
local invisible = false
local infiniteJump = false

-- SPEED FLY
local flySpeed = 60
local moveDir = Vector3.zero

------------------------------------------------
-- 🎨 UI PANEL (MULTICOLOR / GRADIENT STYLE)
------------------------------------------------
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "CoolPanel"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 180, 0, 230)
frame.Position = UDim2.new(0, 20, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)

local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 3
stroke.Color = Color3.fromRGB(0,255,200)

-- Rainbow animation
task.spawn(function()
    while true do
        for i = 0,1,0.01 do
            stroke.Color = Color3.fromHSV(i,1,1)
            task.wait(0.03)
        end
    end
end)

local function makeButton(text, y)
    local b = Instance.new("TextButton", frame)
    b.Size = UDim2.new(1, -10, 0, 45)
    b.Position = UDim2.new(0, 5, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14

    local c = Instance.new("UICorner", b)
    c.CornerRadius = UDim.new(0, 8)

    return b
end

local flyBtn = makeButton("Fly: OFF", 10)
local noclipBtn = makeButton("Noclip: OFF", 60)
local invisBtn = makeButton("Invisible: OFF", 110)
local jumpBtn = makeButton("Infinite Jump: OFF", 160)

------------------------------------------------
-- ✈️ FLY (CORRIGÉ : MOVEMENT RÉEL)
------------------------------------------------
local bv, bg

RunService.RenderStepped:Connect(function()
    if fly then
        local cam = workspace.CurrentCamera
        moveDir = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0,1,0) end

        if bv then
            bv.Velocity = moveDir.Unit * flySpeed
        end
        if bg then
            bg.CFrame = cam.CFrame
        end
    end
end)

local function updateFly()
    if fly then
        bv = Instance.new("BodyVelocity", hrp)
        bv.MaxForce = Vector3.new(1e5,1e5,1e5)

        bg = Instance.new("BodyGyro", hrp)
        bg.MaxTorque = Vector3.new(1e5,1e5,1e5)
        bg.CFrame = hrp.CFrame
    else
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end

------------------------------------------------
-- 🧱 NOCLIP
------------------------------------------------
RunService.Stepped:Connect(function()
    if noclip then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

local function resetCollision()
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = true
        end
    end
end

------------------------------------------------
-- 👻 INVISIBLE
------------------------------------------------
local saved = {}

local function setInvisible(state)
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            if state then
                saved[v] = v.Transparency
                v.Transparency = 1
            else
                v.Transparency = saved[v] or 0
            end
        elseif v:IsA("Decal") then
            v.Transparency = state and 1 or 0
        end
    end
end

------------------------------------------------
-- 🦘 INFINITE JUMP
------------------------------------------------
UIS.JumpRequest:Connect(function()
    if infiniteJump then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

------------------------------------------------
-- 🔘 BUTTONS
------------------------------------------------
flyBtn.MouseButton1Click:Connect(function()
    fly = not fly
    flyBtn.Text = "Fly: " .. (fly and "ON" or "OFF")
    updateFly()
end)

noclipBtn.MouseButton1Click:Connect(function()
    noclip = not noclip
    noclipBtn.Text = "Noclip: " .. (noclip and "ON" or "OFF")
    if not noclip then resetCollision() end
end)

invisBtn.MouseButton1Click:Connect(function()
    invisible = not invisible
    invisBtn.Text = "Invisible: " .. (invisible and "ON" or "OFF")
    setInvisible(invisible)
end)

jumpBtn.MouseButton1Click:Connect(function()
    infiniteJump = not infiniteJump
    jumpBtn.Text = "Infinite Jump: " .. (infiniteJump and "ON" or "OFF")
end)
