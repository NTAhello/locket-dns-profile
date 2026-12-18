local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

-- Link Raw của key.json (có thêm cache-buster để tránh bị cache cũ trên CDN)
local KEY_JSON_URL = "https://raw.githubusercontent.com/NTAhello/locket-dns-profile/refs/heads/main/key.json"

local function getUiParent()
    local ok, ui = pcall(function()
        return (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if ok and ui then
        return ui
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function httpGetSafe(url)
    local ok, res = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(res) == "string" and #res > 0 then
        return true, res
    end

    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if req then
        local rOk, rRes = pcall(function()
            return req({ Url = url, Method = "GET" })
        end)
        if rOk and rRes and rRes.Body then
            return true, tostring(rRes.Body)
        end
    end

    return false, tostring(res)
end

-- Chuẩn hóa "2026-12-25" hoặc "31/12/2026" -> số YYYYMMDD để so sánh
local function parseDateToNumber(dateStr)
    if type(dateStr) ~= "string" then
        return nil
    end
    local y, m, d = dateStr:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if y then
        return tonumber(y .. m .. d)
    end
    d, m, y = dateStr:match("^(%d%d)/(%d%d)/(%d%d%d%d)$")
    if y then
        return tonumber(y .. m .. d)
    end
    return nil
end

local function getTodayNumber()
    local ok, dt = pcall(function()
        return os.date("!*t", os.time() + 7 * 3600) -- Giờ VN (UTC+7)
    end)
    if ok and dt then
        return dt.year * 10000 + dt.month * 100 + dt.day
    end
    return nil
end

local function verifyKeyFromGithub(inputKey)
    local sep = KEY_JSON_URL:find("?", 1, true) and "&" or "?"
    local url = KEY_JSON_URL .. sep .. "t=" .. tostring(os.time())

    local ok, body = httpGetSafe(url)
    if not ok or not body then
        return false, nil, "Lỗi tải key.json!"
    end

    local decodedOk, data = pcall(function()
        return HttpService:JSONDecode(body)
    end)
    if not decodedOk or type(data) ~= "table" then
        return false, nil, "JSON không hợp lệ!"
    end

    local expStr = data[inputKey]
    if not expStr then
        return false, nil, "Key không tồn tại!"
    end

    local expNum = parseDateToNumber(expStr)
    local todayNum = getTodayNumber()
    if expNum and todayNum and todayNum > expNum then
        return false, expStr, "Key đã hết hạn!"
    end

    return true, tostring(expStr), "Key hợp lệ!"
end

local parent = getUiParent()
if parent:FindFirstChild("TheAnhRedHub") then
    parent.TheAnhRedHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TheAnhRedHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = parent

local RED_BORDER = Color3.fromRGB(225, 38, 48)
local BG_BLACK = Color3.fromRGB(10, 10, 12)
local BTN_OFF = Color3.fromRGB(224, 52, 62)
local BTN_ON = Color3.fromRGB(16, 176, 118)

local function addStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or RED_BORDER
    s.Thickness = thickness or 2
    s.ApplyStrokeMode = Enum.StrokeMode.Border
    s.Parent = obj
end

local ReopenBtn = Instance.new("TextButton")
ReopenBtn.Size = UDim2.new(0, 96, 0, 32)
ReopenBtn.Position = UDim2.new(0, 14, 0.5, -16)
ReopenBtn.BackgroundColor3 = BG_BLACK
ReopenBtn.Text = "MỞ MENU"
ReopenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ReopenBtn.Font = Enum.Font.GothamBold
ReopenBtn.TextSize = 12
ReopenBtn.Visible = false
ReopenBtn.Active = true
ReopenBtn.Draggable = true
ReopenBtn.Parent = ScreenGui
Instance.new("UICorner", ReopenBtn).CornerRadius = UDim.new(0, 8)
addStroke(ReopenBtn, RED_BORDER, 2)

local function openMainMenu(expiresText)
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 240, 0, 320)
    MainFrame.Position = UDim2.new(0.5, -120, 0.5, -160)
    MainFrame.BackgroundColor3 = BG_BLACK
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)
    addStroke(MainFrame, RED_BORDER, 2.5)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -16, 0, 30)
    Title.Position = UDim2.new(0, 8, 0, 8)
    Title.BackgroundTransparency = 1
    Title.Text = "THẾ ANH HUB"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBlack
    Title.TextSize = 16
    Title.Parent = MainFrame

    local SubBar = Instance.new("TextLabel")
    SubBar.Size = UDim2.new(1, -16, 0, 22)
    SubBar.Position = UDim2.new(0, 8, 0, 40)
    SubBar.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    SubBar.Text = (expiresText and expiresText ~= "") and ("HSD: " .. expiresText) or "Tính Năng"
    SubBar.TextColor3 = Color3.fromRGB(240, 240, 240)
    SubBar.Font = Enum.Font.GothamBold
    SubBar.TextSize = 11
    SubBar.Parent = MainFrame
    Instance.new("UICorner", SubBar).CornerRadius = UDim.new(0, 4)
    addStroke(SubBar, RED_BORDER, 1)

    local scripts = {
        { Name = "Menu 1: Trapreal Hub", Url = "https://robloxscriptbest.com/script/loader.php?script=trapreal" },
        { Name = "Menu 2: Macro PvP",    Url = "https://raw.githubusercontent.com/zen-hub-macro/macro-pvp/main/MacroPvP.lua" },
        { Name = "Menu 3: Night Hub",    Url = "https://nighthub.site/loader.lua" }
    }

    for i, item in ipairs(scripts) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1, -20, 0, 44)
        Btn.Position = UDim2.new(0, 10, 0, 72 + (i - 1) * 54)
        Btn.BackgroundColor3 = BTN_OFF
        Btn.Text = item.Name .. ": OFF"
        Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        Btn.Font = Enum.Font.GothamBold
        Btn.TextSize = 12
        Btn.Parent = MainFrame
        Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

        local loaded = false
        Btn.MouseButton1Click:Connect(function()
            if loaded then return end
            Btn.Text = "Đang tải..."
            task.spawn(function()
                local ok, code = httpGetSafe(item.Url)
                if not ok then
                    Btn.Text = "Lỗi tải URL!"
                    warn(code)
                    return
                end

                local fn, compileErr = loadstring(code)
                if not fn then
                    Btn.Text = "Lỗi cú pháp!"
                    warn(compileErr)
                    return
                end

                local runOk, runErr = pcall(fn)
                if runOk then
                    loaded = true
                    Btn.BackgroundColor3 = BTN_ON
                    Btn.Text = item.Name .. ": ON"
                else
                    Btn.Text = "Lỗi khi chạy!"
                    warn(runErr)
                end
            end)
        end)
    end

    local HideBtn = Instance.new("TextButton")
    HideBtn.Size = UDim2.new(0.5, -15, 0, 34)
    HideBtn.Position = UDim2.new(0, 10, 1, -62)
    HideBtn.BackgroundColor3 = BG_BLACK
    HideBtn.Text = "ẨN"
    HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    HideBtn.Font = Enum.Font.GothamBold
    HideBtn.TextSize = 12
    HideBtn.Parent = MainFrame
    Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(0, 8)
    addStroke(HideBtn, RED_BORDER, 1.5)

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0.5, -15, 0, 34)
    CloseBtn.Position = UDim2.new(0.5, 5, 1, -62)
    CloseBtn.BackgroundColor3 = BG_BLACK
    CloseBtn.Text = "ĐÓNG"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 12
    CloseBtn.Parent = MainFrame
    Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
    addStroke(CloseBtn, RED_BORDER, 1.5)

    HideBtn.MouseButton1Click:Connect(function()
        MainFrame.Visible = false
        ReopenBtn.Visible = true
    end)

    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    local Credit = Instance.new("TextLabel")
    Credit.Size = UDim2.new(1, -16, 0, 18)
    Credit.Position = UDim2.new(0, 8, 1, -22)
    Credit.BackgroundTransparency = 1
    Credit.Text = "by thế anh"
    Credit.TextColor3 = Color3.fromRGB(185, 185, 195)
    Credit.Font = Enum.Font.GothamMedium
    Credit.TextSize = 11
    Credit.Parent = MainFrame
end

ReopenBtn.MouseButton1Click:Connect(function()
    local main = ScreenGui:FindFirstChild("MainFrame")
    if main and main:IsA("Frame") then
        main.Visible = true
        ReopenBtn.Visible = false
    end
end)

local KeyFrame = Instance.new("Frame")
KeyFrame.Size = UDim2.new(0, 240, 0, 195)
KeyFrame.Position = UDim2.new(0.5, -120, 0.5, -97)
KeyFrame.BackgroundColor3 = BG_BLACK
KeyFrame.BorderSizePixel = 0
KeyFrame.Active = true
KeyFrame.Draggable = true
KeyFrame.Parent = ScreenGui
Instance.new("UICorner", KeyFrame).CornerRadius = UDim.new(0, 14)
addStroke(KeyFrame, RED_BORDER, 2.5)

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Size = UDim2.new(1, -16, 0, 32)
KeyTitle.Position = UDim2.new(0, 8, 0, 8)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "NHẬP KEY"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.Font = Enum.Font.GothamBlack
KeyTitle.TextSize = 15
KeyTitle.Parent = KeyFrame

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -20, 0, 36)
KeyBox.Position = UDim2.new(0, 10, 0, 46)
KeyBox.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
KeyBox.PlaceholderText = "Dán key vào đây..."
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.Font = Enum.Font.Gotham
KeyBox.TextSize = 12
KeyBox.ClearTextOnFocus = false
KeyBox.Parent = KeyFrame
Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 6)
addStroke(KeyBox, RED_BORDER, 1)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 10, 0, 86)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextColor3 = Color3.fromRGB(255, 110, 110)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.Parent = KeyFrame

local VerifyBtn = Instance.new("TextButton")
VerifyBtn.Size = UDim2.new(1, -20, 0, 36)
VerifyBtn.Position = UDim2.new(0, 10, 0, 112)
VerifyBtn.BackgroundColor3 = BTN_ON
VerifyBtn.Text = "XÁC NHẬN KEY"
VerifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
VerifyBtn.Font = Enum.Font.GothamBold
VerifyBtn.TextSize = 13
VerifyBtn.Parent = KeyFrame
Instance.new("UICorner", VerifyBtn).CornerRadius = UDim.new(0, 6)

local KeyCredit = Instance.new("TextLabel")
KeyCredit.Size = UDim2.new(1, -16, 0, 18)
KeyCredit.Position = UDim2.new(0, 8, 1, -24)
KeyCredit.BackgroundTransparency = 1
KeyCredit.Text = "by thế anh"
KeyCredit.TextColor3 = Color3.fromRGB(185, 185, 195)
KeyCredit.Font = Enum.Font.GothamMedium
KeyCredit.TextSize = 11
KeyCredit.Parent = KeyFrame

VerifyBtn.MouseButton1Click:Connect(function()
    local inputKey = KeyBox.Text:gsub("%s+", "")
    if inputKey == "" then
        StatusLabel.Text = "Bạn chưa nhập key!"
        return
    end

    StatusLabel.Text = "Đang kiểm tra..."
    local ok, expStr, msg = verifyKeyFromGithub(inputKey)
    if ok then
        KeyFrame:Destroy()
        openMainMenu(expStr)
    else
        StatusLabel.Text = msg
    end
end)
