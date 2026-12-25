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
local rrotate, lrotate, rshift = bit32.rrotate, bit32.lrotate, bit32.rshift
local byte, char, sub, pack, unpack = string.byte, string.char, string.sub, string.pack, string.unpack
local concat = table.concat
local M = 4294967296
local BUF = type(buffer) == "table" and buffer or nil

-- Unlocking is split across frames: whenever a step has run for a few milliseconds the
-- loader waits for the next frame, so the game never freezes while Pro loads.
local function breather()
	local canYield = type(task) == "table" and type(task.wait) == "function" and coroutine.isyieldable()
	local last = os.clock()
	return function(force)
		if canYield and (force or os.clock() - last > 0.006) then
			task.wait()
			last = os.clock()
		end
	end
end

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

-- Large base64 straight into a buffer: no per-byte strings or tables.
local function unbase64buf(s, breathe)
	s = string.gsub(s, "[^%w%+/=]", "")
	local n = #s
	local padding = sub(s, -2) == "==" and 2 or (sub(s, -1) == "=" and 1 or 0)
	local size = n // 4 * 3 - padding
	local out = BUF.create(size)
	local writeu8 = BUF.writeu8
	local o = 0
	for i = 1, n, 4 do
		local a, b, c, d = byte(s, i, i + 3)
		local x = B64[a] * 262144 + B64[b] * 4096 + (B64[c] or 0) * 64 + (B64[d] or 0)
		writeu8(out, o, rshift(x, 16))
		if o + 1 < size then
			writeu8(out, o + 1, band(rshift(x, 8), 255))
		end
		if o + 2 < size then
			writeu8(out, o + 2, band(x, 255))
		end
		o += 3
		if i % 16384 == 1 then
			breathe()
		end
	end
	return out, size
end

-- ChaCha20 (RFC 8439), counter starting at 0. One block gives 64 bytes of keystream.
local function chachaBlock(k, n1, n2, n3, counter, out)
	local c0, c1, c2, c3 = 0x61707865, 0x3320646e, 0x79622d32, 0x6b206574
	local x0, x1, x2, x3 = c0, c1, c2, c3
	local x4, x5, x6, x7, x8, x9, x10, x11 = k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8]
	local x12, x13, x14, x15 = counter, n1, n2, n3
	for _ = 1, 10 do
		x0 = (x0 + x4) % M; x12 = lrotate(bxor(x12, x0), 16); x8 = (x8 + x12) % M; x4 = lrotate(bxor(x4, x8), 12)
		x0 = (x0 + x4) % M; x12 = lrotate(bxor(x12, x0), 8); x8 = (x8 + x12) % M; x4 = lrotate(bxor(x4, x8), 7)
		x1 = (x1 + x5) % M; x13 = lrotate(bxor(x13, x1), 16); x9 = (x9 + x13) % M; x5 = lrotate(bxor(x5, x9), 12)
		x1 = (x1 + x5) % M; x13 = lrotate(bxor(x13, x1), 8); x9 = (x9 + x13) % M; x5 = lrotate(bxor(x5, x9), 7)
		x2 = (x2 + x6) % M; x14 = lrotate(bxor(x14, x2), 16); x10 = (x10 + x14) % M; x6 = lrotate(bxor(x6, x10), 12)
		x2 = (x2 + x6) % M; x14 = lrotate(bxor(x14, x2), 8); x10 = (x10 + x14) % M; x6 = lrotate(bxor(x6, x10), 7)
		x3 = (x3 + x7) % M; x15 = lrotate(bxor(x15, x3), 16); x11 = (x11 + x15) % M; x7 = lrotate(bxor(x7, x11), 12)
		x3 = (x3 + x7) % M; x15 = lrotate(bxor(x15, x3), 8); x11 = (x11 + x15) % M; x7 = lrotate(bxor(x7, x11), 7)
		x0 = (x0 + x5) % M; x15 = lrotate(bxor(x15, x0), 16); x10 = (x10 + x15) % M; x5 = lrotate(bxor(x5, x10), 12)
		x0 = (x0 + x5) % M; x15 = lrotate(bxor(x15, x0), 8); x10 = (x10 + x15) % M; x5 = lrotate(bxor(x5, x10), 7)
		x1 = (x1 + x6) % M; x12 = lrotate(bxor(x12, x1), 16); x11 = (x11 + x12) % M; x6 = lrotate(bxor(x6, x11), 12)
		x1 = (x1 + x6) % M; x12 = lrotate(bxor(x12, x1), 8); x11 = (x11 + x12) % M; x6 = lrotate(bxor(x6, x11), 7)
		x2 = (x2 + x7) % M; x13 = lrotate(bxor(x13, x2), 16); x8 = (x8 + x13) % M; x7 = lrotate(bxor(x7, x8), 12)
		x2 = (x2 + x7) % M; x13 = lrotate(bxor(x13, x2), 8); x8 = (x8 + x13) % M; x7 = lrotate(bxor(x7, x8), 7)
		x3 = (x3 + x4) % M; x14 = lrotate(bxor(x14, x3), 16); x9 = (x9 + x14) % M; x4 = lrotate(bxor(x4, x9), 12)
		x3 = (x3 + x4) % M; x14 = lrotate(bxor(x14, x3), 8); x9 = (x9 + x14) % M; x4 = lrotate(bxor(x4, x9), 7)
	end
	out[1], out[2], out[3], out[4] = (x0 + c0) % M, (x1 + c1) % M, (x2 + c2) % M, (x3 + c3) % M
	out[5], out[6], out[7], out[8] = (x4 + k[1]) % M, (x5 + k[2]) % M, (x6 + k[3]) % M, (x7 + k[4]) % M
	out[9], out[10], out[11], out[12] = (x8 + k[5]) % M, (x9 + k[6]) % M, (x10 + k[7]) % M, (x11 + k[8]) % M
	out[13], out[14], out[15], out[16] = (x12 + counter) % M, (x13 + n1) % M, (x14 + n2) % M, (x15 + n3) % M
end

local function chacha20(b64, key, nonce, breathe)
	local k = { unpack("<I4I4I4I4I4I4I4I4", key) }
	local n1, n2, n3 = unpack("<I4I4I4", nonce)
	local ks = {}
	if BUF then
		local data, size = unbase64buf(b64, breathe)
		local readu32, writeu32, readu8, writeu8 = BUF.readu32, BUF.writeu32, BUF.readu8, BUF.writeu8
		local counter = 0
		for off = 0, size - 1, 64 do
			chachaBlock(k, n1, n2, n3, counter, ks)
			if off + 64 <= size then
				for i = 0, 15 do
					local p = off + i * 4
					writeu32(data, p, bxor(readu32(data, p), ks[i + 1]))
				end
			else
				for p = off, size - 1 do
					local i = p - off
					writeu8(data, p, bxor(readu8(data, p), band(rshift(ks[i // 4 + 1], i % 4 * 8), 255)))
				end
			end
			counter += 1
			if counter % 32 == 0 then
				breathe()
			end
		end
		return BUF.tostring(data)
	end
	-- Older executors without buffers: same cipher on strings.
	local data = unbase64(b64)
	local parts, out = {}, {}
	local counter = 0
	for pos = 1, #data, 64 do
		chachaBlock(k, n1, n2, n3, counter, ks)
		local stream = pack("<I4I4I4I4I4I4I4I4I4I4I4I4I4I4I4I4", table.unpack(ks, 1, 16))
		local stop = math.min(pos + 63, #data)
		local n = 0
		for j = pos, stop do
			n += 1
			out[n] = bxor(byte(data, j), byte(stream, n))
		end
		counter += 1
		parts[counter] = char(table.unpack(out, 1, n))
		if counter % 16 == 0 then
			breathe()
		end
	end
	return concat(parts)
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

local function decrypt(text, key, breathe)
	local lines = string.split((string.gsub(text, "\r", "")), "\n")
	local format = lines[1]
	if format ~= "BRAMBLEPRO1" and format ~= "BRAMBLEPRO2" and format ~= "BRAMBLEPRO3" then
		error("Bramble Pro: couldn't read the download, try again in a minute.", 0)
	end
	local iter = tonumber(lines[2])
	local salt, nonce, check = unbase64(lines[3]), unbase64(lines[4]), lines[5]
	local k = sha256(salt .. string.upper((string.gsub(key, "^%s+", ""):gsub("%s+$", ""))))
	for i = 2, iter do
		k = sha256(k .. salt)
		if i % 256 == 0 then
			breathe()
		end
	end
	-- Format 3 has an entry for every buyer key. Yours holds the master key the build was
	-- encrypted with, locked with your key. Format 2 was encrypted with the one key directly.
	if format == "BRAMBLEPRO3" then
		local id = sub(tohex(sha256(k .. "bramble-id")), 1, 16)
		local entry = string.match("," .. lines[6], "," .. id .. ":(%x+)")
		local pad = sha256(k .. "bramble-wrap")
		local n = 0
		k = entry and #entry == 64 and (string.gsub(entry, "%x%x", function(h)
			n += 1
			return char(bxor(tonumber(h, 16), byte(pad, n)))
		end)) or nil
	end
	if not k or sub(tohex(sha256(k .. "bramble-check")), 1, 32) ~= check then
		error("Bramble Pro: that key didn't work. Check it against your Discord ticket.", 0)
	end
	if format ~= "BRAMBLEPRO1" then
		return chacha20(lines[format == "BRAMBLEPRO3" and 7 or 6], k, nonce, breathe)
	end
	-- Format 1 (SHA-256 counter mode), kept so a cached older download still opens.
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
		if block % 64 == 0 then
			breathe()
		end
	end
	return concat(parts)
end

return function(key)
	assert(type(key) == "string" and key ~= "", "Bramble Pro: pass your key, e.g. loader(\"YOUR-KEY\")")
	local breathe = breather()
	local text = fetch(BASE)
	breathe(true)
	local source = decrypt(text, key, breathe)
	if type(loadstring) ~= "function" then
		error("Bramble Pro: this executor has no loadstring.", 0)
	end
	-- Compiling and starting Pro are the two steps that can't be split, so each gets a
	-- frame of its own.
	breathe(true)
	local chunk, err = loadstring(source, "=BramblePro")
	if not chunk then
		error("Bramble Pro: " .. tostring(err), 0)
	end
	breathe(true)
	return chunk()
end
