-- test_space_commit.lua
-- Unit test suite for space_commit Rime Lua processor logic

package.path = package.path .. ";./rime/lua/?.lua;./rime/?.lua"
local space_commit = require("space_commit")

local kAccepted = 1
local kNoop = 2

-- Mock KeyEvent
local function create_key_event(name, is_release, ctrl, alt, super)
    return {
        repr = function() return name end,
        release = function() return is_release or false end,
        ctrl = function() return ctrl or false end,
        alt = function() return alt or false end,
        super = function() return super or false end
    }
end

-- Mock Candidate
local function create_candidate(text)
    return { text = text }
end

-- Mock Engine & Context with context:commit() support
local function create_mock_env(initial_input, candidate_text, has_context_commit)
    if has_context_commit == nil then has_context_commit = true end
    local committed_texts = {}
    local context_commit_called = false

    local context = {
        input = initial_input or "",
        _has_menu = (candidate_text ~= nil),
        _candidate = candidate_text and create_candidate(candidate_text) or nil,
        has_menu = function(self) return self._has_menu end,
        get_selected_candidate = function(self) return self._candidate end,
        clear = function(self)
            self.input = ""
            self._has_menu = false
            self._candidate = nil
        end,
        is_composing = function(self) return #self.input > 0 end
    }

    if has_context_commit then
        context.commit = function(self)
            context_commit_called = true
            if self._candidate then
                table.insert(committed_texts, self._candidate.text)
            end
            self:clear()
            return true
        end
    end

    local engine = {
        context = context,
        commit_text = function(self, text)
            table.insert(committed_texts, text)
        end
    }

    local env = {
        engine = engine,
        committed_texts = committed_texts,
        was_context_commit_called = function() return context_commit_called end
    }
    return env
end

print("==========================================================")
print("  RIME LUA PROCESSOR: space_commit UNIT TEST SUITE        ")
print("==========================================================")

local passed, failed = 0, 0
local function assert_test(condition, test_name, err_msg)
    if condition then
        passed = passed + 1
        print(string.format("[PASS] %s", test_name))
    else
        failed = failed + 1
        print(string.format("[FAIL] %s: %s", test_name, tostring(err_msg)))
    end
end

-- Test 1: Space on active menu commits candidate via context:commit() and adds trailing space
do
    local env = create_mock_env("namaste", "नमस्ते", true)
    local space_key = create_key_event("space")
    local res = space_commit(space_key, env)

    assert_test(res == kAccepted, "Test 1A", "Space should be accepted")
    assert_test(env.was_context_commit_called(), "Test 1B", "context:commit() must be invoked for dictionary learning")
    assert_test(#env.committed_texts == 2, "Test 1C", "Expected 2 commit events (candidate + space)")
    assert_test(env.committed_texts[1] == "नमस्ते", "Test 1D", "Candidate text should match")
    assert_test(env.committed_texts[2] == " ", "Test 1E", "Trailing space should be committed")
    assert_test(env.engine.context.input == "", "Test 1F", "Context should be cleared after commit")
end

-- Test 2: Fallback when context:commit() is unavailable
do
    local env = create_mock_env("bhaarat", "भारत", false)
    local space_key = create_key_event("space")
    local res = space_commit(space_key, env)

    assert_test(res == kAccepted, "Test 2A", "Space should be accepted in fallback mode")
    assert_test(#env.committed_texts == 2, "Test 2B", "Expected 2 commit events via fallback")
    assert_test(env.committed_texts[1] == "भारत", "Test 2C", "Fallback committed candidate")
    assert_test(env.committed_texts[2] == " ", "Test 2D", "Fallback committed trailing space")
    assert_test(env.engine.context.input == "", "Test 2E", "Context cleared in fallback")
end

-- Test 3: Space when NO menu is active returns kNoop
do
    local env = create_mock_env("", nil, true)
    local space_key = create_key_event("space")
    local res = space_commit(space_key, env)

    assert_test(res == kNoop, "Test 3", "Space without active menu must return kNoop")
    assert_test(#env.committed_texts == 0, "Test 3 Commit Check", "No text should be committed")
end

-- Test 4: Space when get_selected_candidate() returns nil returns kNoop
do
    local env = create_mock_env("k", nil, true)
    env.engine.context._has_menu = true -- menu flag true, but no candidate object
    local space_key = create_key_event("space")
    local res = space_commit(space_key, env)

    assert_test(res == kNoop, "Test 4", "Space with nil candidate must return kNoop")
end

-- Test 5: BackSpace is passed through untouched (kNoop) to host application
do
    local env = create_mock_env("namaste", "नमस्ते", true)
    local bs_key = create_key_event("BackSpace")
    local res = space_commit(bs_key, env)

    assert_test(res == kNoop, "Test 5", "BackSpace must return kNoop so OS/editor handles it naturally")
    assert_test(#env.committed_texts == 0, "Test 5 Commit Check", "No commit on BackSpace")
end

-- Test 6: Alphanumeric and other regular keys are passed through untouched (kNoop)
do
    local env = create_mock_env("namaste", "नमस्ते", true)
    local keys = {"a", "Return", "1", "Tab", "Escape", "period"}
    local all_noop = true
    for _, k in ipairs(keys) do
        local res = space_commit(create_key_event(k), env)
        if res ~= kNoop then all_noop = false end
    end
    assert_test(all_noop, "Test 6", "All regular keys must return kNoop")
end

-- Test 7: Modifiers (Ctrl+Space, Alt+Space, Super+Space) are ignored safely
do
    local env = create_mock_env("namaste", "नमस्ते", true)
    local ctrl_space = create_key_event("space", false, true, false, false)
    local alt_space  = create_key_event("space", false, false, true, false)
    local sup_space  = create_key_event("space", false, false, false, true)

    assert_test(space_commit(ctrl_space, env) == kNoop, "Test 7A", "Ctrl+Space returns kNoop")
    assert_test(space_commit(alt_space, env) == kNoop, "Test 7B", "Alt+Space returns kNoop")
    assert_test(space_commit(sup_space, env) == kNoop, "Test 7C", "Super+Space returns kNoop")
end

-- Test 8: Key release events are ignored
do
    local env = create_mock_env("namaste", "नमस्ते", true)
    local release_space = create_key_event("space", true)
    local res = space_commit(release_space, env)
    assert_test(res == kNoop, "Test 8", "Key release must return kNoop")
end

-- Test 9: Fault-tolerance / exception handling
do
    local bad_env = {
        engine = {
            context = {
                has_menu = function() error("Simulated Context Error") end
            }
        }
    }
    local ok, res = pcall(space_commit, create_key_event("space"), bad_env)
    assert_test(ok and res == kNoop, "Test 9", "Exceptions inside processor safely caught via pcall and return kNoop")
end

print("----------------------------------------------------------")
print(string.format("Total: %d, Passed: %d, Failed: %d", passed + failed, passed, failed))
print("==========================================================")

if failed > 0 then
    error("Some tests in test_space_commit.lua failed!")
end
