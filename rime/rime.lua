-- rime.lua
-- Entry point for Rime Lua extensions
-- Exposes space_commit processor and devanagari_phonetic_engine translator

-- Ensure Lua module search path includes both root and lua/ subfolder
local rime_user_dir = (rime_api and rime_api.get_user_data_dir and rime_api.get_user_data_dir()) or ""
if rime_user_dir ~= "" then
    package.path = package.path .. ";" .. rime_user_dir .. "/lua/?.lua;" .. rime_user_dir .. "/?.lua"
end
package.path = package.path .. ";./lua/?.lua;./?.lua"

-- Expose space_commit processor (Single Space Commit + Trailing Space)
local ok, mod = pcall(require, "space_commit")
if not ok then
    ok, mod = pcall(require, "lua.space_commit")
end
if ok then
    space_commit = mod
    smart_undo = mod -- backwards compatibility alias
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
