# ==============================================================================
# Test Suite for Devanagari Phonetic Engine
# Verifies T01 through T35 from docs/PHONETIC_MAPPING_SPEC.md (§9)
# ==============================================================================

import std/[strutils, terminal]
import ../src/devanagari_phonetic_engine

type
  TestCase = tuple[id: string, input: string, expected: string, desc: string]

const testCases: seq[TestCase] = @[
  ("T01", "a", "अ", "Start-of-word independent short vowel"),
  ("T02", "aa", "आ", "Longest-match independent vowel"),
  ("T03", "a'i", "अइ", "Apostrophe separator breaks diphthong merge"),
  ("T04", "ai", "ऐ", "Diphthong independent vowel"),
  ("T05", "ka", "क", "Inherent vowel a closes open consonant"),
  ("T06", "kaa", "का", "Matra aa in Context B"),
  ("T07", "ki", "कि", "Short i matra in Context B"),
  ("T08", "kii", "की", "Long ii matra"),
  ("T09", "kee", "की", "Optional ee alias for ii"),
  ("T10", "ku", "कु", "Short u matra"),
  ("T11", "kuu", "कू", "Long uu matra"),
  ("T12", "krri", "कृ", "Vocalic rri matra"),
  ("T13", "rri", "ऋ", "Independent vocalic rri"),
  ("T14", "ke", "के", "Single e matra"),
  ("T15", "kai", "कै", "Diphthong ai matra"),
  ("T16", "ko", "को", "Single o matra"),
  ("T17", "kau", "कौ", "Diphthong au matra"),
  ("T18", "k'h", "क्ह", "Apostrophe breaks kh digraph into क्ह"),
  ("T19", "kh", "ख", "Aspirated velar digraph"),
  ("T20", "gyaan", "ग्यान", "gy produces regular ग्य (not ज्ञ)"),
  ("T21", "jnyaan", "ज्ञान", "jny strictly produces ज्ञ"),
  ("T22", "ksha", "क्ष", "Classical ligature क्ष"),
  ("T23", "shrii", "श्री", "Classical ligature श्र with matra ii"),
  ("T24", "dharm", "धर्म", "Reph automatically formed before consonant"),
  ("T25", "kram", "क्रम", "Paden automatically formed after consonant"),
  ("T26", ".trak", "ट्रक", "Chhatra paden on retroflex consonant"),
  ("T27", ".d.ok.tar", "डॉक्टर", "English loanword with retroflex .d, .o matra, and retroflex .t"),
  ("T28", "namaste", "नमस्ते", "Medial conjunct formed without vowels"),
  ("T29", "bhaagya", "भाग्य", "Medial conjunct gy"),
  ("T30", "krri.s.n", "कृष्ण", "Retroflex n (.n) preceded by retroflex s (.s)"),
  ("T31", "pa.mkh", "पंख", "Anusvara .m attached to open consonant"),
  ("T32", "aa;mkh", "आँख", "Candrabindu ;m on independent vowel aa"),
  ("T33", "du;kh", "दुःख", "Medial visarga ; before consonant"),
  ("T34", "kx", "क्", "Explicit halant x closes without joining"),
  ("T35", "yah sundar hai.", "यह सुन्दर है।", "Purna Virama . at sentence end"),
  ("T36", "kx;nsh", "क्‌श", "Unicode 17.0 ZWNJ ;n prevents conjunct ligature (R13)"),
  ("T37", "kx;jsh", "क्‍श", "Unicode 17.0 ZWJ ;j forces half-consonant form (R14)"),
  ("T38", "rx;jya", "र्‍य", "Unicode 17.0 Eyelash-RA with ZWJ ;j (R5a)"),
  ("T39", "psya", "प्स्य", "Unicode 17.0 canonical multi-consonant cluster (Fig 12-3)"),
  ("T40", "strya", "स्त्र्य", "Unicode 17.0 complex 3-consonant cluster (R12/Table 12-5)"),
  ("T41", "raa.s.tr", "राष्ट्र", "Chhatra-paden retroflex compound"),
  ("T42", ".rr", "ऱ", "Devanagari letter RRA U+0931")
]

proc runTests(): bool =
  echo "=========================================================="
  echo "  DEVANAGARI PHONETIC ENGINE SPECIFICATION VERIFICATION   "
  echo "  Standard Test Suite (T01 - T35)                         "
  echo "=========================================================="
  
  var passed = 0
  var failed = 0

  for tc in testCases:
    var engine = initPhoneticEngine()
    let actual = engine.transliterate(tc.input)
    if actual == tc.expected:
      inc passed
      styledEcho(styleBright, fgGreen, "[PASS] ", fgWhite, alignLeft(tc.id, 5), " ", alignLeft(tc.input, 18), " -> ", actual)
    else:
      inc failed
      styledEcho(styleBright, fgRed, "[FAIL] ", fgWhite, alignLeft(tc.id, 5), " ", alignLeft(tc.input, 18), " -> Got: '", actual, "' | Expected: '", tc.expected, "' (", tc.desc, ")")

  echo "----------------------------------------------------------"
  echo "Total Tests: ", testCases.len
  echo "Passed:      ", passed
  echo "Failed:      ", failed
  let pct = (passed.float / testCases.len.float) * 100.0
  echo "Accuracy:    ", formatFloat(pct, ffDecimal, 2), "%"
  echo "=========================================================="

  return failed == 0

when isMainModule:
  let ok = runTests()
  if not ok:
    quit(1)
