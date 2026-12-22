-- GALATAMA Equipment Detector loader
-- Paste/run this loader in the executor. It only runs the public diagnostic script.

local URL = "https://raw.githubusercontent.com/sizume402-a11y/GALATAMA-EQUIPMENT-DETECTOR/main/detector.lua"
local ok, source = pcall(function() return game:HttpGet(URL) end)
if not ok or type(source) ~= "string" or #source == 0 then
    warn("[GALATAMA-EQUIPMENT] Gagal mengambil detector.lua: " .. tostring(source))
    return
end
local compileOk, chunk = pcall(function() return loadstring(source) end)
if not compileOk or type(chunk) ~= "function" then
    warn("[GALATAMA-EQUIPMENT] Gagal memuat script: " .. tostring(chunk))
    return
end
local runOk, runError = pcall(chunk)
if not runOk then
    warn("[GALATAMA-EQUIPMENT] Error saat menjalankan detector: " .. tostring(runError))
end