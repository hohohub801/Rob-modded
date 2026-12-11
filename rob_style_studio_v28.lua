-- =====================================================================
--  ROB STYLE STUDIO v27  -  one file, one "Studio" button, one "Style" tab
--  Pages: Clothes, 3D, Picture, Wardrobe, Acc Editor, Shader, Blocks,
--         Body, Settings, Tools, Explorer, Buffy
--  No AI service, no external scripts, no catalog tab. Everything is here.
-- =====================================================================
task.spawn(function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui", 30)
if not playerGui then return end

-- ---------- clean up an older copy (and the old Rob Modded gui) ----------
local genv = (getgenv and getgenv()) or _G
if genv.RobStyle27 and genv.RobStyle27.destroy then pcall(genv.RobStyle27.destroy) end
for _, n in ipairs({ "RobModdedGui", "RobStyleGui27" }) do
	local o = playerGui:FindFirstChild(n)
	if o then pcall(function() o:Destroy() end) end
end

local S = {
	alive = true, page = "real", cat = "Shirt", search = "", busy = false,
	saved = {}, savedAcc = {}, wornAcc = {}, shells = {}, pieces = {}, blocks = {},
	pic = nil, picSpec = nil, picTarget = nil, ward = {}, wardBtns = {},
	scale = 1, fit = 1, sticky = true, stack = false, safe = true,
	slots = {}, pscale = {}, pbase = {}, picOnPieces = false,
}
local conns = {}
local function conn(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end

local gui = Instance.new("ScreenGui")
gui.Name = "RobStyleGui27"
gui.ResetOnSpawn = false
gui.DisplayOrder = 2000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- ---------- body helpers ----------
local function char() return player.Character end
local function hum()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function root()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function find(names)
	local c = player.Character
	local out = {}
	if not c then return out end
	if type(names) == "string" then names = { names } end
	for _, n in ipairs(names) do
		local p = c:FindFirstChild(n)
		if p and p:IsA("BasePart") then out[#out + 1] = p end
	end
	return out
end

local UP = { "UpperTorso", "Torso" }
local LO = { "LowerTorso", "Torso" }
local AL = { "LeftUpperArm", "Left Arm" }
local AR = { "RightUpperArm", "Right Arm" }
local AL2 = { "LeftLowerArm" }
local AR2 = { "RightLowerArm" }
local LL = { "LeftUpperLeg", "Left Leg" }
local LR = { "RightUpperLeg", "Right Leg" }
local LL2 = { "LeftLowerLeg" }
local LR2 = { "RightLowerLeg" }
local FL = { "LeftFoot", "Left Leg" }
local FR = { "RightFoot", "Right Leg" }
local HL = { "LeftHand", "Left Arm" }
local HR = { "RightHand", "Right Arm" }
local HEAD = { "Head" }
local ALLBODY = { UP, LO, AL, AR, AL2, AR2, LL, LR, LL2, LR2, FL, FR, HL, HR, HEAD }

local function bodyParts()
	local out, seen = {}, {}
	for _, g in ipairs(ALLBODY) do
		for _, b in ipairs(find(g)) do
			if not seen[b] then
				seen[b] = true
				out[#out + 1] = b
			end
		end
	end
	return out
end

local function kill(o)
	if o then pcall(function() o:Destroy() end) end
end

-- ---------- UI toolkit ----------
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local K = {
	blue = { rgb(0, 185, 255), rgb(95, 85, 255) },
	green = { rgb(45, 215, 155), rgb(0, 155, 235) },
	orange = { rgb(255, 125, 55), rgb(235, 55, 95) },
	red = { rgb(220, 50, 60), rgb(150, 30, 45) },
	grey = { rgb(64, 58, 82), rgb(44, 42, 60) },
	violet = { rgb(130, 70, 255), rgb(255, 65, 185) },
	gold = { rgb(255, 190, 40), rgb(255, 70, 120) },
}
local WHITE = rgb(255, 255, 255)

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = o
	return c
end

local function styleBtn(b, k, ts)
	local c = K[k or "grey"] or K.grey
	b.BackgroundColor3 = rgb(42, 36, 78)
	b.TextColor3 = WHITE
	b.Font = Enum.Font.GothamBold
	b.TextSize = ts or 10
	b.BorderSizePixel = 0
	b.AutoButtonColor = true
	corner(b, 7)
	local st = Instance.new("UIStroke")
	st.Color = rgb(220, 190, 255)
	st.Transparency = 0.45
	st.Thickness = 1.1
	st.Parent = b
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c[1], c[2])
	g.Rotation = 18
	g.Parent = b
	return b
end

local function setOn(b, on)
	if not b or not b.Parent then return end
	local st = b:FindFirstChildOfClass("UIStroke")
	if st then
		st.Color = on and rgb(120, 255, 170) or rgb(220, 190, 255)
		st.Thickness = on and 2.4 or 1.1
		st.Transparency = on and 0 or 0.45
	end
end

local function btn(parent, text, w, k, fn, h, ts)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, w, 0, h or 24)
	b.Text = text
	b.Parent = parent
	styleBtn(b, k, ts)
	if fn then
		b.MouseButton1Click:Connect(function()
			local ok, err = pcall(fn)
			if not ok then warn("[Studio] " .. tostring(err)) end
		end)
	end
	return b
end

local function tbox(parent, w, ph, default)
	local b = Instance.new("TextBox")
	b.Size = UDim2.new(0, w, 0, 24)
	b.BackgroundColor3 = rgb(40, 40, 46)
	b.BorderSizePixel = 0
	b.Text = default and tostring(default) or ""
	b.PlaceholderText = ph or ""
	b.PlaceholderColor3 = rgb(150, 150, 160)
	b.TextColor3 = WHITE
	b.Font = Enum.Font.Gotham
	b.TextSize = 11
	b.ClearTextOnFocus = false
	b.Parent = parent
	corner(b, 6)
	return b
end

local function num(box, default)
	local n = tonumber(box and box.Text)
	if n == nil then return default end
	return n
end

local function ilbl(parent, text, w, ts, color)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, w or 60, 0, 24)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color or rgb(210, 210, 225)
	l.Font = Enum.Font.GothamBold
	l.TextSize = ts or 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local function lbl(parent, text, color, ts)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -10, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextWrapped = true
	l.TextColor3 = color or rgb(170, 170, 190)
	l.Font = Enum.Font.Gotham
	l.TextSize = ts or 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.Parent = parent
	return l
end

local function row(page, h)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, -10, 0, h or 24)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Parent = page
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 4)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	pcall(function() l.Wraps = true end)
	l.Parent = f
	return f
end

local function toggle(parent, text, w, get, set)
	local b
	local function paint()
		b.Text = text .. (get() and ": ON" or ": OFF")
		setOn(b, get())
	end
	b = btn(parent, text, w, "grey", function()
		set(not get())
		paint()
	end)
	paint()
	return b
end

local function cycle(parent, w, list, get, set)
	local b
	local function paint() b.Text = tostring(list[get()] or list[1]) end
	b = btn(parent, "", w, "grey", function()
		local i = get() % #list + 1
		set(i)
		paint()
	end)
	paint()
	return b
end

local function newPage()
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 4
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.Visible = false
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = sf
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 3)
	p.PaddingTop = UDim.new(0, 3)
	p.PaddingBottom = UDim.new(0, 10)
	p.Parent = sf
	return sf
end

local function clearGui(parent)
	if not parent then return end
	for _, c in ipairs(parent:GetChildren()) do
		if c:IsA("GuiObject") then kill(c) end
	end
end

local function gridBox(parent, cw, ch)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, -10, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Parent = parent
	local g = Instance.new("UIGridLayout")
	g.CellSize = UDim2.new(0, cw, 0, ch)
	g.CellPadding = UDim2.new(0, 5, 0, 5)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = f
	return f
end

local function draggable(handle, target, onTap)
	local dragging, moved = false, false
	local dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = target.Position
		end
	end)
	conn(UIS.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			if d.Magnitude > 6 then moved = true end
			if moved then
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end
	end)
	conn(UIS.InputEnded, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			if not moved and onTap then onTap() end
		end
	end)
end

local function say(t)
	t = tostring(t)
	if S.status and S.status.Parent then S.status.Text = t end
end

local function parseColor(txt, default)
	txt = tostring(txt or ""):gsub("%s+", "")
	if txt == "" then return default end
	local hex = txt:match("^#?(%x%x%x%x%x%x)$")
	if hex then
		return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
	end
	local r, g, b = txt:match("^(%d+),(%d+),(%d+)$")
	if r then
		return Color3.fromRGB(math.min(255, tonumber(r)), math.min(255, tonumber(g)), math.min(255, tonumber(b)))
	end
	return default
end

-- =====================================================================
--  PICTURES: files from your phone, web images, picture numbers
-- =====================================================================
local getAsset = getcustomasset or getsynasset

local function fileToAsset(path)
	if not getAsset then return nil, "this executor has no getcustomasset" end
	local ok, a = pcall(getAsset, path)
	if ok and a then return a end
	if readfile and writefile then
		local okr, data = pcall(readfile, path)
		if okr and data and #data > 16 then
			local ext = string.lower(string.match(path, "%.(%w+)$") or "png")
			local fname = "RobImg_" .. tostring(#data) .. "_" .. tostring(#path) .. "." .. ext
			if pcall(writefile, fname, data) then
				local ok2, a2 = pcall(getAsset, fname)
				if ok2 and a2 then return a2 end
			end
		end
	end
	return nil, "could not open " .. tostring(path)
end

local function scanImages()
	local found, seen = {}, {}
	local lf = listfiles
	if not lf then return found, "this executor has no listfiles" end
	local roots = {
		"", ".", "images", "Images", "Pictures", "pictures", "Photos", "photos", "Download", "Downloads",
		"DCIM", "Camera", "Screenshots", "Delta", "Workspace",
		"/storage/emulated/0/Pictures", "/storage/emulated/0/DCIM/Camera", "/storage/emulated/0/DCIM",
		"/storage/emulated/0/Download", "/storage/emulated/0/Pictures/Screenshots",
		"/storage/emulated/0/Delta/Workspace", "/storage/emulated/0/Delta", "/storage/emulated/0/Codex/Workspace",
		"/storage/emulated/0/Arceus x/Workspace", "/storage/emulated/0/Hydrogen/Workspace",
		"/storage/emulated/0/Fluxus/Workspace", "/storage/emulated/0/DCIM/Screenshots",
		"/sdcard/Pictures", "/sdcard/DCIM/Camera", "/sdcard/DCIM", "/sdcard/Download",
		"../../DCIM/Camera", "../../DCIM/Screenshots", "../../DCIM", "../../Pictures", "../../Download",
		"../DCIM/Camera", "../Pictures", "../Download", "../../Delta/Workspace",
	}
	local function isImg(p)
		local e = string.lower(string.match(p, "%.(%w+)$") or "")
		return e == "png" or e == "jpg" or e == "jpeg"
	end
	local function scan(r, depth)
		local ok, list = pcall(lf, r)
		if not ok or type(list) ~= "table" then return end
		for _, p in ipairs(list) do
			if type(p) == "string" then
				if isImg(p) then
					if not seen[p] and #found < 300 then
						seen[p] = true
						found[#found + 1] = p
					end
				elseif depth < 2 and isfolder then
					local okf, isf = pcall(isfolder, p)
					if okf and isf then scan(p, depth + 1) end
				end
			end
		end
	end
	for _, r in ipairs(roots) do scan(r, 0) end
	return found, nil
end

-- ---------- web (search + download) ----------
local WEB_UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
local webCache = {}

local function webGet(url, extra)
	local reqFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
	if type(reqFn) == "function" then
		local hdr = {
			["User-Agent"] = WEB_UA,
			["Accept"] = "image/avif,image/webp,image/apng,image/*,text/html,application/xhtml+xml,*/*;q=0.8",
			["Accept-Language"] = "en-US,en;q=0.9",
		}
		if extra then for k, v in pairs(extra) do hdr[k] = v end end
		local ok, r = pcall(reqFn, { Url = url, Method = "GET", Headers = hdr })
		if ok and type(r) == "table" then
			local body = r.Body or r.body
			local status = r.StatusCode or r.Status or r.status_code
			if type(body) == "string" and #body > 0 and (not status or tonumber(status) == 200) and r.Success ~= false then
				return body
			end
		end
	end
	local body
	pcall(function() body = game:HttpGet(url) end)
	if type(body) == "string" and #body > 0 then return body end
	return nil
end

local function hash(s)
	local h = 5381
	for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 4294967296 end
	return tostring(h)
end

local function unesc(s)
	s = string.gsub(s, "&quot;", '"')
	s = string.gsub(s, "&#39;", "'")
	s = string.gsub(s, "&lt;", "<")
	s = string.gsub(s, "&gt;", ">")
	s = string.gsub(s, "&amp;", "&")
	s = string.gsub(s, "\\/", "/")
	return s
end

-- Safe search ON = strict filters. OFF = filters removed.
local function webSearch(q, offset)
	local enc = HttpService:UrlEncode(q or "")
	local off = tonumber(offset) or 0
	local out, seen = {}, {}
	local safeG = S.safe and "&safe=active" or "&safe=off"
	local safeB = S.safe and "&adlt=strict" or "&adlt=off"
	local safeD = S.safe and "&kp=1" or "&kp=-2"
	local mature = S.safe and "false" or "true"

	local function dec(v)
		if not v then return nil end
		v = unesc(v)
		v = string.gsub(v, "\\u0026", "&")
		v = string.gsub(v, "\\u003d", "=")
		v = string.gsub(v, "\\u003f", "?")
		v = string.gsub(v, "\\u003a", ":")
		v = string.gsub(v, "\\u002f", "/")
		v = string.gsub(v, "^%s+", "")
		v = string.gsub(v, "%s+$", "")
		return v
	end
	local function push(full, thumb, title)
		full, thumb = dec(full), dec(thumb or full)
		local key = full or thumb
		if key and string.match(key, "^https?://") and not seen[key] then
			seen[key] = true
			out[#out + 1] = { full = full, thumb = thumb or full, title = dec(title) or "Image" }
		end
	end

	local g = webGet("https://www.google.com/search?tbm=isch&q=" .. enc .. safeG .. "&ijn=" .. tostring(math.floor(off / 100)), {
		["Referer"] = "https://www.google.com/",
		["Accept"] = "text/html,application/xhtml+xml,*/*;q=0.8",
	})
	if g then
		g = string.gsub(g, "&quot;", '"')
		g = string.gsub(g, "&#x3d;", "=")
		local originals, thumbs, titles = {}, {}, {}
		for v in string.gmatch(g, '"ou"%s*:%s*"(.-)"') do originals[#originals + 1] = dec(v) end
		for v in string.gmatch(g, '"tu"%s*:%s*"(.-)"') do thumbs[#thumbs + 1] = dec(v) end
		for v in string.gmatch(g, '"pt"%s*:%s*"(.-)"') do titles[#titles + 1] = dec(v) end
		for i, full in ipairs(originals) do
			if string.match(full or "", "^https?://") then push(full, thumbs[i] or full, titles[i] or "Google") end
		end
	end

	if #out == 0 then
		local body = webGet("https://www.bing.com/images/async?q=" .. enc .. "&first=" .. tostring(off) .. "&count=35" .. safeB .. "&mmasync=1", {
			["Referer"] = "https://www.bing.com/images/search?q=" .. enc,
			["Accept"] = "text/html,application/xhtml+xml,*/*;q=0.8",
		})
		if body then
			for m in string.gmatch(body, "m=[\"'](.-)[\"']") do
				local d = string.gsub(m, "&quot;", '"')
				local full = string.match(d, '"murl"%s*:%s*"(.-)"')
				local thumb = string.match(d, '"turl"%s*:%s*"(.-)"')
				local title = string.match(d, '"t"%s*:%s*"(.-)"')
				if full or thumb then push(full, thumb or full, title or "Bing") end
			end
		end
	end

	if #out == 0 then
		local init = webGet("https://duckduckgo.com/?q=" .. enc .. "&iax=images&ia=images" .. safeD)
		local vqd = init and (string.match(init, 'vqd="([^"]+)"') or string.match(init, "vqd=([%w%-_]+)"))
		if vqd then
			local jb = webGet("https://duckduckgo.com/i.js?l=us-en&o=json&q=" .. enc .. "&vqd=" .. HttpService:UrlEncode(vqd) .. "&f=,,,,,&p=" .. (S.safe and "1" or "-1") .. "&s=" .. tostring(off), { ["Referer"] = "https://duckduckgo.com/" })
			if jb then
				local ok, data = pcall(function() return HttpService:JSONDecode(jb) end)
				if ok and data and data.results then
					for _, r in ipairs(data.results) do push(r.image, r.thumbnail or r.image, r.title) end
				end
			end
		end
	end

	if #out == 0 then
		local page = math.floor(off / 30) + 1
		local b2 = webGet("https://api.openverse.org/v1/images/?q=" .. enc .. "&mature=" .. mature .. "&page_size=30&page=" .. tostring(page))
		if b2 then
			local ok, data = pcall(function() return HttpService:JSONDecode(b2) end)
			if ok and data and data.results then
				for _, r in ipairs(data.results) do push(r.url, r.thumbnail or r.url, r.title) end
			end
		end
	end
	return out
end

local function webToAsset(url)
	if type(url) ~= "string" or not string.match(url, "^https?://") then return nil, "not an image link" end
	if webCache[url] then return webCache[url] end
	if type(getAsset) ~= "function" or type(writefile) ~= "function" then
		return nil, "this executor needs getcustomasset and writefile"
	end
	local origin = string.match(url, "^(https?://[^/]+)")
	local data = webGet(url, origin and { ["Referer"] = origin .. "/", ["Accept"] = "image/*,*/*;q=0.8" } or nil)
	local function kind(bytes)
		if type(bytes) ~= "string" or #bytes < 64 then return nil end
		local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
		if b1 == 137 and b2 == 80 and b3 == 78 and b4 == 71 then return "png" end
		if b1 == 255 and b2 == 216 then return "jpg" end
		return nil
	end
	local ext = kind(data)
	if not ext then
		data = webGet("https://wsrv.nl/?url=" .. HttpService:UrlEncode(url) .. "&output=png", { ["Referer"] = "https://wsrv.nl/", ["Accept"] = "image/png,*/*;q=0.8" })
		ext = kind(data)
	end
	if not ext then return nil, "download failed or not a png/jpg" end
	local fname = "RobWeb_" .. hash(url) .. "." .. ext
	if not pcall(writefile, fname, data) then return nil, "writefile is blocked" end
	local ok, asset = pcall(getAsset, fname)
	if ok and asset then
		webCache[url] = asset
		return asset
	end
	return nil, "could not make a local image"
end

-- spec -> asset.  spec looks like "file:NAME.png", "web:https://...", "id:12345"
local function resolveSpec(spec)
	spec = tostring(spec or "")
	local kind, rest = spec:match("^(%a+):(.+)$")
	if kind == "id" then return "rbxassetid://" .. rest end
	if kind == "file" then return fileToAsset(rest) end
	if kind == "web" then return webToAsset(rest) end
	return nil, "unknown picture"
end

local function makeSpec(txt)
	txt = tostring(txt or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if txt == "" then return nil end
	if txt:match("^%d+$") then return "id:" .. txt end
	if txt:match("^rbxassetid://%d+$") then return "id:" .. txt:match("(%d+)") end
	if txt:match("^https?://") then return "web:" .. txt end
	return "file:" .. txt
end

-- ---------- wardrobe (saved pictures) ----------
local WARD_FILE = "RobWardrobe27.txt"
local function saveWard()
	if type(writefile) ~= "function" then return end
	pcall(writefile, WARD_FILE, table.concat(S.ward, "\n"))
end
local function loadWard()
	if type(readfile) ~= "function" then return end
	local ok, txt = pcall(readfile, WARD_FILE)
	if not ok or type(txt) ~= "string" then return end
	for line in string.gmatch(txt, "[^\r\n]+") do
		if line:match("^%a+:") then S.ward[#S.ward + 1] = line end
	end
end
loadWard()

local function wardHas(spec)
	for _, s in ipairs(S.ward) do
		if s == spec then return true end
	end
	return false
end

-- sets the current picture (runs the download in the background)
local function usePicture(spec, quiet)
	if not spec then return end
	task.spawn(function()
		say("Loading picture...")
		local asset, err = resolveSpec(spec)
		if not asset then
			say("Picture: " .. tostring(err))
			return
		end
		S.pic, S.picSpec = asset, spec
		if not wardHas(spec) then
			S.ward[#S.ward + 1] = spec
			saveWard()
		end
		if S.onPicture then pcall(S.onPicture) end
		if not quiet then say("Picture is ready. Pick what to put it on.") end
	end)
end

-- ---------- picture browser dialog ----------
local function openFiles(onPick)
	local old = gui:FindFirstChild("RobFiles27")
	if old then kill(old) end
	local cam = Workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(800, 600)
	local W, H = 440, 330
	local dlg = Instance.new("Frame")
	dlg.Name = "RobFiles27"
	dlg.Size = UDim2.new(0, W, 0, H)
	dlg.BackgroundColor3 = rgb(28, 28, 32)
	dlg.BorderSizePixel = 0
	dlg.Active = true
	dlg.ZIndex = 210
	dlg.Parent = gui
	corner(dlg, 10)
	local sc = Instance.new("UIScale")
	sc.Scale = math.clamp(math.min((vs.X - 16) / W, (vs.Y - 16) / H), 0.4, 1)
	sc.Parent = dlg
	dlg.Position = UDim2.new(0, math.max(4, (vs.X - W * sc.Scale) / 2), 0, math.max(4, (vs.Y - H * sc.Scale) / 2))

	local tbar = Instance.new("Frame")
	tbar.Size = UDim2.new(1, -60, 0, 36)
	tbar.BackgroundTransparency = 1
	tbar.Parent = dlg
	draggable(tbar, dlg, nil)
	local t = ilbl(tbar, "Pick a picture (png / jpg)", 200, 14, WHITE)
	t.Position = UDim2.new(0, 12, 0, 6)
	local xb = btn(dlg, "X", 40, "red", function() kill(dlg) end, 26, 13)
	xb.Position = UDim2.new(1, -48, 0, 5)

	local status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Position = UDim2.new(0, 12, 0, 38)
	status.Size = UDim2.new(1, -130, 0, 30)
	status.TextWrapped = true
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextYAlignment = Enum.TextYAlignment.Top
	status.TextColor3 = rgb(190, 190, 205)
	status.Font = Enum.Font.Gotham
	status.TextSize = 9
	status.Text = "Looking for pictures..."
	status.Parent = dlg

	local nameBox = tbox(dlg, W - 130, "or type a file name from your executor Workspace, e.g. me.png", "")
	nameBox.Position = UDim2.new(0, 12, 0, 70)
	local useBtn = btn(dlg, "Use name", 90, "green", function()
		local nm = nameBox.Text
		if nm == "" then return end
		task.spawn(function()
			local asset, e = fileToAsset(nm)
			if asset then
				onPick("file:" .. nm)
				kill(dlg)
			else
				status.Text = tostring(e)
			end
		end)
	end)
	useBtn.Position = UDim2.new(1, -102, 0, 70)

	local grid = Instance.new("ScrollingFrame")
	grid.Position = UDim2.new(0, 10, 0, 100)
	grid.Size = UDim2.new(1, -20, 1, -110)
	grid.BackgroundColor3 = rgb(20, 20, 24)
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = 4
	grid.CanvasSize = UDim2.new(0, 0, 0, 0)
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.Parent = dlg
	corner(grid, 6)
	local gl = Instance.new("UIGridLayout")
	gl.CellSize = UDim2.new(0, 92, 0, 108)
	gl.CellPadding = UDim2.new(0, 6, 0, 6)
	gl.Parent = grid
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 6)
	pad.Parent = grid

	local alive, gen = true, 0
	dlg.Destroying:Connect(function() alive = false end)
	local function refresh()
		gen = gen + 1
		local my = gen
		clearGui(grid)
		status.Text = "Looking for pictures..."
		task.spawn(function()
			local files, err = scanImages()
			if not alive or my ~= gen then return end
			if err then
				status.Text = "Can't list files: " .. tostring(err) .. ". Type a file name below."
				return
			end
			if #files == 0 then
				status.Text = "No png/jpg found. Copy pictures into your executor Workspace folder, press Refresh, or type the file name below."
				return
			end
			status.Text = "Found " .. tostring(#files) .. " pictures. Tap one."
			local thumbs = {}
			for _, path in ipairs(files) do
				local card = Instance.new("TextButton")
				card.Text = ""
				card.Parent = grid
				styleBtn(card, "grey", 10)
				local th = Instance.new("ImageLabel")
				th.BackgroundTransparency = 1
				th.Position = UDim2.new(0, 4, 0, 4)
				th.Size = UDim2.new(1, -8, 0, 72)
				th.ScaleType = Enum.ScaleType.Fit
				th.Parent = card
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency = 1
				l.Position = UDim2.new(0, 3, 0, 78)
				l.Size = UDim2.new(1, -6, 0, 28)
				l.Text = string.match(path, "([^/\\]+)$") or path
				l.TextColor3 = WHITE
				l.Font = Enum.Font.GothamBold
				l.TextSize = 9
				l.TextWrapped = true
				l.TextTruncate = Enum.TextTruncate.AtEnd
				l.Parent = card
				thumbs[#thumbs + 1] = { path = path, img = th }
				card.MouseButton1Click:Connect(function()
					task.spawn(function()
						local asset, e2 = fileToAsset(path)
						if asset then
							onPick("file:" .. path)
							if dlg.Parent then kill(dlg) end
						else
							status.Text = "Image: " .. tostring(e2)
						end
					end)
				end)
			end
			for i, th in ipairs(thumbs) do
				if not alive or my ~= gen then return end
				if i > 80 then break end
				local asset = fileToAsset(th.path)
				if asset and th.img.Parent then th.img.Image = asset end
				task.wait(0.03)
			end
		end)
	end
	local rf = btn(dlg, "Refresh", 100, "blue", refresh, 24, 11)
	rf.Position = UDim2.new(1, -112, 0, 40)
	refresh()
end

-- =====================================================================
--  REAL ROBLOX CLOTHES + ACCESSORIES (loads the real item, like the avatar editor)
-- =====================================================================
local CLS = { Shirt = "Shirt", Pants = "Pants", TShirt = "ShirtGraphic" }
local CATS = {
	{ "Shirt", "Shirts" }, { "Pants", "Pants" }, { "TShirt", "T-Shirts" }, { "Hat", "Hats" },
	{ "HairAccessory", "Hair" }, { "FaceAccessory", "Face acc" }, { "NeckAccessory", "Neck" },
	{ "ShoulderAccessory", "Shoulder" }, { "FrontAccessory", "Front" }, { "BackAccessory", "Back" },
	{ "WaistAccessory", "Waist" }, { "Face", "Faces" },
}
local function catLabel(key)
	for _, c in ipairs(CATS) do
		if c[1] == key then return c[2] end
	end
	return key
end
local function catIndex(key)
	for i, c in ipairs(CATS) do
		if c[1] == key then return i end
	end
	return 1
end

local function loadObjects(id)
	local objs
	local ok = pcall(function() objs = game:GetObjects("rbxassetid://" .. tostring(id)) end)
	if not ok or type(objs) ~= "table" or #objs == 0 then
		objs = nil
		pcall(function() objs = { game:GetService("InsertService"):LoadAsset(tonumber(id)) } end)
	end
	return objs
end

local function firstOf(objs, class)
	for _, o in ipairs(objs or {}) do
		if o:IsA(class) then return o end
		local d = o:FindFirstChildWhichIsA(class, true)
		if d then return d end
	end
	return nil
end

local function strip(cls)
	local c = char()
	if not c then return end
	for _, o in ipairs(c:GetChildren()) do
		if o.ClassName == cls then kill(o) end
	end
end

-- number only; the item must be a catalog number from roblox.com
local function wearReal(cat, id, quiet, asTemplate)
	local c = char()
	if not c then say("Wait for your body, then press again.") return false end
	id = tostring(id or ""):match("(%d+)")
	if not id then say("Type the item number from roblox.com first.") return false end
	local h = hum()
	local cls = CLS[cat]

	-- clothes ---------------------------------------------------------
	if cls then
		local made
		if not asTemplate then
			local inst = firstOf(loadObjects(id), cls)
			if inst then
				strip(cls)
				made = inst
				made.Parent = c
			end
		end
		if not made and not asTemplate and h then
			-- second way: the avatar description (same as the avatar editor)
			local ok = pcall(function()
				local d = h:GetAppliedDescription()
				if cat == "Shirt" then d.Shirt = tonumber(id) end
				if cat == "Pants" then d.Pants = tonumber(id) end
				if cat == "TShirt" then d.GraphicTShirt = tonumber(id) end
				h:ApplyDescription(d)
			end)
			if ok then made = true end
		end
		if not made then
			-- last way: the number is the picture (template) itself
			strip(cls)
			local ok = pcall(function()
				local it = Instance.new(cls)
				local url = "rbxassetid://" .. id
				if cls == "Shirt" then it.ShirtTemplate = url end
				if cls == "Pants" then it.PantsTemplate = url end
				if cls == "ShirtGraphic" then it.Graphic = url end
				it.Parent = c
				made = it
			end)
			if not ok then say("That number did not load. Try another one.") return false end
		end
		S.saved[cat] = { id = id, tpl = asTemplate and true or false }
		if not quiet then
			task.delay(0.8, function()
				local cc = char()
				local has = false
				if cc then
					for _, o in ipairs(cc:GetChildren()) do
						if o.ClassName == cls then has = true end
					end
				end
				if has then
					say(catLabel(cat) .. " is on your body.")
				else
					say("The game removed it. Keep 'Keep after respawn' ON in Settings and press again.")
				end
			end)
		end
		return true
	end

	-- face -------------------------------------------------------------
	if cat == "Face" then
		local head = c:FindFirstChild("Head")
		local dec = firstOf(loadObjects(id), "Decal")
		if not head or not dec then say("That face did not load.") return false end
		for _, o in ipairs(head:GetChildren()) do
			if o:IsA("Decal") then kill(o) end
		end
		dec.Parent = head
		S.savedAcc.Face = id
		if not quiet then say("Face is on.") end
		return true
	end

	-- accessories -------------------------------------------------------
	local acc = firstOf(loadObjects(id), "Accoutrement")
	if not acc then say("That accessory did not load. Check the number.") return false end
	if not S.stack then
		for _, a in ipairs(S.wornAcc) do
			if a.cat == cat and a.obj and a.obj.Parent then kill(a.obj) end
		end
	end
	local okAdd = false
	if h then okAdd = pcall(function() h:AddAccessory(acc) end) end
	if not okAdd then acc.Parent = c end
	S.wornAcc[#S.wornAcc + 1] = { cat = cat, id = id, obj = acc }
	S.savedAcc[cat] = id
	if not quiet then say(catLabel(cat) .. " is on.") end
	return true
end

local function takeOffClothes()
	strip("Shirt")
	strip("Pants")
	strip("ShirtGraphic")
	S.saved = {}
end

local function takeOffAcc()
	for _, a in ipairs(S.wornAcc) do kill(a.obj) end
	S.wornAcc = {}
	S.savedAcc = {}
end

local function whatIsOn()
	local c = char()
	if not c then say("No body yet.") return end
	local lines = {}
	for _, o in ipairs(c:GetChildren()) do
		if o.ClassName == "Shirt" then lines[#lines + 1] = "Shirt" end
		if o.ClassName == "Pants" then lines[#lines + 1] = "Pants" end
		if o.ClassName == "ShirtGraphic" then lines[#lines + 1] = "T-shirt" end
		if o:IsA("Accoutrement") then lines[#lines + 1] = o.Name end
	end
	if #lines == 0 then say("Nothing from this tool on your body now.") else say(table.concat(lines, " | ")) end
end

-- ---------- catalog search (real Roblox items) ----------
-- one pager object per grid (clothes / bundles / gear)
local function newPager()
	local pg = { busy = false, pages = nil, gen = 0 }
	function pg.cards(items, onPick)
		for _, item in ipairs(items or {}) do
			local id = item.Id or item.id
			if id then
				local isBundle = tostring(item.ItemType or ""):find("Bundle") ~= nil
				local b = Instance.new("TextButton")
				b.Text = ""
				b.AutoButtonColor = false
				b.BackgroundColor3 = rgb(46, 46, 54)
				b.BorderSizePixel = 0
				b.Parent = pg.grid
				corner(b, 9)
				local im = Instance.new("ImageLabel")
				im.BackgroundTransparency = 1
				im.Position = UDim2.new(0, 3, 0, 3)
				im.Size = UDim2.new(1, -6, 0, 52)
				im.ScaleType = Enum.ScaleType.Fit
				im.Image = "rbxthumb://type=" .. (isBundle and "BundleThumbnail" or "Asset") .. "&id=" .. tostring(id) .. "&w=150&h=150"
				im.Parent = b
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency = 1
				l.Position = UDim2.new(0, 2, 0, 56)
				l.Size = UDim2.new(1, -4, 0, 24)
				l.Text = tostring(item.Name or "Item")
				l.TextColor3 = WHITE
				l.Font = Enum.Font.GothamBold
				l.TextSize = 9
				l.TextWrapped = true
				l.TextTruncate = Enum.TextTruncate.AtEnd
				l.Parent = b
				b.MouseButton1Click:Connect(function() onPick(id, item) end)
			end
		end
	end
	-- build(params) fills CatalogSearchParams. onPick(id, item) runs when a card is tapped.
	function pg.run(append, build, onPick)
		if pg.busy then return end
		if not append then
			pg.gen = pg.gen + 1
			pg.pages = nil
			clearGui(pg.grid)
			if pg.status then pg.status.Text = "Looking in the Roblox catalog..." end
		elseif not pg.pages then
			return
		end
		pg.busy = true
		local gen = pg.gen
		task.spawn(function()
			local ok, err = pcall(function()
				local svc = game:GetService("AvatarEditorService")
				if not append then
					local params = CatalogSearchParams.new()
					build(params)
					pg.pages = svc:SearchCatalog(params)
				else
					pg.pages:AdvanceToNextPageAsync()
				end
				local list = pg.pages:GetCurrentPage() or {}
				if gen ~= pg.gen then return end
				pg.cards(list, onPick)
				if pg.status then
					pg.status.Text = (#list > 0) and "Tap one. 'More' loads more." or "Nothing found. Try another word."
				end
			end)
			pg.busy = false
			if not ok then
				if pg.status then pg.status.Text = "Search is blocked here. Use the number box." end
				warn("[Studio] catalog: " .. tostring(err))
			end
		end)
	end
	return pg
end

local PGC = newPager()
local function fetchCatalog(append)
	PGC.run(append, function(params)
		params.SearchKeyword = S.search or ""
		local at
		pcall(function() at = Enum.AvatarAssetType[S.cat] end)
		if at then params.AssetTypes = { at } end
		pcall(function() params.SortType = Enum.CatalogSortType.Relevance end)
		pcall(function() params.IncludeOffSale = true end)
		pcall(function() params.Limit = 30 end)
	end, function(id)
		local cat = S.cat
		task.spawn(function() wearReal(cat, id) end)
	end)
end

-- ---------- keep clothes after respawn ----------
local function reapplyWorn()
	local c = char()
	if not c then return end
	for cat, v in pairs(S.saved) do
		local has = false
		for _, o in ipairs(c:GetChildren()) do
			if o.ClassName == CLS[cat] then has = true end
		end
		if not has then
			S.tries = (S.tries or 0) + 1
			if S.tries <= 6 then wearReal(cat, v.id, true, v.tpl) end
		end
	end
	local missing = false
	for cat, id in pairs(S.savedAcc) do
		local alive = false
		for _, a in ipairs(S.wornAcc) do
			if a.cat == cat and a.obj and a.obj.Parent == c then alive = true end
		end
		if not alive then
			missing = true
			S.tries = (S.tries or 0) + 1
			if S.tries <= 6 then
				local keep = S.stack
				S.stack = true
				wearReal(cat, id, true)
				S.stack = keep
			end
		end
	end
	if not missing then
		local allThere = true
		for cat, _ in pairs(S.saved) do
			local has = false
			for _, o in ipairs(c:GetChildren()) do
				if o.ClassName == CLS[cat] then has = true end
			end
			if not has then allThere = false end
		end
		if allThere then S.tries = 0 end
	end
	if S.rebuildPicture then pcall(S.rebuildPicture) end
	if S.rebuildPieces then pcall(S.rebuildPieces) end
end

-- =====================================================================
--  PICTURE ON CLOTHES (real T-shirt / shirt / pants objects + wrap shells)
-- =====================================================================
local FACES4 = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
local FACES6 = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom }
local FACES2 = { Enum.NormalId.Front, Enum.NormalId.Back }

-- picture on an opaque part (decals)
local function decorate(p, asset)
	asset = asset or S.pic
	if not asset then return end
	p.Color = rgb(255, 255, 255)
	for _, f in ipairs(FACES6) do
		local d = Instance.new("Decal")
		d.Texture = asset
		d.Face = f
		d.Parent = p
	end
end

-- picture on an invisible part (keeps see-through parts of the picture)
local function stickerGui(p, faces, asset)
	asset = asset or S.pic
	if not asset then return end
	for _, f in ipairs(faces) do
		local sg = Instance.new("SurfaceGui")
		sg.Face = f
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 100
		sg.LightInfluence = 0
		sg.Adornee = p
		sg.Parent = p
		local il = Instance.new("ImageLabel")
		il.Size = UDim2.new(1, 0, 1, 0)
		il.BackgroundTransparency = 1
		il.Image = asset
		il.ScaleType = Enum.ScaleType.Stretch
		il.Parent = sg
	end
end

local function weldTo(b, p, off, rot)
	local w = Instance.new("Weld")
	w.Part0 = b
	w.Part1 = p
	w.C0 = CFrame.new(off) * (rot or CFrame.new())
	w.C1 = CFrame.new()
	w.Parent = p
end

local function clearShells()
	for _, p in ipairs(S.shells) do kill(p) end
	S.shells = {}
end

local function shell(b, pad, faces)
	local p = Instance.new("Part")
	p.Name = "Cloth27"
	p.Size = b.Size + Vector3.new(pad, pad, pad)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Transparency = 1
	p.CFrame = b.CFrame
	p.Parent = b.Parent
	stickerGui(p, faces, S.pic)
	weldTo(b, p, Vector3.new(0, 0, 0), CFrame.new())
	return p
end

local function hasPart(name)
	local c = char()
	return c and c:FindFirstChild(name) ~= nil
end

local TARGETS = {
	{ key = "tee", label = "T-shirt print", pad = 0.05, faces = FACES2, groups = { UP } },
	{ key = "shirt", label = "Shirt wrap", pad = 0.06, faces = FACES4, groups = { UP, AL, AR, AL2, AR2 } },
	{ key = "pants", label = "Pants wrap", pad = 0.08, faces = FACES4, groups = { LO, LL, LR, LL2, LR2 }, needLower = true },
	{ key = "suit", label = "Full suit", pad = 0.09, faces = FACES4, groups = { UP, LO, AL, AR, AL2, AR2, LL, LR, LL2, LR2 } },
	{ key = "shoes", label = "Shoes", pad = 0.06, faces = FACES4, groups = { FL, FR } },
	{ key = "gloves", label = "Gloves", pad = 0.06, faces = FACES4, groups = { HL, HR } },
	{ key = "headp", label = "Head", pad = 0.05, faces = FACES4, groups = { HEAD } },
	{ key = "body", label = "Body skin", pad = 0.02, faces = FACES6, groups = ALLBODY },
}

local function wearWrap(key)
	local tgt
	for _, t in ipairs(TARGETS) do
		if t.key == key then tgt = t end
	end
	if not tgt then return end
	if not S.pic then say("Pick a picture first (Picture page).") return end
	if not char() then say("No body yet.") return end
	clearShells()
	local seen = {}
	for gi, grp in ipairs(tgt.groups) do
		local skip = false
		if tgt.needLower and gi == 1 and not hasPart("LowerTorso") then skip = true end
		if not skip then
			for _, b in ipairs(find(grp)) do
				if not seen[b] then
					seen[b] = true
					S.shells[#S.shells + 1] = shell(b, tgt.pad * S.fit, tgt.faces)
				end
			end
		end
	end
	S.picTarget = key
	say(tgt.label .. " has your picture.")
end

-- =====================================================================
--  TEMPLATE CLOTHES: any Roblox shirt / pants template picture, cut up and wrapped
--  onto your body exactly like real clothing (works with your own pictures)
-- =====================================================================
local TW, TH = 585, 559
local TREG = {
	torso = { Front = { 231, 74, 128, 128 }, Back = { 427, 74, 128, 128 }, Right = { 165, 74, 64, 128 }, Left = { 361, 74, 64, 128 }, Top = { 231, 8, 128, 64 }, Bottom = { 231, 204, 128, 64 } },
	rlimb = { Front = { 217, 355, 64, 128 }, Right = { 151, 355, 64, 128 }, Back = { 85, 355, 64, 128 }, Left = { 19, 355, 64, 128 }, Top = { 217, 289, 64, 64 }, Bottom = { 217, 485, 64, 64 } },
	llimb = { Front = { 308, 355, 64, 128 }, Left = { 374, 355, 64, 128 }, Back = { 440, 355, 64, 128 }, Right = { 506, 355, 64, 128 }, Top = { 308, 289, 64, 64 }, Bottom = { 308, 485, 64, 64 } },
}
local TCHAIN = {
	torso = { { "UpperTorso", "LowerTorso" }, { "Torso" } },
	rarm = { { "RightUpperArm", "RightLowerArm", "RightHand" }, { "Right Arm" } },
	larm = { { "LeftUpperArm", "LeftLowerArm", "LeftHand" }, { "Left Arm" } },
	rleg = { { "RightUpperLeg", "RightLowerLeg", "RightFoot" }, { "Right Leg" } },
	lleg = { { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" }, { "Left Leg" } },
}
local TKIND = {
	shirt = { { "torso", "torso" }, { "rarm", "rlimb" }, { "larm", "llimb" } },
	pants = { { "torso", "torso" }, { "rleg", "rlimb" }, { "lleg", "llimb" } },
}
S.tpl = {}

local function templateShell(part, pad, region, t0, t1, asset, isTop, isBottom)
	local p = Instance.new("Part")
	p.Name = "Cloth27"
	p.Size = part.Size + Vector3.new(pad, pad, pad)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Transparency = 1
	p.CFrame = part.CFrame
	p.Parent = part.Parent
	for faceName, rc in pairs(region) do
		local side = (faceName ~= "Top" and faceName ~= "Bottom")
		local show = side or (faceName == "Top" and isTop) or (faceName == "Bottom" and isBottom)
		if show then
			local fx, fw = rc[1] / TW, rc[3] / TW
			local fy, fh = rc[2] / TH, rc[4] / TH
			if side then
				fy = fy + t0 * fh
				fh = fh * (t1 - t0)
			end
			if fh > 0.0001 then
				local sg = Instance.new("SurfaceGui")
				sg.Face = Enum.NormalId[faceName]
				sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				sg.PixelsPerStud = 80
				sg.LightInfluence = 0
				sg.Adornee = p
				sg.Parent = p
				local fr = Instance.new("Frame")
				fr.Size = UDim2.new(1, 0, 1, 0)
				fr.BackgroundTransparency = 1
				fr.BorderSizePixel = 0
				fr.ClipsDescendants = true
				fr.Parent = sg
				local il = Instance.new("ImageLabel")
				il.BackgroundTransparency = 1
				il.BorderSizePixel = 0
				il.Size = UDim2.new(1 / fw, 0, 1 / fh, 0)
				il.Position = UDim2.new(-fx / fw, 0, -fy / fh, 0)
				il.Image = asset
				il.ScaleType = Enum.ScaleType.Stretch
				il.Parent = fr
			end
		end
	end
	weldTo(part, p, Vector3.new(0, 0, 0), CFrame.new())
	return p
end

local function buildTemplate(kind, asset, pad)
	local made = {}
	local c = char()
	if not c then return made end
	for _, def in ipairs(TKIND[kind]) do
		local chain
		for _, names in ipairs(TCHAIN[def[1]]) do
			local all = true
			for _, n in ipairs(names) do
				if not c:FindFirstChild(n) then all = false end
			end
			if all then chain = names break end
		end
		if chain then
			local total, hs = 0, {}
			for i, n in ipairs(chain) do
				hs[i] = math.max(0.01, c:FindFirstChild(n).Size.Y)
				total = total + hs[i]
			end
			local t0 = 0
			for i, n in ipairs(chain) do
				local t1 = t0 + hs[i] / total
				made[#made + 1] = templateShell(c:FindFirstChild(n), pad, TREG[def[2]], t0, t1, asset, i == 1, i == #chain)
				t0 = t1
			end
		end
	end
	return made
end

local function removeTemplate(kind)
	local t = S.tpl[kind]
	if t then
		for _, p in ipairs(t.shells) do kill(p) end
	end
	S.tpl[kind] = nil
end

local function wearTemplate(kind)
	if not S.pic then say("Pick a picture first (Picture page).") return end
	if not char() then say("No body yet.") return end
	removeTemplate(kind)
	local pad = (kind == "shirt" and 0.09 or 0.05) * S.fit
	local shells = buildTemplate(kind, S.pic, pad)
	if #shells == 0 then say("No body parts found.") return end
	S.tpl[kind] = { asset = S.pic, shells = shells }
	say((kind == "shirt" and "Shirt" or "Pants") .. " template is on. You can wear a shirt AND pants together.")
end

-- real Roblox objects that take your picture as the texture
local function pictureAsClothes(cls)
	local c = char()
	if not c then say("No body yet.") return end
	if not S.pic then say("Pick a picture first (Picture page).") return end
	strip(cls)
	local it = Instance.new(cls)
	if cls == "Shirt" then it.ShirtTemplate = S.pic end
	if cls == "Pants" then it.PantsTemplate = S.pic end
	if cls == "ShirtGraphic" then it.Graphic = S.pic end
	it.Name = "Pic" .. cls
	it.Parent = c
	S.picClothes = S.picClothes or {}
	S.picClothes[cls] = true
	local label = (cls == "ShirtGraphic") and "T-shirt" or cls
	task.delay(0.7, function()
		local cc = char()
		if it and cc and it.Parent == cc then
			say(label .. " with your picture is on. (Shirt/Pants need a Roblox template picture. A normal photo looks best as a T-shirt.)")
		else
			say("The game removed it. Try 'T-shirt print' or 'Shirt wrap' instead.")
		end
	end)
end

S.rebuildPicture = function()
	if S.picClothes and S.pic then
		local c = char()
		for cls, on in pairs(S.picClothes) do
			if on and c then
				local has = false
				for _, o in ipairs(c:GetChildren()) do
					if o.ClassName == cls then has = true end
				end
				if not has then pictureAsClothes(cls) end
			end
		end
	end
	local kinds2 = {}
	for kind in pairs(S.tpl) do kinds2[#kinds2 + 1] = kind end
	for _, kind in ipairs(kinds2) do
		local t = S.tpl[kind]
		local ok = false
		for _, sh in ipairs(t.shells) do
			if sh and sh.Parent then ok = true end
		end
		if not ok then
			local asset = t.asset
			S.tpl[kind] = nil
			local pad = (kind == "shirt" and 0.09 or 0.05) * S.fit
			local shells = buildTemplate(kind, asset, pad)
			if #shells > 0 then S.tpl[kind] = { asset = asset, shells = shells } end
		end
	end
	if S.picTarget and S.pic then
		local ok = false
		for _, s in ipairs(S.shells) do
			if s and s.Parent then ok = true end
		end
		if not ok then wearWrap(S.picTarget) end
	end
end

S.rebuildAfterSize = function()
	if S.picTarget and S.pic then wearWrap(S.picTarget) end
	local kinds = {}
	for kind in pairs(S.tpl) do kinds[#kinds + 1] = kind end
	for _, kind in ipairs(kinds) do
		local asset = S.tpl[kind].asset
		removeTemplate(kind)
		local shells = buildTemplate(kind, asset, (kind == "shirt" and 0.09 or 0.05) * S.fit)
		if #shells > 0 then S.tpl[kind] = { asset = asset, shells = shells } end
	end
end

-- =====================================================================
--  3D PIECES  (ready-made things + your own pieces)
-- =====================================================================
local SHAPES = { "Block", "Ball", "Cylinder", "Wedge" }
local MATS = { "SmoothPlastic", "Neon", "Metal", "Glass", "Wood", "Foil", "Marble", "Granite", "Ice", "Fabric", "ForceField" }
local PARTLIST = {
	{ "Head", HEAD, "Head" }, { "Torso", UP, "Torso" }, { "Hips", LO, "Hips" },
	{ "Left arm", AL, "Right arm" }, { "Right arm", AR, "Left arm" },
	{ "Left forearm", AL2, "Right forearm" }, { "Right forearm", AR2, "Left forearm" },
	{ "Left hand", HL, "Right hand" }, { "Right hand", HR, "Left hand" },
	{ "Left leg", LL, "Right leg" }, { "Right leg", LR, "Left leg" },
	{ "Left shin", LL2, "Right shin" }, { "Right shin", LR2, "Left shin" },
	{ "Left foot", FL, "Right foot" }, { "Right foot", FR, "Left foot" },
	{ "Root", { "HumanoidRootPart" }, "Root" },
}
local function partNames()
	local t = {}
	for _, p in ipairs(PARTLIST) do t[#t + 1] = p[1] end
	return t
end
local function partIndexByLabel(label)
	for i, p in ipairs(PARTLIST) do
		if p[1] == label then return i end
	end
	return 1
end

local function buildPartObj(b, spec, scale)
	local size = spec.size * scale
	local off = spec.off
	if spec.frac then off = Vector3.new(off.X * b.Size.X, off.Y * b.Size.Y, off.Z * b.Size.Z) end
	off = off * scale
	local rot = CFrame.Angles(math.rad(spec.rot.X), math.rad(spec.rot.Y), math.rad(spec.rot.Z))
	local p
	if spec.shape == "Wedge" then p = Instance.new("WedgePart") else p = Instance.new("Part") end
	p.Name = "Acc27"
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Size = Vector3.new(math.max(0.05, size.X), math.max(0.05, size.Y), math.max(0.05, size.Z))
	p.Transparency = spec.tr or 0
	p.Color = spec.color or rgb(70, 70, 82)
	p.Material = Enum.Material.SmoothPlastic
	if spec.mat then pcall(function() p.Material = Enum.Material[spec.mat] end) end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if spec.shape == "Cylinder" then pcall(function() p.Shape = Enum.PartType.Cylinder end) end
	if spec.shape == "Ball" then pcall(function() p.Shape = Enum.PartType.Ball end) end
	p.CFrame = b.CFrame * CFrame.new(off) * rot
	p.Parent = b.Parent
	if spec.mesh and spec.mesh ~= "" then
		pcall(function()
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.FileMesh
			m.MeshId = "rbxassetid://" .. spec.mesh
			if spec.tex and spec.tex ~= "" then m.TextureId = "rbxassetid://" .. spec.tex end
			m.Scale = Vector3.new(spec.mscale or 1, spec.mscale or 1, spec.mscale or 1)
			m.Parent = p
		end)
	end
	weldTo(b, p, off, rot)
	if spec.pic == "decal" and S.pic then decorate(p, S.pic) end
	if spec.pic == "sticker" and S.pic then
		p.Transparency = 1
		stickerGui(p, FACES6, S.pic)
	end
	return p
end

local function addPiece(spec, scale)
	local entry = { spec = spec, scale = scale or 1, parts = {} }
	local group = spec.group
	local list = find(group)
	if spec.rootGroup then list = find(spec.rootGroup) end
	for _, b in ipairs(list) do
		entry.parts[#entry.parts + 1] = buildPartObj(b, spec, entry.scale)
	end
	S.pieces[#S.pieces + 1] = entry
	return entry
end

local function removeEntry(entry)
	for _, p in ipairs(entry.parts) do kill(p) end
	for i, e in ipairs(S.pieces) do
		if e == entry then table.remove(S.pieces, i) break end
	end
end

local function clearPieces()
	for _, e in ipairs(S.pieces) do
		for _, p in ipairs(e.parts) do kill(p) end
	end
	S.pieces = {}
	S.premade = {}
	if S.refreshPieces then S.refreshPieces() end
end

local function mirrorSpec(spec, otherGroup)
	local m = {}
	for k, v in pairs(spec) do m[k] = v end
	m.group = otherGroup
	m.off = Vector3.new(-spec.off.X, spec.off.Y, spec.off.Z)
	m.rot = Vector3.new(spec.rot.X, -spec.rot.Y, -spec.rot.Z)
	return m
end

S.rebuildPieces = function()
	local anyAlive = false
	for _, e in ipairs(S.pieces) do
		for _, p in ipairs(e.parts) do
			if p and p.Parent then anyAlive = true end
		end
	end
	if anyAlive or #S.pieces == 0 then return end
	local old = S.pieces
	S.pieces = {}
	S.premade = {}
	for _, e in ipairs(old) do
		local ne = addPiece(e.spec, e.scale)
		if e.premadeKey then
			ne.premadeKey = e.premadeKey
			S.premade[e.premadeKey] = S.premade[e.premadeKey] or {}
			table.insert(S.premade[e.premadeKey], ne)
		end
	end
	if S.refreshPieces then S.refreshPieces() end
end

-- ready-made 3D things: part group, size, offset (fraction of the body part), turn, color
local function V(t) return Vector3.new(t[1] or 0, t[2] or 0, t[3] or 0) end
local DARK = rgb(70, 70, 82)
local PREMADE = {
	{ g = "HATS", label = "Cap", pcs = {
		{ HEAD, { 2.1, 0.4, 2.1 }, { 0, 0.55, 0 }, nil, rgb(30, 60, 140) },
		{ HEAD, { 2.0, 0.12, 0.9 }, { 0, 0.4, -0.7 }, nil, rgb(20, 40, 100) } } },
	{ g = "HATS", label = "Top hat", pcs = {
		{ HEAD, { 1.9, 0.12, 1.9 }, { 0, 0.56, 0 }, nil, rgb(25, 25, 30) },
		{ HEAD, { 1.1, 1.2, 1.1 }, { 0, 1.2, 0 }, nil, rgb(25, 25, 30) } } },
	{ g = "HATS", label = "Beanie", pcs = { { HEAD, { 2.05, 0.7, 2.05 }, { 0, 0.45, 0 }, nil, rgb(220, 60, 70) } } },
	{ g = "HATS", label = "Crown", pcs = {
		{ HEAD, { 1.5, 0.25, 1.5 }, { 0, 0.62, 0 }, nil, rgb(240, 200, 40) },
		{ HEAD, { 1.5, 0.55, 0.18 }, { 0, 0.95, -0.66 }, nil, rgb(240, 200, 40) },
		{ HEAD, { 1.5, 0.55, 0.18 }, { 0, 0.95, 0.66 }, nil, rgb(240, 200, 40) },
		{ HEAD, { 0.18, 0.55, 1.5 }, { -0.66, 0.95, 0 }, nil, rgb(240, 200, 40) },
		{ HEAD, { 0.18, 0.55, 1.5 }, { 0.66, 0.95, 0 }, nil, rgb(240, 200, 40) } } },
	{ g = "HATS", label = "Halo", pcs = { { HEAD, { 0.12, 1.1, 1.1 }, { 0, 1.15, 0 }, { 0, 0, 90 }, rgb(255, 220, 90), 0, "Cylinder", "Neon" } } },
	{ g = "HATS", label = "Horns", pcs = {
		{ HEAD, { 0.2, 0.7, 0.2 }, { 0.35, 0.65, 0 }, { 0, 0, -20 }, rgb(160, 30, 30) },
		{ HEAD, { 0.2, 0.7, 0.2 }, { -0.35, 0.65, 0 }, { 0, 0, 20 }, rgb(160, 30, 30) } } },
	{ g = "HATS", label = "Cat ears", pcs = {
		{ HEAD, { 0.55, 0.55, 0.16 }, { 0.34, 0.62, 0 }, { 0, 0, -15 }, rgb(40, 40, 46), 0, "Wedge" },
		{ HEAD, { 0.55, 0.55, 0.16 }, { -0.34, 0.62, 0 }, { 0, 0, 15 }, rgb(40, 40, 46), 0, "Wedge" } } },
	{ g = "HATS", label = "Bunny ears", pcs = {
		{ HEAD, { 0.24, 1.1, 0.14 }, { 0.22, 1.15, 0 }, nil, rgb(245, 245, 250) },
		{ HEAD, { 0.24, 1.1, 0.14 }, { -0.22, 1.15, 0 }, nil, rgb(245, 245, 250) } } },
	{ g = "HATS", label = "Headphones", pcs = {
		{ HEAD, { 2.1, 0.16, 0.3 }, { 0, 0.55, 0 }, nil, rgb(25, 25, 30) },
		{ HEAD, { 0.35, 0.85, 0.85 }, { 0.95, 0.1, 0 }, nil, rgb(25, 25, 30) },
		{ HEAD, { 0.35, 0.85, 0.85 }, { -0.95, 0.1, 0 }, nil, rgb(25, 25, 30) } } },
	{ g = "FACE", label = "Glasses", pcs = { { HEAD, { 1.7, 0.24, 0.1 }, { 0, 0.1, -0.5 }, nil, rgb(20, 20, 24) } } },
	{ g = "FACE", label = "Sunglasses", pcs = { { HEAD, { 1.8, 0.36, 0.12 }, { 0, 0.1, -0.5 }, nil, rgb(10, 10, 12) } } },
	{ g = "FACE", label = "Mask", pcs = { { HEAD, { 1.5, 0.6, 0.12 }, { 0, -0.15, -0.5 }, nil, rgb(20, 20, 24) } } },
	{ g = "FACE", label = "Bandana", pcs = { { HEAD, { 2.0, 0.5, 2.0 }, { 0, 0.15, 0 }, nil, rgb(200, 40, 60) } } },
	{ g = "FACE", label = "Beard", pcs = { { HEAD, { 1.4, 0.55, 0.35 }, { 0, -0.4, -0.42 }, nil, rgb(70, 45, 30) } } },
	{ g = "BODY", label = "Backpack", pcs = { { UP, { 1.4, 1.3, 0.6 }, { 0, 0, 0.62 }, nil, rgb(120, 70, 30) } } },
	{ g = "BODY", label = "Cape", pcs = { { UP, { 1.8, 2.1, 0.1 }, { 0, -0.3, 0.62 }, nil, rgb(150, 20, 40) } } },
	{ g = "BODY", label = "Wings", pcs = {
		{ UP, { 0.12, 1.7, 1.2 }, { 0.75, 0.3, 0.55 }, { 0, 25, 0 }, rgb(245, 245, 250), 0.2 },
		{ UP, { 0.12, 1.7, 1.2 }, { -0.75, 0.3, 0.55 }, { 0, -25, 0 }, rgb(245, 245, 250), 0.2 } } },
	{ g = "BODY", label = "Sword on back", pcs = {
		{ UP, { 0.12, 2.8, 0.12 }, { 0, 0.15, 0.7 }, { 0, 0, 35 }, rgb(180, 180, 190) },
		{ UP, { 0.32, 0.45, 0.32 }, { -0.45, 0.85, 0.7 }, { 0, 0, 35 }, rgb(90, 50, 20) } } },
	{ g = "BODY", label = "Scarf", pcs = { { UP, { 1.2, 0.3, 1.2 }, { 0, 0.52, 0 }, nil, rgb(200, 50, 50) } } },
	{ g = "BODY", label = "Chain", pcs = { { UP, { 0.95, 0.14, 0.14 }, { 0, -0.15, -0.52 }, nil, rgb(240, 200, 60), 0, "Block", "Foil" } } },
	{ g = "BODY", label = "Belt", pcs = {
		{ LO, { 1.1, 0.22, 1.1 }, { 0, -0.4, 0 }, nil, rgb(35, 30, 28) },
		{ LO, { 0.28, 0.26, 0.1 }, { 0, -0.4, -0.52 }, nil, rgb(240, 200, 60) } } },
	{ g = "BODY", label = "Jetpack", pcs = {
		{ UP, { 0.42, 1.0, 0.42 }, { 0.45, 0, 0.7 }, nil, rgb(150, 150, 160), 0, "Cylinder" },
		{ UP, { 0.42, 1.0, 0.42 }, { -0.45, 0, 0.7 }, nil, rgb(150, 150, 160), 0, "Cylinder" } } },
	{ g = "BODY", label = "Tail", pcs = { { LO, { 0.18, 0.18, 0.95 }, { 0, -0.3, 0.62 }, nil, rgb(120, 70, 30) } } },
	{ g = "BODY", label = "3D Jacket", pcs = {
		{ UP, { 1.14, 1.1, 1.14 }, { 0, 0, 0 }, nil, rgb(55, 70, 130) },
		{ AL, { 1.14, 1.06, 1.14 }, { 0, 0, 0 }, nil, rgb(45, 58, 110) },
		{ AR, { 1.14, 1.06, 1.14 }, { 0, 0, 0 }, nil, rgb(45, 58, 110) },
		{ AL2, { 1.1, 1.0, 1.1 }, { 0, 0, 0 }, nil, rgb(55, 70, 130) },
		{ AR2, { 1.1, 1.0, 1.1 }, { 0, 0, 0 }, nil, rgb(55, 70, 130) } } },
	{ g = "HANDS & FEET", label = "Boots", pcs = {
		{ FL, { 0.85, 0.55, 1.05 }, { 0, -0.35, 0.05 }, nil, rgb(85, 50, 25) },
		{ FR, { 0.85, 0.55, 1.05 }, { 0, -0.35, 0.05 }, nil, rgb(85, 50, 25) } } },
	{ g = "HANDS & FEET", label = "3D gloves", pcs = {
		{ HL, { 0.75, 0.55, 0.75 }, { 0, -0.35, 0 }, nil, rgb(25, 25, 30) },
		{ HR, { 0.75, 0.55, 0.75 }, { 0, -0.35, 0 }, nil, rgb(25, 25, 30) } } },
	{ g = "HANDS & FEET", label = "Wristbands", pcs = {
		{ AL2, { 0.72, 0.26, 0.72 }, { 0, -0.3, 0 }, nil, rgb(245, 245, 250) },
		{ AR2, { 0.72, 0.26, 0.72 }, { 0, -0.3, 0 }, nil, rgb(245, 245, 250) } } },
	{ g = "HANDS & FEET", label = "Ankle socks", pcs = {
		{ LL2, { 0.72, 0.35, 0.72 }, { 0, -0.3, 0 }, nil, rgb(245, 245, 250) },
		{ LR2, { 0.72, 0.35, 0.72 }, { 0, -0.3, 0 }, nil, rgb(245, 245, 250) } } },
	{ g = "PICTURE STICKERS", label = "Face sticker", sticker = true, pcs = { { HEAD, { 1.4, 1.4, 0.05 }, { 0, 0, -0.55 } } } },
	{ g = "PICTURE STICKERS", label = "Chest badge", sticker = true, pcs = { { UP, { 1.5, 1.5, 0.05 }, { 0, 0.05, -0.54 } } } },
	{ g = "PICTURE STICKERS", label = "Back poster", sticker = true, pcs = { { UP, { 2.0, 2.2, 0.05 }, { 0, 0, 0.55 } } } },
	{ g = "PICTURE STICKERS", label = "Hat picture", sticker = true, pcs = { { HEAD, { 1.8, 0.05, 1.8 }, { 0, 0.55, 0 } } } },
}
S.premade = {}

local function togglePremade(item, colorTxt, scale)
	local key = item.label
	if S.premade[key] then
		for _, e in ipairs(S.premade[key]) do removeEntry(e) end
		S.premade[key] = nil
		if S.refreshPieces then S.refreshPieces() end
		say(key .. " is off.")
		return
	end
	if not char() then say("No body yet.") return end
	if item.sticker and not S.pic then say("Pick a picture first (Picture page), then press this again.") return end
	local over = parseColor(colorTxt, nil)
	S.premade[key] = {}
	local count = 0
	for _, pc in ipairs(item.pcs) do
		local spec = {
			group = pc[1], size = V(pc[2]), off = V(pc[3]), rot = V(pc[4] or { 0, 0, 0 }),
			color = over or pc[5] or DARK, tr = pc[6] or 0, shape = pc[7] or "Block", mat = pc[8],
			frac = true, pic = item.sticker and "sticker" or (S.picOnPieces and "decal" or nil),
		}
		local e = addPiece(spec, scale)
		e.premadeKey = key
		count = count + #e.parts
		S.premade[key][#S.premade[key] + 1] = e
	end
	if count == 0 then
		for _, e in ipairs(S.premade[key]) do removeEntry(e) end
		S.premade[key] = nil
		say("No matching body part found for " .. key .. ".")
	else
		say(key .. " is on. Tap it again to take it off.")
	end
	if S.refreshPieces then S.refreshPieces() end
end

-- =====================================================================
--  SHADERS (no AI, no internet, no errors)
-- =====================================================================
local FXN = "RS27_"
local function clearFx()
	for _, o in ipairs(Lighting:GetChildren()) do
		if string.sub(o.Name, 1, #FXN) == FXN then kill(o) end
	end
end

local function lightSave()
	if S.lightOld then return end
	S.lightOld = {}
	for _, k in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "ClockTime", "FogEnd", "FogStart", "FogColor", "ExposureCompensation", "GlobalShadows", "ColorShift_Top", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }) do
		pcall(function() S.lightOld[k] = Lighting[k] end)
	end
end

local function worldOff()
	clearFx()
	for k, v in pairs(S.lightOld or {}) do
		pcall(function() Lighting[k] = v end)
	end
	S.lightOld = nil
	S.worldOn = nil
	say("World shader is off.")
end

local function fx(class, props)
	local o = Instance.new(class)
	o.Name = FXN .. class
	for k, v in pairs(props) do pcall(function() o[k] = v end) end
	o.Parent = Lighting
	return o
end

local WORLD = {
	{ "Sunset", { "sunset", "evening", "orange", "warm", "dusk" }, { ClockTime = 17.6, Brightness = 2, Ambient = rgb(120, 80, 70), OutdoorAmbient = rgb(150, 100, 80), ColorShift_Top = rgb(255, 150, 80) },
		{ cc = { Saturation = 0.25, Contrast = 0.1, TintColor = rgb(255, 215, 190) }, bloom = { 0.7, 24, 0.9 }, rays = { 0.25, 0.8 } } },
	{ "Night", { "night", "dark", "moon", "midnight" }, { ClockTime = 0, Brightness = 1, Ambient = rgb(30, 35, 70), OutdoorAmbient = rgb(40, 45, 90) },
		{ cc = { Brightness = -0.03, Contrast = 0.15, TintColor = rgb(190, 205, 255) }, bloom = { 0.5, 20, 1 } } },
	{ "Neon city", { "neon", "cyber", "city", "synth", "vapor", "purple" }, { ClockTime = 23, Brightness = 2, Ambient = rgb(70, 40, 120), OutdoorAmbient = rgb(90, 50, 150) },
		{ cc = { Saturation = 0.6, Contrast = 0.2, TintColor = rgb(235, 190, 255) }, bloom = { 1.4, 30, 0.6 } } },
	{ "Cinematic", { "cinematic", "movie", "film", "epic" }, { Brightness = 2.2, ExposureCompensation = 0.1 },
		{ cc = { Saturation = -0.1, Contrast = 0.25, TintColor = rgb(255, 240, 220) }, bloom = { 0.4, 22, 1 }, dof = { 0.2, 40, 0.5, 0 } } },
	{ "Anime bright", { "anime", "bright", "cute", "happy", "pastel", "soft" }, { Brightness = 3, Ambient = rgb(170, 170, 190), OutdoorAmbient = rgb(190, 190, 210) },
		{ cc = { Saturation = 0.5, Contrast = 0.05, Brightness = 0.04, TintColor = rgb(255, 235, 250) }, bloom = { 0.8, 28, 0.85 } } },
	{ "Horror", { "horror", "scary", "creepy", "spooky", "fear" }, { ClockTime = 2, Brightness = 0.5, Ambient = rgb(20, 10, 10), OutdoorAmbient = rgb(25, 10, 10), FogColor = rgb(25, 10, 10), FogEnd = 220, FogStart = 10 },
		{ cc = { Saturation = -0.4, Contrast = 0.3, TintColor = rgb(255, 200, 200), Brightness = -0.05 } } },
	{ "Underwater", { "underwater", "water", "ocean", "sea", "blue", "aqua" }, { Brightness = 1.5, Ambient = rgb(20, 80, 120), OutdoorAmbient = rgb(30, 100, 150), FogColor = rgb(20, 90, 140), FogEnd = 260, FogStart = 0 },
		{ cc = { Saturation = 0.2, TintColor = rgb(170, 225, 255) }, blur = 6 } },
	{ "Winter", { "winter", "snow", "ice", "cold", "frozen" }, { ClockTime = 13, Brightness = 2.4, Ambient = rgb(150, 165, 190), OutdoorAmbient = rgb(170, 185, 215), FogColor = rgb(200, 215, 235), FogEnd = 700 },
		{ cc = { Saturation = -0.1, Contrast = 0.05, TintColor = rgb(215, 235, 255) }, bloom = { 0.5, 24, 0.9 } } },
	{ "Desert", { "desert", "hot", "sand", "summer", "dry" }, { ClockTime = 12.5, Brightness = 3, Ambient = rgb(160, 130, 90), OutdoorAmbient = rgb(190, 150, 100), FogColor = rgb(230, 200, 150), FogEnd = 900 },
		{ cc = { Saturation = 0.2, Contrast = 0.1, TintColor = rgb(255, 235, 195) }, rays = { 0.3, 0.9 } } },
	{ "Dream", { "dream", "glow", "magic", "fantasy", "fairy" }, { ClockTime = 19, Brightness = 2, Ambient = rgb(120, 100, 150), OutdoorAmbient = rgb(150, 120, 180) },
		{ cc = { Saturation = 0.35, TintColor = rgb(255, 215, 255) }, bloom = { 1.2, 40, 0.7 }, blur = 2 } },
	{ "Black & white", { "black", "white", "bw", "grey", "gray", "noir" }, { Brightness = 2 },
		{ cc = { Saturation = -1, Contrast = 0.2 } } },
	{ "Fullbright", { "fullbright", "light", "lamp", "see" }, { Brightness = 2, Ambient = rgb(190, 190, 200), OutdoorAmbient = rgb(190, 190, 200), GlobalShadows = false, FogEnd = 1000000 }, {} },
}

local function applyWorld(idx)
	local w = WORLD[idx]
	if not w then return end
	lightSave()
	clearFx()
	for k, v in pairs(w[3]) do pcall(function() Lighting[k] = v end) end
	local e = w[4] or {}
	if e.cc then fx("ColorCorrectionEffect", e.cc) end
	if e.bloom then fx("BloomEffect", { Intensity = e.bloom[1], Size = e.bloom[2], Threshold = e.bloom[3] }) end
	if e.rays then fx("SunRaysEffect", { Intensity = e.rays[1], Spread = e.rays[2] }) end
	if e.blur then fx("BlurEffect", { Size = e.blur }) end
	if e.dof then fx("DepthOfFieldEffect", { FarIntensity = e.dof[1], FocusDistance = e.dof[2], InFocusRadius = e.dof[3], NearIntensity = e.dof[4] }) end
	S.worldOn = w[1]
	say(w[1] .. " world shader is on.")
end

local function smartShader(text)
	text = string.lower(tostring(text or ""))
	if text == "" then say("Type a word like sunset, night, neon, horror, anime, winter...") return end
	local best, score = nil, 0
	for i, w in ipairs(WORLD) do
		local s = 0
		for _, kw in ipairs(w[2]) do
			if string.find(text, kw, 1, true) then s = s + 1 end
		end
		if string.find(text, string.lower(w[1]), 1, true) then s = s + 2 end
		if s > score then best, score = i, s end
	end
	if best then applyWorld(best) else say("I do not know that word. Try: sunset, night, neon, cinematic, anime, horror, underwater, winter, desert, dream.") end
end

-- manual world numbers (no limit)
local function setLight(prop, v)
	lightSave()
	pcall(function() Lighting[prop] = v end)
end

-- ---------- body shaders ----------
local function shSaveBase()
	if S.shSaved then return end
	S.shSaved = {}
	for _, p in ipairs(bodyParts()) do
		S.shSaved[p] = { c = p.Color, m = p.Material, t = p.Transparency, r = p.Reflectance }
	end
end

local function shStopJob()
	if S.shJob then
		pcall(function() task.cancel(S.shJob) end)
		S.shJob = nil
	end
end

local function bodyShaderOff()
	shStopJob()
	for p, s in pairs(S.shSaved or {}) do
		pcall(function()
			if p.Parent then
				p.Color, p.Material, p.Transparency, p.Reflectance = s.c, s.m, s.t, s.r
			end
		end)
	end
	S.shSaved = nil
	S.shOn = nil
	if S.picTarget == "body" then
		clearShells()
		S.picTarget = nil
	end
	say("Body shader is off.")
end

local BODYSH = {
	{ "Neon", { m = "Neon" } }, { "Glass", { t = 0.55, m = "Glass" } }, { "Metal", { m = "DiamondPlate", r = 0.3 } },
	{ "Marble", { m = "Marble" } }, { "Wood", { m = "Wood" } }, { "Ice", { m = "Ice", t = 0.15, r = 0.2 } },
	{ "Lava", { m = "CrackedLava" } }, { "Gold", { m = "Foil", c = rgb(240, 200, 60) } }, { "Ghost", { t = 0.75 } },
	{ "Rainbow", { rainbow = true } }, { "My picture", { picture = true } },
}

local function applyBodyShader(idx, col)
	local it = BODYSH[idx]
	if not it then return end
	if #bodyParts() == 0 then say("No body yet.") return end
	local o = it[2]
	if o.picture then
		if S.shSaved then bodyShaderOff() end
		wearWrap("body")
		S.shOn = it[1]
		return
	end
	shSaveBase()
	shStopJob()
	for p, s in pairs(S.shSaved) do
		if p.Parent then
			pcall(function()
				p.Color = col or o.c or s.c
				p.Material = o.m and Enum.Material[o.m] or Enum.Material.SmoothPlastic
				p.Transparency = o.t or 0
				p.Reflectance = o.r or 0
			end)
		end
	end
	if o.rainbow then
		S.shJob = task.spawn(function()
			local h = 0
			while S.alive do
				h = (h + 0.02) % 1
				for p in pairs(S.shSaved or {}) do
					pcall(function() if p.Parent then p.Color = Color3.fromHSV(h, 0.8, 1) end end)
				end
				task.wait(0.1)
			end
		end)
	end
	S.shOn = it[1]
	say(it[1] .. " body shader is on.")
end

-- =====================================================================
--  BLOCKS (your picture on blocks; type how many; delete one or all)
-- =====================================================================
local LAYOUTS = { "Grid in front", "Tower", "Ring around me", "Scatter" }
local blockSerial = 0

local function makeBlocks(n, sx, sy, sz, layout, anchored, usePic, colTxt)
	local r = root()
	if not r then say("Wait for your body.") return end
	n = math.floor(math.max(1, math.min(5000, n or 10)))
	sx, sy, sz = math.max(0.05, sx or 2), math.max(0.05, sy or 2), math.max(0.05, sz or 2)
	local col = parseColor(colTxt, rgb(70, 70, 82))
	local base = r.CFrame
	local gap = math.max(sx, sz) + 0.4
	local perRow = math.max(1, math.floor(math.sqrt(n)))
	for i = 1, n do
		local p = Instance.new("Part")
		p.Name = "PicBlock27"
		p.Size = Vector3.new(sx, sy, sz)
		p.Anchored = anchored
		p.CanCollide = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = Enum.Material.SmoothPlastic
		p.Color = col
		local cf
		if layout == 2 then
			cf = base * CFrame.new(0, sy * (i - 0.5) - 2, -6)
		elseif layout == 3 then
			local a = (i / n) * math.pi * 2
			local rad = math.max(8, n * gap / (math.pi * 2))
			cf = base * CFrame.new(math.cos(a) * rad, sy * 0.5 - 2, math.sin(a) * rad)
		elseif layout == 4 then
			cf = base * CFrame.new(math.random(-40, 40), sy * 0.5 + math.random(0, 20), math.random(-40, 40))
		else
			local c0 = (i - 1) % perRow
			local r0 = math.floor((i - 1) / perRow)
			cf = base * CFrame.new((c0 - (perRow - 1) / 2) * gap, sy * 0.5 - 2 + r0 * 0 , -8 - r0 * gap)
		end
		p.CFrame = cf
		p.Parent = Workspace
		if usePic and S.pic then decorate(p, S.pic) end
		S.blocks[#S.blocks + 1] = p
		blockSerial = blockSerial + 1
		if i % 100 == 0 then task.wait() end
	end
	if S.refreshBlocks then S.refreshBlocks() end
	say(n .. " blocks made. You now have " .. #S.blocks .. ".")
end

local function deleteBlock(p)
	for i, b in ipairs(S.blocks) do
		if b == p then table.remove(S.blocks, i) break end
	end
	kill(p)
	if S.refreshBlocks then S.refreshBlocks() end
end

local function deleteAllBlocks()
	local n = #S.blocks
	for _, p in ipairs(S.blocks) do kill(p) end
	S.blocks = {}
	if S.refreshBlocks then S.refreshBlocks() end
	say(n .. " blocks deleted.")
end

-- tap a block in the world to delete it
local mouse = player:GetMouse()
conn(mouse.Button1Down, function()
	if not S.tapDelete then return end
	local t = mouse.Target
	if t and t.Name == "PicBlock27" then deleteBlock(t) end
end)

-- =====================================================================
--  BODY SIZE (any number, no limit) + head
-- =====================================================================
local function captureBase()
	local c = char()
	if not c then return false end
	if S.pbaseChar == c and next(S.pbase) then return true end
	S.pbase, S.mbase, S.pscale = {}, {}, {}
	S.pbaseChar = c
	local function addPart(o)
		local rec = { size = o.Size, att = {} }
		for _, a in ipairs(o:GetChildren()) do
			if a:IsA("Attachment") then rec.att[a] = a.Position end
		end
		S.pbase[o] = rec
	end
	for _, o in ipairs(c:GetChildren()) do
		if o:IsA("BasePart") and o.Name ~= "Cloth27" and o.Name ~= "Acc27" then
			addPart(o)
		elseif o:IsA("Accoutrement") then
			local hd = o:FindFirstChild("Handle")
			if hd and hd:IsA("BasePart") then addPart(hd) end
		end
	end
	for _, o in ipairs(c:GetDescendants()) do
		if o:IsA("Motor6D") or (o:IsA("Weld") and o.Name == "AccessoryWeld") then
			S.mbase[o] = { c0 = o.C0, c1 = o.C1 }
		end
	end
	local h = hum()
	S.hipBase = h and h.HipHeight or 0
	return true
end

local function vec(p)
	return S.pscale[p] or Vector3.new(1, 1, 1)
end

local function applyManual()
	for p, rec in pairs(S.pbase) do
		if p.Parent then
			local v = vec(p)
			pcall(function()
				p.Size = Vector3.new(math.max(0.01, rec.size.X * v.X), math.max(0.01, rec.size.Y * v.Y), math.max(0.01, rec.size.Z * v.Z))
				for a, pos in pairs(rec.att) do
					if a.Parent then a.Position = pos * v end
				end
			end)
		end
	end
	for m, rec in pairs(S.mbase or {}) do
		if m.Parent then
			pcall(function()
				local v0, v1 = Vector3.new(1, 1, 1), Vector3.new(1, 1, 1)
				if m.Part0 then v0 = vec(m.Part0) end
				if m.Part1 then v1 = vec(m.Part1) end
				m.C0 = CFrame.new(rec.c0.Position * v0) * (rec.c0 - rec.c0.Position)
				m.C1 = CFrame.new(rec.c1.Position * v1) * (rec.c1 - rec.c1.Position)
			end)
		end
	end
	local h = hum()
	if h and h.RigType == Enum.HumanoidRigType.R15 then
		local legs = find(LL)[1]
		local ly = legs and vec(legs).Y or 1
		pcall(function() h.HipHeight = (S.hipBase or 2) * ly end)
	end
end

local function resetManual()
	S.pscale = {}
	if next(S.pbase) then applyManual() end
	S.pbase = {}
	S.mbase = {}
	S.pbaseChar = nil
end

local function bodyReset()
	resetManual()
	if S.rebuildAfterSize then pcall(S.rebuildAfterSize) end
	say("Body and head are normal.")
end

-- whole body: wide, tall, deep, head (any number above 0, no limit)
local function bodySize(w, h, d, headv)
	if not char() then say("No body yet.") return end
	w, h, d = math.max(0.001, w or 1), math.max(0.001, h or 1), math.max(0.001, d or 1)
	resetManual()
	captureBase()
	local v = Vector3.new(w, h, d)
	for p in pairs(S.pbase) do S.pscale[p] = v end
	local hd = char():FindFirstChild("Head")
	if hd and S.pbase[hd] and headv then S.pscale[hd] = v * math.max(0.001, headv) end
	applyManual()
	if S.rebuildAfterSize then pcall(S.rebuildAfterSize) end
	say("Body size " .. tostring(w) .. " / " .. tostring(h) .. " / " .. tostring(d))
end

-- one part only
local function partSize(group, w, h, d)
	if not char() then say("No body yet.") return end
	captureBase()
	local list = find(group)
	if #list == 0 then say("That part is not on this body.") return end
	for _, p in ipairs(list) do
		if S.pbase[p] then S.pscale[p] = Vector3.new(math.max(0.001, w), math.max(0.001, h), math.max(0.001, d)) end
	end
	applyManual()
	if S.rebuildAfterSize then pcall(S.rebuildAfterSize) end
	say("Part size " .. tostring(w) .. " / " .. tostring(h) .. " / " .. tostring(d))
end

local function headShape(shape)
	local hd = char() and char():FindFirstChild("Head")
	if not hd then say("No head yet.") return end
	if hd:IsA("MeshPart") then say("This body has a mesh head. Size works, shape does not.") return end
	local ok = pcall(function() hd.Shape = Enum.PartType[shape] end)
	say(ok and "Head shape changed." or "This game blocks the head shape.")
end

local function wearFace(tex)
	local hd = char() and char():FindFirstChild("Head")
	if not hd then say("No head yet.") return end
	tex = tostring(tex or ""):gsub("%s+", "")
	if tex == "" then say("Type a face number first.") return end
	if tex:match("^%d+$") then
		task.spawn(function() wearReal("Face", tex) end)
		return
	end
	say("Type the face number from roblox.com.")
end

local function noFace()
	local hd = char() and char():FindFirstChild("Head")
	if not hd then return end
	for _, o in ipairs(hd:GetChildren()) do
		if o:IsA("Decal") then kill(o) end
	end
	S.savedAcc.Face = nil
	say("Face is off.")
end

local function headVisible(on)
	local hd = char() and char():FindFirstChild("Head")
	if not hd then return end
	pcall(function() hd.LocalTransparencyModifier = on and 0 or 1 end)
	for _, o in ipairs(hd:GetChildren()) do
		if o:IsA("Decal") then pcall(function() o.Transparency = on and 0 or 1 end) end
	end
end

-- =====================================================================
--  TOOLS
-- =====================================================================
local function setSpeed(v)
	local h = hum()
	if h then h.WalkSpeed = v end
end
local function setJump(v)
	local h = hum()
	if h then
		pcall(function() h.UseJumpPower = true end)
		h.JumpPower = v
	end
end
local function setGravity(v) pcall(function() Workspace.Gravity = v end) end

S.noclipOn = false
local function noclip(on)
	S.noclipOn = on and true or false
	if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
	local c = char()
	if c and not on then
		for _, o in ipairs(c:GetDescendants()) do
			if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" and o.Name:sub(1, 3) ~= "Acc" and o.Name ~= "Cloth27" then
				pcall(function() o.CanCollide = true end)
			end
		end
	end
	if on then
		S.noclipConn = RunService.Stepped:Connect(function()
			local cc = char()
			if not cc then return end
			for _, o in ipairs(cc:GetDescendants()) do
				if o:IsA("BasePart") and o.CanCollide then pcall(function() o.CanCollide = false end) end
			end
		end)
	end
	say(on and "No clip is on." or "No clip is off.")
end

S.flyOn, S.flySpeed, S.flyUp, S.flyDown = false, 60, false, false
local function flyOff()
	S.flyOn = false
	if S.flyConn then pcall(function() S.flyConn:Disconnect() end) S.flyConn = nil end
	kill(S.flyBV)
	kill(S.flyBG)
	S.flyBV, S.flyBG = nil, nil
	local h = hum()
	if h then pcall(function() h.PlatformStand = false end) end
	if S.flyBtns then S.flyBtns.Visible = false end
end
local function fly(on)
	flyOff()
	if not on then say("Fly is off.") return end
	local r, h = root(), hum()
	if not r or not h then say("No body yet.") return end
	S.flyOn = true
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bv.Velocity = Vector3.new(0, 0, 0)
	bv.Parent = r
	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bg.P = 9000
	bg.CFrame = r.CFrame
	bg.Parent = r
	S.flyBV, S.flyBG = bv, bg
	pcall(function() h.PlatformStand = true end)
	if S.flyBtns then S.flyBtns.Visible = true end
	S.flyConn = RunService.RenderStepped:Connect(function()
		local cam = Workspace.CurrentCamera
		local hh, rr = hum(), root()
		if not cam or not hh or not rr or not bv.Parent then return end
		local md = hh.MoveDirection
		local look = cam.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local vel = md * S.flySpeed
		if flat.Magnitude > 0.01 and md.Magnitude > 0.01 then
			local fwd = md:Dot(flat.Unit)
			vel = vel + Vector3.new(0, look.Y * fwd * S.flySpeed, 0)
		end
		local up = (S.flyUp and 1 or 0) - (S.flyDown and 1 or 0)
		if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then up = up + 1 end
		if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.Q) then up = up - 1 end
		vel = vel + Vector3.new(0, up * S.flySpeed, 0)
		bv.Velocity = vel
		bg.CFrame = CFrame.new(rr.Position, rr.Position + Vector3.new(look.X, 0.0001, look.Z))
	end)
	say("Fly is on. Use the up/down buttons or Space/Shift.")
end

S.infJump = false
conn(UIS.JumpRequest, function()
	if S.infJump then
		local h = hum()
		if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
	end
end)

S.clickTP = false
conn(mouse.Button1Down, function()
	if not S.clickTP then return end
	local r = root()
	if r and mouse.Hit then
		pcall(function() r.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3.5, 0)) end)
	end
end)

local function invisible(on)
	local c = char()
	if not c then return end
	for _, o in ipairs(c:GetDescendants()) do
		if o:IsA("BasePart") or o:IsA("Decal") then
			pcall(function() o.LocalTransparencyModifier = on and 1 or 0 end)
		end
	end
	S.invisOn = on
	say(on and "You are invisible here." or "You are visible again.")
end

local function sit(on)
	local h = hum()
	if not h then return end
	h.Sit = on
	if not on then pcall(function() h.Jump = true end) end
end

local function respawn()
	local h = hum()
	if h then h.Health = 0 end
end

local function emote(name)
	local h = hum()
	if not h then say("No body yet.") return end
	local ok = pcall(function() h:PlayEmote(name) end)
	if not ok then say("This game blocks emotes.") end
end

local function playAnim(id)
	local h = hum()
	id = tostring(id or ""):match("(%d+)")
	if not h or not id then say("Type an animation number.") return end
	if S.animTrack then pcall(function() S.animTrack:Stop() end) end
	pcall(function()
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. id
		local animator = h:FindFirstChildOfClass("Animator") or h
		S.animTrack = animator:LoadAnimation(a)
		S.animTrack.Looped = true
		S.animTrack:Play()
	end)
	say("Animation " .. id .. " is playing.")
end

local function stopAnim()
	if S.animTrack then pcall(function() S.animTrack:Stop() end) S.animTrack = nil end
	local h = hum()
	if h then
		for _, t in ipairs(h:GetPlayingAnimationTracks()) do
			if t.Priority == Enum.AnimationPriority.Action then pcall(function() t:Stop() end) end
		end
	end
end

local function fov(v)
	local cam = Workspace.CurrentCamera
	if cam then pcall(function() cam.FieldOfView = v end) end
end
local function zoom(v)
	pcall(function()
		player.CameraMaxZoomDistance = v
		player.CameraMinZoomDistance = 0.5
	end)
end
local function sunHour(hr)
	setLight("ClockTime", hr)
	say("Time is " .. tostring(hr) .. ":00")
end

S.brightOn = false
local function bright(on)
	S.brightOn = on
	if on then
		setLight("Brightness", 2)
		setLight("Ambient", rgb(180, 180, 190))
		setLight("OutdoorAmbient", rgb(180, 180, 190))
		setLight("GlobalShadows", false)
	elseif S.lightOld then
		for _, k in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "GlobalShadows" }) do
			pcall(function() Lighting[k] = S.lightOld[k] end)
		end
	end
end
local function noFog(on)
	if on then
		setLight("FogEnd", 1000000)
		setLight("FogStart", 1000000)
	elseif S.lightOld then
		pcall(function() Lighting.FogEnd = S.lightOld.FogEnd end)
		pcall(function() Lighting.FogStart = S.lightOld.FogStart end)
	end
end

S.xrayParts = {}
local function xray(on)
	if on then
		local n = 0
		for _, o in ipairs(Workspace:GetDescendants()) do
			if o:IsA("BasePart") and not o:IsDescendantOf(char() or Workspace) and not Players:GetPlayerFromCharacter(o.Parent) and o.Transparency < 0.5 and o.Name ~= "PicBlock27" then
				pcall(function() o.LocalTransparencyModifier = 0.6 end)
				S.xrayParts[#S.xrayParts + 1] = o
				n = n + 1
				if n > 6000 then break end
			end
		end
		say("X-ray is on (" .. n .. " parts).")
	else
		for _, o in ipairs(S.xrayParts) do pcall(function() o.LocalTransparencyModifier = 0 end) end
		S.xrayParts = {}
		say("X-ray is off.")
	end
end

local function teleportBy(x, y, z)
	local r = root()
	if not r then say("No body yet.") return end
	pcall(function() r.CFrame = r.CFrame * CFrame.new(x, y, z) end)
end

local function gotoPlayer(p)
	local r, tr = root(), p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if r and tr then pcall(function() r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end) end
end
local function viewPlayer(p)
	local cam = Workspace.CurrentCamera
	local h = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if cam and h then cam.CameraSubject = h end
end
local function viewSelf()
	local cam = Workspace.CurrentCamera
	if cam and hum() then cam.CameraSubject = hum() end
end

-- gear (hand tools)
local GEAR = {
	{ "Linked Sword", 125013769 }, { "Gravity Coil", 166889341 }, { "Speed Coil", 99119240 },
	{ "Boombox", 212641536 }, { "Super Ball", 16641274 }, { "Paintball Gun", 73089190 },
	{ "Magic Wand", 69499437 }, { "Flashlight", 12645646 },
}
local function giveTool(id, name)
	local c, h, bp = char(), hum(), player:FindFirstChildOfClass("Backpack")
	if not c or not h or not bp then say("Body or backpack not ready.") return end
	id = tonumber(tostring(id or ""):match("(%d+)"))
	if not id then say("Type a tool number.") return end
	local t = firstOf(loadObjects(id), "Tool")
	if t then
		t.Parent = bp
		pcall(function() h:EquipTool(t) end)
		say("In your hand: " .. t.Name)
	else
		say("That number is not a tool (or the game blocks loading it).")
	end
end

local function makeBuiltinTool(kind)
	local bp, h = player:FindFirstChildOfClass("Backpack"), hum()
	if not bp then say("Backpack not ready.") return end
	local t = Instance.new("Tool")
	t.RequiresHandle = false
	t.CanBeDropped = false
	if kind == "tp" then
		t.Name = "Click TP"
		t.Activated:Connect(function()
			local r = root()
			if r and mouse.Hit then pcall(function() r.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3.5, 0)) end) end
		end)
	else
		t.Name = "Click Delete (only you see it)"
		t.Activated:Connect(function()
			local tg = mouse.Target
			if tg and not tg:IsDescendantOf(char() or Workspace) and not Players:GetPlayerFromCharacter(tg.Parent) then
				pcall(function() tg.LocalTransparencyModifier = 1 tg.CanCollide = false end)
			end
		end)
	end
	t.Parent = bp
	if h then pcall(function() h:EquipTool(t) end) end
	say(t.Name .. " is in your hand.")
end

-- fps counter
local function setFps(on)
	if not S.fpsLbl then
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(0, 110, 0, 22)
		l.Position = UDim2.new(1, -118, 0, 6)
		l.BackgroundColor3 = rgb(20, 20, 24)
		l.BackgroundTransparency = 0.25
		l.TextColor3 = rgb(140, 255, 200)
		l.Font = Enum.Font.GothamBold
		l.TextSize = 12
		l.Text = "FPS ..."
		l.Parent = gui
		corner(l, 6)
		S.fpsLbl = l
		local frames, clock = 0, os.clock()
		conn(RunService.RenderStepped, function()
			if not S.fpsLbl or not S.fpsLbl.Visible then return end
			frames = frames + 1
			local now = os.clock()
			if now - clock >= 0.5 then
				local ping = ""
				pcall(function() ping = "  " .. tostring(math.floor(player:GetNetworkPing() * 2000)) .. "ms" end)
				S.fpsLbl.Text = "FPS " .. tostring(math.floor(frames / (now - clock) + 0.5)) .. ping
				frames, clock = 0, now
			end
		end)
	end
	S.fpsLbl.Visible = on and true or false
end

-- fix lag
local function fixLag()
	bodyShaderOff()
	worldOff()
	clearPieces()
	clearShells()
	setGravity(196.2)
	xray(false)
	say("Shaders, pieces and wraps are off. Gravity is normal.")
end

-- =====================================================================
--  EXPLORER (browse the game, copy paths, list remotes)
-- =====================================================================
local EXPLORE_ROOTS = { "Workspace", "ReplicatedStorage", "ReplicatedFirst", "Players", "Lighting", "StarterGui", "StarterPack", "StarterPlayer", "SoundService", "Teams" }

local function pathOf(o)
	local parts = {}
	local cur = o
	while cur and cur ~= game do
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	local out = "game"
	for i, n in ipairs(parts) do
		if i == 1 then
			out = out .. ':GetService("' .. n .. '")'
		elseif n:match("^[%a_][%w_]*$") then
			out = out .. "." .. n
		else
			out = out .. '["' .. n .. '"]'
		end
	end
	return out
end

local function copyText(t)
	if type(setclipboard) == "function" then
		pcall(setclipboard, t)
		say("Copied: " .. string.sub(t, 1, 60))
	else
		say(string.sub(t, 1, 90))
	end
end

local function findRemotes()
	local out = {}
	for _, o in ipairs(game:GetDescendants()) do
		if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o:IsA("UnreliableRemoteEvent") then
			if not o:IsDescendantOf(game:GetService("CoreGui")) then
				out[#out + 1] = o
				if #out >= 400 then break end
			end
		end
	end
	return out
end

-- =====================================================================
--  BUNDLES (body bundles + dynamic heads) - bundle body drawn over your body
-- =====================================================================
local OV = { parts = {}, hidden = {}, tag = nil }
OV.ORDER = { "LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
OV.JOINT = {
	Head = "NeckRigAttachment", UpperTorso = "WaistRigAttachment", LowerTorso = "RootRigAttachment",
	LeftUpperArm = "LeftShoulderRigAttachment", LeftLowerArm = "LeftElbowRigAttachment", LeftHand = "LeftWristRigAttachment",
	RightUpperArm = "RightShoulderRigAttachment", RightLowerArm = "RightElbowRigAttachment", RightHand = "RightWristRigAttachment",
	LeftUpperLeg = "LeftHipRigAttachment", LeftLowerLeg = "LeftKneeRigAttachment", LeftFoot = "LeftAnkleRigAttachment",
	RightUpperLeg = "RightHipRigAttachment", RightLowerLeg = "RightKneeRigAttachment", RightFoot = "RightAnkleRigAttachment",
}
OV.PARENT = {
	LowerTorso = "HumanoidRootPart", UpperTorso = "LowerTorso", Head = "UpperTorso",
	LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm",
	RightUpperArm = "UpperTorso", RightLowerArm = "RightUpperArm", RightHand = "RightLowerArm",
	LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg",
	RightUpperLeg = "LowerTorso", RightLowerLeg = "RightUpperLeg", RightFoot = "RightLowerLeg",
}
OV.MOTOR = {
	LowerTorso = "Root", UpperTorso = "Waist", Head = "Neck",
	LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow", LeftHand = "LeftWrist",
	RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow", RightHand = "RightWrist",
	LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee", LeftFoot = "LeftAnkle",
	RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee", RightFoot = "RightAnkle",
}
-- asset type id -> HumanoidDescription property
OV.TYPEPROP = { [11] = "Shirt", [12] = "Pants", [79] = "Head", [17] = "Head", [18] = "Face", [27] = "Torso", [28] = "RightArm", [29] = "LeftArm", [30] = "LeftLeg", [31] = "RightLeg" }

function OV.put(c, name, src)
	local real = c:FindFirstChild(name)
	if not real or not real:IsA("BasePart") then return false end
	local old = OV.parts[name]
	if old then kill(old.clone) end
	local cl = src:Clone()
	for _, d in ipairs(cl:GetDescendants()) do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("BaseScript") or d:IsA("Constraint") then kill(d) end
	end
	cl.Name = "Ov_" .. name
	cl.Anchored = false
	cl.CanCollide = false
	cl.CanTouch = false
	cl.CanQuery = false
	cl.Massless = true
	cl.Transparency = 0
	if name == "Head" and not cl:FindFirstChild("face") then
		local fd = real:FindFirstChild("face") or real:FindFirstChildWhichIsA("Decal")
		if fd then fd:Clone().Parent = cl end
	end
	cl.CFrame = real.CFrame
	local fold = c:FindFirstChild("RobOverlay27")
	if not fold then
		fold = Instance.new("Folder")
		fold.Name = "RobOverlay27"
		fold.Parent = c
	end
	cl.Parent = fold
	if OV.hidden[real] == nil then OV.hidden[real] = real.Transparency end
	real.Transparency = 1
	OV.parts[name] = { clone = cl, real = real }
	return true
end

function OV.link(name)
	local o = OV.parts[name]
	if not o or not o.clone.Parent or not o.real.Parent then return end
	local c = o.real.Parent
	local pname = OV.PARENT[name]
	local po = OV.parts[pname]
	local side
	if po and po.clone.Parent then side = po.clone else side = c:FindFirstChild(pname) end
	if not side then return end
	local an = OV.JOINT[name]
	local pa = an and side:FindFirstChild(an)
	local ca = an and o.clone:FindFirstChild(an)
	local rm = o.real:FindFirstChild(OV.MOTOR[name])
	local c0, c1
	if pa and ca and pa:IsA("Attachment") and ca:IsA("Attachment") then
		c0, c1 = pa.CFrame, ca.CFrame
	elseif rm and rm:IsA("Motor6D") then
		c0, c1 = rm.C0, rm.C1
	else
		c0, c1 = CFrame.new(), CFrame.new()
	end
	local m = o.motor
	if not m or not m.Parent then
		m = Instance.new("Motor6D")
		m.Name = "OvMotor"
		m.Parent = o.clone
		o.motor = m
	end
	m.Part0 = side
	m.Part1 = o.clone
	m.C0 = c0
	m.C1 = c1
	if rm and rm:IsA("Motor6D") then o.rm = rm else o.rm = nil end
end

function OV.relink()
	for _, name in ipairs(OV.ORDER) do
		if OV.parts[name] then pcall(OV.link, name) end
	end
end

function OV.tick()
	if OV.tconn then return end
	local ev
	pcall(function() ev = RunService.PreSimulation end)
	ev = ev or RunService.Stepped
	OV.tconn = ev:Connect(function()
		for _, o in pairs(OV.parts) do
			if o.motor and o.rm and o.rm.Parent and o.motor.Parent then o.motor.Transform = o.rm.Transform end
		end
	end)
	conns[#conns + 1] = OV.tconn
end

function OV.clear()
	for name, o in pairs(OV.parts) do
		kill(o.clone)
		if o.real and o.real.Parent and OV.hidden[o.real] ~= nil then
			pcall(function() o.real.Transparency = OV.hidden[o.real] end)
		end
	end
	OV.parts, OV.hidden = {}, {}
	S.bundleWear = nil
end

function OV.assetIds(bundleId)
	local ids = {}
	local function take(items)
		for _, it in ipairs(items or {}) do
			local ty = tostring(it.Type or it.type or it.ItemType or "Asset")
			local iid = tonumber(it.Id or it.id)
			if iid and string.find(ty, "Asset", 1, true) then ids[#ids + 1] = iid end
		end
	end
	local ok, det = pcall(function()
		return game:GetService("AvatarEditorService"):GetItemDetails(bundleId, Enum.AvatarItemType.Bundle)
	end)
	if ok and det and det.Items then take(det.Items) end
	if #ids == 0 then
		local ok2, info = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(bundleId, Enum.InfoType.Bundle)
		end)
		if ok2 and info and info.Items then take(info.Items) end
	end
	if #ids == 0 then
		for _, host in ipairs({ "https://catalog.roproxy.com", "https://catalog.roblox.com" }) do
			local body = webGet(host .. "/v1/bundles/" .. tostring(bundleId) .. "/details")
			if body and #body > 2 then
				local okj, data = pcall(function() return HttpService:JSONDecode(body) end)
				if okj and data then
					take(data.items)
					if #ids > 0 then break end
				end
			end
		end
	end
	return ids
end

OV.typeCache = {}
function OV.typeOf(aid)
	if OV.typeCache[aid] then return OV.typeCache[aid] end
	local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(aid) end)
	local t = (ok and info and info.AssetTypeId) or -1
	OV.typeCache[aid] = t
	return t
end

-- bundleId -> puts the bundle's body on you
function OV.wear(bundleId, name, withClothes)
	local c, h = char(), hum()
	if not c or not h then say("Wait for your body.") return false end
	say("Loading bundle " .. tostring(name or bundleId) .. "...")
	local ids = OV.assetIds(bundleId)
	if #ids == 0 then say("Could not read that bundle.") return false end
	local desc
	pcall(function() desc = h:GetAppliedDescription() end)
	if not desc then desc = Instance.new("HumanoidDescription") end
	local used = 0
	for _, aid in ipairs(ids) do
		local prop = OV.TYPEPROP[OV.typeOf(aid)]
		if prop and (withClothes or (prop ~= "Shirt" and prop ~= "Pants")) then
			if pcall(function() desc[prop] = aid end) then used = used + 1 end
		end
	end
	if used == 0 then say("Nothing in that bundle can be worn.") return false end
	if h.RigType ~= Enum.HumanoidRigType.R15 then
		local ok = pcall(function() h:ApplyDescription(desc) end)
		say(ok and "Bundle applied (R6 body)." or "This game blocks it.")
		return ok
	end
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then say("Could not build the bundle avatar: " .. tostring(model)) return false end
	OV.clear()
	local n = 0
	for _, pname in ipairs(OV.ORDER) do
		local src = model:FindFirstChild(pname)
		if src and src:IsA("BasePart") and OV.put(c, pname, src) then n = n + 1 end
	end
	kill(model)
	if n > 0 then
		OV.relink()
		OV.tick()
		S.bundleWear = { id = bundleId, name = name, clothes = withClothes }
		say("Bundle on: " .. tostring(name or bundleId) .. " (" .. n .. " parts).")
		return true
	end
	say("Nothing applied.")
	return false
end

-- =====================================================================
--  PICTURE PLACER: tap anywhere in the world to put your picture there
-- =====================================================================
local PLC = { on = false, mode = 1, w = 4, h = 4, roll = 0, items = {}, glue = true }

function PLC.put(pos, normal, target)
	if not S.pic then say("Pick a picture first (Picture page or Wardrobe).") return end
	local p = Instance.new("Part")
	p.Name = "Placed27"
	p.Size = Vector3.new(math.max(0.05, PLC.w), math.max(0.05, PLC.h), 0.05)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = true
	p.CanTouch = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local up = Vector3.new(0, 1, 0)
	if math.abs(normal.Y) > 0.95 then up = Vector3.new(0, 0, -1) end
	local at = pos + normal * 0.03
	p.CFrame = CFrame.lookAt(at, at + normal, up) * CFrame.Angles(0, 0, math.rad(PLC.roll))
	if PLC.glue and target and target:IsA("BasePart") and not target.Anchored then
		p.Anchored = false
		p.Parent = Workspace
		local w = Instance.new("WeldConstraint")
		w.Part0 = p
		w.Part1 = target
		w.Parent = p
	else
		p.Anchored = true
		p.Parent = Workspace
	end
	stickerGui(p, FACES2, S.pic)
	PLC.items[#PLC.items + 1] = p
	if PLC.refresh then PLC.refresh() end
	say("Picture placed. " .. #PLC.items .. " in the world.")
end

function PLC.remove(p)
	for i, q in ipairs(PLC.items) do
		if q == p then table.remove(PLC.items, i) break end
	end
	kill(p)
	if PLC.refresh then PLC.refresh() end
end

function PLC.clearAll()
	for _, p in ipairs(PLC.items) do kill(p) end
	PLC.items = {}
	if PLC.refresh then PLC.refresh() end
	say("All placed pictures are deleted.")
end

function PLC.here()
	local r = root()
	if not r then return end
	PLC.put(r.Position + r.CFrame.LookVector * 6, -r.CFrame.LookVector, nil)
end

do
	local startPos
	conn(UIS.InputBegan, function(input, gp)
		if gp or not PLC.on then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			startPos = input.Position
		end
	end)
	conn(UIS.InputEnded, function(input, gp)
		if not PLC.on or not startPos then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local moved = (input.Position - startPos).Magnitude
		local sp = startPos
		startPos = nil
		if moved > 14 then return end
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local ray = cam:ScreenPointToRay(sp.X, sp.Y)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ign = {}
		if char() then ign[#ign + 1] = char() end
		rp.FilterDescendantsInstances = ign
		local res = Workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
		if not res then return end
		if PLC.mode == 2 then
			if res.Instance and res.Instance.Name == "Placed27" then PLC.remove(res.Instance) end
		else
			PLC.put(res.Position, res.Normal, res.Instance)
		end
	end)
end

-- =====================================================================
--  GEAR / TOOLS in the game
-- =====================================================================
local PGG = newPager()
local function findGameTools()
	local out, seen = {}, {}
	local roots = { game:GetService("ReplicatedStorage"), game:GetService("StarterPack"), Workspace, game:GetService("Lighting"), game:GetService("ReplicatedFirst") }
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then roots[#roots + 1] = bp end
	for _, r in ipairs(roots) do
		for _, o in ipairs(r:GetDescendants()) do
			if o:IsA("Tool") and not seen[o] and not o:IsDescendantOf(char() or r) then
				seen[o] = true
				out[#out + 1] = o
				if #out >= 150 then return out end
			end
		end
	end
	return out
end

local function cloneGameTool(t)
	local bp, h = player:FindFirstChildOfClass("Backpack"), hum()
	if not bp then say("Backpack not ready.") return end
	local ok, cl = pcall(function() return t:Clone() end)
	if not ok or not cl then say("The game blocks copying that tool.") return end
	cl.Parent = bp
	if h then pcall(function() h:EquipTool(cl) end) end
	say("In your hand: " .. cl.Name)
end

-- =====================================================================
--  WINDOW  (flat: two panels side by side, every page on its own)
-- =====================================================================
local function buildUI()
local PG = {}
local PAGES = {
	{ "real", "Clothes" }, { "bundle", "Bundles" }, { "three", "3D" }, { "photo", "Picture" },
	{ "ward", "Wardrobe" }, { "place", "Placer" }, { "acc", "Acc Editor" }, { "shade", "Shader" },
	{ "block", "Blocks" }, { "body", "Body" }, { "move", "Move" }, { "tools", "Tools" },
	{ "explore", "Explorer" }, { "buffy", "Buffy" }, { "set", "Settings" },
}
local pageFrames, pageL, pageR, navBtns = {}, {}, {}, {}

local camera0 = Workspace.CurrentCamera
local vs0 = camera0 and camera0.ViewportSize or Vector2.new(800, 600)
local WW, WH = 660, 360
local win = Instance.new("Frame")
win.Name = "StyleWindow"
win.Size = UDim2.new(0, WW, 0, WH)
win.BackgroundColor3 = rgb(26, 26, 30)
win.BorderSizePixel = 0
win.Active = true
win.ZIndex = 100
win.ClipsDescendants = true
win.Parent = gui
corner(win, 8)
local uiScale = Instance.new("UIScale")
uiScale.Scale = math.clamp(math.min((vs0.X - 20) / WW, (vs0.Y - 20) / WH), 0.4, 1)
uiScale.Parent = win
win.Position = UDim2.new(0, math.max(4, (vs0.X - WW * uiScale.Scale) / 2), 0, math.max(4, (vs0.Y - WH * uiScale.Scale) / 2))
S.win, S.uiScale = win, uiScale

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 28)
bar.BackgroundColor3 = rgb(18, 18, 22)
bar.BorderSizePixel = 0
bar.Parent = win
local ttl = Instance.new("TextLabel")
ttl.BackgroundTransparency = 1
ttl.Position = UDim2.new(0, 10, 0, 0)
ttl.Size = UDim2.new(1, -330, 1, 0)
ttl.Text = "Studio  (drag here)"
ttl.TextColor3 = WHITE
ttl.Font = Enum.Font.GothamBold
ttl.TextSize = 13
ttl.TextXAlignment = Enum.TextXAlignment.Left
ttl.Parent = bar
draggable(bar, win, nil)

local xBtn = btn(bar, "X", 36, "red", function() win.Visible = false end, 22, 12)
xBtn.Position = UDim2.new(1, -42, 0, 3)
local resetBtn = btn(bar, "Reset all", 66, "orange", function()
	if S.resetAll then S.resetAll() end
end, 22, 10)
resetBtn.Position = UDim2.new(1, -112, 0, 3)
local safeBtn
safeBtn = btn(bar, "", 100, "grey", function()
	S.safe = not S.safe
	safeBtn.Text = "Safe search: " .. (S.safe and "ON" or "OFF")
	setOn(safeBtn, S.safe)
	say("Safe search is " .. (S.safe and "ON" or "OFF") .. ".")
	if S.safeBtn2 then S.safeBtn2.Text = safeBtn.Text setOn(S.safeBtn2, S.safe) end
end, 22, 9)
safeBtn.Position = UDim2.new(1, -218, 0, 3)
safeBtn.Text = "Safe search: ON"
setOn(safeBtn, true)
S.safeBtn1 = safeBtn

local tabBtn = btn(win, "Style", 80, "gold", nil, 22, 11)
tabBtn.Position = UDim2.new(0, 6, 0, 32)
setOn(tabBtn, true)

local nav = Instance.new("Frame")
nav.Position = UDim2.new(0, 6, 0, 58)
nav.Size = UDim2.new(1, -12, 0, 52)
nav.BackgroundTransparency = 1
nav.Parent = win
local ng = Instance.new("UIGridLayout")
ng.CellSize = UDim2.new(0, 76, 0, 22)
ng.CellPadding = UDim2.new(0, 4, 0, 4)
ng.FillDirectionMaxCells = 8
ng.SortOrder = Enum.SortOrder.LayoutOrder
ng.Parent = nav

local holder = Instance.new("Frame")
holder.Position = UDim2.new(0, 6, 0, 114)
holder.Size = UDim2.new(1, -12, 1, -138)
holder.BackgroundTransparency = 1
holder.Parent = win

local status = Instance.new("TextLabel")
status.Position = UDim2.new(0, 8, 1, -22)
status.Size = UDim2.new(1, -40, 0, 18)
status.BackgroundTransparency = 1
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = rgb(120, 250, 205)
status.Font = Enum.Font.GothamBold
status.TextSize = 10
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Text = "Ready. Pick a page above."
status.Parent = win
S.status = status

local function showPage(name)
	S.page = name
	for k, f in pairs(pageFrames) do f.Visible = (k == name) end
	for k, b in pairs(navBtns) do setOn(b, k == name) end
	if name == "ward" and S.refreshWard then S.refreshWard() end
	if name == "move" and S.refreshPlayers then S.refreshPlayers() end
end
S.showPage = showPage

for i, p in ipairs(PAGES) do
	local b = btn(nav, p[2], 76, "grey", function() showPage(p[1]) end, 22, 10)
	b.LayoutOrder = i
	navBtns[p[1]] = b
	local pf = Instance.new("Frame")
	pf.Size = UDim2.new(1, 0, 1, 0)
	pf.BackgroundTransparency = 1
	pf.Visible = false
	pf.Parent = holder
	local L = newPage()
	L.Size = UDim2.new(0, 300, 1, 0)
	L.Visible = true
	L.Parent = pf
	local R = newPage()
	R.Position = UDim2.new(0, 306, 0, 0)
	R.Size = UDim2.new(1, -306, 1, 0)
	R.BackgroundColor3 = rgb(22, 22, 26)
	R.BackgroundTransparency = 0
	R.Visible = true
	R.Parent = pf
	corner(R, 6)
	pageFrames[p[1]], pageL[p[1]], pageR[p[1]] = pf, L, R
end

-- resize corner
do
	local grip = Instance.new("TextButton")
	grip.Text = "::"
	grip.TextColor3 = rgb(200, 200, 210)
	grip.Font = Enum.Font.GothamBold
	grip.TextSize = 12
	grip.BackgroundColor3 = rgb(50, 50, 58)
	grip.BorderSizePixel = 0
	grip.AnchorPoint = Vector2.new(1, 1)
	grip.Position = UDim2.new(1, 0, 1, 0)
	grip.Size = UDim2.new(0, 22, 0, 20)
	grip.ZIndex = 120
	grip.Parent = win
	local rsz, rStart, rW, rH = false, Vector3.new(), WW, WH
	grip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			rsz = true
			rStart = input.Position
			rW, rH = win.Size.X.Offset, win.Size.Y.Offset
		end
	end)
	conn(UIS.InputChanged, function(input)
		if rsz and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - rStart
			local s = uiScale.Scale
			win.Size = UDim2.new(0, math.clamp(rW + d.X / s, 520, 1200), 0, math.clamp(rH + d.Y / s, 300, 900))
		end
	end)
	conn(UIS.InputEnded, function(input)
		if rsz and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then rsz = false end
	end)
end

local launch = Instance.new("TextButton")
launch.Name = "StudioButton"
launch.Text = "Studio"
launch.Size = UDim2.new(0, 74, 0, 30)
launch.Position = UDim2.new(0, 10, 0, 170)
launch.ZIndex = 90
launch.Parent = gui
styleBtn(launch, "gold", 13)
draggable(launch, launch, function() win.Visible = not win.Visible end)

local function sec(parent, text)
	return lbl(parent, text, rgb(255, 210, 120), 10)
end

-- picture buttons shared by Picture and Wardrobe
local function pictureActions(L)
	sec(L, "Put the current picture on:")
	local r1 = row(L)
	btn(r1, "Shirt (template)", 96, "green", function() wearTemplate("shirt") end)
	btn(r1, "Pants (template)", 96, "green", function() wearTemplate("pants") end)
	btn(r1, "T-shirt print", 90, "green", function() wearWrap("tee") end)
	lbl(L, "Template = a Roblox shirt/pants template picture, cut up and wrapped on your body. Wear shirt AND pants together.", rgb(150, 150, 170), 9)
	local r2 = row(L)
	btn(r2, "Shirt off", 66, "red", function() removeTemplate("shirt") say("Shirt template is off.") end)
	btn(r2, "Pants off", 66, "red", function() removeTemplate("pants") say("Pants template is off.") end)
	btn(r2, "Real T-shirt", 84, "blue", function() pictureAsClothes("ShirtGraphic") end)
	btn(r2, "Real Shirt", 76, "blue", function() pictureAsClothes("Shirt") end)
	btn(r2, "Real Pants", 76, "blue", function() pictureAsClothes("Pants") end)
	sec(L, "Wrap your whole body or one part:")
	local r3 = row(L)
	for _, t in ipairs(TARGETS) do
		local key = t.key
		if key ~= "tee" then btn(r3, t.label, 86, "violet", function() wearWrap(key) end) end
	end
	local r4 = row(L)
	btn(r4, "Take picture off", 110, "red", function()
		clearShells()
		S.picTarget = nil
		S.picClothes = nil
		removeTemplate("shirt")
		removeTemplate("pants")
		local c = char()
		if c then
			for _, o in ipairs(c:GetChildren()) do
				if string.sub(o.Name, 1, 3) == "Pic" and (o.ClassName == "Shirt" or o.ClassName == "Pants" or o.ClassName == "ShirtGraphic") then kill(o) end
			end
		end
		say("Picture clothes are off.")
	end)
	ilbl(r4, "Fit", 22)
	local fitBox = tbox(r4, 46, "1", S.fit)
	btn(r4, "Set fit", 52, "grey", function()
		S.fit = num(fitBox, 1)
		if S.rebuildAfterSize then S.rebuildAfterSize() end
	end)
end

-- =====================================================================
--  PAGE: CLOTHES
-- =====================================================================
PG.real = function(L, R)
	lbl(L, "Real Roblox items. Tap one on the right and it goes on your body.", rgb(200, 200, 220))
	local catRow = row(L)
	local catBtns = {}
	for _, c in ipairs(CATS) do
		local key = c[1]
		catBtns[key] = btn(catRow, c[2], 66, "grey", function()
			S.cat = key
			for k, bb in pairs(catBtns) do setOn(bb, k == key) end
			fetchCatalog(false)
		end)
	end
	setOn(catBtns[S.cat], true)
	local r2 = row(L)
	local sb = tbox(r2, 180, "Search (hat, jacket, hoodie...)", "")
	btn(r2, "Search", 56, "green", function() S.search = sb.Text fetchCatalog(false) end)
	btn(r2, "More", 44, "blue", function() fetchCatalog(true) end)
	sb.FocusLost:Connect(function(enter) if enter then S.search = sb.Text fetchCatalog(false) end end)
	local r3 = row(L)
	local nb = tbox(r3, 110, "item number", "")
	btn(r3, "Wear number", 86, "gold", function() task.spawn(function() wearReal(S.cat, nb.Text, false, S.asTpl) end) end)
	toggle(r3, "Number is picture", 120, function() return S.asTpl end, function(v) S.asTpl = v end)
	local r4 = row(L)
	btn(r4, "Clothes off", 76, "red", function() takeOffClothes() say("Clothes are off.") end)
	btn(r4, "Acc. off", 62, "red", function() takeOffAcc() say("Accessories are off.") end)
	btn(r4, "What is on?", 80, "grey", whatIsOn)
	PGC.status = lbl(L, "Pick a type above to see items.", rgb(120, 250, 205))
	PGC.grid = gridBox(R, 64, 86)
end

-- =====================================================================
--  PAGE: BUNDLES
-- =====================================================================
PG.bundle = function(L, R)
	lbl(L, "Body bundles and dynamic heads (Korblox, headless, etc). The bundle body is drawn over yours.", rgb(200, 200, 220))
	local B = { mode = 1 }
	local PGB = newPager()
	PGB.status = lbl(L, "Press Search to list bundles.", rgb(120, 250, 205))
	PGB.grid = gridBox(R, 70, 90)
	local function go(append)
		PGB.run(append, function(params)
			params.SearchKeyword = B.q or ""
			local bt = {}
			pcall(function() bt[1] = (B.mode == 2) and Enum.BundleType.DynamicHead or Enum.BundleType.BodyParts end)
			params.BundleTypes = bt
			pcall(function() params.SortType = Enum.CatalogSortType.Relevance end)
			pcall(function() params.IncludeOffSale = true end)
		end, function(id, item)
			task.spawn(function() OV.wear(id, item and item.Name, S.bundleClothes) end)
		end)
	end
	local r1 = row(L)
	cycle(r1, 130, { "Body bundles", "Dynamic heads" }, function() return B.mode end, function(v) B.mode = v go(false) end)
	local r2 = row(L)
	local sb = tbox(r2, 170, "search (korblox, headless...)", "")
	btn(r2, "Search", 56, "green", function() B.q = sb.Text go(false) end)
	btn(r2, "More", 44, "blue", function() go(true) end)
	sb.FocusLost:Connect(function(enter) if enter then B.q = sb.Text go(false) end end)
	local r3 = row(L)
	local nb = tbox(r3, 110, "bundle number", "")
	btn(r3, "Wear bundle", 86, "gold", function()
		local id = tonumber(nb.Text)
		if id then task.spawn(function() OV.wear(id, "Bundle " .. id, S.bundleClothes) end) else say("Type a bundle number.") end
	end)
	local r4 = row(L)
	toggle(r4, "Include clothes", 110, function() return S.bundleClothes end, function(v) S.bundleClothes = v end)
	btn(r4, "Bundle off", 80, "red", function() OV.clear() say("Bundle is off. Your own body is back.") end)
end

-- =====================================================================
--  PAGE: 3D
-- =====================================================================
PG.three = function(L, R)
	lbl(L, "Ready-made 3D things (right side). Tap to put on, tap again to take off. Stickers use your picture.", rgb(200, 200, 220))
	local r1 = row(L)
	ilbl(r1, "Size x", 40)
	local sizeBox = tbox(r1, 54, "1", "1")
	ilbl(r1, "Color", 34)
	local colBox = tbox(r1, 90, "#hex or r,g,b", "")
	local r2 = row(L)
	toggle(r2, "Picture on pieces", 130, function() return S.picOnPieces end, function(v) S.picOnPieces = v end)
	btn(r2, "Clear all 3D", 86, "red", function() clearPieces() say("All 3D pieces are off.") end)
	S.preBtns = {}
	local last, rr
	for _, it in ipairs(PREMADE) do
		if it.g ~= last then
			sec(R, it.g)
			last = it.g
			rr = row(R)
		end
		local item = it
		S.preBtns[it.label] = btn(rr, it.label, 96, "grey", function()
			togglePremade(item, colBox.Text, math.max(0.05, num(sizeBox, 1)))
		end)
	end
end

-- =====================================================================
--  PAGE: PICTURE (+ web search on the right)
-- =====================================================================
PG.photo = function(L, R)
	local top = row(L, 56)
	local prev = Instance.new("ImageLabel")
	prev.Size = UDim2.new(0, 54, 0, 54)
	prev.BackgroundColor3 = rgb(20, 20, 24)
	prev.BorderSizePixel = 0
	prev.ScaleType = Enum.ScaleType.Fit
	prev.Parent = top
	corner(prev, 6)
	S.prevImg = prev
	local col = Instance.new("Frame")
	col.BackgroundTransparency = 1
	col.Size = UDim2.new(0, 230, 0, 54)
	col.Parent = top
	local cl = Instance.new("UIListLayout")
	cl.Padding = UDim.new(0, 4)
	cl.Parent = col
	local ra = row(col)
	btn(ra, "My pictures", 84, "green", function() openFiles(function(spec) usePicture(spec) end) end)
	local linkBox = tbox(ra, 90, "link / number", "")
	btn(ra, "Use", 34, "blue", function()
		local sp = makeSpec(linkBox.Text)
		if sp then usePicture(sp) else say("Type a link or a number first.") end
	end)
	S.picInfo = lbl(col, "No picture yet.", rgb(120, 250, 205), 9)
	S.onPicture = function()
		if S.prevImg and S.prevImg.Parent then S.prevImg.Image = S.pic or "" end
		if S.picInfo then S.picInfo.Text = "Picture ready: " .. tostring(S.picSpec) end
		if S.refreshWard then S.refreshWard() end
	end
	pictureActions(L)

	sec(R, "Web pictures (uses the Safe search switch at the top)")
	local rs = row(R)
	local wq = tbox(rs, 190, "search any picture", "")
	local W = { q = "", offset = 0, loading = false, gen = 0 }
	local grid = gridBox(R, 84, 84)
	local info = lbl(R, "", rgb(170, 170, 190))
	local function run(append)
		if not append then
			W.gen = W.gen + 1
			W.offset = 0
			W.loading = false
			clearGui(grid)
		end
		if W.q == "" or W.loading then return end
		W.loading = true
		local gen = W.gen
		info.Text = "Searching..."
		task.spawn(function()
			local ok, items = pcall(function()
				if not append and string.match(W.q, "^https?://") then return { { full = W.q, thumb = W.q } } end
				return webSearch(W.q, W.offset)
			end)
			if gen ~= W.gen then W.loading = false return end
			if not ok or type(items) ~= "table" then
				info.Text = "Search failed. Your executor may block web requests."
				W.loading = false
				return
			end
			W.offset = W.offset + 35
			if #items == 0 then
				info.Text = append and "No more results." or "No results."
				W.loading = false
				return
			end
			info.Text = "Tap a picture to use it."
			for i, item in ipairs(items) do
				local card = Instance.new("TextButton")
				card.Text = ""
				card.Parent = grid
				styleBtn(card, "grey", 10)
				local th = Instance.new("ImageLabel")
				th.BackgroundTransparency = 1
				th.Position = UDim2.new(0, 3, 0, 3)
				th.Size = UDim2.new(1, -6, 1, -6)
				th.ScaleType = Enum.ScaleType.Fit
				th.Parent = card
				task.spawn(function()
					task.wait(0.05 * (i - 1))
					if gen ~= W.gen or not th.Parent then return end
					local okA, asset = pcall(function() return webToAsset(item.thumb or item.full) end)
					if okA and asset and th.Parent then th.Image = asset end
				end)
				card.MouseButton1Click:Connect(function()
					task.spawn(function()
						info.Text = "Loading picture..."
						local url = item.full or item.thumb
						local a = webToAsset(url)
						if not a and item.thumb and item.thumb ~= url then
							url = item.thumb
							a = webToAsset(url)
						end
						if a then
							usePicture("web:" .. url)
							info.Text = "Picture loaded."
						else
							info.Text = "Could not load that picture. Try another."
						end
					end)
				end)
			end
			W.loading = false
		end)
	end
	btn(rs, "Search", 56, "green", function() W.q = wq.Text run(false) end)
	btn(rs, "More", 44, "blue", function() run(true) end)
	wq.FocusLost:Connect(function(enter) if enter then W.q = wq.Text run(false) end end)
end

-- =====================================================================
--  PAGE: WARDROBE
-- =====================================================================
PG.ward = function(L, R)
	lbl(L, "Your saved pictures (right). Tap one to use it, then tap what to put it on. They stay saved.", rgb(200, 200, 220))
	local r1 = row(L)
	btn(r1, "Add from my pictures", 140, "green", function() openFiles(function(spec) usePicture(spec) end) end)
	btn(r1, "Web search", 80, "violet", function() showPage("photo") end)
	local r1b = row(L)
	local lb = tbox(r1b, 130, "link or number", "")
	btn(r1b, "Add", 40, "blue", function()
		local sp = makeSpec(lb.Text)
		if sp then usePicture(sp) end
	end)
	btn(r1b, "Delete all", 70, "red", function() S.ward = {} saveWard() S.refreshWard() end)
	local info = lbl(L, "", rgb(120, 250, 205))
	pictureActions(L)
	local grid = gridBox(R, 78, 86)
	S.refreshWard = function()
		if not grid.Parent then return end
		clearGui(grid)
		info.Text = (#S.ward == 0) and "Nothing saved yet." or (tostring(#S.ward) .. " saved. Selected: " .. tostring(S.picSpec or "none"))
		for i, spec in ipairs(S.ward) do
			local card = Instance.new("TextButton")
			card.Text = ""
			card.Parent = grid
			styleBtn(card, "grey", 10)
			setOn(card, spec == S.picSpec)
			local th = Instance.new("ImageLabel")
			th.BackgroundTransparency = 1
			th.Position = UDim2.new(0, 3, 0, 3)
			th.Size = UDim2.new(1, -6, 0, 62)
			th.ScaleType = Enum.ScaleType.Fit
			th.Parent = card
			local nm = Instance.new("TextLabel")
			nm.BackgroundTransparency = 1
			nm.Position = UDim2.new(0, 2, 0, 66)
			nm.Size = UDim2.new(1, -4, 0, 18)
			nm.Text = (spec:match("([^/\\:]+)$") or spec)
			nm.TextColor3 = WHITE
			nm.Font = Enum.Font.Gotham
			nm.TextSize = 8
			nm.TextTruncate = Enum.TextTruncate.AtEnd
			nm.Parent = card
			local del = btn(card, "x", 18, "red", function()
				table.remove(S.ward, i)
				saveWard()
				S.refreshWard()
			end, 18, 10)
			del.Position = UDim2.new(1, -20, 0, 2)
			card.MouseButton1Click:Connect(function() usePicture(spec) end)
			task.spawn(function()
				task.wait(0.04 * i)
				local a = resolveSpec(spec)
				if a and th.Parent then th.Image = a end
			end)
		end
	end
end

-- =====================================================================
--  PAGE: PLACER (tap anywhere in the world to put the picture there)
-- =====================================================================
PG.place = function(L, R)
	lbl(L, "Turn Placing ON, then tap anywhere in the world (wall, floor, anything). Your picture is placed right there.", rgb(200, 200, 220))
	local info = lbl(L, "", rgb(120, 250, 205))
	local function refreshInfo() info.Text = "Picture: " .. tostring(S.picSpec or "none yet (pick one on the Picture page)") end
	refreshInfo()
	local r0 = row(L)
	btn(r0, "Pick picture", 90, "green", function()
		openFiles(function(spec) usePicture(spec) task.delay(1, refreshInfo) end)
	end)
	btn(r0, "Wardrobe", 70, "violet", function() showPage("ward") end)
	local r1 = row(L)
	toggle(r1, "Placing", 90, function() return PLC.on end, function(v) PLC.on = v if v then refreshInfo() end end)
	cycle(r1, 130, { "Mode: place", "Mode: delete" }, function() return PLC.mode end, function(v) PLC.mode = v end)
	local r2 = row(L)
	ilbl(r2, "Wide", 28)
	local wb = tbox(r2, 46, "4", "4")
	ilbl(r2, "Tall", 24)
	local hb = tbox(r2, 46, "4", "4")
	ilbl(r2, "Turn", 28)
	local rb = tbox(r2, 46, "0", "0")
	btn(r2, "Set", 36, "blue", function()
		PLC.w, PLC.h, PLC.roll = num(wb, 4), num(hb, 4), num(rb, 0)
		say("Picture size " .. PLC.w .. " x " .. PLC.h .. ", turn " .. PLC.roll)
	end)
	local r3 = row(L)
	toggle(r3, "Stick to moving things", 150, function() return PLC.glue end, function(v) PLC.glue = v end)
	local r4 = row(L)
	btn(r4, "Place in front of me", 130, "gold", function() PLC.here() end)
	btn(r4, "Delete ALL", 80, "red", function() PLC.clearAll() end)
	lbl(L, "Delete mode: tap a placed picture to remove it. Any size works (type any number).", rgb(150, 150, 170), 9)
	local cnt = lbl(R, "", rgb(120, 250, 205))
	local list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, -10, 0, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.Parent = R
	local lg = Instance.new("UIGridLayout")
	lg.CellSize = UDim2.new(0, 120, 0, 24)
	lg.CellPadding = UDim2.new(0, 4, 0, 4)
	lg.SortOrder = Enum.SortOrder.LayoutOrder
	lg.Parent = list
	PLC.refresh = function()
		if not list.Parent then return end
		clearGui(list)
		cnt.Text = tostring(#PLC.items) .. " pictures placed"
		local k = 0
		for n = #PLC.items, math.max(1, #PLC.items - 39), -1 do
			local p = PLC.items[n]
			k = k + 1
			local b = btn(list, "Picture " .. n .. "  x", 120, "red", function() PLC.remove(p) end, 24, 10)
			b.LayoutOrder = k
		end
	end
	PLC.refresh()
end

-- =====================================================================
--  PAGE: ACCESSORY EDITOR
-- =====================================================================
PG.acc = function(L, R)
	lbl(L, "Make your own piece. Choose where it goes, then size, place, turn and color. Any number works.", rgb(200, 200, 220))
	local E = { part = 1, shape = 1, mat = 1, pic = 1, both = false, sel = nil }
	local names = partNames()
	local r1 = row(L)
	ilbl(r1, "Part", 28)
	cycle(r1, 100, names, function() return E.part end, function(v) E.part = v end)
	ilbl(r1, "Shape", 34)
	cycle(r1, 70, SHAPES, function() return E.shape end, function(v) E.shape = v end)
	local r1b = row(L)
	ilbl(r1b, "Material", 46)
	cycle(r1b, 110, MATS, function() return E.mat end, function(v) E.mat = v end)
	cycle(r1b, 130, { "Picture: none", "Picture: on faces", "Picture: sticker" }, function() return E.pic end, function(v) E.pic = v end)
	local r2 = row(L)
	ilbl(r2, "Size", 28)
	local sx, sy, sz = tbox(r2, 52, "x", "1"), tbox(r2, 52, "y", "1"), tbox(r2, 52, "z", "1")
	local r2b = row(L)
	ilbl(r2b, "Place", 28)
	local px, py, pz = tbox(r2b, 52, "x", "0"), tbox(r2b, 52, "y", "1"), tbox(r2b, 52, "z", "0")
	local r3 = row(L)
	ilbl(r3, "Turn", 28)
	local rx, ry, rz = tbox(r3, 52, "x", "0"), tbox(r3, 52, "y", "0"), tbox(r3, 52, "z", "0")
	local r3b = row(L)
	ilbl(r3b, "Color", 34)
	local cb = tbox(r3b, 84, "#hex or r,g,b", "#5a8cff")
	ilbl(r3b, "See", 24)
	local tb = tbox(r3b, 44, "0-1", "0")
	local r4 = row(L)
	ilbl(r4, "Mesh id", 44)
	local mb = tbox(r4, 76, "number", "")
	ilbl(r4, "Texture", 40)
	local xb2 = tbox(r4, 76, "number", "")
	local r4b = row(L)
	ilbl(r4b, "Mesh x", 36)
	local msb = tbox(r4b, 44, "1", "1")
	toggle(r4b, "Both sides", 96, function() return E.both end, function(v) E.both = v end)

	local function formSpec()
		return {
			group = PARTLIST[E.part][2],
			size = Vector3.new(num(sx, 1), num(sy, 1), num(sz, 1)),
			off = Vector3.new(num(px, 0), num(py, 0), num(pz, 0)),
			rot = Vector3.new(num(rx, 0), num(ry, 0), num(rz, 0)),
			color = parseColor(cb.Text, rgb(90, 140, 255)),
			tr = math.clamp(num(tb, 0), 0, 1),
			shape = SHAPES[E.shape], mat = MATS[E.mat],
			mesh = mb.Text:match("(%d+)"), tex = xb2.Text:match("(%d+)"), mscale = num(msb, 1),
			frac = false,
			pic = (E.pic == 2 and "decal") or (E.pic == 3 and "sticker") or nil,
		}
	end
	local r6 = row(L)
	btn(r6, "Add piece", 76, "green", function()
		if not char() then say("No body yet.") return end
		local spec = formSpec()
		local e = addPiece(spec, 1)
		local made = #e.parts
		if made == 0 then
			removeEntry(e)
			say("That body part is not on your body. Try Head or Torso.")
			return
		end
		if E.both then
			local mi = partIndexByLabel(PARTLIST[E.part][3])
			if mi ~= E.part then
				local e2 = addPiece(mirrorSpec(spec, PARTLIST[mi][2]), 1)
				made = made + #e2.parts
			end
		end
		S.refreshPieces()
		say(made .. " piece(s) added.")
	end)
	btn(r6, "Update selected", 104, "blue", function()
		local e = E.sel and S.pieces[E.sel]
		if not e then say("Tap Edit next to a piece first.") return end
		local ne = addPiece(formSpec(), 1)
		table.remove(S.pieces, #S.pieces)
		for _, p in ipairs(e.parts) do kill(p) end
		e.spec, e.parts, e.scale = ne.spec, ne.parts, 1
		S.refreshPieces()
		say("Piece updated.")
	end)
	local r7 = row(L)
	btn(r7, "Delete all pieces", 110, "red", function() clearPieces() say("All pieces deleted.") end)
	local cnt = lbl(R, "", rgb(120, 250, 205))
	local list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, -10, 0, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.Parent = R
	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 3)
	ll.Parent = list
	S.refreshPieces = function()
		if S.preBtns then
			for label, b in pairs(S.preBtns) do setOn(b, S.premade[label] ~= nil) end
		end
		if not list.Parent then return end
		clearGui(list)
		cnt.Text = tostring(#S.pieces) .. " piece group(s) on you"
		for n = #S.pieces, math.max(1, #S.pieces - 30), -1 do
			local e = S.pieces[n]
			local r = row(list)
			ilbl(r, (e.premadeKey or "My piece") .. " #" .. n, 110)
			btn(r, "Edit", 44, "blue", function()
				E.sel = n
				local s = e.spec
				sx.Text, sy.Text, sz.Text = tostring(s.size.X), tostring(s.size.Y), tostring(s.size.Z)
				px.Text, py.Text, pz.Text = tostring(s.off.X), tostring(s.off.Y), tostring(s.off.Z)
				rx.Text, ry.Text, rz.Text = tostring(s.rot.X), tostring(s.rot.Y), tostring(s.rot.Z)
				say("Piece " .. n .. " loaded. Change numbers, then Update selected.")
			end, 22)
			btn(r, "x", 30, "red", function()
				removeEntry(e)
				if e.premadeKey and S.premade[e.premadeKey] then S.premade[e.premadeKey] = nil end
				S.refreshPieces()
			end, 22)
		end
	end
	S.refreshPieces()
end

-- =====================================================================
--  PAGE: SHADER
-- =====================================================================
PG.shade = function(L, R)
	lbl(L, "World shaders change how the game looks (only for you). Offline, no AI, no errors.", rgb(200, 200, 220))
	local r1 = row(L)
	local sbx = tbox(r1, 190, "type: sunset, night, neon, horror...", "")
	btn(r1, "Apply word", 80, "green", function() smartShader(sbx.Text) end)
	sbx.FocusLost:Connect(function(enter) if enter then smartShader(sbx.Text) end end)
	local r2 = row(L)
	for i, w in ipairs(WORLD) do
		local idx = i
		btn(r2, w[1], 92, "violet", function() applyWorld(idx) end)
	end
	btn(r2, "World OFF", 92, "red", worldOff)
	sec(R, "World numbers (any number, press Set)")
	local function numRow(label, prop, default)
		local r = row(R)
		ilbl(r, label, 120)
		local b = tbox(r, 70, tostring(default), "")
		btn(r, "Set", 44, "blue", function()
			local v = tonumber(b.Text)
			if v then setLight(prop, v) say(label .. " = " .. tostring(v)) end
		end)
	end
	numRow("Brightness", "Brightness", 2)
	numRow("Exposure", "ExposureCompensation", 0)
	numRow("Time of day (0-24)", "ClockTime", 14)
	numRow("Fog end", "FogEnd", 100000)
	numRow("Fog start", "FogStart", 0)
	sec(R, "Body shaders (your body only)")
	local rc = row(R)
	ilbl(rc, "Color", 34)
	local colBox = tbox(rc, 110, "optional #hex or r,g,b", "")
	local r3 = row(R)
	for i, sh in ipairs(BODYSH) do
		local idx = i
		btn(r3, sh[1], 76, "orange", function() applyBodyShader(idx, parseColor(colBox.Text, nil)) end)
	end
	local r4 = row(R)
	btn(r4, "Body shader OFF", 110, "red", bodyShaderOff)
	btn(r4, "Everything OFF", 110, "red", function() bodyShaderOff() worldOff() end)
end

-- =====================================================================
--  PAGE: BLOCKS
-- =====================================================================
PG.block = function(L, R)
	lbl(L, "Make as many blocks as you type with one tap. Put your picture on them. Delete one or all.", rgb(200, 200, 220))
	local B = { layout = 1, anchored = true, usePic = true }
	local r1 = row(L)
	ilbl(r1, "How many", 56)
	local cnt = tbox(r1, 60, "10", "10")
	ilbl(r1, "Color", 32)
	local colb = tbox(r1, 70, "#hex", "")
	local r1b = row(L)
	ilbl(r1b, "Size", 28)
	local bx, by, bz = tbox(r1b, 52, "wide", "2"), tbox(r1b, 52, "tall", "2"), tbox(r1b, 52, "deep", "2")
	local r2 = row(L)
	cycle(r2, 120, LAYOUTS, function() return B.layout end, function(v) B.layout = v end)
	toggle(r2, "Stay in air", 100, function() return B.anchored end, function(v) B.anchored = v end)
	local r2b = row(L)
	toggle(r2b, "My picture", 100, function() return B.usePic end, function(v) B.usePic = v end)
	toggle(r2b, "Tap block = delete", 130, function() return S.tapDelete end, function(v) S.tapDelete = v end)
	local r3 = row(L)
	btn(r3, "MAKE BLOCKS", 120, "green", function()
		task.spawn(function()
			makeBlocks(num(cnt, 10), num(bx, 2), num(by, 2), num(bz, 2), B.layout, B.anchored, B.usePic, colb.Text)
		end)
	end, 28, 12)
	btn(r3, "Delete ALL", 84, "red", deleteAllBlocks, 28, 11)
	btn(r3, "Delete last", 76, "red", function()
		local p = S.blocks[#S.blocks]
		if p then deleteBlock(p) end
	end, 28, 11)
	local info = lbl(R, "", rgb(120, 250, 205))
	local list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, -10, 0, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.Parent = R
	local lg = Instance.new("UIGridLayout")
	lg.CellSize = UDim2.new(0, 110, 0, 24)
	lg.CellPadding = UDim2.new(0, 4, 0, 4)
	lg.SortOrder = Enum.SortOrder.LayoutOrder
	lg.Parent = list
	S.refreshBlocks = function()
		if not list.Parent then return end
		clearGui(list)
		info.Text = tostring(#S.blocks) .. " blocks in the world" .. ((#S.blocks > 40) and " (showing the last 40)" or "")
		local k = 0
		for n = #S.blocks, math.max(1, #S.blocks - 39), -1 do
			local p = S.blocks[n]
			k = k + 1
			local b = btn(list, "Block " .. n .. "  x", 110, "red", function() deleteBlock(p) end, 24, 10)
			b.LayoutOrder = k
		end
	end
	S.refreshBlocks()
end

-- =====================================================================
--  PAGE: BODY
-- =====================================================================
PG.body = function(L, R)
	lbl(L, "Any number works: 0.1 = tiny, 1 = normal, 10 = giant, 1000 = enormous. No limit.", rgb(200, 200, 220))
	local r1 = row(L)
	ilbl(r1, "Wide", 30)
	local bw = tbox(r1, 52, "1", "1")
	ilbl(r1, "Tall", 28)
	local bh = tbox(r1, 52, "1", "1")
	local r1b = row(L)
	ilbl(r1b, "Deep", 30)
	local bd = tbox(r1b, 52, "1", "1")
	ilbl(r1b, "Head", 28)
	local bhd = tbox(r1b, 52, "1", "1")
	local function applyAll() bodySize(num(bw, 1), num(bh, 1), num(bd, 1), num(bhd, 1)) end
	local r2 = row(L)
	btn(r2, "Apply size", 80, "green", applyAll)
	local function mul(f)
		bw.Text, bh.Text, bd.Text = tostring(num(bw, 1) * f), tostring(num(bh, 1) * f), tostring(num(bd, 1) * f)
		applyAll()
	end
	btn(r2, "x2", 38, "blue", function() mul(2) end)
	btn(r2, "/2", 38, "blue", function() mul(0.5) end)
	btn(r2, "x10", 38, "blue", function() mul(10) end)
	btn(r2, "/10", 38, "blue", function() mul(0.1) end)
	local r3 = row(L)
	ilbl(r3, "Same for all", 70)
	local ub = tbox(r3, 60, "number", "")
	btn(r3, "Apply", 52, "green", function()
		local v = tonumber(ub.Text)
		if v then
			bw.Text, bh.Text, bd.Text = tostring(v), tostring(v), tostring(v)
			applyAll()
		end
	end)
	local r4 = row(L)
	btn(r4, "Reset body", 90, "red", function()
		bw.Text, bh.Text, bd.Text, bhd.Text = "1", "1", "1", "1"
		bodyReset()
	end)
	ilbl(r4, "Hip height", 60)
	local hb = tbox(r4, 50, "2", "")
	btn(r4, "Set", 40, "blue", function()
		local h, v = hum(), tonumber(hb.Text)
		if h and v then pcall(function() h.HipHeight = v end) end
	end)
	lbl(L, "Put clothes on after you change the size, or they are rebuilt to fit automatically.", rgb(150, 150, 170), 9)

	sec(R, "One part only (set the whole body first, then a part)")
	local P1 = { part = 1 }
	local r5 = row(R)
	cycle(r5, 110, partNames(), function() return P1.part end, function(v) P1.part = v end)
	local r5b = row(R)
	local pw, ph, pd = tbox(r5b, 52, "wide", "1"), tbox(r5b, 52, "tall", "1"), tbox(r5b, 52, "deep", "1")
	btn(r5b, "Apply part", 76, "green", function()
		partSize(PARTLIST[P1.part][2], num(pw, 1), num(ph, 1), num(pd, 1))
	end)
	sec(R, "Head and face")
	local r6 = row(R)
	for _, sh in ipairs({ "Block", "Ball", "Cylinder", "Wedge" }) do
		local shape = sh
		btn(r6, "Head " .. sh, 84, "violet", function() headShape(shape) end)
	end
	local r6b = row(R)
	toggle(r6b, "Show head", 90, function() return S.headShown ~= false end, function(v) S.headShown = v headVisible(v) end)
	local r7 = row(R)
	local fb = tbox(r7, 110, "face number", "")
	btn(r7, "Wear face", 80, "gold", function() wearFace(fb.Text) end)
	btn(r7, "Face off", 70, "red", noFace)
end

-- =====================================================================
--  PAGE: MOVE
-- =====================================================================
-- on-screen up/down for flying
do
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, 56, 0, 116)
	f.Position = UDim2.new(1, -66, 1, -190)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = gui
	S.flyBtns = f
	local function hold(text, y, key)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 56, 0, 54)
		b.Position = UDim2.new(0, 0, 0, y)
		b.Text = text
		b.Parent = f
		styleBtn(b, "blue", 22)
		b.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then S[key] = true end
		end)
		b.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then S[key] = false end
		end)
	end
	hold("UP", 0, "flyUp")
	hold("DN", 62, "flyDown")
end

PG.move = function(L, R)
	local function setRow(parent, label, default, fn, w)
		local r = row(parent)
		ilbl(r, label, w or 96)
		local b = tbox(r, 64, tostring(default), "")
		btn(r, "Set", 40, "blue", function()
			local v = tonumber(b.Text)
			if v then fn(v) say(label .. " = " .. tostring(v)) end
		end)
		return r
	end
	sec(L, "Move (others see you moving, flying and teleporting)")
	setRow(L, "Walk speed", 16, setSpeed)
	setRow(L, "Jump power", 50, setJump)
	local rg = setRow(L, "Gravity", 196.2, setGravity)
	btn(rg, "Normal", 52, "grey", function() setGravity(196.2) end)
	setRow(L, "Fly speed", 60, function(v) S.flySpeed = v end)
	local r1 = row(L)
	toggle(r1, "Fly", 60, function() return S.flyOn end, function(v) fly(v) end)
	toggle(r1, "No clip", 74, function() return S.noclipOn end, function(v) noclip(v) end)
	toggle(r1, "Infinite jump", 104, function() return S.infJump end, function(v) S.infJump = v end)
	local r1b = row(L)
	toggle(r1b, "Tap to teleport", 110, function() return S.clickTP end, function(v) S.clickTP = v end)
	local r2 = row(L)
	btn(r2, "Up 20", 52, "blue", function() teleportBy(0, 20, 0) end)
	btn(r2, "Forward 50", 76, "blue", function() teleportBy(0, 0, -50) end)
	btn(r2, "Back 50", 62, "blue", function() teleportBy(0, 0, 50) end)
	local r2b = row(L)
	btn(r2b, "Sit", 40, "grey", function() sit(true) end)
	btn(r2b, "Stand", 50, "grey", function() sit(false) end)
	btn(r2b, "Reset me", 70, "red", respawn)
	sec(L, "View (only you)")
	setRow(L, "Field of view", 70, fov)
	setRow(L, "Max zoom", 128, zoom)
	setRow(L, "Time of day", 14, sunHour)
	local r3 = row(L)
	toggle(r3, "Bright", 76, function() return S.brightOn end, function(v) bright(v) end)
	toggle(r3, "No fog", 76, function() return S.noFog end, function(v) S.noFog = v noFog(v) end)
	toggle(r3, "X-ray", 70, function() return #S.xrayParts > 0 end, function(v) xray(v) end)
	local r3b = row(L)
	toggle(r3b, "Invisible", 86, function() return S.invisOn end, function(v) invisible(v) end)
	toggle(r3b, "FPS + ping", 90, function() return S.fpsLbl and S.fpsLbl.Visible or false end, function(v) setFps(v) end)

	sec(R, "Emotes and animations (other players see these)")
	local r4 = row(R)
	for _, e in ipairs({ "wave", "point", "dance", "dance2", "dance3", "laugh", "cheer" }) do
		local name = e
		btn(r4, name, 56, "violet", function() emote(name) end)
	end
	local r5 = row(R)
	local ab = tbox(r5, 110, "animation number", "")
	btn(r5, "Play", 44, "green", function() playAnim(ab.Text) end)
	btn(r5, "Stop", 44, "red", stopAnim)
	sec(R, "Players")
	local r9 = row(R)
	btn(r9, "Refresh list", 90, "blue", function() S.refreshPlayers() end)
	btn(r9, "View me", 70, "grey", viewSelf)
	local plist = Instance.new("Frame")
	plist.BackgroundTransparency = 1
	plist.Size = UDim2.new(1, -10, 0, 0)
	plist.AutomaticSize = Enum.AutomaticSize.Y
	plist.Parent = R
	local pl = Instance.new("UIListLayout")
	pl.Padding = UDim.new(0, 3)
	pl.Parent = plist
	S.refreshPlayers = function()
		if not plist.Parent then return end
		clearGui(plist)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local r = row(plist)
				ilbl(r, p.DisplayName, 120)
				btn(r, "Go to", 52, "blue", function() gotoPlayer(p) end, 22)
				btn(r, "Watch", 52, "violet", function() viewPlayer(p) end, 22)
			end
		end
	end
	S.refreshPlayers()
end

-- =====================================================================
--  PAGE: TOOLS (hand tools / gear)
-- =====================================================================
PG.tools = function(L, R)
	lbl(L, "Hand tools. Search real Roblox gear, type a tool number, or copy a tool from the game you are in.", rgb(200, 200, 220))
	PGG.status = lbl(L, "Search gear, then tap one on the right.", rgb(120, 250, 205))
	PGG.grid = gridBox(R, 70, 90)
	local G = { q = "" }
	local function go(append)
		PGG.run(append, function(params)
			params.SearchKeyword = G.q or ""
			pcall(function() params.AssetTypes = { Enum.AvatarAssetType.Gear } end)
			pcall(function() params.SortType = Enum.CatalogSortType.Relevance end)
			pcall(function() params.IncludeOffSale = true end)
		end, function(id, item)
			task.spawn(function() giveTool(id, item and item.Name) end)
		end)
	end
	local r1 = row(L)
	local sb = tbox(r1, 160, "search gear (sword, coil, gun...)", "")
	btn(r1, "Search", 56, "green", function() G.q = sb.Text go(false) end)
	btn(r1, "More", 44, "blue", function() go(true) end)
	sb.FocusLost:Connect(function(enter) if enter then G.q = sb.Text go(false) end end)
	local r2 = row(L)
	local gb = tbox(r2, 110, "tool number", "")
	btn(r2, "Get tool", 70, "gold", function() task.spawn(function() giveTool(gb.Text) end) end)
	sec(L, "Popular tools")
	local r3 = row(L)
	for _, g in ipairs(GEAR) do
		local gid, gname = g[2], g[1]
		btn(r3, gname, 88, "blue", function() task.spawn(function() giveTool(gid, gname) end) end)
	end
	sec(L, "Built-in tools")
	local r4 = row(L)
	btn(r4, "Click TP tool", 90, "gold", function() makeBuiltinTool("tp") end)
	btn(r4, "Click Delete tool", 110, "gold", function() makeBuiltinTool("del") end)
	local r5 = row(L)
	btn(r5, "Tools from this game", 140, "violet", function() S.showGameTools() end)
	btn(r5, "Drop my tools", 100, "red", function()
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then kill(t) end end end
		local c = char()
		if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") then kill(t) end end end
		say("Tools removed.")
	end)
	lbl(L, "Gear from the catalog works on your screen. Its server effects only work if the game itself uses that tool.", rgb(150, 150, 170), 9)
	local glist = Instance.new("Frame")
	glist.BackgroundTransparency = 1
	glist.Size = UDim2.new(1, -10, 0, 0)
	glist.AutomaticSize = Enum.AutomaticSize.Y
	glist.Parent = R
	local gl = Instance.new("UIListLayout")
	gl.Padding = UDim.new(0, 3)
	gl.Parent = glist
	S.showGameTools = function()
		clearGui(glist)
		local list = findGameTools()
		if #list == 0 then
			lbl(glist, "No tools found in this game.", rgb(170, 170, 190))
			return
		end
		for _, t in ipairs(list) do
			local r = row(glist)
			ilbl(r, t.Name, 140)
			btn(r, "Get", 44, "green", function() cloneGameTool(t) end, 22)
		end
		say(#list .. " tools found in this game.")
	end
end

-- =====================================================================
--  PAGE: EXPLORER
-- =====================================================================
PG.explore = function(L, R)
	lbl(L, "Look inside the game like a file browser. Tap a name to open it. Copy gives you its path.", rgb(200, 200, 220))
	local X = { cur = nil }
	local pathLbl = lbl(L, "game", rgb(120, 250, 205))
	local r1 = row(L)
	local list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, -10, 0, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.Parent = R
	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 3)
	ll.Parent = list

	local function entry(o, label)
		local r = row(list)
		local isRemote = o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o:IsA("UnreliableRemoteEvent")
		local b = btn(r, label, 200, isRemote and "orange" or "grey", nil, 22, 9)
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.MouseButton1Click:Connect(function()
			if #o:GetChildren() > 0 then
				X.cur = o
				S.exploreShow()
			else
				copyText(pathOf(o))
			end
		end)
		btn(r, "Path", 40, "blue", function() copyText(pathOf(o)) end, 22, 9)
		btn(r, "Name", 40, "grey", function() copyText(o.Name) end, 22, 9)
	end

	S.exploreShow = function()
		clearGui(list)
		if not X.cur then
			pathLbl.Text = "game"
			for _, n in ipairs(EXPLORE_ROOTS) do
				local ok, svc = pcall(function() return game:GetService(n) end)
				if ok and svc then entry(svc, n .. "  <" .. svc.ClassName .. ">  (" .. #svc:GetChildren() .. ")") end
			end
			return
		end
		pathLbl.Text = pathOf(X.cur)
		local kids = X.cur:GetChildren()
		table.sort(kids, function(a, b) return a.Name:lower() < b.Name:lower() end)
		for i, o in ipairs(kids) do
			if i > 250 then
				lbl(list, "... " .. (#kids - 250) .. " more not shown", rgb(170, 170, 190))
				break
			end
			local n = #o:GetChildren()
			entry(o, o.Name .. "  <" .. o.ClassName .. ">" .. (n > 0 and ("  (" .. n .. ")") or ""))
		end
	end
	btn(r1, "Top", 40, "grey", function() X.cur = nil S.exploreShow() end)
	btn(r1, "Up", 40, "grey", function()
		if X.cur and X.cur.Parent and X.cur.Parent ~= game then X.cur = X.cur.Parent else X.cur = nil end
		S.exploreShow()
	end)
	local r2 = row(L)
	btn(r2, "All remotes", 84, "orange", function()
		clearGui(list)
		pathLbl.Text = "All RemoteEvents / RemoteFunctions"
		local rem = findRemotes()
		if #rem == 0 then lbl(list, "None found.", rgb(170, 170, 190)) end
		for _, o in ipairs(rem) do entry(o, o.Name .. "  <" .. o.ClassName .. ">  " .. (o.Parent and o.Parent.Name or "")) end
	end)
	btn(r2, "Local scripts", 90, "violet", function()
		clearGui(list)
		pathLbl.Text = "Scripts you can see"
		local n = 0
		for _, o in ipairs(game:GetDescendants()) do
			if (o:IsA("LocalScript") or o:IsA("ModuleScript")) and not o:IsDescendantOf(game:GetService("CoreGui")) then
				n = n + 1
				if n > 250 then break end
				entry(o, o.Name .. "  <" .. o.ClassName .. ">")
			end
		end
	end)
	btn(r2, "Tools", 50, "gold", function()
		clearGui(list)
		pathLbl.Text = "Tools in the game"
		for i, o in ipairs(findGameTools()) do entry(o, o.Name .. "  <Tool>  " .. (o.Parent and o.Parent.Name or "")) end
	end)
	S.exploreShow()
end

-- =====================================================================
--  PAGE: BUFFY
-- =====================================================================
local function buffyAnswer(text)
	local s = string.lower(tostring(text or ""))
	if s == "" then return "Type something first." end
	local function has(...)
		for _, w in ipairs({ ... }) do
			if string.find(s, w, 1, true) then return true end
		end
		return false
	end
	local nums = {}
	for n in string.gmatch(s, "%-?%d+%.?%d*") do nums[#nums + 1] = tonumber(n) end
	local bigId = string.match(s, "(%d%d%d%d%d+)")
	local n1 = nums[1]
	if has("hello") or s == "hi" or has("hey") then
		return "Hi, I am Buffy. I live inside this script. Tell me what you want, like: make 50 blocks, head 5, big, shirt 123456, shader sunset, fly, speed 100, delete blocks, or help."
	end
	if has("help", "what can you") then
		return "I can: 'make 20 blocks', 'delete blocks', 'big' / 'small' / 'tall 3' / 'wide 2', 'head 4', 'shirt 123', 'pants 123', 'hat 123', 'shader night', 'shader off', 'fly', 'noclip', 'speed 80', 'jump 120', 'gravity 50', 'invisible', 'safe on' / 'safe off', 'fix lag', 'reset', 'place picture', 'go tools'. I am not a live AI, I know these words."
	end
	if has("who sees", "others see", "fe ", "other players") then
		return "Only you see clothes, blocks, sizes, shaders and pictures (Roblox does not let one player change what others see). Others DO see you move, fly, teleport, emote and play animations."
	end
	if has("block") then
		if has("delete", "remove", "clear", "erase") then deleteAllBlocks() return "All blocks are deleted." end
		local n = n1 or 10
		task.spawn(function() makeBlocks(n, 2, 2, 2, 1, true, true, "") end)
		return "Making " .. tostring(math.floor(n)) .. " blocks" .. (S.pic and " with your picture." or ". (Pick a picture first if you want it on them.)")
	end
	if has("place") and has("pic") then
		PLC.on = true
		S.showPage("place")
		return "Placing is ON. Tap anywhere in the world to put your picture there."
	end
	if has("shader", "shade") or has("sunset", "night", "neon", "horror", "anime", "winter", "desert", "underwater", "cinematic", "dream") then
		if has("off", "stop") then bodyShaderOff() worldOff() return "Shaders are off." end
		smartShader(s)
		return "Done. Say 'shader off' to undo."
	end
	if has("head") and n1 then partSize(HEAD, n1, n1, n1) return "Head size is " .. tostring(n1) .. "." end
	if has("reset body", "normal size", "normal body") then bodyReset() return "Body is normal." end
	if has("giant", "big", "huge") then local v = n1 or 3 bodySize(v, v, v, 1) return "Body size " .. tostring(v) .. "." end
	if has("tiny", "small", "mini") then local v = n1 or 0.4 bodySize(v, v, v, 1) return "Body size " .. tostring(v) .. "." end
	if has("tall") and n1 then bodySize(1, n1, 1, 1) return "Height is " .. tostring(n1) .. "." end
	if has("wide", "fat") and n1 then bodySize(n1, 1, 1, 1) return "Width is " .. tostring(n1) .. "." end
	if has("shirt", "pants", "tshirt", "t-shirt", "hat", "hair", "back", "face") and bigId then
		local cat = "Shirt"
		if has("pants") then cat = "Pants" elseif has("tshirt", "t-shirt") then cat = "TShirt"
		elseif has("hat") then cat = "Hat" elseif has("hair") then cat = "HairAccessory"
		elseif has("back") then cat = "BackAccessory" elseif has("face") then cat = "Face" end
		task.spawn(function() wearReal(cat, bigId) end)
		return "Putting " .. catLabel(cat) .. " " .. bigId .. " on you."
	end
	if has("cloth", "shirt", "pants") then return "Open Clothes. Tap a type, tap an item. Or type the number from roblox.com and press Wear number. For your own picture, use Picture then Shirt/Pants (template)." end
	if has("picture", "photo", "image") then S.showPage("photo") return "Opened Picture." end
	if has("wardrobe") then S.showPage("ward") return "Opened Wardrobe." end
	if has("bundle") then S.showPage("bundle") return "Opened Bundles." end
	if has("fly") then fly(not S.flyOn) return S.flyOn and "Fly is on." or "Fly is off." end
	if has("noclip", "no clip") then noclip(not S.noclipOn) return "No clip is " .. (S.noclipOn and "on." or "off.") end
	if has("invisible") then invisible(not S.invisOn) return "Done." end
	if has("speed") and n1 then setSpeed(n1) return "Walk speed " .. tostring(n1) .. "." end
	if has("jump") and n1 then setJump(n1) return "Jump power " .. tostring(n1) .. "." end
	if has("gravity") and n1 then setGravity(n1) return "Gravity " .. tostring(n1) .. "." end
	if has("safe") then
		S.safe = not has("off")
		local t = "Safe search: " .. (S.safe and "ON" or "OFF")
		if S.safeBtn1 then S.safeBtn1.Text = t setOn(S.safeBtn1, S.safe) end
		if S.safeBtn2 then S.safeBtn2.Text = t setOn(S.safeBtn2, S.safe) end
		return "Safe search is " .. (S.safe and "ON." or "OFF.")
	end
	if has("lag", "slow", "fps") then fixLag() return "Done. Shaders, pieces and wraps are off." end
	if has("reset", "everything") then S.resetAll() return "Everything is reset." end
	if has("go ", "open ") then
		for _, p in ipairs(PAGES) do
			if has(string.lower(p[2])) or has(p[1]) then S.showPage(p[1]) return "Opened " .. p[2] .. "." end
		end
	end
	if has("thank") then return "You are welcome." end
	if has("who", "you") then return "I am Buffy, a helper built into this script. I am not a live AI, but I press the buttons for you when you say a command. Say help." end
	return "I did not get that. Say 'help' to see what I can do."
end

PG.buffy = function(L, R)
	local log = Instance.new("ScrollingFrame")
	log.Size = UDim2.new(1, -8, 1, -36)
	log.BackgroundColor3 = rgb(20, 20, 24)
	log.BorderSizePixel = 0
	log.ScrollBarThickness = 4
	log.CanvasSize = UDim2.new(0, 0, 0, 0)
	log.AutomaticCanvasSize = Enum.AutomaticSize.Y
	log.Parent = R
	corner(log, 6)
	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 3)
	ll.Parent = log
	local lp = Instance.new("UIPadding")
	lp.PaddingLeft = UDim.new(0, 5)
	lp.PaddingTop = UDim.new(0, 4)
	lp.PaddingRight = UDim.new(0, 5)
	lp.Parent = log
	local function talk(who, text)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -8, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.Gotham
		l.TextSize = 11
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.TextWrapped = true
		l.TextColor3 = (who == "Buffy") and rgb(200, 150, 255) or rgb(180, 255, 210)
		l.Text = who .. ": " .. tostring(text)
		l.Parent = log
		task.defer(function() if log.Parent then log.CanvasPosition = Vector2.new(0, 100000) end end)
	end
	local inp = tbox(R, 250, "Tell Buffy what to do...", "")
	inp.Position = UDim2.new(0, 4, 1, -28)
	local function send(t)
		if not t or t == "" then return end
		talk("You", t)
		local ok, ans = pcall(buffyAnswer, t)
		talk("Buffy", ok and ans or ("Oops: " .. tostring(ans)))
	end
	local sendBtn = btn(R, "Send", 60, "green", function()
		local t = inp.Text
		inp.Text = ""
		send(t)
	end)
	sendBtn.Position = UDim2.new(0, 258, 1, -28)
	inp.FocusLost:Connect(function(enter)
		if enter then
			local t = inp.Text
			inp.Text = ""
			send(t)
		end
	end)
	lbl(L, "Buffy lives in this script. She is not a live AI: she understands the commands below and presses the buttons for you.", rgb(200, 200, 220))
	local r2 = row(L)
	for _, q in ipairs({ "help", "make 30 blocks", "delete blocks", "big", "head 4", "shader sunset", "shader off", "fly", "who sees", "fix lag" }) do
		local qq = q
		btn(r2, qq, 90, "grey", function() send(qq) end)
	end
	talk("Buffy", "Hi, I am Buffy. Tell me what you want, like 'make 50 blocks' or 'shader night'. Say help.")
end

-- =====================================================================
--  PAGE: SETTINGS
-- =====================================================================
local function saveLook(i)
	if not char() then say("No body yet.") return end
	local function copy(t)
		local o = {}
		for k, v in pairs(t) do o[k] = v end
		return o
	end
	S.slots[i] = { saved = copy(S.saved), acc = copy(S.savedAcc), spec = S.picSpec, target = S.picTarget, clothes = S.picClothes and copy(S.picClothes) or nil }
	say("Look " .. i .. " is saved.")
end

local function wearLook(i)
	local l = S.slots[i]
	if not l then say("Look " .. i .. " is empty.") return end
	task.spawn(function()
		takeOffClothes()
		takeOffAcc()
		clearShells()
		for cat, v in pairs(l.saved) do wearReal(cat, v.id, true, v.tpl) end
		for cat, id in pairs(l.acc) do
			local keep = S.stack
			S.stack = true
			wearReal(cat, id, true)
			S.stack = keep
		end
		if l.spec then
			local a = resolveSpec(l.spec)
			if a then
				S.pic, S.picSpec = a, l.spec
				if l.clothes then
					S.picClothes = {}
					for cls in pairs(l.clothes) do pictureAsClothes(cls) end
				end
				if l.target then wearWrap(l.target) end
			end
		end
		say("Look " .. i .. " is on.")
	end)
end

PG.set = function(L, R)
	sec(L, "Switches")
	local r1 = row(L)
	local sb2
	sb2 = btn(r1, "Safe search: ON", 120, "grey", function()
		S.safe = not S.safe
		sb2.Text = "Safe search: " .. (S.safe and "ON" or "OFF")
		setOn(sb2, S.safe)
		if S.safeBtn1 then S.safeBtn1.Text = sb2.Text setOn(S.safeBtn1, S.safe) end
		say("Safe search is " .. (S.safe and "ON" or "OFF") .. ".")
	end)
	S.safeBtn2 = sb2
	sb2.Text = "Safe search: " .. (S.safe and "ON" or "OFF")
	setOn(sb2, S.safe)
	toggle(r1, "Keep after respawn", 130, function() return S.sticky end, function(v) S.sticky = v end)
	local r1b = row(L)
	toggle(r1b, "Stack accessories", 126, function() return S.stack end, function(v) S.stack = v end)
	toggle(r1b, "Bright world", 100, function() return S.brightOn end, function(v) bright(v) end)
	local r2 = row(L)
	toggle(r2, "FPS + ping", 90, function() return S.fpsLbl and S.fpsLbl.Visible or false end, function(v) setFps(v) end)
	sec(L, "Window")
	local r3 = row(L)
	ilbl(r3, "UI size", 44)
	local ub = tbox(r3, 50, "1", tostring(math.floor(uiScale.Scale * 100) / 100))
	btn(r3, "Set size", 64, "blue", function()
		local v = tonumber(ub.Text)
		if v and v > 0.2 then uiScale.Scale = v end
	end)
	btn(r3, "Center", 56, "blue", function()
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local vs = cam.ViewportSize
		win.Position = UDim2.new(0, math.max(4, (vs.X - win.Size.X.Offset * uiScale.Scale) / 2), 0, math.max(4, (vs.Y - win.Size.Y.Offset * uiScale.Scale) / 2))
		win.Visible = true
	end)
	local r4 = row(L)
	btn(r4, "RESET EVERYTHING", 140, "red", function() if S.resetAll then S.resetAll() end end, 26, 11)
	btn(r4, "Fix lag", 80, "orange", fixLag, 26, 11)
	sec(R, "Looks (save what you wear, put it on later)")
	for i = 1, 3 do
		local r = row(R)
		ilbl(r, "Look " .. i, 46)
		btn(r, "Save", 60, "green", function() saveLook(i) end)
		btn(r, "Wear", 60, "blue", function() wearLook(i) end)
	end
	sec(R, "Who can see what")
	lbl(R, "ONLY YOU see: clothes, bundles, 3D pieces, pictures, blocks, sizes, shaders, tools from the catalog. Roblox does not let one player change what other players see.", rgb(190, 190, 210), 10)
	lbl(R, "EVERYONE sees: you walking, flying, teleporting, no-clip movement, emotes and animations you play.", rgb(120, 250, 205), 10)
	lbl(R, "To look different to everybody for real: change your avatar on roblox.com (or upload your shirt/pants template there as clothing) and rejoin.", rgb(190, 190, 210), 10)
end

-- =====================================================================
--  START
-- =====================================================================
for _, p in ipairs(PAGES) do
	local ok, err = pcall(PG[p[1]], pageL[p[1]], pageR[p[1]])
	if not ok then
		warn("[Studio] page " .. p[1] .. " failed: " .. tostring(err))
		lbl(pageL[p[1]], "This page had an error: " .. tostring(err), rgb(255, 120, 120))
	end
end

S.resetAll = function()
	pcall(bodyReset)
	pcall(bodyShaderOff)
	pcall(worldOff)
	pcall(clearPieces)
	pcall(clearShells)
	pcall(takeOffClothes)
	pcall(takeOffAcc)
	pcall(deleteAllBlocks)
	pcall(PLC.clearAll)
	pcall(OV.clear)
	pcall(removeTemplate, "shirt")
	pcall(removeTemplate, "pants")
	pcall(noclip, false)
	pcall(fly, false)
	pcall(xray, false)
	pcall(invisible, false)
	S.picTarget, S.picClothes = nil, nil
	say("Everything is reset.")
end

conn(player.CharacterAdded, function(c)
	flyOff()
	S.shSaved, S.shOn = nil, nil
	shStopJob()
	S.pbase, S.pscale, S.mbase, S.pbaseChar = {}, {}, {}, nil
	OV.parts, OV.hidden = {}, {}
	if not S.sticky then return end
	task.wait(1.5)
	pcall(reapplyWorn)
	local bw = S.bundleWear
	if bw then task.spawn(function() OV.wear(bw.id, bw.name, bw.clothes) end) end
end)

task.spawn(function()
	while S.alive do
		task.wait(3)
		if S.sticky and char() then pcall(reapplyWorn) end
	end
end)

genv.RobStyle27 = {
	destroy = function()
		S.alive = false
		pcall(S.resetAll)
		pcall(function() if S.fpsLbl then S.fpsLbl:Destroy() end end)
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		kill(gui)
		genv.RobStyle27 = nil
	end,
}

showPage("real")
fetchCatalog(false)
say("Studio is ready. Every page is on its own. Tap a page name above.")
end
buildUI()
end)
