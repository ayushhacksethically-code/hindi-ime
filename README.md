# Hindi IME — Hinglish to Devanagari

A fast, offline-first Hinglish → Devanagari transliteration system for Linux, built on Fcitx5 + Rime + Pure Lua.

![Hindi IME Live Demo](docs/demo.gif)

## Why This Exists

Linux में वो चीज़ नहीं मिल रही थी जो चीज़ मुझे चाहिए थी। जोकि मैं एक WhatsApp उपयोगकर्ता हूँ, इसलिए मैं Hinglish में लिखा करता था — परन्तु सोचा कि चलो हिन्दी देवनागरी में लिख लेते। नोट्स तो जैसा मैंने MS Word में feel किया था वैसा नहीं रहा, क्यूँकि यहाँ readymade ibus etc. के नियम strict थे — या भले न हों — परन्तु लिखने में flow टूट रहा था। इसलिए मैंने ये तैयार किया, AI के सहारे।

## Features

- ✅ **Natural Hinglish input** — not formal transliteration
- ✅ **Offline-first** — works without internet
- ✅ **No background daemon** — table-driven Lua engine runs inline inside Rime's event loop (<2 µs per word). Dictionary lookup is near-instant.
- ✅ **Hybrid intelligence** — Pure Lua engine (Unicode 17.0) + Curated Dictionary + User Adaptive Learning
- ✅ **212,683 entries** (96,399 unique words, 193,383 Roman phonetic keys)
- ✅ **2,700+ curated Hinglish words**
- ✅ **Hindi WordNet** (40k+ entries)
- ✅ **Architecture is language-agnostic** — Currently ships Hindi only.
- ✅ **Rime + Fcitx5 integration**
- ✅ **Optional Google API fallback** (runtime config, OFF by default)

## Recent Updates

### v1.3.0
- **Deterministic Lua Phonetic Engine**: Table-driven, Unicode 17.0 core compliant Devanagari transliterator (`devanagari_phonetic_engine.lua`) with zero external dependencies, running inline in Rime's event loop at C-level speed (<2 µs per word) and taking only ~22 KB RAM.
- **Single Space Commit Processor**: Dedicated `space_commit.lua` processor that performs single trailing space commits cleanly on Linux with zero text-duplication.
- **Expanded Vocabulary & Loanwords**: 125+ new loanwords and conversational vocabulary integrated.
- **Comprehensive Verification Suite**: 64 automated tests (42 Unicode 17.0 standard rules + 22 space commit test cases) at 100% pass rate.
- **Alphanumeric Speller**: Support for digits (`0-9`) directly within phonetic composition.

- **Additional Vocabulary**: 40+ curated words across conversational phrases and terms (`assignment`, `pyq`, `datesheet`, `submit`, `aagya`, `chaiye`, `dedo`, `krege`, `skta`)
- **Conversational Chat Corpus**: 420+ curated chat words across slang (`gc`, `dm`, `kalesh`), verbs (`kr`, `rha`, `gya`, `bta`), pronouns, reactions, and loanwords
- **Curated Prefix Words**: 180+ words with prefixes (`be-`, `sam-`, `vi-`, `nir-`, `pra-`, `su-`, `up-`, `bad-`, `na-`, `khush-`)
- **Trailing Halant Cleanup**: Rule engine automatically trims dangling halant (`्`) for consonant-ending words
- **212,683 entries** (96,399 unique words)
- WhatsApp conversation words (200+)
- Ordinal numbers 1-100
- Question words (koun, kaha, kaise)
- Matra handling fix (pyari, karti, gadiyan)
- Smart English passthrough (office, whatsapp)
- User choice respected (no forced defaults)

## Project Stats

[![KWoC 2024-25](https://img.shields.io/badge/KWoC-2024--25-0052cc?style=flat-square&logo=git)](https://kwoc.kossiitkgp.org)
![Started](https://img.shields.io/github/created-at/ayushhacksethically-code/hindi-ime?style=flat-square&label=Project%20Started&color=blue)
![Latest Release](https://img.shields.io/github/v/release/ayushhacksethically-code/hindi-ime?style=flat-square&label=Latest%20Release&color=green)
![Commits](https://img.shields.io/github/commit-activity/t/ayushhacksethically-code/hindi-ime?style=flat-square&label=Commits)
![Stars](https://img.shields.io/github/stars/ayushhacksethically-code/hindi-ime?style=flat-square&label=Stars)

- **Latest Release**: `v1.3.0`
- **Dictionary entries**: 212,683
- **Unique words**: 96,399 (193,383 Roman transliteration keys)
- **Dictionary file**: 7.4 MB
- **Source code (tracked)**: ~8.4 MB
- **Full clone (with history)**: ~41 MB

## Install

No need to install Nim or compile anything.

### Recommended: Inspect before running

```bash
# Step 1: Download the installer
curl -fsSL https://raw.githubusercontent.com/ayushhacksethically-code/hindi-ime/main/install.sh -o install.sh

# Step 2: Inspect it (recommended)
less install.sh

# Step 3: Run it
bash install.sh
```

> ⚠️ **Security note:** Always inspect install scripts before running them. Never pipe `curl` directly to `bash`.

<details>
<summary>Quick install (not recommended)</summary>

```bash
curl -fsSL https://raw.githubusercontent.com/ayushhacksethically-code/hindi-ime/main/install.sh | bash
```

</details>

Then, select **Rime** in Fcitx5 and press F4 to select the **hindi_ai** schema.

## Quick Start (Manual / Developer)

### Prerequisites

- Fcitx5 with Rime
- Linux (X11 or Wayland)
- Nim 2.0+ (optional, only needed for compiling from source)

### Install

```bash
git clone https://github.com/ayushhacksethically-code/hindi-ime
cd hindi-ime
./install.sh
```

### Manual Build

```bash
nim c -d:release src/compile_rime_hindi.nim
./src/compile_rime_hindi
fcitx5 -r -d
```

Then select **hindi_ai** in Fcitx5.

## How to Update

If you installed via the one-line script, just run the same command again:
```bash
curl -fsSL https://raw.githubusercontent.com/ayushhacksethically-code/hindi-ime/main/install.sh | bash
```

If you cloned the repository, just run:
```bash
cd hindi-ime
./update.sh
```

Both methods will update the dictionary and schema while preserving your Rime user learning data (`hindi_ai.userdb`).

### Dictionary Coverage

The repository includes a pre-generated Rime dictionary (`rime/hindi_ai.dict.yaml`, 7.4 MB) covering 212,683 entries (96,399 unique words) derived from Hindi WordNet (IIT Bombay, GPL) plus curated Hinglish vocabulary.

For **regenerating** from source, place `wordnet_hindi_dict.bin` (6 MB) in `~/.local/share/hindi-ime/` and run:

```bash
nim c -d:release src/compile_rime_hindi.nim
./src/compile_rime_hindi
```

## Installation Notes

This installer does NOT change your system's default keyboard 
or input method. Your existing setup remains untouched.

To use Hindi IME:
1. Ensure Fcitx5 has Rime added as an input method
2. Switch to Rime via Ctrl+Space
3. Select 'hindi_ai' schema

To make Hindi your default:
- Manually configure in Fcitx5 settings
- Or set in ~/.config/fcitx5/profile

We believe in user choice — no forced defaults.

## Usage

Type Hinglish, get Devanagari:

| You type | You get |
|----------|---------|
| `samasya` | समस्या |
| `namaste` | नमस्ते |
| `nhi` | नहीं |
| `aaplog` | आपलोग |
| `karta` | करता |
| `koun` | कौन |
| `pyari` | प्यारी |
| `office` | office |
| `hlo` | हैलो |
| `bekhabar` | बेख़बर |
| `samvaad` | संवाद |
| `nirmaan` | निर्माण |
| `chaturbhuj` | चतुर्भुज |
| `samasyaen` | समस्याएँ |

Spacebar commits the candidate + inserts a space in one go.

## Bhai, test karo!

यह IME ready हैं परन्तु अकेले से पता नही चलेगा मुझे इसलिए आप टेस्ट कीजिये जो गलती दिखे issue कीजिये|

कैसे:
1. Install कीजिये|
2. रोज के मैसेज को type कीजिये|
3. जो गलत आये Github issue खोल के भेजीये|

गलती format:
```text
Input: jaan
Output: जाआँच
Expected: जान
Type: Informal
```

## Architecture

```
Input (Hinglish / QWERTY)
    ↓
Lua Space-Commit Processor (space_commit.lua)
    ↓
Deterministic Lua Phonetic Engine (devanagari_phonetic_engine.lua, Unicode 17.0)
    ↓
Rime Dictionary & Phonetic Candidates (hindi_ai.dict.yaml, 212k+ entries)
    ↓
User Adaptive Learning History (hindi_ai.userdb)
    ↓
Output (Devanagari)
```

## Google API (Optional)

The Google API fallback is **disabled by default**. The core system works fully offline without it.

⚠️ **Warning**: Uses an **UNOFFICIAL** Google endpoint. Not documented, not supported by Google. May break anytime.

### Enable via environment variable

```bash
export HINDI_IME_GOOGLE_API=1
```

### Enable via config file

```bash
mkdir -p ~/.config/hindi-ime
echo '{"google_api": true}' > ~/.config/hindi-ime/config.json
```

### Priority

Environment variable > Config file > Default (off)

## Data Sources

- Common high-frequency Hinglish vocabulary (curated)
- Hindi WordNet (IIT Bombay, GPL license)
- Conversational corpus (anonymized, aggregated)
- Academic & technical terms
- WhatsApp conversation corpus (anonymized)

## Project Structure

```
hindi-ime/
├── rime/               Rime schema, dictionary, and Lua extensions
│   ├── hindi_ai.schema.yaml
│   ├── hindi_ai.dict.yaml
│   ├── rime.lua
│   └── lua/
│       ├── devanagari_phonetic_engine.lua
│       ├── space_commit.lua
│       └── smart_undo.lua
├── data/               Common dict + categorization sources
│   ├── categories/     Modular dictionaries (verbs, name, etc.)
│   └── common_dict.nim Unified dictionary loader
├── src/                Nim dictionary compiler & build sources
│   └── compile_rime_hindi.nim
├── tests/              Automated test suites (Lua unit tests)
│   ├── test_lua_phonetic_engine.lua
│   └── test_space_commit.lua
└── docs/               Media & demo assets
```

## Kharagpur Winter of Code (KWoC 2024-25)

We are officially participating in **KWoC 2024-25** organized by KOSS, IIT Kharagpur! Student contributors are welcome to explore and pick up curated issues:

- [Issue #6: Curate and Integrate 100+ High-Frequency Hinglish Chat Slang & Conversational Verbs](https://github.com/ayushhacksethically-code/hindi-ime/issues/6) (`kwoc`, `difficulty: medium`)
- [Issue #7: Build Comprehensive Automated Accuracy Benchmark Suite (200+ Real Sentences)](https://github.com/ayushhacksethically-code/hindi-ime/issues/7) (`kwoc`, `difficulty: hard`, `testing`)
- [Issue #8: Create Arch Linux (AUR) PKGBUILD and Debian (.deb) Packaging Automation](https://github.com/ayushhacksethically-code/hindi-ime/issues/8) (`kwoc`, `difficulty: hard`)
- [Issue #9: Ambiguity Resolution & Context-Aware Disambiguation for Colliding Phonetic Keys](https://github.com/ayushhacksethically-code/hindi-ime/issues/9) (`kwoc`, `difficulty: hard`)

Please review our [CONTRIBUTING.md](CONTRIBUTING.md) guidelines before submitting PRs.

## Contributing

Pull requests welcome! Especially for:

- More common Hinglish words
- Regional variations
- Other Indic languages (Tamil, Telugu, Bengali)
- Bug fixes

Open an issue first for major changes.

## Credits

- **Concept, direction, testing**: Project Maintainer & Community Contributors
- **AI assistance**: Gemini (Google) + DeepSeek
- **Built with**: Nim, Rime, Fcitx5
- **Dictionary**: Hindi WordNet (IIT Bombay, GPL)
- **Inspiration**: Google Input Tools (2009-2018)

## License

GPL-3.0 — see [LICENSE](LICENSE)

Licensed under GPL-3.0 because dictionary data is derived from Hindi WordNet (IIT Bombay, GPL).
