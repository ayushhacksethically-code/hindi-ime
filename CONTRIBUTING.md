# Contributing to Hindi IME

Bhai, contribute kar — Hindi IME ko aur better aur robust banate hain!

---

## How to Test Your Changes Safely

You do NOT need to install the IME system-wide to test your changes:

### 1. Test Phonetic Engine & Transliteration (Pure Lua)
Run the automated Lua test suite in isolation:
```bash
lua tests/test_lua_phonetic_engine.lua
lua tests/test_space_commit.lua
```
All 64+ automated test cases (covering Unicode 17.0 core Devanagari rules, conjuncts, matras, and space commit) must pass at 100%.

### 2. Test Dictionary Compiler
If you modify vocabulary in `data/categories/*.nim`:
```bash
nim c -d:release src/compile_rime_hindi.nim
./src/compile_rime_hindi
```
This will compile and regenerate `rime/hindi_ai.dict.yaml` with updated frequencies, deduplication, and Roman phonetic keys.

### 3. Full IME Local Test (Completely Reversible)
```bash
./install.sh --dry-run   # Shows target files without making changes
./install.sh             # Deploys schema, dictionary, and Lua extensions
```
If you ever want to revert or test clean removal:
```bash
./uninstall.sh
```

---

## Ways to Contribute

### 1. Report Errors / Misspellings (Sabse Aasan Kaam)
Agar koi common Hinglish word galat Hindi me convert ho raha hai, toh GitHub par issue open karein:

```text
Input: jaan
Output: जाआँच
Expected: जान
Type: Daily Chat / Informal
```

### 2. Add Missing Words & Vocabulary
Apne daily use ya area ke common words add karein:

```nim
result["jaan"] = @["जान"]
result["kasam"] = @["कसम"]
```

1. Relevant file me add karein (`data/categories/whatsapp_chat.nim`, `data/categories/verbs.nim`, `data/categories/misc.nim`, etc.).
2. **Project Rule on Personal Names:** Common categories me personal names (vyakti ke naam) strictly prohibited hain. Names sirf `data/categories/name.nim` me hi add kiye ja sakte hain.
3. Dictionary compile karein:
   ```bash
   nim c -d:release src/compile_rime_hindi.nim
   ./src/compile_rime_hindi
   fcitx5 -r -d
   ```
4. Verify karein aur PR submit karein.

### 3. Improve Phonetic Rules & Engine
Transliteration rules ko optimize karein ya naye edge cases handle karein (`rime/lua/devanagari_phonetic_engine.lua`).

### 4. Enhance Documentation & Test Cases
Naye unit test cases add karein (`tests/test_lua_phonetic_engine.lua`) ya documentation me examples improve karein.

---

## Pull Request Guidelines

1. Fork the repository.
2. Create your feature branch:
   ```bash
   git checkout -b feature/nayi-vocabulary
   ```
3. Make your changes and test locally:
   ```bash
   lua tests/test_lua_phonetic_engine.lua
   ```
4. Commit your changes:
   ```bash
   git commit -m "dict: add 50 daily conversational words"
   ```
5. Push to your fork:
   ```bash
   git push origin feature/nayi-vocabulary
   ```
6. Open a Pull Request on GitHub with a clear description of what was added or fixed.

---

## Contribution Rules

- **Friendly raho:** Sabhi contributors aur learners ka welcome hai.
- **Test before PR:** Unit tests aur dictionary compiler run karke verify karein.
- **Focused PRs:** Ek PR me ek focused kaam karein taaki review karna aasan ho.
- **Zero Personal Names:** General vocabulary categories me personal names strictly forbidden hain.

---

## Content Policy

This IME includes common colloquial Hindi/Hinglish expletives and slang as part of natural everyday language for creative writing, realistic dialogue, and informal chat. We treat these as legitimate vocabulary.

**However, we strictly DO NOT include:**
- Casteist slurs
- Communal or religious slurs
- Hate speech or targeted harassment against any group

---

Bhai, chalo milkar Hindi typing ko Linux par blazing fast banate hain! 🇮🇳
