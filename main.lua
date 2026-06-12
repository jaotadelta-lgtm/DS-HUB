local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

-- 🔗 Discord Webhook ของคุณ
local WebhookUrl = "https://discord.com/api/webhooks/1508440422836473886/QQ2AMM8iUA9xQMNGl2wYsoJOH2IfKp5GccwKt8b-w3A-ylvXu8AS-4W5Q5o0TdNOESjc"

-- ชื่อไฟล์เก็บฐานข้อมูลคีย์ในเครื่องผู้ใช้
local SaveFileName = "CyberKey_SystemData.txt"

-- โหลด Rayfield Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ฟังก์ชันสำหรับส่งข้อมูลการรับคีย์ไปแจ้งเตือนที่ Discord
local function SendToDiscord(title, key, expireText)
    local player = game:GetService("Players").LocalPlayer
    local data = {
        ["embeds"] = {{
            ["title"] = "🔑 " .. title,
            ["description"] = "มีการกดรับคีย์ใหม่จากระบบจัดการในเกม",
            ["color"] = 16711935, -- สีชมพูนีออน Cyberpunk
            ["fields"] = {
                {["name"] = "👤 ชื่อผู้เล่น", ["value"] = player.Name .. " (" .. player.UserId .. ")", ["inline"] = true},
                {["name"] = "🎫 KEY", ["value"] = "`" .. key .. "`", ["inline"] = true},
                {["name"] = "⏳ สถานะ/วันหมดอายุ", ["value"] = expireText, ["inline"] = false}
            },
            ["timestamp"] = DateTime.now():ToIsoDate()
        }}
    }
    
    pcall(function()
        local request = syn and syn.request or http and http.request or http_request or fluxus and fluxus.request or request
        if request then
            request({
                Url = WebhookUrl,
                Method = "POST",
                Headers = {["Content-Type"] = "application/json"},
                Body = HttpService:JSONEncode(data)
            })
        end
    end)
end

-- ฟังก์ชันสุ่มคีย์มั่ว 10 หลัก
local function GenerateRandomKey()
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    local key = ""
    for i = 1, 10 do
        local rand = math.random(1, #chars)
        key = key .. string.sub(chars, rand, rand)
    end
    return key
end

-- ฟังก์ชันบันทึกข้อมูลคีย์ลงเครื่อง
local function SaveLocalKey(key, expireTimestamp, readableExpire)
    local data = {
        ["Key"] = key,
        ["Expire"] = expireTimestamp,
        ["Readable"] = readableExpire
    }
    writefile(SaveFileName, HttpService:JSONEncode(data))
end

-- ฟังก์ชันโหลดคีย์จากเครื่อง
local function LoadLocalKey()
    if isfile(SaveFileName) then
        local success, result = pcall(function()
            return HttpService:JSONDecode(readfile(SaveFileName))
        end)
        if success then return result end
    end
    return nil
end

-- ฟังก์ชันตรวจสอบความถูกต้องและเวลาหมดอายุของคีย์
local function VerifyCurrentKey(enteredKey)
    local localData = LoadLocalKey()
    if not localData then
        return false, "❌ ไม่พบคีย์ในเครื่อง! กรุณากดปุ่มสร้างคีย์ด้านล่างก่อน"
    end
    
    if localData.Key ~= enteredKey then
        return false, "❌ คีย์ไม่ถูกต้อง! หรือระบุคีย์ผิดตัวอักษร"
    end
    
    if localData.Expire == "permanent" then
        return true, "👑 ผ่าน! คีย์ถาวรเปิดใช้งานระบบเรียบร้อย"
    else
        local currentTimestamp = os.time()
        if currentTimestamp <= tonumber(localData.Expire) then
            return true, "⏳ ผ่าน! คีย์ใช้ได้ถึง: " .. localData.Readable
        else
            return false, "🔒 คีย์นี้หมดอายุแล้ว! ต้องกดปุ่มสร้างคีย์ใหม่เพื่อต่ออายุ"
        end
    end
end

-- ====================================================================
-- 🌐 สร้างหน้าต่างหลักเพียงบานเดียว (แก้ไขหัวข้อเป็น DS HUB By Dark Shop)
-- ====================================================================
local Window = Rayfield:CreateWindow({
   Name = "DS HUB By Dark Shop",
   LoadingTitle = "⚡ DS SECURITY INITIALIZING...",
   LoadingSubtitle = "by Dark Shop",
   ConfigurationSaving = { Enabled = false }
})

-- แท็บที่ 1: ระบบจัดการคีย์ (จะโชว์ให้เห็นเป็นอันแรก)
local KeyTab = Window:CreateTab("🔐 ระบบยืนยัน Key", 4483362458)

local InputKeyString = ""

KeyTab:CreateInput({
   Name = "กรอก Key ของคุณที่นี่",
   PlaceholderText = "วางคีย์ 10 หลักที่ได้จากการกดรับปุ่มด้านล่าง...",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
       InputKeyString = Text
   end,
})

local DaysToCreate = 1
KeyTab:CreateInput({
   Name = "ตั้งค่าจำนวนวันใช้งาน (สำหรับคีย์แบบเลือกวัน)",
   PlaceholderText = "พิมพ์ตัวเลขจำนวนวัน เช่น 1, 3, 7",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
       local num = tonumber(Text)
       if num and num > 0 then
           DaysToCreate = num
       end
   end,
})

-- ปุ่มสร้างคีย์ตามจำนวนวัน
KeyTab:CreateButton({
    Name = "⚡ [กดรับคีย์] แบบเลือกจำนวนวัน (ส่งเข้า Discord)",
    Callback = function()
        local newKey = GenerateRandomKey()
        local durationSeconds = DaysToCreate * 24 * 60 * 60
        local expireTimestamp = os.time() + durationSeconds
        local readableExpire = os.date("%d/%m/%Y %X", expireTimestamp)
        
        SaveLocalKey(newKey, expireTimestamp, readableExpire)
        SendToDiscord("สร้างคีย์ใหม่ (แบบระบุเวลา)", newKey, readableExpire .. " (อายุ " .. DaysToCreate .. " วัน)")
        
        setclipboard(newKey)
        Rayfield:Notify({
            Title = "🎉 ส่งข้อมูลคีย์สำเร็จ!",
            Content = "โปรดตรวจสอบคีย์ในดิสคอร์ด หรือติดต่อแอดมินต้า",
            Duration = 6,
            Image = 4483362458
        })
    end
})

-- ปุ่มสร้างคีย์ถาวร
KeyTab:CreateButton({
    Name = "👑 [กดรับคีย์] แบบถาวร (ส่งเข้า Discord)",
    Callback = function()
        local newKey = GenerateRandomKey()
        
        SaveLocalKey(newKey, "permanent", "ไม่มีวันหมดอายุ")
        SendToDiscord("สร้างคีย์ใหม่ (ถาวร)", newKey, "ถาวรไม่มีวันหมดอายุ (Permanent)")
        
        setclipboard(newKey)
        Rayfield:Notify({
            Title = "🎉 ส่งข้อมูลคีย์ถาวรสำเร็จ!",
            Content = "โปรดตรวจสอบคีย์ในดิสคอร์ด หรือติดต่อแอดมินต้า",
            Duration = 6,
            Image = 4483362458
        })
    end
})

-- ====================================================================
-- 🛑 ส่วนสร้างระบบร้านค้าเสกเกมพาส
-- ====================================================================
local function UnlockMainStore(ValidKey)
    -- โหลดแท็บของเล่นเสกเกมพาสขึ้นมาทำงานในหน้าต่างเดิมทันท่วงที
    local StoreTab = Window:CreateTab("🎁 Premium Store", 4483362458)
    
    -- ลูปเบื้องหลังตรวจเช็คคีย์หมดอายุระหว่างเปิดสคริปต์ทิ้งไว้ทุกๆ 30 วินาที
    task.spawn(function()
        while task.wait(30) do
            local isOk, _ = VerifyCurrentKey(ValidKey)
            if not isOk then
                Rayfield:Destroy()
                game:GetService("Players").LocalPlayer:Kick("🔒 คีย์เข้าใช้งานของคุณหมดอายุระหว่างใช้งานแล้ว!")
                break
            end
        end
    end)

    local TargetGamepasses = {
        ["1812841814"] = 3601873420,
        ["1811227847"] = 3601873415,
        ["1811095820"] = 3601873414,
        ["1812679704"] = 3601873418,
        ["1811881878"] = 3601873410,
        ["1811581855"] = 3601876895,
        ["1811335728"] = 3601873417,
        ["1812919751"] = 3601873416,
        ["1812620452"] = 3601873411
    }

    local function ClaimGamepass(gamepassId)
        pcall(function()
            local remote = ReplicatedStorage:FindFirstChild("GameSettings")
                and ReplicatedStorage.GameSettings:FindFirstChild("Events")
                and ReplicatedStorage.GameSettings.Events:FindFirstChild("UpdateData")
            
            if remote then
                remote:FireServer("OwnedGamePass", tostring(gamepassId), true)
                Rayfield:Notify({
                   Title = "✅ Success!",
                   Content = "รับ Gamepass เรียบร้อยแล้ว",
                   Duration = 3,
                   Image = 4483362458,
                })
            else
                Rayfield:Notify({
                   Title = "❌ Error",
                   Content = "ไม่พบ Remote Event สำหรับส่งข้อมูล",
                   Duration = 3,
                   Image = 4483362458,
                })
            end
        end)
    end

    -- เจนปุ่มสินค้าทั้งหมด
    for id, _ in pairs(TargetGamepasses) do
        local Button = StoreTab:CreateButton({
           Name = "กำลังโหลด ID: " .. id,
           Callback = function()
               ClaimGamepass(id)
           end,
        })
        
        task.spawn(function()
            local ok, info = pcall(function()
                return MarketplaceService:GetProductInfo(tonumber(id), Enum.InfoType.GamePass)
            end)
            if ok and info and info.Name then
                Button:Set(info.Name)
            else
                Button:Set("Gamepass " .. id)
            end
        end)
    end
end

-- ปุ่มกดยืนยันคีย์ (เมื่อผ่านจะทำการเปิดแท็บหลัก)
KeyTab:CreateButton({
    Name = "🔓 [ตรวจสอบคีย์] เพื่อเปิดเข้าใช้งานหน้าเสกเกมพาส",
    Callback = function()
        local success, message = VerifyCurrentKey(InputKeyString)
        
        if success then
            Rayfield:Notify({
                Title = "🔓 ACCESS GRANTED",
                Content = message .. " ปลดล็อกแท็บร้านค้าสำเร็จ!",
                Duration = 4,
                Image = 4483362458
            })
            
            -- ปลดล็อกแท็บเสกเกมพาสในหน้าต่างเดิม
            UnlockMainStore(InputKeyString)
        else
            Rayfield:Notify({
                Title = "🔒 ACCESS DENIED",
                Content = message,
                Duration = 5,
                Image = 4483362458
            })
        end
    end
})
