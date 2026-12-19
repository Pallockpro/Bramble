--!nocheck
-- Bramble Pro loader
--
--   local Pro = loadstring(game:HttpGet("https://bramble.thyanime.me/pro.luau"))()
--   local Bramble = Pro("YOUR-KEY")
--
-- Downloads the encrypted Pro build from the site, checks the key and decrypts it in memory.
-- The key comes from your Discord ticket; buy Pro at https://bramble.thyanime.me/#pricing.
-- Nothing secret is in this file: without the key the download is unreadable.

local BASE = "https://bramble.thyanime.me/pro/bramble-pro.dat"

local band, bor, bxor, bnot = bit32.band, bit32.bor, bit32.bxor, bit32.bnot
local rrotate, rshift = bit32.rrotate, bit32.rshift
local byte, char, sub, pack, unpack = string.byte, string.char, string.sub, string.pack, string.unpack
local concat = table.concat
local M = 4294967296

local K = {
	0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
	0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
	0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
	0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
	0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
	0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
	0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
	0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}

local w = table.create and table.create(64, 0) or {}

local function sha256(msg)
	local len = #msg
	msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64) .. pack(">I4I4", math.floor(len / 536870912), (len * 8) % M)
	local h1, h2, h3, h4 = 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a
	local h5, h6, h7, h8 = 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
	for pos = 1, #msg, 64 do
		for i = 1, 16 do
			w[i] = unpack(">I4", msg, pos + (i - 1) * 4)
		end
		for i = 17, 64 do
			local a, b = w[i - 15], w[i - 2]
			local s0 = bxor(rrotate(a, 7), rrotate(a, 18), rshift(a, 3))
			local s1 = bxor(rrotate(b, 17), rrotate(b, 19), rshift(b, 10))
			w[i] = (w[i - 16] + s0 + w[i - 7] + s1) % M
		end
		local a, b, c, d, e, f, g, h = h1, h2, h3, h4, h5, h6, h7, h8
		for i = 1, 64 do
			local S1 = bxor(rrotate(e, 6), rrotate(e, 11), rrotate(e, 25))
			local ch = bxor(band(e, f), band(bnot(e), g))
			local t1 = (h + S1 + ch + K[i] + w[i]) % M
			local S0 = bxor(rrotate(a, 2), rrotate(a, 13), rrotate(a, 22))
			local maj = bxor(band(a, b), band(a, c), band(b, c))
			h, g, f, e, d, c, b, a = g, f, e, (d + t1) % M, c, b, a, (t1 + S0 + maj) % M
		end
		h1, h2, h3, h4 = (h1 + a) % M, (h2 + b) % M, (h3 + c) % M, (h4 + d) % M
		h5, h6, h7, h8 = (h5 + e) % M, (h6 + f) % M, (h7 + g) % M, (h8 + h) % M
	end
	return pack(">I4I4I4I4I4I4I4I4", h1, h2, h3, h4, h5, h6, h7, h8)
end

local B64 = {}
do
	local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, 64 do
		B64[byte(alphabet, i)] = i - 1
	end
end

local function unbase64(s)
	s = string.gsub(s, "[^%w%+/=]", "")
	local out, n = {}, 0
	for i = 1, #s, 4 do
		local a, b, c, d = byte(s, i, i + 3)
		local x = B64[a] * 262144 + B64[b] * 4096 + (B64[c] or 0) * 64 + (B64[d] or 0)
		n += 1
		if c == 61 then
			out[n] = char(rshift(x, 16))
		elseif d == 61 then
			out[n] = char(rshift(x, 16), band(rshift(x, 8), 255))
		else
			out[n] = char(rshift(x, 16), band(rshift(x, 8), 255), band(x, 255))
		end
	end
	return concat(out)
end

local function tohex(s)
	return (string.gsub(s, ".", function(c)
		return string.format("%02x", byte(c))
	end))
end

-- game:HttpGet is how executors (Potassium and others) download; request() is the fallback some
-- of them also offer. HttpService only works on a server or in Studio, so it is tried last.
local function fetch(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" and body ~= "" then
		return body
	end
	local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
	if req then
		local rok, res = pcall(req, { Url = url, Method = "GET" })
		if rok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
			return res.Body
		end
	end
	local hok, hbody = pcall(function()
		return game:GetService("HttpService"):GetAsync(url)
	end)
	if hok and type(hbody) == "string" then
		return hbody
	end
	error("Bramble Pro: couldn't download Pro. Run this in an executor that supports game:HttpGet.", 0)
end

local function decrypt(text, key)
	local lines = string.split((string.gsub(text, "\r", "")), "\n")
	if lines[1] ~= "BRAMBLEPRO1" then
		error("Bramble Pro: couldn't read the download, try again in a minute.", 0)
	end
	local iter = tonumber(lines[2])
	local salt, nonce, check = unbase64(lines[3]), unbase64(lines[4]), lines[5]
	local k = sha256(salt .. string.upper((string.gsub(key, "^%s+", ""):gsub("%s+$", ""))))
	for _ = 2, iter do
		k = sha256(k .. salt)
	end
	if sub(tohex(sha256(k .. "bramble-check")), 1, 32) ~= check then
		error("Bramble Pro: that key didn't work. Check it against your Discord ticket.", 0)
	end
	local data = unbase64(lines[6])
	local out, parts = {}, {}
	local block = 0
	for pos = 1, #data, 32 do
		local ks = sha256(k .. nonce .. pack(">I4", block))
		local stop = math.min(pos + 31, #data)
		local n = 0
		for j = pos, stop do
			n += 1
			out[n] = bxor(byte(data, j), byte(ks, n))
		end
		block += 1
		parts[block] = char(table.unpack(out, 1, n))
	end
	return concat(parts)
end

return function(key)
	assert(type(key) == "string" and key ~= "", "Bramble Pro: pass your key, e.g. loader(\"YOUR-KEY\")")
	local source = decrypt(fetch(BASE), key)
	if type(loadstring) ~= "function" then
		error("Bramble Pro: this executor has no loadstring.", 0)
	end
	local chunk, err = loadstring(source, "=BramblePro")
	if not chunk then
		error("Bramble Pro: " .. tostring(err), 0)
	end
	return chunk()
end
