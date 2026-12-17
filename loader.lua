-- loader: fetch protected payload, verify integrity, run
local URL = "https://raw.githubusercontent.com/xxdowanaxx/Celery-3/main/Celery-lol.lua"
local EXPECTED = "ca642d05d1b25525a7f2ccc5654d6881"
local LENGTH = 76020

local ok, t = pcall(function()
	return game:HttpGet(URL)
end)
if not ok or type(t) ~= "string" then
	warn("[celery] load failed")
	return
end
if #t ~= LENGTH then
	warn("[celery] integrity check failed")
	return
end

local function hash(source, cut, length)
    local bytes = buffer.fromstring(source)
    local n = #source
    local h1, h2, h3, h4 = 0x1d8e4c37, 0x5f3a2b61, 0x2c7e9d14, 0x4b6a1f83
    local m1, m2, m3, m4 = 0x19e377, 0x1b873d, 0x16a09f, 0x1c2b2b
    local readu32, readu8, lrotate, xor = buffer.readu32, buffer.readu8, bit32.lrotate, bit32.bxor
    local function absorb(from, to)
        local i = from
        while i + 16 <= to do
            h1 = lrotate(xor(h1, readu32(bytes, i)) * m1 % 4294967296, 13)
            h2 = lrotate(xor(h2, readu32(bytes, i + 4)) * m2 % 4294967296, 13)
            h3 = lrotate(xor(h3, readu32(bytes, i + 8)) * m3 % 4294967296, 13)
            h4 = lrotate(xor(h4, readu32(bytes, i + 12)) * m4 % 4294967296, 13)
            i += 16
        end
        while i < to do
            h1 = lrotate(xor(h1, readu8(bytes, i)) * m1 % 4294967296, 7)
            i += 1
        end
    end
    absorb(0, cut)
    absorb(cut + length, n)
    h1 = xor(h1, cut)
    h2 = xor(h2, n - cut - length)
    for _ = 1, 4 do
        h1 = lrotate(xor(h1, h2) * m1 % 4294967296, 11)
        h2 = lrotate(xor(h2, h3) * m2 % 4294967296, 11)
        h3 = lrotate(xor(h3, h4) * m3 % 4294967296, 11)
        h4 = lrotate(xor(h4, h1) * m4 % 4294967296, 11)
    end
    return string.format("%08x%08x%08x%08x", h1, h2, h3, h4)
end

if hash(t, 0, 0) ~= EXPECTED then
	warn("[celery] integrity check failed")
	return
end

local f = loadstring(t)
if not f then
	warn("[celery] compile failed")
	return
end
return f()
