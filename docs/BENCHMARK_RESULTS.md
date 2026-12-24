# Hindi IME Accuracy Benchmark Results

- **Corpus:** `tests/sentence_benchmark.txt` (**220** conversational Hinglish sentences, **1444** reference words)
- **Metrics:**
  - **WER (Word Error Rate):** Word-level Levenshtein edits / reference words (lower is better).
  - **CER (Character Error Rate):** Unicode rune-level Levenshtein edits / reference characters (lower is better).
  - **Sentence Exact Match (%):** Percentage of sentences where Top-1 predicted output exactly equals the gold reference.
  - **Top-3 Word Match (%):** Percentage of reference words appearing in the engine's first 3 candidates.

## Summary by Category

| Category | Sentences | WER (%) | CER (%) | Exact Match (%) | Top-3 Word Match (%) |
| --- | ---: | ---: | ---: | ---: | ---: |
| `conjuncts_matras` | 55 | 20.11% | 8.53% | 16.36% | 85.60% |
| `mixed_english` | 55 | 32.92% | 21.92% | 3.64% | 73.82% |
| `slang_contractions` | 55 | 12.20% | 8.31% | 47.27% | 90.55% |
| `daily_conversational` | 55 | 14.12% | 6.58% | 36.36% | 88.76% |
| **OVERALL** | **220** | **20.43%** | **11.94%** | **25.91%** | **84.21%** |

## Sample Predictions

| Category | Hinglish Input | Expected | Top-1 Output | Exact |
| --- | --- | --- | --- | --- |
| `conjuncts_matras` | tyohaar ke din sabhi khush hain | त्योहार के दिन सभी खुश हैं | ट्योहार के दिन सभी खुश हैं | No |
| `conjuncts_matras` | mera drishtikon bilkul alag hai | मेरा दृष्टिकोण बिल्कुल अलग है | मेरा दरिश्टिकोन बिल्कुल अलग है | No |
| `conjuncts_matras` | shaktiya hamesha sahi disha me lagani chahiye | शक्तियाँ हमेशा सही दिशा में लगानी चाहिए | शक्टिया हमेशा सही दिशा में लगनी चाहिए | No |
| `conjuncts_matras` | svatantrata sabse bada adhikar hai | स्वतंत्रता सबसे बड़ा अधिकार है | स्वटन्त्रटा सबसे बड़ा अधिकर है | No |
| `conjuncts_matras` | subah prarthana karne se man shant hota hai | सुबह प्रार्थना करने से मन शांत होता है | सुबह प्रार्थना करने से माँ शांत होता है | No |
| `conjuncts_matras` | gyan baantne se hamesha badhta hai | ज्ञान बाँटने से हमेशा बढ़ता है | ज्ञान बान्ट्ने से हमेशा बड्ह्टा है | No |
| `conjuncts_matras` | pariksha ki taiyari achhi chal rahi hai | परीक्षा की तैयारी अच्छी चल रही है | परीक्षा कि तैयारी अच्छी चल रही है | No |
| `conjuncts_matras` | galti ke liye kshama maangna zaroori hai | गलती के लिए क्षमा माँगना ज़रूरी है | गलती के लिए क्षमा मान्ग्ना ज़रूरी है | No |
| `conjuncts_matras` | is vishesh avsar par sabhi ko badhai | इस विशेष अवसर पर सभी को बधाई | इस विशेष अव्सर पर सभी को बढई | No |
| `conjuncts_matras` | chhatron ki sankhya is saal badh gayi hai | छात्रों की संख्या इस साल बढ़ गई है | छतरोन कि सन्ख्या इस साल बढ़ गई है | No |

## Reproducing

```bash
nim c -r tests/run_benchmark.nim
# or:
bash scripts/benchmark.sh
```
