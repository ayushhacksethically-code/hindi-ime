# Hindi Devanagari Phonetic QWERTY Mapping Specification

**Version 1.0 · Hindi-only · lowercase QWERTY · no Shift, no Caps Lock for Hindi letters**

This document is a mapping and rules specification only. It contains no program code. Unicode code points are given in U+XXXX form and follow the Devanagari block (U+0900–U+097F) of the Unicode Standard. Transliteration conventions mentioned (ITRANS, Velthuis, ISO 15919, IAST) are used as reference points; where this design departs from them, the reason is stated.

---

## 1. Design Principles

1. **Lowercase only.** Every Hindi letter, vowel sign and conjunct can be typed without Shift or Caps Lock. Shift is needed only for punctuation that already needs it on an English keyboard (`?`, `!`, `(`, `)`, and so on).
2. **Strict and deterministic.** There is no dictionary and no guessing. Every vowel the reader sees is typed. The engine never deletes or adds a vowel on its own. This is the biggest difference from "Hinglish" typing, and it is what makes the system predictable (see §8 and §10).
3. **Regular patterns, easy to learn.**
   - Aspirated consonant = plain consonant + `h` (`k` → क, `kh` → ख).
   - Long vowel = doubled letter (`i` → इ, `ii` → ई).
   - Retroflex consonant = dental letter with a dot prefix (`t` → त, `.t` → ट). The dot stands for the "dot below" used in scholarly transliteration (ṭ, ḍ, ṇ, ṣ).
4. **Conjuncts are automatic.** Two consonants typed next to each other, with no vowel between them, are joined with a halant (`्`). No conjunct needs its own key, except where a plain sequence would give the wrong result (क्ष, ज्ञ).
5. **The key `a` is the "inherent vowel" key.** After a consonant, `a` means "this consonant keeps its built-in अ sound". It prints nothing, but it stops the next consonant from joining this one. At the start of a word it prints अ.
6. **Longest match wins.** The engine always reads the longest valid input sequence (`chh` before `ch` before `c`).
7. **Valid, normalized Unicode.** Output is in logical order: consonant, nukta, halant or vowel sign, then candrabindu/anusvara/visarga. Nukta consonants are written as base + U+093C, never as the precomposed code points U+0958–U+095F (those are composition-excluded and are rewritten by NFC anyway).
8. **Small set of control keys.** Only a few non-letter keys have special meaning, all reachable without Shift:

| Key | Role | Reason |
|:---|:---|:---|
| `a` | Inherent vowel / conjunct breaker after a consonant | Core rule of the scheme |
| `'` (apostrophe) | Invisible separator. Breaks a multi-key match | Same idea as pinyin input |
| `x` | Explicit halant (`्`) | `x` is otherwise unused in Hindi |
| `/` | Nukta (`़`) after a consonant | Rare in Hindi text, easy to reach |
| `.` | Danda, or a "dot-below" prefix | See §5 and §7 |
| `;` | Prefix for rare letters (ङ, ञ, ऽ, ॐ) | Keeps common sequences free |
| `\` | Escape. Next key is typed literally | Lets English text pass through |

9. **Optional conventions** are labelled "optional" in the tables. An implementer can drop them without breaking the core design.

---

## 2. Independent Vowel Mapping

Independent vowels are used at the start of a word, after another vowel, or after anything that is not an open consonant (see §3 for the exact context rule).

| Input | Output | Unicode | Alternatives | Conflicts and notes |
|:---|:---:|:---|:---|:---|
| `a` | अ | U+0905 | none | Prefix of `aa`, `ai`, `au`; the engine waits one key. After a consonant it is the inherent vowel instead (§3). |
| `aa` | आ | U+0906 | none | Longest match beats `a` + `a`. To type अ + अ, use `a'a`. |
| `i` | इ | U+0907 | none | Prefix of `ii`. |
| `ii` | ई | U+0908 | `ee` (optional) | `ee` is the common Hinglish habit. It conflicts only with ए + ए, which is rare. |
| `u` | उ | U+0909 | none | Prefix of `uu`. |
| `uu` | ऊ | U+090A | `oo` (optional) | `oo` conflicts with ओ + ओ (rare). It can mislead for words like "phone" (type `fon`, not `foon`). |
| `rri` | ऋ | U+090B | none | Plain `ri` is र + इ (रि), so ऋ needs `rri`. Conflict with र् + रि is very rare. Use `r'ri` if needed. |
| `e` | ए | U+090F | none | Prefix of `ee` (when the alias is on). |
| `ai` | ऐ | U+0910 | none | `a` + `i` always merges to ऐ. For अ + इ type `a'i`. |
| `o` | ओ | U+0913 | none | Prefix of `oo` (when the alias is on). |
| `au` | औ | U+0914 | none | `a` + `u` always merges to औ. For अ + उ type `a'u`. |
| `.o` (optional) | ऑ | U+0911 | none | For English words such as "office" (ऑफ़िस). Not needed for native Hindi words. |

*Not included on purpose, because they are not part of standard Hindi:* ॠ (U+0960), ऌ (U+090C), ॡ (U+0961), ऍ (U+090D), ऎ (U+090E), ऒ (U+0912).

---

## 3. Dependent Vowel Signs (Matras)

The same keys produce a matra or an independent vowel depending on context.

### 3.1 The Context Rule
* **Context B (after a consonant):** The previous output unit is a consonant letter (with or without a nukta), and it has not yet received a vowel sign, a halant, or the inherent `a`. Call this an **open consonant**. A vowel key here produces the matra.
* **Context A (everything else):** Start of a word, after a space, digit or punctuation, after an independent vowel, after a matra, after `ं` `ँ` `ः`, after a consonant that was closed by `a`, or after an explicit halant. A vowel key here produces the independent vowel.

### 3.2 Matra Table

| Input | Matra (Context B) | Unicode | Independent form (Context A) | Example in Context B |
|:---|:---:|:---|:---:|:---|
| `a` | none (inherent अ). Closes consonant | no code point | अ U+0905 | `ka` → क |
| `aa` | ा | U+093E | आ | `kaa` → का |
| `i` | ि | U+093F | इ | `ki` → कि |
| `ii` / `ee` | ी | U+0940 | ई | `kii` → की |
| `u` | ु | U+0941 | उ | `ku` → कु |
| `uu` / `oo` | ू | U+0942 | ऊ | `kuu` → कू |
| `rri` | ृ | U+0943 | ऋ | `krri` → कृ |
| `e` | े | U+0947 | ए | `ke` → के |
| `ai` | ै | U+0948 | ऐ | `kai` → कै |
| `o` | ो | U+094B | ओ | `ko` → को |
| `au` | ौ | U+094C | औ | `kau` → कौ |
| `.o` (optional) | ॉ | U+0949 | ऑ | `.d.oktar` → डॉक्टर |

*Note on `.o`:* Write the consonant, then `.o`. For example, `d.oktar` → डॉक्टर needs the retroflex ड, so type `.d.okta + r` (see test T27 in §9).

### 3.3 Behaviour in the Two Contexts, with Examples

| Typed | Context | Result | Why |
|:---|:---|:---:|:---|
| `aa` | word start | आ | Independent vowel |
| `kaa` | after क | का | Matra |
| `aai` | start, then `ai` | आइ | `aa` then `i` (independent, because आ is a vowel) |
| `kaa` + `a` (`kaaa`) | after a matra | काअ | A matra closes the syllable, so the next vowel is independent |
| `ka'i` | after inherent `a` | कइ | `a` closed the consonant; `'` blocks the merge into `ai` |
| `kx` + `i` | after explicit halant | क्इ | Strict defined behaviour (engines may ignore the vowel instead) |

---

## 4. Complete Consonant Mapping

All 33 standard consonants (व्यंजन) are covered, then the nukta consonants, then one optional extra. A consonant key on its own prints the consonant letter, which carries its inherent अ in Devanagari. The key `a` after it does not change the output, it only closes the syllable (§3.1).

### 4.1 क-वर्ग (Velar)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `k` | क | U+0915 | none | Prefix of `kh`, `ksh`. |
| `kh` | ख | U+0916 | none | Use `k'h` for क्ह. |
| `g` | ग | U+0917 | none | `gy` is ग्य (as in भाग्य), not ज्ञ. See §6. |
| `gh` | घ | U+0918 | none | Use `g'h` for ग्ह. |
| `;ng` | ङ | U+0919 | none | Plain `ng` is न् + ग (as in "mangal" → मन्गल), so ङ gets a prefix form. Rare in modern Hindi, which uses `ं` instead. |

### 4.2 च-वर्ग (Palatal)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `ch` | च | U+091A | none | Lone `c` is not mapped; it passes through as the letter `c`. |
| `chh` | छ | U+091B | none | Longest match beats `ch` + `h`. Use `ch'h` for च्ह. |
| `j` | ज | U+091C | none | Prefix of `jh`, `jny`. |
| `jh` | झ | U+091D | none | Prefix of `j'h`. |
| `;ny` | ञ | U+091E | none | Plain `ny` is न् + य (as in अन्य). ञ is rare outside Sanskrit words. |

### 4.3 ट-वर्ग (Retroflex)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `.t` | ट | U+091F | none | Dot prefix means retroflex. Dental `t` is the unmarked form. |
| `.th` | ठ | U+0920 | none | Longest match beats `.t` + `h`. |
| `.d` | ड | U+0921 | none | Dental `d` is unmarked. |
| `.dh` | ढ | U+0922 | none | Retroflex aspirated. |
| `.n` | ण | U+0923 | none | Dental `n` is न. |

### 4.4 त-वर्ग (Dental)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `t` | त | U+0924 | none | Doubling gives conjuncts: `tt` → त्त (उत्तम). That is why retroflex does not use doubling. |
| `th` | थ | U+0925 | none | Use `t'h` for त्ह. |
| `d` | द | U+0926 | none | Dental voiced stop. |
| `dh` | ध | U+0927 | none | Use `d'h` for द्ह. |
| `n` | न | U+0928 | none | `nn` is न्न (अन्न), not ण. |

### 4.5 प-वर्ग (Labial)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `p` | प | U+092A | none | Unaspirated voiceless labial. |
| `ph` | फ | U+092B | none | Plain फ. Use `f` for फ़ (nukta). Use `p'h` for प्ह. |
| `b` | ब | U+092C | none | Voiced labial. |
| `bh` | भ | U+092D | none | Aspirated voiced labial. |
| `m` | म | U+092E | none | Labial nasal. |

### 4.6 अंतःस्थ व्यंजन (Semivowels and Liquids)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `y` | य | U+092F | none | Semivowel. |
| `r` | र | U+0930 | none | `rri` is the vowel ऋ (§2), so avoid typing `rri` for र् + रि. |
| `l` | ल | U+0932 | none | Liquid dental. |
| `v` | व | U+0935 | `w` | `w` is a justified duplicate: very common Hinglish habit ("wo", "wapas"). |

### 4.7 ऊष्म व्यंजन (Sibilants and Aspirate)

| Input | Output | Unicode | Alternatives | Notes and ambiguities |
|:---|:---:|:---|:---|:---|
| `sh` | श | U+0936 | none | Palatal sibilant. Use `s'h` for स्ह (rare). |
| `.s` | ष | U+0937 | none | Retroflex sibilant, dot-prefix like ट-वर्ग. |
| `s` | स | U+0938 | none | Dental sibilant. |
| `h` | ह | U+0939 | none | After a vowel, `h` is just ह (`aah` → आह). |

### 4.8 Nukta Consonants (नुक़्ता व्यंजन)

The nukta key `/` can follow any consonant and adds U+093C. Seven nukta consonants are used in standard Hindi. The most common ones also have one-key shortcuts:

| Input | Output | Unicode (Decomposed) | Shortcut / Alternative | Notes |
|:---|:---:|:---|:---|:---|
| `k/` | क़ | U+0915 U+093C | `q` | Arabic qāf: क़िला, क़ानून. |
| `kh/` | ख़ | U+0916 U+093C | none | ख़ुशी, ख़बर. |
| `g/` | ग़ | U+0917 U+093C | none | ग़रीब, ग़लत. |
| `j/` | ज़ | U+091C U+093C | `z` | ज़रूर, ज़िंदगी. |
| `.r` | ड़ | U+0921 U+093C | `.d/` | Matches the ISO 15919 habit of writing ड़ as ṛ. बड़ा, लड़का. |
| `.rh` | ढ़ | U+0922 U+093C | `.dh/` | पढ़ना, बढ़ना. |
| `ph/` | फ़ | U+092B U+093C | `f` | फ़ोन, फ़ैसला. |

*Important:* ऋ uses `rri`, not `.r`. This differs from Velthuis, where `.r` means ऋ. The reason is that in Hindi ड़ is far more common than ऋ, and ISO 15919 already uses ṛ for ड़.

### 4.9 Optional Extra

| Input | Output | Unicode | Notes |
|:---|:---:|:---|:---|
| `.l` (optional) | ळ | U+0933 | Used in Marathi and Vedic text. |
| `.rr` (optional) | ऱ | U+0931 | Devanagari letter RRA (Marathi/Newari). |

*Note:* ऩ (U+0929) and ऴ (U+0934) are not mapped.

### 4.10 Coverage Check
- क-वर्ग 5 + च-वर्ग 5 + ट-वर्ग 5 + त-वर्ग 5 + प-वर्ग 5 = 25 stop consonants.
- य र ल व = 4. श ष स ह = 4. Total 33 standard consonants, all present.
- Nukta consonants: 7. Dedicated conjunct letters क्ष त्र ज्ञ श्र are handled in §6.

---

## 5. Modifiers, Signs and Punctuation (मात्रा, चिह्न और विराम)

In accordance with Design Principle 1 (lowercase only, no Shift needed for Hindi characters) and Principle 8 (small control key set), modifiers and Devanagari punctuation are produced using unambiguous prefixes without Shift:

| Input | Sign | Unicode | Canonical Name | Rules & Context | Example |
|:---|:---:|:---|:---|:---|:---|
| `.m` | ं | U+0902 | Anusvara | Follows an open consonant, closed vowel or matra. | `an.k` → अंक, `pa.nkh` → पंख |
| `;m` | ँ | U+0901 | Candrabindu | Semicolon prefix for nasalized vowels (replaces unavailable Shift `~`). | `a;mkh` → आँख, `ha;ms` → हँस |
| `;h` | ः | U+0903 | Visarga | Semicolon prefix for visarga (replaces Shift `:`). | `pratah;h` → प्रातः, `du;kh` → दुःख |
| `;j` | - | U+200D | Zero Width Joiner (ZWJ) | Unicode 17.0 Rule R14: Forces explicit half-form or eyelash-RA. | `kx;jsh` → क्‍श, `rx;jya` → र्‍य |
| `;n` | - | U+200C | Zero Width Non-Joiner (ZWNJ) | Unicode 17.0 Rule R13: Blocks conjunct ligature, keeps visible halant. | `kx;nsh` → क्‌श |
| `x` | ् | U+094D | Explicit Virama | Forces a visible halant without joining the next character. | `kx` → क्, `bhagavanx` → भगवन् |
| `;a` | ऽ | U+093D | Avagraha | Semicolon prefix for vowel elision in Sanskrit/Hindi hymns. | `so;aham` → सोऽहम् |
| `;om` | ॐ | U+0950 | Sacred Om | Direct ligature sequence for Om. | `;om` → ॐ |
| `.` (post-space) | । | U+0964 | Purna Virama (Danda) | Dot typed after a closed word or space emits Danda. | `...` or `.` after word → `।` |
| `..` | ॥ | U+0965 | Deergha Virama | Two consecutive dots at sentence boundary emit Double Danda. | `..` → `॥` |
| `'` (apostrophe) | - | - | Zero-Width Separator | Prevents multigraph merger; drops out cleanly. | `a'i` → अइ, `k'h` → क्ह |
| `\` | - | - | Literal Escape | Passes through the next key as untransliterated ASCII. | `\a` → `a`, `\t` → `t` |

---

## 6. Dedicated Conjuncts & Special Ligatures (संयुक्त व्यंजन और 'र' के विशेष रूप)

Standard Hindi contains four traditional ligatures (क्ष, त्र, ज्ञ, श्र) that are recognized as unitary letters in Devanagari literacy. In addition, the semivowel **र (Ra)** exhibits three distinct orthographic forms depending on whether it precedes or succeeds other consonants.

### 6.1 The Four Traditional Conjuncts

| Input | Output | Logical Unicode Decomposition | Reason & Disambiguation |
|:---|:---:|:---|:---|
| `ksh` | क्ष | U+0915 U+094D U+0937 | Dedicated compound (क् + ष). Also reachable via `k` + `.s`. |
| `tr` | त्र | U+0924 U+094D U+0930 | Automatic conjunct (त् + र) as per §1.4. |
| `jny` | ज्ञ | U+091C U+094D U+091E | Sanskrit etymological form (ज् + ञ). `gy` produces ग्य (as in भाग्य). |
| `shr` | श्र | U+0936 U+094D U+0930 | Dedicated compound (श् + र). |

### 6.2 The Three Forms of 'र' (Ra Rules)

1. **रेफ़ (Reph - र् above the succeeding consonant):**
   When `r` is typed before another consonant without an intervening vowel, it automatically forms Reph.
   - `dharm` → ध + र् + म = **धर्म**
   - `karm` → क + र् + म = **कर्म**
   - `varshaa` → व + र् + ष + ा = **वर्षा**
2. **पदेन (Paden - र् diagonal stroke below vertical-stem consonants):**
   When a vertical-stem consonant precedes `r` without an intervening vowel:
   - `kram` → क + ् + र + म = **क्रम**
   - `prakaash` → प + ् + र + क + ा + श = **प्रकाश**
   - `bramh` → ब + ् + र + म + ् + ह = **ब्रम्ह**
3. **छत्र पदेन (Chhatra Paden - र् inverted-V below rounded retroflex consonants):**
   When rounded retroflex consonants (`.t`, `.th`, `.d`, `.dh`) precede `r`:
   - `.trak` → ट + ् + र + क = **ट्रक**
   - `.draaivar` → ड + ् + र + ा + इ + व + र = **ड्राइवर**
   - `raashtr` → र + ा + ष + ् + ट + ् + र = **राष्ट्र**

---

## 7. Numerals and English Interop (अंक और विराम)

Standard Hindi uses both International Arabic Numerals (`0–9`) and traditional Devanagari numerals (`०–९`).

| Key | Latin Pass-through (Default) | Devanagari Mode (Prefix `;`) | Unicode |
|:---:|:---:|:---:|:---|
| `0` | `0` | `;0` → ० | U+0966 |
| `1` | `1` | `;1` → १ | U+0967 |
| `2` | `2` | `;2` → २ | U+0968 |
| `3` | `3` | `;3` → ३ | U+0969 |
| `4` | `4` | `;4` → ४ | U+096A |
| `5` | `5` | `;5` → ५ | U+096B |
| `6` | `6` | `;6` → ६ | U+096C |
| `7` | `7` | `;7` → ७ | U+096D |
| `8` | `8` | `;8` → ८ | U+096E |
| `9` | `9` | `;9` → ९ | U+096F |

*Standard Punctuation:* `,`, `?`, `!`, `-`, `(`, `)`, `"`, `"` are preserved directly in accordance with standard keyboard behavior.

---

## 8. Finite State Machine (FSM) Engine Architecture

The transliteration engine operates as a strictly deterministic Mealy Finite State Machine without lookahead buffers or probabilistic language models.

```
       ┌────────────────────────────────────────────────────────┐
       │                                                        │
       ▼                                                        │ Space / Punct
[State 0: NEUTRAL] ──Consonant──► [State 1: OPEN_CONSONANT]    │
   (Context A)                         (Context B)              │
       │                                     │                  │
   Vowel Key                            Consonant Key           │
       │                                     │                  │
       ▼                                     ▼                  │
[State 3: INDEP_VOWEL]            [State 2: CONJUNCT_HALANT]    │
       │                                     │                  │
       │                                  Vowel Key             │
       │                                     │                  │
       │                                     ▼                  │
       └─────────────────────────► [State 4: MATRA_CLOSED] ─────┘
                                       (Context A)
```

### State Definitions:
* **State 0 (NEUTRAL / Context A):** Idle state. A vowel key typed here generates an Independent Vowel (U+0905–U+0914).
* **State 1 (OPEN_CONSONANT / Context B):** A consonant was emitted. The engine holds the consonant open.
  - If a **vowel** follows: Emit the corresponding dependent matra and transition to **State 4**.
  - If the inherent vowel **`a`** follows: Emit nothing, mark consonant closed, transition to **State 0**.
  - If another **consonant** follows: Emit U+094D (halant) between them, emit the new consonant, remain in **State 1**.
  - If explicit **`x`** follows: Emit U+094D (halant) and transition to **State 0**.
* **State 4 (MATRA_CLOSED / Context A):** The consonant has received its matra. The syllable is closed. Subsequent vowel keys produce independent vowels.

---

## 9. Comprehensive Verification Test Suite (T1 – T35)

This test suite covers all edge cases, disambiguation boundaries, and morphological formations described in §1 through §8.

| ID | Input Sequence | Logical Target | Output | Primary Feature Verified |
|:---|:---|:---|:---:|:---|
| **T01** | `a` | अ | अ | Start-of-word independent short vowel |
| **T02** | `aa` | आ | आ | Longest-match independent vowel |
| **T03** | `a'i` | अ + इ | अइ | Apostrophe separator breaks diphthong merge |
| **T04** | `ai` | ऐ | ऐ | Diphthong independent vowel |
| **T05** | `ka` | क | क | Inherent vowel `a` closes open consonant |
| **T06** | `kaa` | क + ा | का | Matra `aa` in Context B |
| **T07** | `ki` | क + ि | कि | Short `i` matra in Context B |
| **T08** | `kii` | क + ी | की | Long `ii` matra |
| **T09** | `kee` | क + ी | की | Optional `ee` alias for `ii` |
| **T10** | `ku` | क + ु | कु | Short `u` matra |
| **T11** | `kuu` | क + ू | कू | Long `uu` matra |
| **T12** | `krri` | क + ृ | कृ | Vocalic `rri` matra |
| **T13** | `rri` | ऋ | ऋ | Independent vocalic `rri` |
| **T14** | `ke` | क + े | के | Single `e` matra |
| **T15** | `kai` | क + ै | कै | Diphthong `ai` matra |
| **T16** | `ko` | क + ो | को | Single `o` matra |
| **T17** | `kau` | क + ौ | कौ | Diphthong `au` matra |
| **T18** | `k'h` | क + ् + ह | क्ह | Apostrophe breaks `kh` digraph into क्ह |
| **T19** | `kh` | ख | ख | Aspirated velar digraph |
| **T20** | `gyaan` | ग + ् + य + ा + न | ग्यान | `gy` produces regular ग्य (not ज्ञ) |
| **T21** | `jnyaan` | ज + ् + ञ + ा + न | ज्ञान | `jny` strictly produces ज्ञ |
| **T22** | `ksha` | क + ् + ष | क्ष | Classical ligature क्ष |
| **T23** | `shri` | श + ् + र + ी | श्री | Classical ligature श्र with matra `i` |
| **T24** | `dharm` | ध + र् + म | धर्म | Reph automatically formed before consonant |
| **T25** | `kram` | क + ् + र + म | क्रम | Paden automatically formed after consonant |
| **T26** | `.trak` | ट + ् + र + क | ट्रक | Chhatra paden on retroflex consonant |
| **T27** | `.d.oktar` | ड + ॉ + क + ् + ट + र | डॉक्टर | English loanword with retroflex `.d` and `.o` matra |
| **T28** | `namaste` | न + म + स + ् + त + े | नमस्ते | Medial conjunct formed without vowels |
| **T29** | `bhaagya` | भ + ा + ग + ् + य | भाग्य | Medial conjunct `gy` |
| **T30** | `krrishn` | क + ृ + ष + ् + ण | कृष्ण | Retroflex `n` (`.n`) preceded by conjunct |
| **T31** | `pa.nkh` | प + ं + ख | पंख | Anusvara `.m` attached to open consonant |
| **T32** | `a;mkh` | आ + ँ + ख | आँख | Candrabindu `;m` on independent vowel |
| **T33** | `du;kh` | द + ु + ः + ख | दुःख | Medial visarga `;h` |
| **T34** | `kx` | क + ् | क् | Explicit halant `x` closes without joining |
| **T35** | `yeh sundar hai.` | यह सुन्दर है। | यह सुन्दर है। | Purna Virama `.` at sentence end |
| **T36** | `kx;nsh` | क + ् + ZWNJ + श | क्‌श | Unicode 17.0 ZWNJ `;n` prevents conjunct ligature (R13) |
| **T37** | `kx;jsh` | क + ् + ZWJ + श | क्‍श | Unicode 17.0 ZWJ `;j` forces half-consonant form (R14) |
| **T38** | `rx;jya` | र + ् + ZWJ + य | र्‍य | Unicode 17.0 Eyelash-RA with ZWJ `;j` (R5a) |
| **T39** | `psya` | प + ् + स + ् + य | प्स्य | Unicode 17.0 canonical multi-consonant cluster (Fig 12-3) |
| **T40** | `strya` | स + ् + त + ् + र + ् + य | स्त्र्य | Unicode 17.0 complex 3-consonant cluster (R12/Table 12-5) |
| **T41** | `raa.s.tr` | र + ा + ष + ् + ट + ् + र | राष्ट्र | Chhatra-paden retroflex compound |
| **T42** | `.rr` | ऱ | ऱ | Devanagari letter RRA U+0931 |

---

## 10. Comparison Matrix with Existing Transliteration Schemes

| Feature / Criteria | This Specification (v1.0) | Standard ITRANS | OptiTrans v2 (m17n) | InScript (BIS Standard) | Typical Hinglish IME |
|:---|:---:|:---:|:---:|:---:|:---:|
| **Shift Key Required for Letters** | **None (0%)** | Yes (`T`, `D`, `N`, `S`, `A`) | Moderate | Yes (50% of layout) | None (Guessing) |
| **Determinism (Dictionary-less)** | **100% Deterministic** | 100% Deterministic | 100% Deterministic | 100% Deterministic | Non-deterministic (Dict guess) |
| **Retroflex Representation** | Dot Prefix (`.t`, `.d`, `.n`) | Capitalization (`T`, `D`, `N`) | Capitalization (`T`, `D`, `N`) | Dedicated QWERTY keys | Statistical / Spell guess |
| **Inherent Vowel Handling** | `a` is explicit closer | `a` is required everywhere | Default carries `a`, `nn` gives virama | Inherent; virama explicit | Schwa deletion guessed |
| **Loanword Support (ॉ)** | `.o` (e.g. `.d.oktar`) | `aa.c` / `oa` | `.oa` | `\` key | Unpredictable |
| **Learning Curve** | Minimal (< 15 mins) | High (Many caps/specials) | Medium | Very High | Zero |
