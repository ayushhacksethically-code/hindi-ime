# ==============================================================================
# Devanagari Phonetic Engine (Pure Deterministic Abugida Implementation)
# Complies with: Unicode 17.0 Core Specification (Sec 12.1)
#
# Characteristics:
# - Zero dictionary, 100% deterministic
# - Lowercase QWERTY only
# - Context A (Independent / Closed) vs Context B (Open Consonant)
# - Automatic Conjuncts (halant insertion between consecutive consonants)
# - 'a' key as inherent vowel closer
# ==============================================================================

import std/[strutils, unicode]

type
  ContextMode* = enum
    ContextA, # Neutral / Independent / Closed consonant / After matra or vowel
    ContextB  # Open consonant waiting for vowel/matra, inherent 'a', or next consonant

  PhoneticEngine* = object
    context: ContextMode
    openConsonant: string

proc initPhoneticEngine*(): PhoneticEngine =
  result.context = ContextA
  result.openConsonant = ""

proc transliterate*(engine: var PhoneticEngine, input: string): string =
  var res = ""
  var i = 0
  let n = input.len

  proc matchPrefix(prefix: string): bool =
    if i + prefix.len <= n and input[i ..< i + prefix.len] == prefix:
      return true
    return false

  while i < n:
    # -------------------------------------------------------------
    # 1. Escape Prefix '\'
    # -------------------------------------------------------------
    if input[i] == '\\':
      if i + 1 < n:
        res.add(input[i + 1])
        i += 2
      else:
        i += 1
      engine.context = ContextA
      continue

    # -------------------------------------------------------------
    # 2. Separator '\''
    # -------------------------------------------------------------
    if input[i] == '\'':
      # Invisible separator breaks digraphs and diphthongs
      i += 1
      continue

    # -------------------------------------------------------------
    # 3. Semicolon Prefix ';' (Rare letters, Vedic symbols, Avagraha, Digits)
    # -------------------------------------------------------------
    if input[i] == ';':
      if matchPrefix(";om"):
        res.add("ॐ")
        i += 3
        engine.context = ContextA
        continue
      elif matchPrefix(";ng"):
        if engine.context == ContextB: res.add("्")
        res.add("ङ")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(";ny"):
        if engine.context == ContextB: res.add("्")
        res.add("ञ")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(";m"):
        # Candrabindu ँ
        res.add("ँ")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(";h") or (i + 1 < n and input[i + 1] in {'k', 'p'}):
        # Visarga ः (direct ';h' or shortcut before stop like in du;kh)
        res.add("ः")
        if matchPrefix(";h"): i += 2 else: i += 1
        engine.context = ContextA
        continue
      elif matchPrefix(";a"):
        # Avagraha ऽ
        res.add("ऽ")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(";j"):
        # Unicode 17.0: Zero Width Joiner (ZWJ U+200D) for explicit half-forms / eyelash-RA
        res.add("\u200D")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(";n"):
        # Unicode 17.0: Zero Width Non-Joiner (ZWNJ U+200C) for explicit halant / preventing ligatures
        res.add("\u200C")
        i += 2
        engine.context = ContextA
        continue
      elif i + 1 < n and input[i + 1] in {'0'..'9'}:
        # Devanagari numerals (;2026 -> २०२६)
        let devDigits = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]
        i += 1
        while i < n and input[i] in {'0'..'9'}:
          res.add(devDigits[input[i].ord - '0'.ord])
          i += 1
        engine.context = ContextA
        continue

    # -------------------------------------------------------------
    # 4. Dot Prefix '.' (Retroflexes, Danda, Anusvara, Loanword matra)
    # -------------------------------------------------------------
    if input[i] == '.':
      if matchPrefix("..."):
        res.add("\u2026")
        i += 3
        engine.context = ContextA
        continue
      elif matchPrefix(".."):
        res.add("॥")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(".c"):
        # Candrabindu ँ
        res.add("ँ")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(".h"):
        # Visarga ः
        res.add("ः")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(".o"):
        # English loanword vowel/matra ॉ / ऑ
        if engine.context == ContextB:
          res.add("ॉ")
        else:
          res.add("ऑ")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(".th"):
        if engine.context == ContextB: res.add("्")
        res.add("ठ")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(".dh/"):
        if engine.context == ContextB: res.add("्")
        res.add("ढ़")
        i += 4
        engine.context = ContextB
        continue
      elif matchPrefix(".dh"):
        if engine.context == ContextB: res.add("्")
        res.add("ढ")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(".d/"):
        if engine.context == ContextB: res.add("्")
        res.add("ड़")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(".d"):
        if engine.context == ContextB: res.add("्")
        res.add("ड")
        i += 2
        engine.context = ContextB
        continue
      elif matchPrefix(".rr"):
        if engine.context == ContextB: res.add("्")
        res.add("ऱ")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(".rh"):
        if engine.context == ContextB: res.add("्")
        res.add("ढ़")
        i += 3
        engine.context = ContextB
        continue
      elif matchPrefix(".r"):
        if engine.context == ContextB: res.add("्")
        res.add("ड़")
        i += 2
        engine.context = ContextB
        continue
      elif matchPrefix(".t"):
        if engine.context == ContextB: res.add("्")
        res.add("ट")
        i += 2
        engine.context = ContextB
        continue
      elif matchPrefix(".s"):
        if engine.context == ContextB: res.add("्")
        res.add("ष")
        i += 2
        engine.context = ContextB
        continue
      elif matchPrefix(".n"):
        if engine.context == ContextB: res.add("्")
        res.add("ण")
        i += 2
        engine.context = ContextB
        continue
      elif matchPrefix(".m"):
        # Anusvara ं
        res.add("ं")
        i += 2
        engine.context = ContextA
        continue
      elif matchPrefix(".l"):
        if engine.context == ContextB: res.add("्")
        res.add("ळ")
        i += 2
        engine.context = ContextB
        continue
      else:
        # Lone dot: Purna Virama (Danda) ।
        res.add("।")
        i += 1
        engine.context = ContextA
        continue

    # -------------------------------------------------------------
    # 5. Explicit Halant 'x'
    # -------------------------------------------------------------
    if input[i] == 'x':
      res.add("्")
      i += 1
      engine.context = ContextA
      continue

    # -------------------------------------------------------------
    # 6. Dedicated Traditional Ligatures (क्ष, ज्ञ, श्र, त्र)
    # -------------------------------------------------------------
    if matchPrefix("ksh"):
      if engine.context == ContextB: res.add("्")
      res.add("क्ष")
      i += 3
      engine.context = ContextB
      continue
    elif matchPrefix("jny"):
      if engine.context == ContextB: res.add("्")
      res.add("ज्ञ")
      i += 3
      engine.context = ContextB
      continue
    elif matchPrefix("shr"):
      if engine.context == ContextB: res.add("्")
      res.add("श्र")
      i += 3
      engine.context = ContextB
      continue
    elif matchPrefix("tr"):
      if engine.context == ContextB: res.add("्")
      res.add("त्र")
      i += 2
      engine.context = ContextB
      continue

    # -------------------------------------------------------------
    # 7. Nukta Consonants (Base + '/') or Single-key Shortcuts
    # -------------------------------------------------------------
    if matchPrefix("kh/"):
      if engine.context == ContextB: res.add("्")
      res.add("ख़")
      i += 3
      engine.context = ContextB
      continue
    elif matchPrefix("g/"):
      if engine.context == ContextB: res.add("्")
      res.add("ग़")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("k/") or input[i] == 'q':
      if engine.context == ContextB: res.add("्")
      res.add("क़")
      i += (if input[i] == 'q': 1 else: 2)
      engine.context = ContextB
      continue
    elif matchPrefix("j/") or input[i] == 'z':
      if engine.context == ContextB: res.add("्")
      res.add("ज़")
      i += (if input[i] == 'z': 1 else: 2)
      engine.context = ContextB
      continue
    elif matchPrefix("ph/") or input[i] == 'f':
      if engine.context == ContextB: res.add("्")
      res.add("फ़")
      i += (if input[i] == 'f': 1 else: 3)
      engine.context = ContextB
      continue

    # -------------------------------------------------------------
    # 8. Standard Multi-character Consonants (Longest Match)
    # -------------------------------------------------------------
    if matchPrefix("chh"):
      if engine.context == ContextB: res.add("्")
      res.add("छ")
      i += 3
      engine.context = ContextB
      continue
    elif matchPrefix("ch"):
      if engine.context == ContextB: res.add("्")
      res.add("च")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("kh"):
      if engine.context == ContextB: res.add("्")
      res.add("ख")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("gh"):
      if engine.context == ContextB: res.add("्")
      res.add("घ")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("jh"):
      if engine.context == ContextB: res.add("्")
      res.add("झ")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("th"):
      if engine.context == ContextB: res.add("्")
      res.add("थ")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("dh"):
      if engine.context == ContextB: res.add("्")
      res.add("ध")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("ph"):
      if engine.context == ContextB: res.add("्")
      res.add("फ")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("bh"):
      if engine.context == ContextB: res.add("्")
      res.add("भ")
      i += 2
      engine.context = ContextB
      continue
    elif matchPrefix("sh"):
      if engine.context == ContextB: res.add("्")
      res.add("श")
      i += 2
      engine.context = ContextB
      continue

    # -------------------------------------------------------------
    # 9. Vowels (Multi-char first, then single-char)
    # -------------------------------------------------------------
    if matchPrefix("rri"):
      if engine.context == ContextB:
        res.add("ृ")
      else:
        res.add("ऋ")
      i += 3
      engine.context = ContextA
      continue
    elif matchPrefix("aa"):
      if engine.context == ContextB:
        res.add("ा")
      else:
        res.add("आ")
      i += 2
      engine.context = ContextA
      continue
    elif matchPrefix("ii") or matchPrefix("ee"):
      if engine.context == ContextB:
        res.add("ी")
      else:
        res.add("ई")
      i += 2
      engine.context = ContextA
      continue
    elif matchPrefix("uu") or matchPrefix("oo"):
      if engine.context == ContextB:
        res.add("ू")
      else:
        res.add("ऊ")
      i += 2
      engine.context = ContextA
      continue
    elif matchPrefix("ai"):
      if engine.context == ContextB:
        res.add("ै")
      else:
        res.add("ऐ")
      i += 2
      engine.context = ContextA
      continue
    elif matchPrefix("au"):
      if engine.context == ContextB:
        res.add("ौ")
      else:
        res.add("औ")
      i += 2
      engine.context = ContextA
      continue
    elif input[i] == 'a':
      # Core Rule: After an open consonant, 'a' keeps inherent vowel (emits nothing, closes)
      if engine.context == ContextB:
        engine.context = ContextA
      else:
        res.add("अ")
        engine.context = ContextA
      i += 1
      continue
    elif input[i] == 'i':
      if engine.context == ContextB:
        res.add("ि")
      else:
        res.add("इ")
      i += 1
      engine.context = ContextA
      continue
    elif input[i] == 'u':
      if engine.context == ContextB:
        res.add("ु")
      else:
        res.add("उ")
      i += 1
      engine.context = ContextA
      continue
    elif input[i] == 'e':
      if engine.context == ContextB:
        res.add("े")
      else:
        res.add("ए")
      i += 1
      engine.context = ContextA
      continue
    elif input[i] == 'o':
      if engine.context == ContextB:
        res.add("ो")
      else:
        res.add("ओ")
      i += 1
      engine.context = ContextA
      continue

    # -------------------------------------------------------------
    # 10. Single-character Consonants
    # -------------------------------------------------------------
    let c = input[i]
    var cons = ""
    case c
    of 'k': cons = "क"
    of 'g': cons = "ग"
    of 'j': cons = "ज"
    of 't': cons = "त"
    of 'd': cons = "द"
    of 'n': cons = "न"
    of 'p': cons = "प"
    of 'b': cons = "ब"
    of 'm': cons = "म"
    of 'y': cons = "य"
    of 'r': cons = "र"
    of 'l': cons = "ल"
    of 'v', 'w': cons = "व"
    of 's': cons = "स"
    of 'h': cons = "ह"
    else: cons = ""

    if cons.len > 0:
      if engine.context == ContextB:
        # Automatic conjunct halant between consecutive consonants
        res.add("्")
      res.add(cons)
      i += 1
      engine.context = ContextB
      continue

    # -------------------------------------------------------------
    # 11. Whitespace, Punctuation and Non-Devanagari characters
    # -------------------------------------------------------------
    res.add(input[i])
    i += 1
    engine.context = ContextA

  return res

proc transliterateSentence*(text: string): string =
  var engine = initPhoneticEngine()
  return engine.transliterate(text)

when isMainModule:
  import std/os
  if paramCount() > 0:
    let input = commandLineParams().join(" ")
    echo transliterateSentence(input)
  else:
    echo "Devanagari Phonetic Engine (Pure Deterministic)"
    echo "Usage: devanagari_phonetic_engine <qwerty_input>"
