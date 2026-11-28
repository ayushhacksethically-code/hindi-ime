-- test_smart_undo.lua
-- Backward compatibility test runner for smart_undo -> space_commit transition

package.path = package.path .. ";./rime/lua/?.lua;./rime/?.lua;./tests/?.lua"

print("==========================================================")
print("  Running smart_undo (Deprecated alias) Compatibility Test")
print("==========================================================")

-- Verify that require("smart_undo") resolves cleanly to space_commit
local smart_undo = require("smart_undo")
assert(type(smart_undo) == "function", "smart_undo module must export a callable processor")

-- Execute comprehensive test suite for space_commit
dofile("tests/test_space_commit.lua")

print("✅ smart_undo backward-compatibility verification complete.")
