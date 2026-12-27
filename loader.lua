local CONFIG = {
    KEY_LINK = "https://work.ink/3gDJ/claudemcpks",
    WORKER_URL = "https://mcpkey.disablerchampgithub.workers.dev",
    SAVE_FILE = "mcpkey.txt",
}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local UUID = "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"

local function fetchMain(key)
    if not key:match(UUID) then
        return nil, "That doesn't look like a key"
    end
    local ok, body = pcall(function()
        return game:HttpGet(CONFIG.WORKER_URL .. "/?key=" .. key)
    end)
    if not ok then
        return nil, "Couldn't reach the server, try again"
    end
    if body == "DENIED" then
        return nil, "Invalid or expired key"
    end
    local chunk, err = loadstring(body)
    if not chunk then
        return nil, "Script error: " .. tostring(err)
    end
    return chunk
end

local function readSaved()
    if not (isfile and readfile) then return nil end
    local ok, text = pcall(function()
        return isfile(CONFIG.SAVE_FILE) and readfile(CONFIG.SAVE_FILE) or nil
    end)
    return ok and text or nil
end

local saved = readSaved()
if saved then
    local chunk = fetchMain(saved)
    if chunk then
        chunk()
        return
    end
end

----------------------------------------------------------------------------------------------
-- GUI: "Tenacity Keysystem" card, draggable by its title bar
----------------------------------------------------------------------------------------------

local ACCENT_1 = Color3.fromRGB(127, 119, 221) -- purple
local ACCENT_2 = Color3.fromRGB(29, 158, 117)  -- teal
local CARD_BG = Color3.fromRGB(21, 19, 28)
local FIELD_BG = Color3.fromRGB(33, 30, 43)
local BORDER_COLOR = Color3.fromRGB(58, 53, 72)
local MUTED_TEXT = Color3.fromRGB(154, 147, 171)

local gui = Instance.new("ScreenGui")
gui.Name = "TenacityKeysystem"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
local parented = pcall(function()
    gui.Parent = gethui and gethui() or game:GetService("CoreGui")
end)
if not parented then
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local borderFrame = Instance.new("Frame")
borderFrame.Name = "GradientBorder"
borderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
borderFrame.Position = UDim2.fromScale(0.5, 0.5)
borderFrame.Size = UDim2.fromOffset(300, 206)
borderFrame.BorderSizePixel = 0
borderFrame.Parent = gui

local borderCorner = Instance.new("UICorner")
borderCorner.CornerRadius = UDim.new(0, 16)
borderCorner.Parent = borderFrame

local borderGradient = Instance.new("UIGradient")
borderGradient.Rotation = 135
borderGradient.Color = ColorSequence.new(ACCENT_1, ACCENT_2)
borderGradient.Parent = borderFrame

local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.new(1, -3, 1, -3)
card.BackgroundColor3 = CARD_BG
card.BorderSizePixel = 0
card.Parent = borderFrame

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 14)
cardCorner.Parent = card

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 20)
padding.PaddingBottom = UDim.new(0, 20)
padding.PaddingLeft = UDim.new(0, 20)
padding.PaddingRight = UDim.new(0, 20)
padding.Parent = card

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.Position = UDim2.fromOffset(0, 4)
dot.BorderSizePixel = 0
dot.Parent = card
local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot
local dotGradient = Instance.new("UIGradient")
dotGradient.Rotation = 135
dotGradient.Color = ColorSequence.new(ACCENT_1, ACCENT_2)
dotGradient.Parent = dot

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 0)
title.Size = UDim2.new(1, -16, 0, 18)
title.Font = Enum.Font.GothamMedium
title.TextSize = 15
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Tenacity Keysystem"
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(0, 22)
subtitle.Size = UDim2.new(1, 0, 0, 16)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 12
subtitle.TextColor3 = MUTED_TEXT
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Text = "Verify your key to continue"
subtitle.Parent = card

local dragHandle = Instance.new("Frame")
dragHandle.BackgroundTransparency = 1
dragHandle.Position = UDim2.fromOffset(0, 0)
dragHandle.Size = UDim2.new(1, 0, 0, 40)
dragHandle.ZIndex = 5
dragHandle.Parent = card

local box = Instance.new("TextBox")
box.Position = UDim2.fromOffset(0, 50)
box.Size = UDim2.new(1, 0, 0, 36)
box.BackgroundColor3 = FIELD_BG
box.BorderSizePixel = 0
box.Font = Enum.Font.Gotham
box.TextSize = 13
box.TextColor3 = Color3.new(1, 1, 1)
box.PlaceholderText = "Paste your key"
box.PlaceholderColor3 = MUTED_TEXT
box.Text = ""
box.ClearTextOnFocus = false
box.Parent = card
local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 8)
boxCorner.Parent = box
local boxStroke = Instance.new("UIStroke")
boxStroke.Color = BORDER_COLOR
boxStroke.Thickness = 1
boxStroke.Parent = box
local boxPad = Instance.new("UIPadding")
boxPad.PaddingLeft = UDim.new(0, 12)
boxPad.PaddingRight = UDim.new(0, 12)
boxPad.Parent = box

local submit = Instance.new("TextButton")
submit.Position = UDim2.fromOffset(0, 96)
submit.Size = UDim2.new(0.5, -4, 0, 34)
submit.BackgroundColor3 = ACCENT_1
submit.BorderSizePixel = 0
submit.Font = Enum.Font.GothamMedium
submit.TextSize = 13
submit.TextColor3 = Color3.new(1, 1, 1)
submit.Text = "Check key"
submit.Parent = card
local submitCorner = Instance.new("UICorner")
submitCorner.CornerRadius = UDim.new(0, 8)
submitCorner.Parent = submit
local submitGradient = Instance.new("UIGradient")
submitGradient.Rotation = 135
submitGradient.Color = ColorSequence.new(ACCENT_1, ACCENT_2)
submitGradient.Parent = submit

local getKey = Instance.new("TextButton")
getKey.Position = UDim2.new(0.5, 4, 0, 96)
getKey.Size = UDim2.new(0.5, -4, 0, 34)
getKey.BackgroundTransparency = 1
getKey.BorderSizePixel = 0
getKey.Font = Enum.Font.Gotham
getKey.TextSize = 13
getKey.TextColor3 = Color3.new(1, 1, 1)
getKey.Text = "Get key"
getKey.Parent = card
local getKeyCorner = Instance.new("UICorner")
getKeyCorner.CornerRadius = UDim.new(0, 8)
getKeyCorner.Parent = getKey
local getKeyStroke = Instance.new("UIStroke")
getKeyStroke.Color = BORDER_COLOR
getKeyStroke.Thickness = 1
getKeyStroke.Parent = getKey

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(0, 138)
status.Size = UDim2.new(1, 0, 0, 28)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextColor3 = MUTED_TEXT
status.TextWrapped = true
status.Text = "Enter your key, or tap Get key"
status.Parent = card

----------------------------------------------------------------------------------------------
-- Dragging (title bar only, so it doesn't fight the box/buttons)
----------------------------------------------------------------------------------------------

local dragging = false
local dragInput, dragStart, startPos

local function updatePosition(input)
    local delta = input.Position - dragStart
    borderFrame.Position = UDim2.new(
        startPos.X.Scale, startPos.X.Offset + delta.X,
        startPos.Y.Scale, startPos.Y.Offset + delta.Y
    )
end

dragHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = borderFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

dragHandle.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        updatePosition(input)
    end
end)

----------------------------------------------------------------------------------------------
-- Button behavior
----------------------------------------------------------------------------------------------

getKey.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(CONFIG.KEY_LINK)
        status.Text = "Link copied, open it in your browser"
    else
        box.Text = CONFIG.KEY_LINK
        status.Text = "Copy the link from the box"
    end
end)

local busy = false
submit.MouseButton1Click:Connect(function()
    if busy then return end
    busy = true
    status.Text = "Checking..."
    local key = box.Text:match("^%s*(.-)%s*$")
    local chunk, reason = fetchMain(key)
    if not chunk then
        status.Text = reason
        busy = false
        return
    end
    if writefile then
        pcall(writefile, CONFIG.SAVE_FILE, key)
    end
    gui:Destroy()
    chunk()
end)
