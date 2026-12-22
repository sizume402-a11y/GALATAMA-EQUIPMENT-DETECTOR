-- GALATAMA Equipment Detector — client-visible diagnostic only
-- Scans replicated character descendants; does not access private server data.
-- Output is intended for executor console/log review.

local Players = game:GetService("Players")
local PREFIX = "[GALATAMA-EQUIPMENT]"
local SCAN_INTERVAL = 8
local running = true

local function safeGetAttributes(instance)
    local ok, attrs = pcall(function() return instance:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return {} end
    local clean = {}
    for key, value in pairs(attrs) do
        local kind = typeof(value)
        if kind == "string" or kind == "number" or kind == "boolean" then
            clean[tostring(key)] = value
        end
    end
    return clean
end

local function getVisibleTools(character)
    local tools = {}
    if not character then return tools end
    local ok, descendants = pcall(function() return character:GetDescendants() end)
    if not ok then return tools end
    for _, instance in ipairs(descendants) do
        if instance:IsA("Tool") then
            table.insert(tools, {
                name = instance.Name,
                class = instance.ClassName,
                attributes = safeGetAttributes(instance),
                parent = instance.Parent and instance.Parent.Name or ""
            })
        end
    end
    return tools
end

local function scanPlayer(player)
    local character = player.Character
    return {
        userId = player.UserId,
        username = player.Name,
        displayName = player.DisplayName,
        characterPresent = character ~= nil,
        visibleTools = getVisibleTools(character),
        characterAttributes = character and safeGetAttributes(character) or {}
    }
end

local function emitSnapshot()
    local snapshot = { timestamp = os.time(), players = {} }
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(snapshot.players, scanPlayer(player))
    end
    local ok, encoded = pcall(function()
        return game:GetService("HttpService"):JSONEncode(snapshot)
    end)
    if ok then
        print(PREFIX .. " SNAPSHOT " .. encoded)
    else
        warn(PREFIX .. " Gagal membuat JSON diagnostik.")
    end
end

print(PREFIX .. " mulai. Hanya memeriksa objek yang terlihat oleh client.")
print(PREFIX .. " Pemantauan pemain aktif; interval " .. tostring(SCAN_INTERVAL) .. " detik.")
task.spawn(function()
    while running do
        emitSnapshot()
        task.wait(SCAN_INTERVAL)
    end
end)

-- Hentikan dengan menjalankan: getgenv().GALATAMA_EQUIPMENT_STOP = true
task.spawn(function()
    while running do
        task.wait(1)
        if getgenv and getgenv().GALATAMA_EQUIPMENT_STOP == true then
            running = false
            print(PREFIX .. " dihentikan.")
        end
    end
end)