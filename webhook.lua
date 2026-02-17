local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- 🛠️ ตั้งค่า Webhook
local WEBHOOK_URL = "https://discord.com/api/webhooks/1473235272509427805/DJCv7YOyiLXONBPjw0wreKLEhZZuH1OBTv4K2WFQ7ndnTIbhQGHcJeqTUtyWXyuXp_lo"
local REPORT_INTERVAL = 1800 -- 30 นาที (หน่วยเป็นวินาที)

-- 🔥 เปลี่ยนชื่อตัวหนังสือได้ตรงนี้! 🔥
local TOKEN_NAME = "เงิน"
local LEVEL_NAME = "เลเวล"
local HEARTS_NAME = "โทเค็น"

local TOKEN_ATTR = "Tokens"
local LEVEL_ATTR = "Level"
local HEARTS_ATTR = "AccumulatedTickets"

task.wait(4)

local initial_tokens = player:GetAttribute(TOKEN_ATTR) or 0
local initial_hearts = player:GetAttribute(HEARTS_ATTR) or 0

-- Function สำหรับส่ง Webhook
local function sendWebhook(isFirstTime)
    local current_tokens = player:GetAttribute(TOKEN_ATTR) or 0
    local current_level = player:GetAttribute(LEVEL_ATTR) or 0
    local current_hearts = player:GetAttribute(HEARTS_ATTR) or 0
    
    local farmed_tokens = current_tokens - initial_tokens
    local farmed_hearts = current_hearts - initial_hearts

    local title = isFirstTime and "🚀 เริ่มต้นการทำงาน (Script Started)" or "📊 รายงานสถานะประจำ 30 นาที"
    local color = isFirstTime and 65280 or 3447003 -- สีเขียวตอนเริ่ม / สีฟ้าตอนรายงาน

    local data = {
        ["embeds"] = {{
            ["title"] = title,
            ["color"] = color,
            ["fields"] = {
                {["name"] = "👤 ผู้เล่น", ["value"] = player.Name, ["inline"] = true},
                {["name"] = "🎮 " .. LEVEL_NAME, ["value"] = tostring(current_level), ["inline"] = true},
                {["name"] = "💰 " .. TOKEN_NAME, ["value"] = current_tokens .. " (เพิ่มขึ้น: " .. farmed_tokens .. ")", ["inline"] = false},
                {["name"] = "❤️ " .. HEARTS_NAME, ["value"] = current_hearts .. " (เพิ่มขึ้น: " .. farmed_hearts .. ")", ["inline"] = false}
            },
            ["footer"] = {["text"] = "Evade Stat Tracker • " .. os.date("%X")},
            ["timestamp"] = DateTime.now():ToIsoDate()
        }}
    }

    local jsonData = HttpService:JSONEncode(data)
    
    -- ใช้ request สำหรับ Executor ส่วนใหญ่
    local success, err = pcall(function()
        (syn and syn.request or http_request or request or HttpService.PostAsync)({
            Url = WEBHOOK_URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = jsonData
        })
    end)

    if not success then
        warn("❌ ส่ง Webhook ไม่สำเร็จ: " .. tostring(err))
    else
        print("✅ ส่ง Webhook เรียบร้อยแล้ว!")
    end
end

-- --- สร้าง UI เหมือนเดิม ---
local pg = player:WaitForChild("PlayerGui", 8)
if not pg then warn("ไม่เจอ PlayerGui!") return end

local sg = Instance.new("ScreenGui")
sg.Name = "MinimalDisplay"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.Parent = pg

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.5, 0, 0.35, 0)
frame.Position = UDim2.new(0.25, 0, 0.3, 0)
frame.BackgroundTransparency = 1
frame.Parent = sg

local tokensTxt = Instance.new("TextLabel")
tokensTxt.Size = UDim2.new(1, 0, 0.33, 0)
tokensTxt.BackgroundTransparency = 1
tokensTxt.TextColor3 = Color3.fromRGB(255, 215, 0)
tokensTxt.TextScaled = true
tokensTxt.Font = Enum.Font.GothamBold
tokensTxt.Parent = frame

local levelTxt = Instance.new("TextLabel")
levelTxt.Size = UDim2.new(1, 0, 0.33, 0)
levelTxt.Position = UDim2.new(0, 0, 0.33, 0)
levelTxt.BackgroundTransparency = 1
levelTxt.TextColor3 = Color3.fromRGB(100, 255, 180)
levelTxt.TextScaled = true
levelTxt.Font = Enum.Font.GothamBold
levelTxt.Parent = frame

local heartsTxt = Instance.new("TextLabel")
heartsTxt.Size = UDim2.new(1, 0, 0.33, 0)
heartsTxt.Position = UDim2.new(0, 0, 0.66, 0)
heartsTxt.BackgroundTransparency = 1
heartsTxt.TextColor3 = Color3.fromRGB(139, 69, 19)
heartsTxt.TextScaled = true
heartsTxt.Font = Enum.Font.GothamBold
heartsTxt.Parent = frame

local function updateUI()
    local current_tokens = player:GetAttribute(TOKEN_ATTR) or 0
    local farmed_tokens = current_tokens - initial_tokens
    tokensTxt.Text = TOKEN_NAME .. ": " .. current_tokens .. " (+" .. farmed_tokens .. ")"
    
    local lvl = player:GetAttribute(LEVEL_ATTR)
    levelTxt.Text = LEVEL_NAME .. ": " .. (lvl and tostring(lvl) or "--")
    
    local hearts = player:GetAttribute(HEARTS_ATTR) or 0
    local farmed_hearts = hearts - initial_hearts
    heartsTxt.Text = HEARTS_NAME .. ": " .. hearts .. " (+" .. farmed_hearts .. ")"
end

-- Loop สำหรับอัปเดต UI และ Webhook
updateUI()
sendWebhook(true) -- ส่งครั้งแรกทันทีที่รัน

local lastUIUpdate = tick()
local lastWebhookUpdate = tick()

RunService.Heartbeat:Connect(function()
    local now = tick()
    
    -- อัปเดต UI ทุก 0.5 วินาที
    if now - lastUIUpdate >= 0.5 then
        updateUI()
        lastUIUpdate = now
    end
    
    -- ส่ง Webhook ทุก 30 นาที
    if now - lastWebhookUpdate >= REPORT_INTERVAL then
        sendWebhook(false)
        lastWebhookUpdate = now
    end
end)

print("✅ Tracker & Webhook Loaded!")
