-- KEY SYSTEM
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local VALID_KEY = "APvx-oixt-weiu"
local LINK = "https://linkvertise.com/4473711/8AyFDAcD8EMJ?o=sharing"
local SAVE_FILE = "ItemESP_Key.txt"

local function loadSavedKey()
    if isfile and isfile(SAVE_FILE) then
        return readfile(SAVE_FILE):gsub("%s+", "")
    end
    return nil
end

local function saveKey(key)
    if writefile then
        writefile(SAVE_FILE, key)
    end
end

local function runMainScript()
    -- MAIN SCRIPT STARTS HERE
    task.wait(2)

    local Players = game:GetService("Players")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local Camera = workspace.CurrentCamera
    local LocalPlayer = Players.LocalPlayer
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")

    local CONFIG = {
        Enabled = true,
        MaxDistance = 2000,
        ShowName = true,
        ShowDistance = true,
        BoxESP = true,
        BoxColor = Color3.fromRGB(0, 255, 0),
        TextColor = Color3.fromRGB(255, 255, 255),
    }

    local espMap = {}
    local itemsFolder = Workspace:FindFirstChild("Items")
    local scanThread = nil
    local renderConn = nil
    local gui = nil

    local function isValidItem(obj)
        if not obj or not obj.Parent then return false end
        if obj:IsA("BasePart") then return true end
        if obj:IsA("Model") then
            return obj:FindFirstChildWhichIsA("BasePart") ~= nil
        end
        return false
    end

    local function getAllItems()
        local items = {}
        if not itemsFolder then return items end
        local function scan(parent)
            for _, child in ipairs(parent:GetChildren()) do
                if isValidItem(child) then
                    table.insert(items, child)
                end
                if child:IsA("Model") or child:IsA("Folder") then
                    scan(child)
                end
            end
        end
        scan(itemsFolder)
        return items
    end

    local function createESP(item)
        if espMap[item] then return end
        local box = Drawing.new("Square")
        box.Visible = false
        box.Color = CONFIG.BoxColor
        box.Thickness = 2
        box.Filled = false
        local text = Drawing.new("Text")
        text.Visible = false
        text.Color = CONFIG.TextColor
        text.Size = 14
        text.Center = true
        text.Outline = true
        text.OutlineColor = Color3.new(0,0,0)
        text.Font = 3
        espMap[item] = {Box = box, Text = text}
    end

    local function removeESP(item)
        local d = espMap[item]
        if d then
            d.Box:Remove()
            d.Text:Remove()
            espMap[item] = nil
        end
    end

    local function getItemPos(item)
        if item:IsA("BasePart") then
            return item.Position
        elseif item:IsA("Model") then
            local p = item.PrimaryPart or item:FindFirstChild("HumanoidRootPart") or item:FindFirstChildWhichIsA("BasePart")
            if p then return p.Position end
        end
        return nil
    end

    local function syncESP()
        if not itemsFolder then
            itemsFolder = Workspace:FindFirstChild("Items")
            if not itemsFolder then return end
        end
        local current = getAllItems()
        for item, _ in pairs(espMap) do
            if not item.Parent then
                removeESP(item)
            end
        end
        for _, item in ipairs(current) do
            if not espMap[item] then
                createESP(item)
            end
        end
    end

    local function autoScanLoop()
        while true do
            task.wait(2)
            syncESP()
        end
    end

    local function updateESP()
        if not CONFIG.Enabled then
            for _, d in pairs(espMap) do
                d.Box.Visible = false
                d.Text.Visible = false
            end
            return
        end
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local myPos = root.Position
        for item, d in pairs(espMap) do
            if not item or not item.Parent then
                removeESP(item)
                continue
            end
            local pos = getItemPos(item)
            if not pos then
                d.Box.Visible = false
                d.Text.Visible = false
                continue
            end
            local dist = (pos - myPos).Magnitude
            if dist > CONFIG.MaxDistance then
                d.Box.Visible = false
                d.Text.Visible = false
                continue
            end
            local vec, onScreen = Camera:WorldToViewportPoint(pos)
            if not onScreen then
                d.Box.Visible = false
                d.Text.Visible = false
                continue
            end
            if CONFIG.BoxESP then
                local scale = 80 / (vec.Z * 0.5 + 0.1)
                local sz = Vector2.new(30 * scale, 30 * scale)
                d.Box.Position = Vector2.new(vec.X - sz.X/2, vec.Y - sz.Y/2)
                d.Box.Size = sz
                d.Box.Visible = true
                d.Box.Color = CONFIG.BoxColor
            else
                d.Box.Visible = false
            end
            local txt = item.Name
            if CONFIG.ShowDistance then
                txt = txt .. " [" .. math.floor(dist) .. "m]"
            end
            d.Text.Text = txt
            d.Text.Position = Vector2.new(vec.X, vec.Y - 25)
            d.Text.Visible = CONFIG.ShowName or CONFIG.ShowDistance
            d.Text.Color = CONFIG.TextColor
        end
    end

    local function createGUI()
        if gui and gui.Parent then gui:Destroy() end
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "ItemESP_Auto"
        screenGui.Parent = playerGui
        screenGui.ResetOnSpawn = false

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 200, 0, 90)
        frame.Position = UDim2.new(0.5, -100, 0.5, -45)
        frame.BackgroundColor3 = Color3.fromRGB(30,30,40)
        frame.BackgroundTransparency = 0.1
        frame.Active = true
        frame.Draggable = true
        frame.Parent = screenGui
        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = UDim.new(0, 10)
        frameCorner.Parent = frame  -- Fixed: parented to frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1,0,0,25)
        title.BackgroundColor3 = Color3.fromRGB(0,150,255)
        title.Text = "📦 Item ESP"
        title.TextColor3 = Color3.new(1,1,1)
        title.TextSize = 16
        title.Font = Enum.Font.GothamBold
        title.BorderSizePixel = 0
        title.Parent = frame
        local titleCorner = Instance.new("UICorner")
        titleCorner.CornerRadius = UDim.new(0, 10)
        titleCorner.Parent = title  -- Fixed: parented to title

        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0.7, 0, 0, 35)
        toggleBtn.Position = UDim2.new(0.15, 0, 0.4, 0)
        toggleBtn.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
        toggleBtn.Text = CONFIG.Enabled and "ON" or "OFF"
        toggleBtn.TextColor3 = Color3.new(1,1,1)
        toggleBtn.TextSize = 18
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Parent = frame
        local toggleCorner = Instance.new("UICorner")
        toggleCorner.CornerRadius = UDim.new(0, 8)
        toggleCorner.Parent = toggleBtn  -- Fixed: parented to toggleBtn

        toggleBtn.MouseButton1Click:Connect(function()
            CONFIG.Enabled = not CONFIG.Enabled
            toggleBtn.Text = CONFIG.Enabled and "ON" or "OFF"
            toggleBtn.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
        end)

        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(1, -10, 0, 15)
        info.Position = UDim2.new(0, 5, 1, -18)
        info.BackgroundTransparency = 1
        info.Text = "RightShift ẩn/hiện"
        info.TextColor3 = Color3.fromRGB(150,150,150)
        info.TextSize = 10
        info.Font = Enum.Font.Gotham
        info.Parent = frame

        gui = screenGui
    end

    UserInputService.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.RightShift and gui then
            gui.Enabled = not gui.Enabled
        end
    end)

    task.spawn(function()
        createGUI()
        task.wait(1)
        itemsFolder = Workspace:FindFirstChild("Items")
        if itemsFolder then
            print("[ItemESP] Found Workspace.Items. Starting ESP...")
            syncESP()
            scanThread = task.spawn(autoScanLoop)
        else
            print("[ItemESP] Workspace.Items not found.")
        end
        renderConn = RunService.RenderStepped:Connect(updateESP)
    end)

    print("✅ Item ESP (Auto-Scan) loaded successfully.")
end

-- KEY UI
local function showKeyUI()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "KeySystem"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 320, 0, 185)
    bg.Position = UDim2.new(0.5, -160, 0.5, -92)
    bg.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    bg.BorderSizePixel = 0
    bg.Active = true
    bg.Draggable = true
    bg.Parent = screenGui
    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(0, 12)
    bgCorner.Parent = bg

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 36)
    title.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
    title.Text = "🔑  Key System"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.BorderSizePixel = 0
    title.Parent = bg
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = title

    local linkBtn = Instance.new("TextButton")
    linkBtn.Size = UDim2.new(0.85, 0, 0, 30)
    linkBtn.Position = UDim2.new(0.075, 0, 0, 44)
    linkBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    linkBtn.Text = "📎  Get Key (Copy Link)"
    linkBtn.TextColor3 = Color3.new(1, 1, 1)
    linkBtn.TextSize = 13
    linkBtn.Font = Enum.Font.GothamBold
    linkBtn.BorderSizePixel = 0
    linkBtn.Parent = bg
    local linkCorner = Instance.new("UICorner")
    linkCorner.CornerRadius = UDim.new(0, 8)
    linkCorner.Parent = linkBtn

    linkBtn.MouseButton1Click:Connect(function()
        setclipboard(LINK)
        linkBtn.Text = "✅  Link Copied!"
        task.wait(2)
        linkBtn.Text = "📎  Get Key (Copy Link)"
    end)

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(0.85, 0, 0, 32)
    input.Position = UDim2.new(0.075, 0, 0, 84)
    input.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    input.Text = ""
    input.PlaceholderText = "Paste your key here..."
    input.TextColor3 = Color3.new(1, 1, 1)
    input.PlaceholderColor3 = Color3.fromRGB(110, 110, 130)
    input.TextSize = 13
    input.Font = Enum.Font.Gotham
    input.ClearTextOnFocus = false
    input.BorderSizePixel = 0
    input.Parent = bg
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 8)
    inputCorner.Parent = input

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 18)
    status.Position = UDim2.new(0, 0, 0, 122)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(255, 70, 70)
    status.TextSize = 12
    status.Font = Enum.Font.Gotham
    status.Parent = bg

    local submitBtn = Instance.new("TextButton")
    submitBtn.Size = UDim2.new(0.85, 0, 0, 32)
    submitBtn.Position = UDim2.new(0.075, 0, 0, 144)
    submitBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
    submitBtn.Text = "Submit Key"
    submitBtn.TextColor3 = Color3.new(1, 1, 1)
    submitBtn.TextSize = 15
    submitBtn.Font = Enum.Font.GothamBold
    submitBtn.BorderSizePixel = 0
    submitBtn.Parent = bg
    local submitCorner = Instance.new("UICorner")
    submitCorner.CornerRadius = UDim.new(0, 8)
    submitCorner.Parent = submitBtn

    submitBtn.MouseButton1Click:Connect(function()
        local entered = input.Text:gsub("%s+", "")
        if entered == VALID_KEY then
            saveKey(entered)
            status.TextColor3 = Color3.fromRGB(0, 220, 80)
            status.Text = "✅  Key accepted! Loading..."
            submitBtn.Active = false
            task.wait(1.2)
            screenGui:Destroy()
            runMainScript()  -- directly call, no coroutine needed
        else
            status.TextColor3 = Color3.fromRGB(255, 70, 70)
            status.Text = "❌  Invalid key! Try again."
            input.Text = ""
        end
    end)
end

-- ENTRY POINT
local saved = loadSavedKey()
if saved == VALID_KEY then
    runMainScript()
else
    showKeyUI()
end
