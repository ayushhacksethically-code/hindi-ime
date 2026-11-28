-- ==============================================================================
-- space_commit.lua
--
-- Rime Lua processor: "Space = commit selected candidate + one trailing space".
--
-- When the candidate menu is open and Space is pressed:
--   1. the selected candidate is committed through Rime's normal commit path
--      (context:commit()), so user dictionary / history learning still happens;
--   2. a single space is then committed;
--   3. Space is swallowed so Rime does not process it a second time.
-- Every other key (BackSpace included) is passed through untouched.
--
-- Place this processor BEFORE `speller` and the editor in the schema's
-- engine/processors list, otherwise it never sees Space.
-- ==============================================================================

local DEBUG = false  -- true: write a debug log to /tmp (records keys, keep it off)

local kAccepted = 1
local kNoop = 2

local function log_debug(msg)
    if not DEBUG then return end
    local f = io.open("/tmp/rime_space_commit.log", "a")
    if f then
        f:write(os.date("%Y-%m-%d %H:%M:%S") .. " [space_commit] " .. tostring(msg) .. "\n")
        f:close()
    end
end

local function space_commit_impl(key_event, env)
    if key_event:release() then
        return kNoop
    end

    -- leave shortcuts alone
    if key_event:ctrl() or key_event:alt() or key_event:super() then
        return kNoop
    end

    if key_event:repr() ~= "space" then
        return kNoop
    end

    local engine = env.engine
    local context = engine.context
    if not context:has_menu() then
        return kNoop
    end

    local cand = context:get_selected_candidate()
    if not cand then
        return kNoop
    end

    if type(context.commit) == "function" then
        -- normal commit path: triggers commit notifiers and dictionary learning
        context:commit()
    else
        -- fallback for builds without Context:commit()
        engine:commit_text(cand.text)
        context:clear()
    end
    engine:commit_text(" ")

    log_debug("committed '" .. tostring(cand.text) .. "' + space")
    return kAccepted
end

local function space_commit(key_event, env)
    local ok, res = pcall(space_commit_impl, key_event, env)
    if ok then
        return res
    end
    log_debug("ERROR: " .. tostring(res))
    return kNoop
end

return space_commit
