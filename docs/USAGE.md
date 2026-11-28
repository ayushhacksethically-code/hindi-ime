# Usage Guide

## Activating Hindi IME

1. Ensure Fcitx5 is running (`fcitx5 &`).
2. Switch input method to `hindi_ai` (default toggle is usually `Ctrl + Space` or `Super + Space`).

## Typing in Hinglish

Type phonetic Hinglish words as you naturally spell them:

- `namaste` → **नमस्ते**
- `aapka` → **आपका**
- `kya haal hai` → **क्या हाल है**
- `samasya` → **समस्या**
- `zindagi` → **ज़िंदगी**
- `bekhabar` → **बेख़बर**
- `samvaad` → **संवाद**
- `upahar` → **उपहार**
- `nirmaan` → **निर्माण**

## Single-Space Commit

The `hindi_ai` schema is configured with single-space commit:
- Typing a word and pressing `Space` immediately commits the top Devanagari candidate and inserts a single space.
- Number keys (`1` - `5`) can be pressed to pick alternative candidate suggestions.

## Candidate Window & Phonetic Fallback

- **`DG` Candidate Tag**: Candidate suggestions display a compact `DG` label (Devanagari) to keep the popup window minimal and unobtrusive on your screen.
- **Deterministic Phonetic Engine**: Even if a rare word or technical term is not in the dictionary, the pure Lua phonetic engine automatically converts your phonetic input into accurate Devanagari according to Unicode 17.0 core standards (e.g., `antariksh` → **अन्तरिक्ष**, `dhanyavaad` → **धन्यवाद**, `prashna` → **प्रश्न**).

