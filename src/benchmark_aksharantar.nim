import std/[tables, strutils, json, os]
import hindi_live_ime

type
  SourceStats = object
    total: int
    top1: int
    top3: int
    top5: int

proc main() =
  let datasetPath = getEnv("AKSHARANTAR_TEST_JSON", "tests/hin_test_benchmark.txt")
  if not fileExists(datasetPath):
    echo "Error: Test dataset not found at ", datasetPath
    echo "Set AKSHARANTAR_TEST_JSON=/path/to/hin_test.json or run from the repo root with tests/hin_test_benchmark.txt"
    quit(1)

  let params = commandLineParams()
  var customDict = ""
  if params.len > 0 and fileExists(params[0]):
    customDict = params[0]

  echo "=========================================================="
  echo "           HINDI IME ACCURACY BENCHMARK SUITE            "
  echo "=========================================================="
  echo "Dataset: ", datasetPath
  echo "Loading dictionaries into memory..."

  initHindiEngine()

  if customDict.len > 0:
    echo "Overriding Rime dictionary with: ", customDict
    loadRimeDict(customDict)

  echo "Dictionary loaded. Running benchmark..."
  echo "----------------------------------------------------------"

  var overallStats = SourceStats()
  var sourceMap = initTable[string, SourceStats]()

  var lineNum = 0
  for line in lines(datasetPath):
    inc lineNum
    let trimmed = line.strip()
    if trimmed.len == 0 or trimmed.startsWith("#"): continue

    var eng = ""
    var expected = ""
    var src = "Aksharantar"

    if trimmed.startsWith("{"):
      let node = parseJson(trimmed)
      eng = node["english word"].getStr().strip().toLowerAscii()
      expected = node["native word"].getStr().strip()
      src = node.getOrDefault("source").getStr("Unknown")
    elif '|' in trimmed:
      let parts = trimmed.split('|', maxsplit = 1)
      eng = parts[0].strip().toLowerAscii()
      expected = parts[1].strip()
    else:
      continue

    if eng.len == 0 or expected.len == 0: continue

    if not sourceMap.hasKey(src):
      sourceMap[src] = SourceStats()

    var srcStat = sourceMap[src]

    inc overallStats.total
    inc srcStat.total

    let cands = getPhoneticCandidates(eng)

    var matchedRank = 0
    for idx, cand in cands:
      if cand == expected:
        matchedRank = idx + 1
        break

    if matchedRank == 1:
      inc overallStats.top1
      inc srcStat.top1
    if matchedRank >= 1 and matchedRank <= 3:
      inc overallStats.top3
      inc srcStat.top3
    if matchedRank >= 1 and matchedRank <= 5:
      inc overallStats.top5
      inc srcStat.top5

    sourceMap[src] = srcStat

    if lineNum mod 2000 == 0:
      echo "Processed ", lineNum, " words..."

  if overallStats.total == 0:
    echo "Error: No valid test pairs found in ", datasetPath
    quit(1)

  echo "----------------------------------------------------------"
  echo "                      RESULTS SUMMARY                     "
  echo "----------------------------------------------------------"
  echo alignLeft("Category", 15), alignLeft("Total", 10), alignLeft("Top-1 Acc", 14), alignLeft("Top-3 Acc", 14), alignLeft("Top-5 Acc", 14)
  echo "----------------------------------------------------------"

  for src, stat in sourceMap:
    let top1Pct = (stat.top1.float / stat.total.float) * 100.0
    let top3Pct = (stat.top3.float / stat.total.float) * 100.0
    let top5Pct = (stat.top5.float / stat.total.float) * 100.0
    echo alignLeft(src, 15),
         alignLeft($stat.total, 10),
         alignLeft(formatFloat(top1Pct, ffDecimal, 2) & "%", 14),
         alignLeft(formatFloat(top3Pct, ffDecimal, 2) & "%", 14),
         alignLeft(formatFloat(top5Pct, ffDecimal, 2) & "%", 14)

  echo "----------------------------------------------------------"
  let ovTop1 = (overallStats.top1.float / overallStats.total.float) * 100.0
  let ovTop3 = (overallStats.top3.float / overallStats.total.float) * 100.0
  let ovTop5 = (overallStats.top5.float / overallStats.total.float) * 100.0
  echo alignLeft("OVERALL", 15),
       alignLeft($overallStats.total, 10),
       alignLeft(formatFloat(ovTop1, ffDecimal, 2) & "%", 14),
       alignLeft(formatFloat(ovTop3, ffDecimal, 2) & "%", 14),
       alignLeft(formatFloat(ovTop5, ffDecimal, 2) & "%", 14)
  echo "=========================================================="

main()
