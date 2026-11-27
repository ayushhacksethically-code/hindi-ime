-- rime.lua
-- Entry point for Rime Lua extensions
-- Exposes smart_undo processor to hindi_ai schema

-- Ensure Lua module search path includes both root and lua/ subfolder
local rime_user_dir = (rime_api and rime_api.get_user_data_dir and rime_api.get_user_data_dir()) or ""
if rime_user_dir ~= "" then
    package.path = package.path .. ";" .. rime_user_dir .. "/lua/?.lua;" .. rime_user_dir .. "/?.lua"
end
package.path = package.path .. ";./lua/?.lua;./?.lua"

local ok, mod = pcall(require, "smart_undo")
if ok then
    smart_undo = mod
else
    local ok2, mod2 = pcall(require, "lua.smart_undo")
    if ok2 then
        smart_undo = mod2
    end
end

-- Expose Devanagari Phonetic Engine (Pure Deterministic Abugida translator)
local ok_dev, dev_mod = pcall(require, "devanagari_phonetic_engine")
if ok_dev and dev_mod and dev_mod.translator then
    devanagari_phonetic_engine = dev_mod.translator
else
    local ok_dev2, dev_mod2 = pcall(require, "lua.devanagari_phonetic_engine")
    if ok_dev2 and dev_mod2 and dev_mod2.translator then
        devanagari_phonetic_engine = dev_mod2.translator
    end
end
