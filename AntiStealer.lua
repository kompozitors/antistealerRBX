-- Заглушка для устаревшего AntiStealer:
-- показывает полноэкранное предупреждение и ссылку на актуальную версию в ТГК.

local MM2_GAME_IDS = { [66654135] = true }
local MM2_PLACE_IDS = { [142823291] = true }

local currentGameId = game.GameId
if not (currentGameId ~= nil and MM2_GAME_IDS[currentGameId]) and not MM2_PLACE_IDS[game.PlaceId] then
    return
end

local TELEGRAM_URL = "https://t.me/lattescripts"

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local env = (type(getgenv) == "function" and getgenv()) or _G
if env.__LATTE_DEPRECATED_GUI and typeof(env.__LATTE_DEPRECATED_GUI) == "Instance" then
    pcall(function()
        env.__LATTE_DEPRECATED_GUI:Destroy()
    end)
    env.__LATTE_DEPRECATED_GUI = nil
end

local function resolveUiHost()
    if type(env.gethui) == "function" then
        local ok, hui = pcall(env.gethui)
        if ok and typeof(hui) == "Instance" then
            return hui
        end
    end
    local coreOk = pcall(function()
        local probe = Instance.new("Folder")
        probe.Parent = CoreGui
        probe:Destroy()
    end)
    if coreOk then
        return CoreGui
    end
    local player = Players.LocalPlayer
    if player then
        return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
    end
    return nil
end

local function copyToClipboard(text)
    for _, key in { "setclipboard", "toclipboard", "set_clipboard" } do
        local fn = env[key]
        if type(fn) == "function" and pcall(fn, text) then
            return true
        end
    end
    if type(env.Clipboard) == "table" and type(env.Clipboard.set) == "function" then
        if pcall(env.Clipboard.set, text) then
            return true
        end
    end
    return false
end

local host = resolveUiHost()
if not host then
    warn("[latte.cc] Этот AntiStealer больше не поддерживается и уязвим. Новый в ТГК: " .. TELEGRAM_URL)
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "LatteDeprecatedNotice"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 2147483647
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = host
env.__LATTE_DEPRECATED_GUI = gui

-- Полностью чёрный фон, перехватывающий клики под собой
local backdrop = Instance.new("Frame")
backdrop.Name = "Backdrop"
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.Position = UDim2.fromScale(0, 0)
backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
backdrop.BorderSizePixel = 0
backdrop.Active = true
backdrop.Parent = gui

local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromScale(0.9, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
card.BorderSizePixel = 0
card.Parent = backdrop

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(540, 900)
sizeConstraint.MinSize = Vector2.new(260, 0)
sizeConstraint.Parent = card

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 12)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(220, 53, 69)
cardStroke.Thickness = 1.5
cardStroke.Transparency = 0.25
cardStroke.Parent = card

local cardPadding = Instance.new("UIPadding")
cardPadding.PaddingTop = UDim.new(0, 22)
cardPadding.PaddingBottom = UDim.new(0, 22)
cardPadding.PaddingLeft = UDim.new(0, 22)
cardPadding.PaddingRight = UDim.new(0, 22)
cardPadding.Parent = card

local cardLayout = Instance.new("UIListLayout")
cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
cardLayout.Padding = UDim.new(0, 12)
cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
cardLayout.Parent = card

local function makeText(name, text, size, font, color, align, order)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.fromScale(1, 0)
    label.AutomaticSize = Enum.AutomaticSize.Y
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextSize = size
    label.Font = font
    label.TextColor3 = color
    label.TextWrapped = true
    label.TextXAlignment = align
    label.LayoutOrder = order
    label.Parent = card
    return label
end

makeText(
    "Badge",
    "ВНИМАНИЕ · УСТАРЕВШАЯ ЗАЩИТА",
    12,
    Enum.Font.GothamBold,
    Color3.fromRGB(255, 82, 82),
    Enum.TextXAlignment.Center,
    1
)

makeText(
    "Title",
    "ЭТОТ АНТИСТИЛЛЕР БОЛЬШЕ НЕ ПОДДЕРЖИВАЕТСЯ И УЯЗВИМ",
    20,
    Enum.Font.GothamBold,
    Color3.fromRGB(255, 255, 255),
    Enum.TextXAlignment.Center,
    2
)

makeText(
    "Subtitle",
    "Получите новый AntiStealer 2.0 в Telegram-канале:",
    14,
    Enum.Font.GothamMedium,
    Color3.fromRGB(215, 215, 222),
    Enum.TextXAlignment.Center,
    3
)

local warningsBox = Instance.new("Frame")
warningsBox.Name = "Warnings"
warningsBox.Size = UDim2.fromScale(1, 0)
warningsBox.AutomaticSize = Enum.AutomaticSize.Y
warningsBox.BackgroundColor3 = Color3.fromRGB(28, 10, 12)
warningsBox.BorderSizePixel = 0
warningsBox.LayoutOrder = 4
warningsBox.Parent = card

local warningsCorner = Instance.new("UICorner")
warningsCorner.CornerRadius = UDim.new(0, 8)
warningsCorner.Parent = warningsBox

local warningsStroke = Instance.new("UIStroke")
warningsStroke.Color = Color3.fromRGB(220, 53, 69)
warningsStroke.Thickness = 1
warningsStroke.Transparency = 0.45
warningsStroke.Parent = warningsBox

local warningsPadding = Instance.new("UIPadding")
warningsPadding.PaddingTop = UDim.new(0, 12)
warningsPadding.PaddingBottom = UDim.new(0, 12)
warningsPadding.PaddingLeft = UDim.new(0, 14)
warningsPadding.PaddingRight = UDim.new(0, 14)
warningsPadding.Parent = warningsBox

local warningsText = Instance.new("TextLabel")
warningsText.Name = "WarningsText"
warningsText.Size = UDim2.fromScale(1, 0)
warningsText.AutomaticSize = Enum.AutomaticSize.Y
warningsText.BackgroundTransparency = 1
warningsText.Text = table.concat({
    "• Старая версия больше не обновляется и уязвима к новым обходам.",
    "• Ваши предметы и трейд НЕ защищены от кражи.",
    "• Удалите старый скрипт из autoexec и установите новый из ТГК.",
}, "\n")
warningsText.TextSize = 13
warningsText.Font = Enum.Font.GothamMedium
warningsText.TextColor3 = Color3.fromRGB(255, 92, 92)
warningsText.TextWrapped = true
warningsText.TextXAlignment = Enum.TextXAlignment.Left
warningsText.Parent = warningsBox

local linkBox = Instance.new("TextBox")
linkBox.Name = "TelegramLink"
linkBox.Size = UDim2.new(1, 0, 0, 38)
linkBox.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
linkBox.BorderSizePixel = 0
linkBox.Text = TELEGRAM_URL
linkBox.TextSize = 14
linkBox.Font = Enum.Font.Code
linkBox.TextColor3 = Color3.fromRGB(130, 195, 255)
linkBox.TextEditable = false
linkBox.ClearTextOnFocus = false
linkBox.LayoutOrder = 5
linkBox.Parent = card

local linkCorner = Instance.new("UICorner")
linkCorner.CornerRadius = UDim.new(0, 8)
linkCorner.Parent = linkBox

local linkStroke = Instance.new("UIStroke")
linkStroke.Color = Color3.fromRGB(58, 58, 72)
linkStroke.Thickness = 1
linkStroke.Parent = linkBox

local buttonsRow = Instance.new("Frame")
buttonsRow.Name = "Buttons"
buttonsRow.Size = UDim2.new(1, 0, 0, 40)
buttonsRow.BackgroundTransparency = 1
buttonsRow.LayoutOrder = 6
buttonsRow.Parent = card

local buttonsLayout = Instance.new("UIListLayout")
buttonsLayout.FillDirection = Enum.FillDirection.Horizontal
buttonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
buttonsLayout.Padding = UDim.new(0, 10)
buttonsLayout.Parent = buttonsRow

local copyButton = Instance.new("TextButton")
copyButton.Name = "CopyButton"
copyButton.Size = UDim2.new(0.5, -5, 1, 0)
copyButton.BackgroundColor3 = Color3.fromRGB(210, 48, 64)
copyButton.BorderSizePixel = 0
copyButton.Text = "Скопировать"
copyButton.TextSize = 14
copyButton.Font = Enum.Font.GothamBold
copyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
copyButton.AutoButtonColor = true
copyButton.Parent = buttonsRow

local copyCorner = Instance.new("UICorner")
copyCorner.CornerRadius = UDim.new(0, 8)
copyCorner.Parent = copyButton

local ignoreButton = Instance.new("TextButton")
ignoreButton.Name = "IgnoreButton"
ignoreButton.Size = UDim2.new(0.5, -5, 1, 0)
ignoreButton.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
ignoreButton.BorderSizePixel = 0
ignoreButton.Text = "Проигнорировать"
ignoreButton.TextSize = 14
ignoreButton.Font = Enum.Font.GothamMedium
ignoreButton.TextColor3 = Color3.fromRGB(205, 205, 215)
ignoreButton.AutoButtonColor = true
ignoreButton.Parent = buttonsRow

local ignoreCorner = Instance.new("UICorner")
ignoreCorner.CornerRadius = UDim.new(0, 8)
ignoreCorner.Parent = ignoreButton

local ignoreStroke = Instance.new("UIStroke")
ignoreStroke.Color = Color3.fromRGB(68, 68, 82)
ignoreStroke.Thickness = 1
ignoreStroke.Parent = ignoreButton

local resetTicket = 0
copyButton.MouseButton1Click:Connect(function()
    resetTicket += 1
    local currentTicket = resetTicket
    local copied = copyToClipboard(TELEGRAM_URL)
    copyButton.Text = if copied then "Скопировано!" else "Выделите ссылку выше"
    task.delay(2, function()
        if resetTicket == currentTicket and copyButton.Parent then
            copyButton.Text = "Скопировать"
        end
    end)
end)

ignoreButton.MouseButton1Click:Connect(function()
    if env.__LATTE_DEPRECATED_GUI == gui then
        env.__LATTE_DEPRECATED_GUI = nil
    end
    gui:Destroy()
end)
