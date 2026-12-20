-- test_lua_phonetic_engine.lua
-- Unit test suite for devanagari_phonetic_engine.lua (Rime Lua Translator)
-- Verifies T01 through T42 specification parity with the core Nim engine.

package.path = package.path .. ";./rime/lua/?.lua;./rime/?.lua"
local eng = require("devanagari_phonetic_engine")

local cases = {
  {"T01", "a", "अ", "Start-of-word independent short vowel"},
  {"T02", "aa", "आ", "Longest-match independent vowel"},
  {"T03", "a\x27i", "अइ", "Apostrophe separator breaks diphthong merge"},
  {"T04", "ai", "ऐ", "Diphthong independent vowel"},
  {"T05", "ka", "क", "Inherent vowel a closes open consonant"},
  {"T06", "kaa", "का", "Matra aa in Context B"},
  {"T07", "ki", "कि", "Short i matra in Context B"},
  {"T08", "kii", "की", "Long ii matra"},
  {"T09", "kee", "की", "Optional ee alias for ii"},
  {"T10", "ku", "कु", "Short u matra"},
  {"T11", "kuu", "कू", "Long uu matra"},
  {"T12", "krri", "कृ", "Vocalic rri matra"},
  {"T13", "rri", "ऋ", "Independent vocalic rri"},
  {"T14", "ke", "के", "Single e matra"},
  {"T15", "kai", "कै", "Diphthong ai matra"},
  {"T16", "ko", "को", "Single o matra"},
  {"T17", "kau", "कौ", "Diphthong au matra"},
  {"T18", "k\x27h", "क्ह", "Apostrophe breaks kh digraph into क्ह"},
  {"T19", "kh", "ख", "Aspirated velar digraph"},
  {"T20", "gyaan", "ग्यान", "gy produces regular ग्य (not ज्ञ)"},
  {"T21", "jnyaan", "ज्ञान", "jny strictly produces ज्ञ"},
  {"T22", "ksha", "क्ष", "Classical ligature क्ष"},
  {"T23", "shrii", "श्री", "Classical ligature श्र with matra ii"},
  {"T24", "dharm", "धर्म", "Reph automatically formed before consonant"},
  {"T25", "kram", "क्रम", "Paden automatically formed after consonant"},
  {"T26", ".trak", "ट्रक", "Chhatra paden on retroflex consonant"},
  {"T27", ".d.ok.tar", "डॉक्टर", "English loanword with retroflex .d, .o matra, and retroflex .t"},
  {"T28", "namaste", "नमस्ते", "Medial conjunct formed without vowels"},
  {"T29", "bhaagya", "भाग्य", "Medial conjunct gy"},
  {"T30", "krri.s.n", "कृष्ण", "Retroflex n (.n) preceded by retroflex s (.s)"},
  {"T31", "pa.mkh", "पंख", "Anusvara .m attached to open consonant"},
  {"T32", "aa;mkh", "आँख", "Candrabindu ;m on independent vowel aa"},
  {"T33", "du;kh", "दुःख", "Medial visarga ; before consonant"},
  {"T34", "kx", "क्", "Explicit halant x closes without joining"},
  {"T35", "yah sundar hai.", "यह सुन्दर है।", "Purna Virama . at sentence end"},
  {"T36", "kx;nsh", "क्\xE2\x80\x8Cश", "Unicode 17.0 ZWNJ ;n prevents conjunct ligature"},
  {"T37", "kx;jsh", "क्\xE2\x80\x8Dश", "Unicode 17.0 ZWJ ;j forces half-consonant form"},
  {"T38", "rx;jya", "र्\xE2\x80\x8Dय", "Unicode 17.0 Eyelash-RA with ZWJ ;j"},
  {"T39", "psya", "प्स्य", "Unicode 17.0 canonical multi-consonant cluster"},
  {"T40", "strya", "स्त्र्य", "Unicode 17.0 complex 3-consonant cluster"},
  {"T41", "raa.s.tr", "राष्ट्र", "Chhatra-paden retroflex compound"},
  {"T42", ".rr", "ऱ", "Devanagari letter RRA U+0931"},
  {"T43", ";ng", "ङ", "Velar nasal ;ng produces ङ (not ZWNJ + ग)"},
  {"T44", ";ny", "ञ", "Palatal nasal ;ny produces ञ (not ZWNJ + य)"}
}

print("==========================================================")
print("  RIME LUA PHONETIC ENGINE SPECIFICATION VERIFICATION     ")
print("  Standard Test Suite (T01 - T42)                         ")
print("==========================================================")

local passed, failed = 0, 0
for _, tc in ipairs(cases) do
    local id, input, expected, desc = tc[1], tc[2], tc[3], tc[4]
    local actual, unmapped = eng.transliterate(input)
    if actual == expected then
        passed = passed + 1
        print(string.format("[PASS] %-5s %-18s -> %s", id, input, actual))
    else
        failed = failed + 1
        print(string.format("[FAIL] %-5s %-18s -> Got: '%s' | Expected: '%s' (%s)", id, input, actual, expected, desc))
    end
end

print("----------------------------------------------------------")
print(string.format("Total Tests: %d", #cases))
print(string.format("Passed:      %d", passed))
print(string.format("Failed:      %d", failed))
local pct = (passed / #cases) * 100
print(string.format("Accuracy:    %.2f%%", pct))
print("==========================================================")

if failed > 0 then
    error("Some tests in test_lua_phonetic_engine.lua failed!")
end
