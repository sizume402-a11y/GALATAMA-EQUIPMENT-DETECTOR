-- GALATAMA Equipment Detector — visible client diagnostic
-- Reads only objects replicated and visible to this client.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local PREFIX = "[GALATAMA-EQUIPMENT]"
local INTERVAL = 5

local function log(message)
    print(PREFIX .. " " .. tostring(message))
end

local function makeGui()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not playerGui then
        warn(PREFIX .. " PlayerGui tidak ditemukan.")
        return nil
    end
    local old = playerGui:FindFirstChild("GalatamaEquipmentDiagnostic")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "GalatamaEquipmentDiagnostic"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 9999
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(390, 150)
    panel.Position = UDim2.new(0, 18, 0, 100)
    panel.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(40, 190, 160)
    stroke.Thickness = 1.5
    stroke.Parent = panel

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(14, 10)
    title.Size = UDim2.new(1, -28, 0, 25)
    title.Font = Enum.Font.GothamBold
    title.Text = "GALATAMA • EQUIPMENT DIAGNOSTIC"
    title.TextColor3 = Color3.fromRGB(80, 230, 190)
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local body = Instance.new("TextLabel")
    body.Name = "Status"
    body.BackgroundTransparency = 1
    body.Position = UDim2.fromOffset(14, 42)
    body.Size = UDim2.new(1, -28, 1, -52)
    body.Font = Enum.Font.Code
    body.Text = "Memulai pemeriksaan..."
    body.TextColor3 = Color3.fromRGB(235, 240, 245)
    body.TextSize = 12
    body.TextWrapped = true
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.TextYAlignment = Enum.TextYAlignment.Top
    body.Parent = panel

    return body
end

local statusLabel = makeGui()
if not statusLabel then
    log("GAGAL: GUI diagnostik tidak dapat dibuat.")
    return
end

local function readVisibleEquipment(character)
    local tools, nameMatches = {}, {}
    if not character then return tools, nameMatches end

    local ok, descendants = pcall(function()
        return character:GetDescendants()
    end)
    if not ok then return tools, nameMatches end

    -- Cari Tool berdasarkan ClassName DAN nama objek yang terlihat.
    -- Ini tetap terbatas pada karakter yang direplikasi ke client.
    local keywords = {
        "rod", "fishing", "pet", "ability", "reel", "bait",
        "spear", "staff", "wand", "equipment", "tool"
    }

    for _, obj in ipairs(descendants) do
        if obj:IsA("Tool") then
            table.insert(tools, obj.Name)
        end

        local lowerName = string.lower(obj.Name)
        local matched = false
        for _, keyword in ipairs(keywords) do
            if string.find(lowerName, keyword, 1, true) then
                matched = true
                break
            end
        end

        if matched and not obj:IsA("Tool") then
            table.insert(nameMatches, obj.Name .. " [" .. obj.ClassName .. "]")
        end
    end
    return tools, nameMatches
end


-- Additional replicated-data diagnostics:
-- Inspect player/character attributes and ValueBase objects with equipment-like names.
local function collectReplicatedMetadata(player)
    local results = {}
    local keywords = {"rod", "fishing", "pet", "ability", "equip", "bait", "reel", "tool", "item"}
    local function relevant(name)
        local n = string.lower(tostring(name))
        for _, keyword in ipairs(keywords) do
            if string.find(n, keyword, 1, true) then return true end
        end
        return false
    end
    local function add(text)
        if #results < 18 then table.insert(results, text) end
    end
    local function inspect(instance, label)
        if not instance then return end
        local ok, attrs = pcall(function() return instance:GetAttributes() end)
        if ok then
            for name, value in pairs(attrs) do
                if relevant(name) then
                    add(label .. " attribute " .. name .. "=" .. tostring(value))
                end
            end
        end
        local okChildren, descendants = pcall(function() return instance:GetDescendants() end)
        if okChildren then
            for _, obj in ipairs(descendants) do
                if relevant(obj.Name) then
                    local detail = label .. " " .. obj:GetFullName() .. " [" .. obj.ClassName .. "]"
                    if obj:IsA("ValueBase") then
                        pcall(function() detail = detail .. "=" .. tostring(obj.Value) end)
                    end
                    add(detail)
                end
                local attrOk, childAttrs = pcall(function() return obj:GetAttributes() end)
                if attrOk then
                    for name, value in pairs(childAttrs) do
                        if relevant(name) then
                            add(label .. " " .. obj:GetFullName() .. " attribute " .. name .. "=" .. tostring(value))
                        end
                    end
                end
            end
        end
    end
    inspect(player, "PLAYER")
    inspect(player.Character, "CHARACTER")
    return results
end

local function scan()
    local list = Players:GetPlayers()
    local lines = {}
    local totalTools = 0
    for _, player in ipairs(list) do
        local tools, nameMatches = readVisibleEquipment(player.Character)
        local metadata = collectReplicatedMetadata(player)
        totalTools = totalTools + #tools
        local display = player.DisplayName
        local toolText = (#tools > 0) and table.concat(tools, ", ") or "Tool tidak terlihat"
        if #nameMatches > 0 then
            toolText = toolText .. " | Nama cocok: " .. table.concat(nameMatches, ", ")
        end
        if #metadata > 0 then
            toolText = toolText .. " | DATA: " .. table.concat(metadata, " ; ")
        end
        table.insert(lines, display .. " (@" .. player.Name .. "): " .. toolText)
    end
    local header = "STATUS: AKTIF\nPemain terlihat: " .. #list .. " | Tool terlihat: " .. totalTools
    statusLabel.Text = header .. "\n\n" .. table.concat(lines, "\n")
    log(header)
    local payload = { timestamp = os.time(), players = {} }
    for _, player in ipairs(list) do
        table.insert(payload.players, {
            userId = player.UserId,
            username = player.Name,
            displayName = player.DisplayName,
            visibleTools = select(1, readVisibleEquipment(player.Character)),
            visibleNameMatches = select(2, readVisibleEquipment(player.Character)),
            replicatedMetadata = collectReplicatedMetadata(player)
        })
    end
    local ok, json = pcall(function() return HttpService:JSONEncode(payload) end)
    if ok then log("DATA " .. json) end
end

log("Script berhasil dijalankan; panel diagnostik dibuat.")
scan()
task.spawn(function()
    while statusLabel and statusLabel.Parent do
        task.wait(INTERVAL)
        local ok, err = pcall(scan)
        if not ok then
            statusLabel.Text = "STATUS: ERROR\n" .. tostring(err)
            warn(PREFIX .. " " .. tostring(err))
        end
    end
end)
