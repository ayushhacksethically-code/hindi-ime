import std/[os, strformat, strutils, tables, unicode]
import ../src/hindi_live_ime

type
  CategoryStats = object
    sentences: int
    exactMatches: int
    refWords: int
    wordEdits: int
    refRunes: int
    runeEdits: int
    top3WordHits: int

  BenchmarkSample = object
    category: string
    input: string
    expected: string
    predicted: string
    exact: bool

proc seqEditDistance[T](a, b: openArray[T]): int =
  ## Standard Levenshtein edit distance over arbitrary token/rune sequences.
  let m = a.len
  let n = b.len
  if m == 0: return n
  if n == 0: return m

  var prev = newSeq[int](n + 1)
  var curr = newSeq[int](n + 1)
  for j in 0 .. n:
    prev[j] = j

  for i in 1 .. m:
    curr[0] = i
    for j in 1 .. n:
      let cost = if a[i - 1] == b[j - 1]: 0 else: 1
      curr[j] = min(min(curr[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost)
    swap(prev, curr)

  return prev[n]

proc wordEditDistance(reference, hypothesis: seq[string]): int =
  seqEditDistance(reference, hypothesis)

proc runeEditDistance(reference, hypothesis: string): int =
  let refRunes = toRunes(reference)
  let hypRunes = toRunes(hypothesis)
  seqEditDistance(refRunes, hypRunes)

proc runSelfTests() =
  ## Verify WER/CER edit distance on known insertions, deletions, and substitutions.
  doAssert wordEditDistance(@["a", "b", "c"], @["a", "b", "c"]) == 0
  doAssert wordEditDistance(@["a", "b", "c"], @["a", "x", "c"]) == 1 # substitution
  doAssert wordEditDistance(@["a", "b"], @["a", "x", "b"]) == 1      # insertion
  doAssert wordEditDistance(@["a", "b", "c"], @["a", "c"]) == 1      # deletion

  doAssert runeEditDistance("नमस्ते", "नमस्ते") == 0
  doAssert runeEditDistance("कमल", "कमाल") == 1   # Unicode rune insertion
  doAssert runeEditDistance("राम", "रोम") == 1     # Unicode rune substitution
  doAssert runeEditDistance("भारत", "भार") == 1   # Unicode rune deletion

proc splitWords(text: string): seq[string] =
  for tok in strutils.splitWhitespace(text):
    if tok.len > 0:
      result.add(tok)

proc pct(num, den: int): float =
  if den == 0: return 0.0
  (num.float / den.float) * 100.0

proc main() =
  runSelfTests()

  let corpusPath = getEnv("BENCHMARK_CORPUS", "tests/sentence_benchmark.txt")
  let reportPath = getEnv("BENCHMARK_REPORT", "docs/BENCHMARK_RESULTS.md")
  if not fileExists(corpusPath):
    stderr.writeLine("Error: Benchmark corpus not found at ", corpusPath)
    quit(1)

  initHindiEngine()
  if fileExists("rime/hindi_ai.dict.yaml"):
    loadRimeDict("rime/hindi_ai.dict.yaml")

  var overall = CategoryStats()
  var byCategory = initOrderedTable[string, CategoryStats]()
  var samples: seq[BenchmarkSample] = @[]

  for rawLine in lines(corpusPath):
    let line = rawLine.strip()
    if line.len == 0 or line.startsWith("#"):
      continue

    let parts = line.split('|')
    if parts.len < 3:
      continue

    let category = parts[0].strip()
    let inputSentence = parts[1].strip()
    let expectedSentence = parts[2].strip()
    if category.len == 0 or inputSentence.len == 0 or expectedSentence.len == 0:
      continue

    if not byCategory.hasKey(category):
      byCategory[category] = CategoryStats()

    let inWords = splitWords(inputSentence)
    let refWords = splitWords(expectedSentence)
    var hypWords: seq[string] = @[]
    var top3HitsForSentence = 0

    for idx, w in inWords:
      let cands = getPhoneticCandidates(w)
      let top1 = if cands.len > 0: cands[0] else: w
      hypWords.add(top1)

      if idx < refWords.len:
        let refWord = refWords[idx]
        let limit = min(3, cands.len)
        var foundInTop3 = false
        for k in 0 ..< limit:
          if cands[k] == refWord:
            foundInTop3 = true
            break
        if foundInTop3:
          inc top3HitsForSentence

    let hypSentence = hypWords.join(" ")
    let isExact = (hypSentence == expectedSentence)
    let wEdits = wordEditDistance(refWords, hypWords)
    let cEdits = runeEditDistance(expectedSentence, hypSentence)
    let cLen = toRunes(expectedSentence).len

    var catStat = byCategory[category]
    inc catStat.sentences
    inc overall.sentences
    if isExact:
      inc catStat.exactMatches
      inc overall.exactMatches
    catStat.refWords += refWords.len
    overall.refWords += refWords.len
    catStat.wordEdits += wEdits
    overall.wordEdits += wEdits
    catStat.refRunes += cLen
    overall.refRunes += cLen
    catStat.runeEdits += cEdits
    overall.runeEdits += cEdits
    catStat.top3WordHits += top3HitsForSentence
    overall.top3WordHits += top3HitsForSentence
    byCategory[category] = catStat

    if samples.len < 10:
      samples.add(BenchmarkSample(
        category: category,
        input: inputSentence,
        expected: expectedSentence,
        predicted: hypSentence,
        exact: isExact,
      ))

  if overall.sentences == 0:
    stderr.writeLine("Error: No valid sentence pairs found in ", corpusPath)
    quit(1)

  echo "================================================================================"
  echo "                  HINDI IME SENTENCE ACCURACY BENCHMARK                         "
  echo "================================================================================"
  echo fmt"Corpus: {corpusPath} ({overall.sentences} sentences, {overall.refWords} words)"
  echo "--------------------------------------------------------------------------------"
  echo alignLeft("Category", 22),
       alignLeft("Sentences", 11),
       alignLeft("WER (%)", 11),
       alignLeft("CER (%)", 11),
       alignLeft("Exact (%)", 12),
       alignLeft("Top-3 Word (%)", 14)
  echo "--------------------------------------------------------------------------------"

  var mdLines: seq[string] = @[
    "# Hindi IME Accuracy Benchmark Results",
    "",
    fmt"- **Corpus:** `{corpusPath}` (**{overall.sentences}** conversational Hinglish sentences, **{overall.refWords}** reference words)",
    "- **Metrics:**",
    "  - **WER (Word Error Rate):** Word-level Levenshtein edits / reference words (lower is better).",
    "  - **CER (Character Error Rate):** Unicode rune-level Levenshtein edits / reference characters (lower is better).",
    "  - **Sentence Exact Match (%):** Percentage of sentences where Top-1 predicted output exactly equals the gold reference.",
    "  - **Top-3 Word Match (%):** Percentage of reference words appearing in the engine's first 3 candidates.",
    "",
    "## Summary by Category",
    "",
    "| Category | Sentences | WER (%) | CER (%) | Exact Match (%) | Top-3 Word Match (%) |",
    "| --- | ---: | ---: | ---: | ---: | ---: |",
  ]

  for category, stat in byCategory:
    let wer = pct(stat.wordEdits, stat.refWords)
    let cer = pct(stat.runeEdits, stat.refRunes)
    let exact = pct(stat.exactMatches, stat.sentences)
    let top3 = pct(stat.top3WordHits, stat.refWords)
    echo alignLeft(category, 22),
         alignLeft($stat.sentences, 11),
         alignLeft(formatFloat(wer, ffDecimal, 2) & "%", 11),
         alignLeft(formatFloat(cer, ffDecimal, 2) & "%", 11),
         alignLeft(formatFloat(exact, ffDecimal, 2) & "%", 12),
         alignLeft(formatFloat(top3, ffDecimal, 2) & "%", 14)
    mdLines.add(
      fmt"| `{category}` | {stat.sentences} | {wer:.2f}% | {cer:.2f}% | {exact:.2f}% | {top3:.2f}% |"
    )

  let ovWer = pct(overall.wordEdits, overall.refWords)
  let ovCer = pct(overall.runeEdits, overall.refRunes)
  let ovExact = pct(overall.exactMatches, overall.sentences)
  let ovTop3 = pct(overall.top3WordHits, overall.refWords)
  echo "--------------------------------------------------------------------------------"
  echo alignLeft("OVERALL", 22),
       alignLeft($overall.sentences, 11),
       alignLeft(formatFloat(ovWer, ffDecimal, 2) & "%", 11),
       alignLeft(formatFloat(ovCer, ffDecimal, 2) & "%", 11),
       alignLeft(formatFloat(ovExact, ffDecimal, 2) & "%", 12),
       alignLeft(formatFloat(ovTop3, ffDecimal, 2) & "%", 14)
  echo "================================================================================"

  mdLines.add(
    fmt"| **OVERALL** | **{overall.sentences}** | **{ovWer:.2f}%** | **{ovCer:.2f}%** | **{ovExact:.2f}%** | **{ovTop3:.2f}%** |"
  )
  mdLines.add("")
  mdLines.add("## Sample Predictions")
  mdLines.add("")
  mdLines.add("| Category | Hinglish Input | Expected | Top-1 Output | Exact |")
  mdLines.add("| --- | --- | --- | --- | --- |")
  for s in samples:
    let badge = if s.exact: "Yes" else: "No"
    mdLines.add(fmt"| `{s.category}` | {s.input} | {s.expected} | {s.predicted} | {badge} |")
  mdLines.add("")
  mdLines.add("## Reproducing")
  mdLines.add("")
  mdLines.add("```bash")
  mdLines.add("nim c -r tests/run_benchmark.nim")
  mdLines.add("# or:")
  mdLines.add("bash scripts/benchmark.sh")
  mdLines.add("```")

  createDir(parentDir(reportPath))
  writeFile(reportPath, mdLines.join("\n") & "\n")
  echo "Wrote Markdown report: ", reportPath

main()
