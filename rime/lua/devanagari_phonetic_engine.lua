-- ==============================================================================
-- Devanagari Phonetic Engine (Rime Lua Translator)  --  spec version 1.0
--
-- Table-driven, longest-match transliterator. Same public interface as before:
--   require("devanagari_phonetic_engine").transliterate(input) -> text, unmapped
--   require("devanagari_phonetic_engine").translator(input, seg)  (Rime)
--
-- Works on Lua 5.1 / LuaJIT / 5.3 / 5.4 (no utf8 library, no bit operators).
-- ==============================================================================

local DEBUG = false  -- set true to log every conversion to /tmp

-- Encode a BMP code point (U+0800..U+FFFF) as UTF-8 without the utf8 library.
local function cp(n)
    return string.char(224 + math.floor(n / 4096),
                       128 + math.floor(n / 64) % 64,
                       128 + n % 64)
end

local VIRAMA   = cp(0x094D)
local NUKTA    = cp(0x093C)
local ZWNJ     = cp(0x200C)
local ZWJ      = cp(0x200D)
local ELLIPSIS = cp(0x2026)

-- ---------------------------------------------------------------------------
-- Consonant tokens (key = QWERTY input). nukta=true means the output already
-- carries U+093C, so a following "/" is not consumed.
-- ---------------------------------------------------------------------------
local function C(t) return { t = t } end
local function N(base) return { t = base .. NUKTA, nukta = true } end
local function J(a, b) return { t = a .. VIRAMA .. b } end

local CONS = {
    -- क-वर्ग
    k = C("क"), kh = C("ख"), g = C("ग"), gh = C("घ"), [";ng"] = C("ङ"),
    -- च-वर्ग
    ch = C("च"), chh = C("छ"), j = C("ज"), jh = C("झ"), [";ny"] = C("ञ"),
    -- ट-वर्ग (retroflex, dot prefix)
    [".t"] = C("ट"), [".th"] = C("ठ"), [".d"] = C("ड"), [".dh"] = C("ढ"), [".n"] = C("ण"),
    -- त-वर्ग
    t = C("त"), th = C("थ"), d = C("द"), dh = C("ध"), n = C("न"),
    -- प-वर्ग
    p = C("प"), ph = C("फ"), b = C("ब"), bh = C("भ"), m = C("म"),
    -- अंतःस्थ
    y = C("य"), r = C("र"), l = C("ल"), v = C("व"), w = C("व"),
    -- ऊष्म
    sh = C("श"), [".s"] = C("ष"), s = C("स"), h = C("ह"),
    -- optional
    [".l"] = C("ळ"),
    -- nukta shortcuts (general form is <consonant>/ )
    q = N("क"), z = N("ज"), f = N("फ"), [".rr"] = C("ऱ"), [".r"] = N("ड"), [".rh"] = N("ढ"),
    -- the only two conjunct exceptions
    ksh = J("क", "ष"), jny = J("ज", "ञ"),
}

-- ---------------------------------------------------------------------------
-- Vowel tokens: ind = independent form, mat = dependent sign (nil for inherent a)
-- ---------------------------------------------------------------------------
local VOW = {
    a = { ind = "अ" },
    aa = { ind = "आ", mat = "ा" },
    i = { ind = "इ", mat = "ि" },
    ii = { ind = "ई", mat = "ी" }, ee = { ind = "ई", mat = "ी" },
    u = { ind = "उ", mat = "ु" },
    uu = { ind = "ऊ", mat = "ू" }, oo = { ind = "ऊ", mat = "ू" },
    rri = { ind = "ऋ", mat = "ृ" },
    e = { ind = "ए", mat = "े" },
    ai = { ind = "ऐ", mat = "ै" },
    o = { ind = "ओ", mat = "ो" },
    au = { ind = "औ", mat = "ौ" },
    [".o"] = { ind = "ऑ", mat = "ॉ" },
}

-- ---------------------------------------------------------------------------
-- context: 0 = Context A (independent vowels), 1 = Context B (open consonant)
-- Returns: output string, unmapped (true if an unescaped ASCII letter passed through)
-- ---------------------------------------------------------------------------
local function transliterate(input)
    if not input or input == "" then return "", false end

    local res, i, n = {}, 1, #input
    local context = 0
    local unmapped = false

    local function push(s) res[#res + 1] = s end
    local function starts(p) return input:sub(i, i + #p - 1) == p end

    while i <= n do
        local c = input:sub(i, i)

        if c == "\\" then                       -- escape: next key literally
            if i < n then push(input:sub(i + 1, i + 1)) end
            i = i + 2
            context = 0

        elseif c == "'" then                    -- separator: prints nothing
            i = i + 1

        elseif starts(";om") then push("ॐ"); i = i + 3; context = 0
        elseif starts(";m") then push("ँ"); i = i + 2; context = 0
        elseif starts(";j") then push(ZWJ); i = i + 2; context = 0
        elseif starts(";n") and not starts(";ng") and not starts(";ny") then push(ZWNJ); i = i + 2; context = 0
        elseif starts(";h") then push("ः"); i = i + 2; context = 0
        elseif c == ";" and i < n and input:sub(i + 1, i + 1):match("[kp]") then
            push("ः"); i = i + 1; context = 0
        elseif starts(";a") then push("ऽ"); i = i + 2; context = 0
        elseif c == ";" and input:sub(i + 1, i + 1):match("%d") then
            -- optional: ';' + digits -> Devanagari digits, e.g. ;2026 -> २०२६
            i = i + 1
            while i <= n and input:sub(i, i):match("%d") do
                push(cp(0x0966 + tonumber(input:sub(i, i))))
                i = i + 1
            end
            context = 0
        elseif starts("...") then push(ELLIPSIS); i = i + 3; context = 0
        elseif starts("..") then push("॥"); i = i + 2; context = 0
        elseif starts(".h") then push("ः"); i = i + 2; context = 0
        elseif starts(".c") then push("ँ"); i = i + 2; context = 0
        elseif starts(".m") then push("ं"); i = i + 2; context = 0

        else
            local matched = false
            for len = 4, 1, -1 do
                local tok = input:sub(i, i + len - 1)
                if #tok == len then
                    local v = VOW[tok]
                    local k = CONS[tok]
                    if v then
                        i = i + len
                        if context == 1 then
                            if v.mat then push(v.mat) end   -- inherent a prints nothing
                        else
                            push(v.ind)
                        end
                        context = 0
                        matched = true
                        break
                    elseif k then
                        i = i + len
                        if context == 1 then push(VIRAMA) end
                        push(k.t)
                        if not k.nukta and input:sub(i, i) == "/" then
                            push(NUKTA)                      -- general nukta key
                            i = i + 1
                        end
                        context = 1
                        matched = true
                        break
                    end
                end
            end

            if not matched then
                if c == "x" then                -- halant only after a consonant
                    if context == 1 then
                        push(VIRAMA)
                        i = i + 1
                        if input:sub(i, i) == "x" then   -- xx = halant + ZWNJ
                            push(ZWNJ)
                            i = i + 1
                        end
                    else
                        push("x")
                        unmapped = true
                        i = i + 1
                    end
                    context = 0
                elseif c == "." then            -- danda, or decimal point between digits
                    local prev = input:sub(i - 1, i - 1)
                    local nxt = input:sub(i + 1, i + 1)
                    if i > 1 and prev:match("%d") and nxt:match("%d") then
                        push(".")
                    else
                        push("।")
                    end
                    i = i + 1
                    context = 0
                elseif c == ";" then            -- lone semicolon prefix: wait for next key, don't yield candidate
                    push(";")
                    unmapped = true
                    i = i + 1
                    context = 0
                else                            -- anything else passes through
                    push(c)
                    if c:match("%a") then unmapped = true end
                    i = i + 1
                    context = 0
                end
            end
        end
    end

    return table.concat(res, ""), unmapped
end

local function log_debug(msg)
    if not DEBUG then return end
    local f = io.open("/tmp/rime_devanagari.log", "a")
    if f then
        f:write(os.date("%Y-%m-%d %H:%M:%S") .. " [devanagari] " .. tostring(msg) .. "\n")
        f:close()
    end
end

local function translator(input, seg)
    if not input or input == "" then return end
    local dev, unmapped = transliterate(input)
    -- An unescaped ASCII letter (e.g. lone 'c') means the input is not pure
    -- Devanagari; stay silent so dictionary candidates can take over.
    if dev == "" or unmapped then return end
    log_debug("Input: '" .. input .. "' -> Output: '" .. dev .. "'")
    if Candidate then
        local cand = Candidate("phonetic_rule", seg.start, seg._end, dev, "DG")
        cand.quality = 100
        yield(cand)
    end
end

return {
    transliterate = transliterate,
    translator = translator,
}
