-- ==============================================================================
-- Devanagari Phonetic Engine (Rime Lua Translator)
-- Complies with: docs/PHONETIC_MAPPING_SPEC.md (Version 1.0)
--
-- Pure Deterministic Abugida Rule Engine for Fcitx5-Rime
-- Runs inside Rime's event loop at C-level speed (<0.1ms)
-- ==============================================================================

local function transliterate(input)
    if not input or input == "" then return "" end

    local res = {}
    local i = 1
    local n = #input

    -- ContextMode: 0 = ContextA (Independent/Closed), 1 = ContextB (Open Consonant)
    local context = 0

    local function matchPrefix(prefix)
        local len = #prefix
        if i + len - 1 <= n and input:sub(i, i + len - 1) == prefix then
            return true
        end
        return false
    end

    while i <= n do
        local c = input:sub(i, i)

        -- 1. Escape Prefix '\'
        if c == "\\" then
            if i + 1 <= n then
                table.insert(res, input:sub(i + 1, i + 1))
                i = i + 2
            else
                i = i + 1
            end
            context = 0

        -- 2. Separator '\''
        elseif c == "'" then
            i = i + 1

        -- 3. Semicolon Prefix ';'
        elseif c == ";" then
            if matchPrefix(";om") then
                table.insert(res, "ॐ")
                i = i + 3
                context = 0
            elseif matchPrefix(";ng") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ङ")
                i = i + 3
                context = 1
            elseif matchPrefix(";ny") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ञ")
                i = i + 3
                context = 1
            elseif matchPrefix(";m") then
                table.insert(res, "ँ")
                i = i + 2
                context = 0
            elseif matchPrefix(";h") or (i + 1 <= n and (input:sub(i + 1, i + 1) == "k" or input:sub(i + 1, i + 1) == "p")) then
                table.insert(res, "ः")
                if matchPrefix(";h") then i = i + 2 else i = i + 1 end
                context = 0
            elseif matchPrefix(";a") then
                table.insert(res, "ऽ")
                i = i + 2
                context = 0
            elseif matchPrefix(";j") then
                table.insert(res, "\226\128\141") -- U+200D ZWJ
                i = i + 2
                context = 0
            elseif matchPrefix(";n") then
                table.insert(res, "\226\128\140") -- U+200C ZWNJ
                i = i + 2
                context = 0
            elseif i + 1 <= n and input:sub(i + 1, i + 1):match("%d") then
                local devDigits = {"०", "१", "२", "३", "४", "५", "६", "७", "८", "९"}
                local digitVal = tonumber(input:sub(i + 1, i + 1))
                table.insert(res, devDigits[digitVal + 1])
                i = i + 2
                context = 0
            else
                table.insert(res, ";")
                i = i + 1
                context = 0
            end

        -- 4. Dot Prefix '.'
        elseif c == "." then
            if matchPrefix("..") then
                table.insert(res, "॥")
                i = i + 2
                context = 0
            elseif matchPrefix(".o") then
                if context == 1 then
                    table.insert(res, "ॉ")
                else
                    table.insert(res, "ऑ")
                end
                i = i + 2
                context = 0
            elseif matchPrefix(".th") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ठ")
                i = i + 3
                context = 1
            elseif matchPrefix(".dh/") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ढ़")
                i = i + 4
                context = 1
            elseif matchPrefix(".dh") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ढ")
                i = i + 3
                context = 1
            elseif matchPrefix(".d/") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ड़")
                i = i + 3
                context = 1
            elseif matchPrefix(".d") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ड")
                i = i + 2
                context = 1
            elseif matchPrefix(".rr") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ऱ")
                i = i + 3
                context = 1
            elseif matchPrefix(".rh") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ढ़")
                i = i + 3
                context = 1
            elseif matchPrefix(".r") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ड़")
                i = i + 2
                context = 1
            elseif matchPrefix(".t") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ट")
                i = i + 2
                context = 1
            elseif matchPrefix(".s") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ष")
                i = i + 2
                context = 1
            elseif matchPrefix(".n") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ण")
                i = i + 2
                context = 1
            elseif matchPrefix(".m") then
                table.insert(res, "ं")
                i = i + 2
                context = 0
            elseif matchPrefix(".l") then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, "ळ")
                i = i + 2
                context = 1
            else
                table.insert(res, "।")
                i = i + 1
                context = 0
            end

        -- 5. Explicit Halant 'x'
        elseif c == "x" then
            table.insert(res, "्")
            i = i + 1
            context = 0

        -- 6. Dedicated Ligatures
        elseif matchPrefix("ksh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "क्ष")
            i = i + 3
            context = 1
        elseif matchPrefix("jny") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "ज्ञ")
            i = i + 3
            context = 1
        elseif matchPrefix("shr") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "श्र")
            i = i + 3
            context = 1
        elseif matchPrefix("tr") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "त्र")
            i = i + 2
            context = 1

        -- 7. Nukta Consonants
        elseif matchPrefix("kh/") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "ख़")
            i = i + 3
            context = 1
        elseif matchPrefix("g/") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "ग़")
            i = i + 2
            context = 1
        elseif matchPrefix("k/") or c == "q" then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "क़")
            i = i + (c == "q" and 1 or 2)
            context = 1
        elseif matchPrefix("j/") or c == "z" then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "ज़")
            i = i + (c == "z" and 1 or 2)
            context = 1
        elseif matchPrefix("ph/") or c == "f" then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "फ़")
            i = i + (c == "f" and 1 or 3)
            context = 1

        -- 8. Multi-char Consonants
        elseif matchPrefix("chh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "छ")
            i = i + 3
            context = 1
        elseif matchPrefix("ch") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "च")
            i = i + 2
            context = 1
        elseif matchPrefix("kh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "ख")
            i = i + 2
            context = 1
        elseif matchPrefix("gh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "घ")
            i = i + 2
            context = 1
        elseif matchPrefix("jh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "झ")
            i = i + 2
            context = 1
        elseif matchPrefix("th") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "थ")
            i = i + 2
            context = 1
        elseif matchPrefix("dh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "ध")
            i = i + 2
            context = 1
        elseif matchPrefix("ph") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "फ")
            i = i + 2
            context = 1
        elseif matchPrefix("bh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "भ")
            i = i + 2
            context = 1
        elseif matchPrefix("sh") then
            if context == 1 then table.insert(res, "्") end
            table.insert(res, "श")
            i = i + 2
            context = 1

        -- 9. Vowels
        elseif matchPrefix("rri") then
            table.insert(res, context == 1 and "ृ" or "ऋ")
            i = i + 3
            context = 0
        elseif matchPrefix("aa") then
            table.insert(res, context == 1 and "ा" or "आ")
            i = i + 2
            context = 0
        elseif matchPrefix("ii") or matchPrefix("ee") then
            table.insert(res, context == 1 and "ी" or "ई")
            i = i + 2
            context = 0
        elseif matchPrefix("uu") or matchPrefix("oo") then
            table.insert(res, context == 1 and "ू" or "ऊ")
            i = i + 2
            context = 0
        elseif matchPrefix("ai") then
            table.insert(res, context == 1 and "ै" or "ऐ")
            i = i + 2
            context = 0
        elseif matchPrefix("au") then
            table.insert(res, context == 1 and "ौ" or "औ")
            i = i + 2
            context = 0
        elseif c == "a" then
            if context == 1 then
                context = 0
            else
                table.insert(res, "अ")
                context = 0
            end
            i = i + 1
        elseif c == "i" then
            table.insert(res, context == 1 and "ि" or "इ")
            i = i + 1
            context = 0
        elseif c == "u" then
            table.insert(res, context == 1 and "ु" or "उ")
            i = i + 1
            context = 0
        elseif c == "e" then
            table.insert(res, context == 1 and "े" or "ए")
            i = i + 1
            context = 0
        elseif c == "o" then
            table.insert(res, context == 1 and "ो" or "ओ")
            i = i + 1
            context = 0

        -- 10. Single Consonants
        else
            local singleCons = {
                k="क", g="ग", j="ज", t="त", d="द", n="न",
                p="प", b="ब", m="म", y="य", r="र", l="ल",
                v="व", w="व", s="स", h="ह"
            }
            local mapped = singleCons[c]
            if mapped then
                if context == 1 then table.insert(res, "्") end
                table.insert(res, mapped)
                i = i + 1
                context = 1
            else
                table.insert(res, c)
                i = i + 1
                context = 0
            end
        end
    end

    return table.concat(res, "")
end

local function log_debug(msg)
    local f = io.open("/tmp/rime_devanagari.log", "a")
    if f then
        f:write(os.date("%Y-%m-%d %H:%M:%S") .. " [devanagari] " .. tostring(msg) .. "\n")
        f:close()
    end
end

local function translator(input, seg)
    if not input or input == "" then return end
    local dev = transliterate(input)
    if dev and dev ~= "" then
        log_debug("Input: '" .. input .. "' -> Output: '" .. dev .. "'")
        if Candidate then
            -- If dev contains unmapped ASCII letters (e.g. untransliterated 'c' in 'doctor'),
            -- do not yield it as top rank so dictionary loanwords can take precedence.
            local has_ascii = dev:match("[a-zA-Z]") ~= nil
            if not has_ascii then
                local cand = Candidate("phonetic_rule", seg.start, seg._end, dev, "Devanagari")
                cand.quality = 100 -- Ensure top rank for valid Devanagari
                yield(cand)
            end
        end
    end
end

return {
    transliterate = transliterate,
    translator = translator
}
