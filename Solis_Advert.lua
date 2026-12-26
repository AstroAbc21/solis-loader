local ADVERT_CONFIG = {
  mainLoaderUrl = "https://raw.githubusercontent.com/AstroAbc21/solis-loader/main/Solis_Loader.lua",
  fallbackLoaderUrl = "https://api.luarmor.net/files/v4/loaders/9e0d2c82cf62b0042d033443f8d8aa4e.lua",
}

local VERSION = "1.0"
local ADVERT_CONFIG = ADVERT_CONFIG or {}

local MAIN_LOADER_URL = ADVERT_CONFIG.mainLoaderUrl
  or "https://raw.githubusercontent.com/AstroAbc21/solis-loader/main/Solis_Loader.lua"
local FALLBACK_LOADER_URL = ADVERT_CONFIG.fallbackLoaderUrl or ""
local KEY_API = ADVERT_CONFIG.keyApi or "https://solishub.xyz/api/tier"
local WEBSITE_URL = ADVERT_CONFIG.websiteUrl or "https://solishub.xyz/free"
local DISCORD_INVITE = ADVERT_CONFIG.discordInvite or "https://discord.gg/kH4M6N4A96"
local KEY_FILE = "Solis_key.txt"
local ONBOARDING_FILE = "Solis_onboarding.json"

local function clamp(v, a, b)
  if v < a then return a elseif v > b then return b end
  return v
end
local function clamp01(v)
  if v < 0 then return 0 elseif v > 1 then return 1 end
  return v
end
local function lerp(a, b, t) return a + (b - a) * t end
local function easeOutCubic(t)
  t = clamp01(t)
  local u = 1 - t
  return 1 - u * u * u
end
local function approach(cur, target, k)
  if cur == target then return target end
  cur = cur + (target - cur) * k
  if math.abs(target - cur) < 0.002 then return target end
  return cur
end
local function firstLine(s)
  s = tostring(s or "")
  local line = s:match("^[^\r\n]*") or s
  if #line > 180 then line = line:sub(1, 177) .. "..." end
  return line
end
local function trim(s)
  s = tostring(s or "")
  local a = s:match("^%s*()")
  local b = s:match("()%s*$")
  if not a or not b or b <= a then return "" end
  return s:sub(a, b - 1)
end

local function indexKey(t, k) return t[k] end
local function setFieldStrict(o, k, v) o[k] = v end
local readXY
local function sameValue(a, b)
  if a == b then return true end
  if a == nil or b == nil then return false end
  if type(a) == "table" and type(b) == "table" then
    local ax, bx = a.X, b.X
    if type(ax) == "number" and type(bx) == "number" then
      if ax ~= bx or a.Y ~= b.Y then return false end
      return a.Z == b.Z
    end
    local ar, br = a.R, b.R
    if type(ar) == "number" and type(br) == "number" then
      return ar == br and a.G == b.G and a.B == b.B
    end
  end
  return false
end
local function newDrawingRaw(lib, kind) return lib.new(kind) end
local function connectSignal(sig, fn) return sig:Connect(fn) end
local function disconnectConn(c) c:Disconnect() end
local function getServiceMethod(self, name) return self:GetService(name) end
local function getMouseLocationMethod(self) return self:GetMouseLocation() end
local function isKeyDownMethod(self, kc) return self:IsKeyDown(kc) end
local function callDestroyOn(o) o:Destroy() end
local setRenderPropFn = nil
local function setRenderPropertyZ(o, v) setRenderPropFn(o, "ZIndex", v) end
local function debugTrace(err)
  if type(debug) == "table" and type(debug.traceback) == "function" then
    local ok, tb = pcall(debug.traceback, tostring(err))
    if ok and type(tb) == "string" then return tb end
  end
  return tostring(err)
end

local Color3Lib = Color3
local Vector2Lib = Vector2
local EnumLib = Enum
local DrawingLib = Drawing
local game_ = game
local workspace_ = workspace

local function rgb(r, g, b)
  r = math.floor(clamp(tonumber(r) or 0, 0, 255) + 0.5)
  g = math.floor(clamp(tonumber(g) or 0, 0, 255) + 0.5)
  b = math.floor(clamp(tonumber(b) or 0, 0, 255) + 0.5)
  if Color3Lib ~= nil and type(Color3Lib.fromRGB) == "function" then
    local ok, c = pcall(Color3Lib.fromRGB, r, g, b)
    if ok and c ~= nil then return c end
  end
  return { R = r / 255, G = g / 255, B = b / 255 }
end

local mixCache, mixCacheCount = {}, 0
local function mixColor(a, b, t)
  if a == nil then return b end
  if b == nil then return a end
  t = clamp01(t)
  local tq = math.floor(t * 1024 + 0.5)
  local byB = mixCache[a]
  local byT = byB ~= nil and byB[b] or nil
  local cached = byT ~= nil and byT[tq] or nil
  if cached ~= nil then return cached end
  local ar = tonumber(a.R) or 0
  local ag = tonumber(a.G) or 0
  local ab = tonumber(a.B) or 0
  local br = tonumber(b.R) or 0
  local bg = tonumber(b.G) or 0
  local bb = tonumber(b.B) or 0
  local r = ar + (br - ar) * t
  local g = ag + (bg - ag) * t
  local bl = ab + (bb - ab) * t
  local c = nil
  if Color3Lib ~= nil and type(Color3Lib.fromRGB) == "function" then
    local ok, res = pcall(Color3Lib.fromRGB, math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(bl * 255 + 0.5))
    if ok and res ~= nil then c = res end
  end
  if c == nil then c = { R = r, G = g, B = bl } end
  if mixCacheCount >= 1024 then
    mixCache = {}
    mixCacheCount = 0
    byB = nil
  end
  if byB == nil then byB = {}; mixCache[a] = byB end
  byT = byB[b]
  if byT == nil then byT = {}; byB[b] = byT end
  byT[tq] = c
  mixCacheCount += 1
  return c
end

local v2Cache, v2Count = {}, 0
local function v2(x, y)
  x = tonumber(x) or 0
  y = tonumber(y) or 0
  local xi = math.floor(x * 256 + 0.5)
  local yi = math.floor(y * 256 + 0.5)
  local key = (xi + 4194304) * 8388608 + (yi + 4194304)
  local cached = v2Cache[key]
  if cached ~= nil then return cached end
  local v = nil
  if Vector2Lib ~= nil and type(Vector2Lib.new) == "function" then
    local ok, r = pcall(Vector2Lib.new, x, y)
    if ok and r ~= nil then v = r end
  end
  if v == nil then v = { X = x, Y = y } end
  v2Count += 1
  if v2Count > 8000 then v2Cache = {}; v2Count = 0 end
  v2Cache[key] = v
  return v
end

local C = {
  BLACK = rgb(0, 0, 0),
  WHITE = rgb(255, 255, 255),
  BG = rgb(15, 15, 23),
  INK = rgb(9, 9, 14),
  BACKDROP = rgb(7, 7, 11),
  CARD = rgb(28, 28, 36),
  BG_CARD = rgb(24, 24, 32),
  CARD_HOVER = rgb(37, 37, 45),
  CARD_HI = rgb(44, 44, 54),
  INPUT = rgb(33, 33, 41),
  BORDER = rgb(52, 52, 63),
  BORDER_SOFT = rgb(40, 40, 48),
  ACCENT = rgb(244, 143, 184),
  ACCENT_LIGHT = rgb(246, 163, 197),
  ACCENT_DEEP = rgb(92, 46, 64),
  TEXT = rgb(239, 241, 248),
  TEXT_DIM = rgb(158, 163, 184),
  TEXT_MUTED = rgb(112, 118, 138),
  SUCCESS = rgb(72, 215, 132),
  DISCORD = rgb(88, 101, 242),
  DISCORD_LIGHT = rgb(116, 128, 255),
  DANGER = rgb(245, 96, 112),
  WARN = rgb(255, 200, 87),
  ON_ACCENT = rgb(10, 10, 15),
}
local LOGO_TILE = rgb(14, 15, 23)
local LOGO_TILE_SHEEN = mixColor(LOGO_TILE, C.WHITE, 0.05)
local LOGO_TILE_BORDER = mixColor(C.BORDER, C.ACCENT, 0.24)
local LOGO_PALETTE = { rgb(255, 182, 218), rgb(255, 228, 240) }
local LOGO_RLE = {
  {11,4,10,1,1},{9,5,11,1,1},{7,6,8,1,1},{6,7,7,1,1},{5,8,6,1,1},{5,9,7,1,1},{5,10,12,1,1},{5,11,14,1,1},
  {7,12,13,1,1},{10,13,6,1,1},{16,13,2,2,2},{18,13,2,2,1},{12,14,4,1,1},{11,15,4,1,1},{15,15,3,1,2},{18,15,1,2,1},
  {10,16,4,1,1},{14,16,4,1,2},{7,17,6,1,1},{13,17,4,1,2},{17,17,1,1,1},{4,18,7,1,1},{11,18,4,1,2},{15,18,1,1,1},
  {3,19,7,1,1},{10,19,2,1,2},{12,19,1,1,1},
}
local Z = {
  BACKDROP = 20, SHADOW = 40, BORDER = 42, BG = 44, ACCENT = 46, CARD = 50,
  CARD_BORDER = 51, ICON = 52, TEXT_DIM = 53, TEXT = 55, CLOSE = 56,
  BUTTON = 57, BUTTON_TEXT = 58, OVERLAY = 60,
}
local Z_OFFSET = 2000

local UI_SUBTITLE = "multi-game hub  \u{00B7}  v" .. VERSION
local UI_FOOTER = "solishub.xyz  \u{00B7}  discord.gg/kH4M6N4A96"
local UI_HINT = "license  \u{00B7}  v" .. VERSION
local UI_DIVIDER = "NO KEY YET?"
local UI_NOTE = "Free keys: join the Discord or open solishub.xyz/free"
local UI_BTN_DISCORD = "Join Discord"
local UI_BTN_WEBSITE = "Get Free Key"
local STATUS_DEFAULT = "Enter your license key to continue"

local EXEC_ALIASES = {
  setrenderproperty = { "setrenderproperty", "set_render_property" },
  getrenderproperty = { "getrenderproperty", "get_render_property" },
  readfile = { "readfile", "read_file" },
  isfile = { "isfile", "is_file" },
  writefile = { "writefile", "write_file" },
  getclipboard = { "getclipboard", "get_clipboard", "readclipboard", "getclipboardasync" },
  setclipboard = { "setclipboard", "set_clipboard", "toclipboard", "writeclipboard", "toClipboard" },
  loadstring = { "loadstring" },
  load = { "load" },
  Drawing = { "Drawing", "drawing" },
  identifyexecutor = { "identifyexecutor", "getexecutorname", "get_executor_name" },
  request = { "request", "http_request", "httpRequest", "httprequest", "HttpRequest" },
  HttpGet = { "HttpGet", "httpget", "HttpGetAsync", "http_get" },
}
local function loaderGenv()
  local fn = nil
  local okB, bare = pcall(function() return getgenv end)
  if okB and type(bare) == "function" then fn = bare end
  if fn == nil then
    local okG, gv = pcall(function() return _G.getgenv end)
    if okG and type(gv) == "function" then fn = gv end
  end
  if fn == nil then
    for _, name in ipairs({ "Xeno", "__Xeno", "syn", "fluxus", "krnl", "Krnl", "http", "shared" }) do
      local okH, h = pcall(function() return _G[name] end)
      if okH and type(h) == "table" then
        local okF, hf = pcall(function() return h.getgenv end)
        if okF and type(hf) == "function" then fn = hf; break end
      end
    end
  end
  if fn == nil then return nil end
  local ok, g = pcall(fn)
  if ok and type(g) == "table" then return g end
  return nil
end
local function envLookup(alias)
  local g = loaderGenv()
  local function tryTable(t)
    if type(t) ~= "table" then return nil end
    local ok, v = pcall(function() return t[alias] end)
    if ok and v ~= nil then return v end
    return nil
  end
  local okEnv, env = pcall(function() return getfenv(1) end)
  if okEnv then
    local vEnv = tryTable(env)
    if vEnv ~= nil then return vEnv end
  end
  local v = tryTable(g)
  if v ~= nil then return v end
  if g ~= nil then
    for _, k in ipairs({ "Xeno", "__Xeno", "syn", "fluxus", "krnl", "Krnl", "http", "shared" }) do
      local ok, h = pcall(function() return g[k] end)
      if ok then
        v = tryTable(h)
        if v ~= nil then return v end
        if type(h) == "table" then
          local ok2, sx = pcall(function() return h.__Xeno end)
          if ok2 then v = tryTable(sx); if v ~= nil then return v end end
        end
      end
    end
  end
  local globals = {}
  local function addGlobal(t) if type(t) == "table" then globals[#globals + 1] = t end end
  pcall(function() addGlobal(Xeno) end)
  pcall(function() addGlobal(__Xeno) end)
  pcall(function() addGlobal(syn) end)
  pcall(function() addGlobal(fluxus) end)
  pcall(function() addGlobal(krnl) end)
  pcall(function() addGlobal(Krnl) end)
  pcall(function() addGlobal(http) end)
  pcall(function() addGlobal(shared) end)
  for i = 1, #globals do
    v = tryTable(globals[i])
    if v ~= nil then return v end
  end
  local okG, gv = pcall(function() return _G[alias] end)
  if okG and gv ~= nil then return gv end
  return nil
end
local function execAny(name, bare)
  if bare ~= nil then return bare end
  local names = EXEC_ALIASES[name] or { name }
  for i = 1, #names do
    local v = envLookup(names[i])
    if v ~= nil then return v end
  end
  return nil
end
local function execFn(name, bare)
  if type(bare) == "function" then return bare end
  local v = execAny(name, nil)
  if type(v) == "function" then return v end
  return nil
end

local function removeRaw(o)
  if o == nil then return end
  pcall(setFieldStrict, o, "Visible", false)
  local okGet, rem = pcall(indexKey, o, "Remove")
  if okGet and type(rem) == "function" then
    if pcall(rem, o) then return end
  end
  pcall(callDestroyOn, o)
end

setRenderPropFn = execFn("setrenderproperty", setrenderproperty)
local getRenderPropFn = execFn("getrenderproperty", getrenderproperty)

local draw = {
  ok = false,
  rawIsOpacity = true,
  textBoundsOk = false,
  centerOk = false,
  zMode = {},
  pool = { Square = {}, Circle = {}, Line = {}, Text = {} },
  used = { Square = 0, Circle = 0, Line = 0, Text = 0 },
  bad = {},
  dead = {},
  cache = {},
  measure = {},
  writes = 0,
  skipped = 0,
}

local function probeDraw()
  draw.ok = false
  draw.rawIsOpacity = true
  draw.textBoundsOk = false
  draw.centerOk = false
  draw.zMode = {}
  draw.bad = {}
  draw.dead = {}
  draw.cache = {}
  draw.measure = {}
  if DrawingLib == nil or type(DrawingLib.new) ~= "function" then
    local resolved = execAny("Drawing", Drawing)
    if resolved ~= nil then DrawingLib = resolved end
  end
  if DrawingLib == nil or type(DrawingLib.new) ~= "function" then return end

  local storeAll = false
  local okT, probeT = pcall(newDrawingRaw, DrawingLib, "Text")
  if okT and probeT ~= nil then
    pcall(setFieldStrict, probeT, "TextSize", 13)
    pcall(setFieldStrict, probeT, "Size", 13)
    if pcall(setFieldStrict, probeT, "__solis_probe_unknown__", 918273) then
      local okU, backU = pcall(indexKey, probeT, "__solis_probe_unknown__")
      if okU and backU == 918273 then storeAll = true end
    end
    pcall(setFieldStrict, probeT, "Text", "SOLIS")
    local okB, b = pcall(indexKey, probeT, "TextBounds")
    if okB and b ~= nil then
      local bx, by = readXY(b)
      if type(bx) == "number" and type(by) == "number" and bx > 0 and by > 0 then
        draw.textBoundsOk = true
      end
    end
    pcall(setFieldStrict, probeT, "Center", true)
    local okC, bc = pcall(indexKey, probeT, "Center")
    draw.centerOk = okC and bc == true
    pcall(setFieldStrict, probeT, "Center", false)
    pcall(setFieldStrict, probeT, "Text", "")
    removeRaw(probeT)
  end

  local okS, probeS = pcall(newDrawingRaw, DrawingLib, "Square")
  if okS and probeS ~= nil then
    local okD, def = pcall(indexKey, probeS, "Transparency")
    if okD and def == 0 then
      draw.rawIsOpacity = false
    elseif okD and def == 1 then
      draw.rawIsOpacity = true
    else
      local okW = pcall(setFieldStrict, probeS, "Transparency", 0.25)
      local okB, backT = pcall(indexKey, probeS, "Transparency")
      if okW and okB and backT == 0.25 then draw.rawIsOpacity = false
      elseif okW and okB and backT == 0.75 then draw.rawIsOpacity = true
      else draw.rawIsOpacity = true end
    end
    removeRaw(probeS)
  end

  for _, kind in ipairs({ "Square", "Circle", "Line", "Text" }) do
    local mode = "none"
    local okK, probeZ = pcall(newDrawingRaw, DrawingLib, kind)
    if okK and probeZ ~= nil then
      local want = 37 + Z_OFFSET
      local okD2 = pcall(setFieldStrict, probeZ, "ZIndex", want)
      local okR, rv = pcall(indexKey, probeZ, "ZIndex")
      local directVerified = okD2 and okR and rv == want
      local srpOk, srpVerified = false, false
      if setRenderPropFn ~= nil then
        srpOk = pcall(setRenderPropertyZ, probeZ, want)
        if srpOk then
          if getRenderPropFn ~= nil then
            local okG, gv = pcall(getRenderPropFn, probeZ, "ZIndex")
            srpVerified = okG and gv == want
          else
            srpVerified = not okD2
          end
        end
      end
      if srpVerified then mode = "setrp"
      elseif directVerified then mode = "direct"
      elseif okD2 and srpOk then mode = "both"
      elseif srpOk then mode = "setrp"
      elseif okD2 then mode = "direct" end
      removeRaw(probeZ)
    end
    draw.zMode[kind] = mode
  end

  draw.ok = true
end

local function rawAlpha(alpha)
  alpha = clamp01(alpha or 0)
  if draw.rawIsOpacity then return alpha end
  return 1 - alpha
end

local TEXT_SIZE_PROPS = { "TextSize", "Size" }
local function safeSet(o, kind, key, value)
  if o == nil then return end
  local badK = draw.bad[kind]
  if badK == nil then badK = {}; draw.bad[kind] = badK end
  local cache = draw.cache[o]
  if cache == nil then cache = {}; draw.cache[o] = cache end
  if kind == "Text" and key == "TextSize" then
    local n = tonumber(value) or value
    for i = 1, 2 do
      local prop = TEXT_SIZE_PROPS[i]
      if not badK[prop] then
        local old = cache[prop]
        if old ~= nil and sameValue(old, n) then
          draw.skipped += 1
        else
          local ok = pcall(setFieldStrict, o, prop, n)
          if ok then
            cache[prop] = n
            draw.writes += 1
          else
            badK[prop] = true
          end
        end
      end
    end
    return
  end
  local mappedKey = key
  if mappedKey == "ZIndex" then value = (tonumber(value) or 0) + Z_OFFSET end
  if badK[mappedKey] then return end
  local old = cache[mappedKey]
  if old ~= nil and sameValue(old, value) then
    draw.skipped += 1
    return
  end
  if mappedKey == "ZIndex" then
    local mode = (draw.zMode and draw.zMode[kind]) or (if setRenderPropFn ~= nil then "setrp" else "direct")
    if mode == "none" then
      return
    elseif mode == "both" then
      local okD = pcall(setFieldStrict, o, "ZIndex", value)
      local okS = setRenderPropFn ~= nil and pcall(setRenderPropertyZ, o, value)
      if okD or okS then
        cache[mappedKey] = value
        draw.writes += 1
      else
        badK[mappedKey] = true
      end
      return
    elseif mode == "setrp" then
      if setRenderPropFn ~= nil then
        local ok2 = pcall(setRenderPropertyZ, o, value)
        if ok2 then
          cache[mappedKey] = value
          draw.writes += 1
        else
          badK[mappedKey] = true
        end
        return
      end
      mode = "direct"
    end
    local ok = pcall(setFieldStrict, o, "ZIndex", value)
    if ok then
      cache[mappedKey] = value
      draw.writes += 1
    elseif setRenderPropFn ~= nil then
      local ok2 = pcall(setRenderPropertyZ, o, value)
      if ok2 then
        cache[mappedKey] = value
        draw.writes += 1
      else
        badK[mappedKey] = true
      end
    else
      badK[mappedKey] = true
    end
    return
  end
  local ok = pcall(setFieldStrict, o, mappedKey, value)
  if ok then
    cache[mappedKey] = value
    draw.writes += 1
  else
    badK[mappedKey] = true
  end
end

local function nextObj(kind)
  if not draw.ok then return nil end
  if draw.dead[kind] then return nil end
  local n = draw.used[kind] + 1
  draw.used[kind] = n
  local bucket = draw.pool[kind]
  local o = bucket[n]
  if o == nil then
    local ok, raw = pcall(newDrawingRaw, DrawingLib, kind)
    if not ok or raw == nil then
      draw.dead[kind] = true
      return nil
    end
    bucket[n] = raw
    o = raw
    if kind == "Square" or kind == "Circle" then
      safeSet(o, kind, "Filled", true)
      safeSet(o, kind, "Thickness", 0)
    elseif kind == "Line" then
      safeSet(o, kind, "Thickness", 1)
    elseif kind == "Text" then
      safeSet(o, kind, "Center", false)
      safeSet(o, kind, "Outline", false)
      safeSet(o, kind, "Font", 0)
    end
  end
  safeSet(o, kind, "Visible", true)
  return o
end

local function resetFrame()
  draw.used.Square = 0
  draw.used.Circle = 0
  draw.used.Line = 0
  draw.used.Text = 0
end

local function hideUnused()
  for kind, bucket in pairs(draw.pool) do
    local used = draw.used[kind]
    for i = used + 1, #bucket do
      safeSet(bucket[i], kind, "Visible", false)
    end
  end
end

local function destroyAllDrawings()
  draw.used.Square = 0
  draw.used.Circle = 0
  draw.used.Line = 0
  draw.used.Text = 0
  for _, bucket in pairs(draw.pool) do
    for i = 1, #bucket do removeRaw(bucket[i]) end
    for i = #bucket, 1, -1 do bucket[i] = nil end
  end
  draw.cache = {}
  draw.measure = {}
  v2Cache = {}
  v2Count = 0
  mixCache = {}
  mixCacheCount = 0
end

local function pSquare(x, y, w, h, color, z, alpha)
  if w <= 0 or h <= 0 then return nil end
  local o = nextObj("Square")
  if o == nil then return nil end
  safeSet(o, "Square", "Position", v2(x, y))
  safeSet(o, "Square", "Size", v2(w, h))
  safeSet(o, "Square", "Color", color)
  safeSet(o, "Square", "Transparency", rawAlpha(alpha))
  safeSet(o, "Square", "ZIndex", z)
  return o
end

local function pCircle(x, y, r, color, z, alpha, filled, thickness)
  if r <= 0 then return nil end
  local o = nextObj("Circle")
  if o == nil then return nil end
  safeSet(o, "Circle", "Position", v2(x, y))
  safeSet(o, "Circle", "Radius", r)
  safeSet(o, "Circle", "Color", color)
  safeSet(o, "Circle", "Transparency", rawAlpha(alpha))
  safeSet(o, "Circle", "ZIndex", z)
  if filled == false then
    safeSet(o, "Circle", "Filled", false)
    safeSet(o, "Circle", "Thickness", math.max(0.8, thickness or 1.2))
  else
    safeSet(o, "Circle", "Filled", true)
    safeSet(o, "Circle", "Thickness", 0)
  end
  return o
end

local function pLine(x1, y1, x2, y2, color, z, thickness, alpha)
  local o = nextObj("Line")
  if o == nil then return nil end
  safeSet(o, "Line", "From", v2(x1, y1))
  safeSet(o, "Line", "To", v2(x2, y2))
  safeSet(o, "Line", "Color", color)
  safeSet(o, "Line", "Thickness", math.max(0.8, thickness or 1))
  safeSet(o, "Line", "Transparency", rawAlpha(alpha))
  safeSet(o, "Line", "ZIndex", z)
  return o
end

local function writeTextCore(o, str, size, color, z, alpha, center)
  str = tostring(str or "")
  local pxSize = math.max(9, math.floor((size or 12) + 0.5))
  safeSet(o, "Text", "Text", str)
  safeSet(o, "Text", "TextSize", pxSize)
  safeSet(o, "Text", "Color", color)
  safeSet(o, "Text", "Center", center == true)
  safeSet(o, "Text", "Outline", false)
  safeSet(o, "Text", "OutlineColor", color)
  safeSet(o, "Text", "Transparency", rawAlpha(alpha))
  safeSet(o, "Text", "ZIndex", z)
  return str, pxSize
end

local function textWidth(str, size)
  return #tostring(str or "") * size * 0.56
end

local function measureText(o, str, pxSize)
  str = tostring(str or "")
  local m = draw.measure[o]
  local same = m ~= nil and m.size == pxSize and m.str == str
  if same and (m.exact or not draw.textBoundsOk or (m.tries or 0) >= 2) then return m.w end
  local w, exact = nil, false
  if draw.textBoundsOk then
    local okB, b = pcall(indexKey, o, "TextBounds")
    if okB and b ~= nil then
      local bx = readXY(b)
      if type(bx) == "number" and bx > 0 then w = bx; exact = true end
    end
  end
  if w == nil then w = textWidth(str, pxSize) end
  local tries = 1
  if same then tries = (m.tries or 0) + 1 end
  if m ~= nil then
    m.size = pxSize
    m.str = str
    m.w = w
    m.exact = exact
    m.tries = exact and 0 or tries
  else
    draw.measure[o] = { size = pxSize, str = str, w = w, exact = exact, tries = exact and 0 or 1 }
  end
  return w
end

local function pText(x, y, str, size, color, z, alpha)
  local o = nextObj("Text")
  if o == nil then return nil end
  local s, pxSize = tostring(str or ""), math.max(9, math.floor((size or 12) + 0.5))
  safeSet(o, "Text", "Text", s)
  safeSet(o, "Text", "TextSize", pxSize)
  safeSet(o, "Text", "Color", color)
  safeSet(o, "Text", "Center", false)
  safeSet(o, "Text", "Outline", false)
  safeSet(o, "Text", "OutlineColor", color)
  safeSet(o, "Text", "Transparency", rawAlpha(alpha))
  safeSet(o, "Text", "ZIndex", z)
  safeSet(o, "Text", "Position", v2(x, y))
  return o
end

local function pTextCentered(cx, y, str, size, color, z, alpha)
  local o = nextObj("Text")
  if o == nil then return nil end
  if draw.centerOk then
    writeTextCore(o, str, size, color, z, alpha, true)
    safeSet(o, "Text", "Position", v2(cx, y))
    return o
  end
  local s, pxSize = writeTextCore(o, str, size, color, z, alpha, false)
  local w = measureText(o, s, pxSize)
  safeSet(o, "Text", "Position", v2(cx - w * 0.5, y))
  return o
end

local function textWidthOf(o, str, size)
  if o == nil then return textWidth(str, size) end
  local pxSize = math.max(9, math.floor((size or 12) + 0.5))
  return measureText(o, tostring(str or ""), pxSize)
end

local function roundRect(x, y, w, h, r, color, z, alpha, bg)
  if w <= 0 or h <= 0 then return end
  if alpha ~= nil and alpha > 0.001 and alpha < 0.999 then
    color = mixColor(bg or C.BACKDROP, color, alpha)
    alpha = 1
  end
  r = math.min(r or 0, w * 0.5, h * 0.5)
  if r <= 0.5 then
    pSquare(x, y, w, h, color, z, alpha)
    return
  end
  local semi = (alpha or 0) > 0.001 and (alpha or 0) < 0.999
  local ov = math.min(semi and 0.75 or 1.5, r * 0.5)
  if r * 2 >= h and w >= h then
    pSquare(x + r - ov, y, w - 2 * r + 2 * ov, h, color, z, alpha)
    pCircle(x + r, y + r, r, color, z, alpha, true)
    pCircle(x + w - r, y + r, r, color, z, alpha, true)
    return
  end
  if semi then
    pSquare(x, y + r - ov, r + ov, h - 2 * r + 2 * ov, color, z, alpha)
    pSquare(x + w - r - ov, y + r - ov, r + ov, h - 2 * r + 2 * ov, color, z, alpha)
    pSquare(x + r - ov, y, w - 2 * r + 2 * ov, r + ov, color, z, alpha)
    pSquare(x + r - ov, y + h - r - ov, w - 2 * r + 2 * ov, r + ov, color, z, alpha)
    pSquare(x + r - ov, y + r - ov, w - 2 * r + 2 * ov, h - 2 * r + 2 * ov, color, z, alpha)
  else
    pSquare(x, y + r - ov, w, h - 2 * r + 2 * ov, color, z, alpha)
    pSquare(x + r - ov, y, w - 2 * r + 2 * ov, r + ov, color, z, alpha)
    pSquare(x + r - ov, y + h - r - ov, w - 2 * r + 2 * ov, r + ov, color, z, alpha)
  end
  pCircle(x + r, y + r, r, color, z, alpha, true)
  pCircle(x + w - r, y + r, r, color, z, alpha, true)
  pCircle(x + r, y + h - r, r, color, z, alpha, true)
  pCircle(x + w - r, y + h - r, r, color, z, alpha, true)
end

local function drawPixelLogo(x, y, size, alpha, z)
  local cell = size / 24
  for i = 1, #LOGO_RLE do
    local e = LOGO_RLE[i]
    local x0 = math.floor(x + e[1] * cell + 0.5)
    local y0 = math.floor(y + e[2] * cell + 0.5)
    local x1 = math.floor(x + (e[1] + e[3]) * cell + 0.5)
    local y1 = math.floor(y + (e[2] + e[4]) * cell + 0.5)
    if x1 <= x0 then x1 = x0 + 1 end
    if y1 <= y0 then y1 = y0 + 1 end
    pSquare(x0 + 0.05, y0 + 0.05, (x1 - x0) + 0.1, (y1 - y0) + 0.1, LOGO_PALETTE[e[5]], z, alpha)
  end
end

local function drawLogo(x, y, size, alpha, z)
  local r = size * 0.24
  roundRect(x - 1.2, y - 1.2, size + 2.4, size + 2.4, r + 1.2, LOGO_TILE_BORDER, Z.BORDER, 0.95 * alpha)
  roundRect(x, y, size, size, r, LOGO_TILE, Z.BG, alpha)
  roundRect(x + size * 0.10, y + size * 0.05, size * 0.80, size * 0.14, r * 0.45, LOGO_TILE_SHEEN, Z.BG + 1, 0.60 * alpha)
  local pad = math.max(1.5, size * 0.055)
  drawPixelLogo(x + pad, y + pad, size - pad * 2, alpha, z)
end

local services = { UserInputService = nil, RunService = nil, GuiService = nil, Workspace = nil }
local function getService(name)
  if game_ ~= nil then
    local ok, svc = pcall(getServiceMethod, game_, name)
    if ok and svc ~= nil then return svc end
  end
  if name == "Workspace" and workspace_ ~= nil then return workspace_ end
  return nil
end
local function collectServices()
  services.UserInputService = getService("UserInputService")
  services.RunService = getService("RunService")
  services.GuiService = getService("GuiService")
  services.Workspace = workspace_ or getService("Workspace")
end

local function zeroRect(r) r.x = 0; r.y = 0; r.w = 0; r.h = 0 end
local function setRect(r, x, y, w, h) r.x = x; r.y = y; r.w = w; r.h = h end
local function inRect(px, py, r)
  return r ~= nil and r.w > 0 and r.h > 0 and px >= r.x and px <= r.x + r.w and py >= r.y and py <= r.y + r.h
end

local DEFAULT_KEY_STATUS = STATUS_DEFAULT
local G = {
  mode = "key",
  running = false, t = 0, clock = 0,
  keyInput = "", status = DEFAULT_KEY_STATUS, statusKind = "dim",
  busy = false, busyLabel = "Checking…",
  hoverClose = false, hoverActivate = false, hoverPaste = false,
  hoverDiscord = false, hoverWebsite = false,
  mouseX = 0, mouseY = 0,
  vw = 1920, vh = 1080, scale = 1,
  lx = 0, ly = 0, lw = 0, lh = 0,
  mouseSaved = false, origMouseBehavior = nil,
  lastError = nil, launchAttempts = 0,
  rects = {
    close = { x = 0, y = 0, w = 0, h = 0 },
    input = { x = 0, y = 0, w = 0, h = 0 },
    paste = { x = 0, y = 0, w = 0, h = 0 },
    activate = { x = 0, y = 0, w = 0, h = 0 },
    discord = { x = 0, y = 0, w = 0, h = 0 },
    website = { x = 0, y = 0, w = 0, h = 0 },
  },
}

local function readViewport(ws)
  if ws == nil then return nil, nil end
  local cam = ws.CurrentCamera
  if cam == nil then return nil, nil end
  local vs = cam.ViewportSize
  if vs == nil then return nil, nil end
  return vs.X, vs.Y
end
local function updateViewport()
  local vw, vh = 1920, 1080
  local ws = services.Workspace or workspace_
  if ws ~= nil then
    local ok, x, y = pcall(readViewport, ws)
    if ok and type(x) == "number" and type(y) == "number" and x >= 64 and y >= 64 then
      vw, vh = x, y
    end
  end
  G.vw = vw
  G.vh = vh
  G.scale = clamp(math.min(vw / 1280, vh / 720), 0.66, 1.3)
end

local BASE_W, BASE_H = 640, 430
local layoutW, layoutH, layoutScale = nil, nil, nil
local function computeLayout()
  local s = G.scale
  if layoutW == G.vw and layoutH == G.vh and layoutScale == s then return end
  layoutW, layoutH, layoutScale = G.vw, G.vh, s
  local lw, lh = BASE_W * s, BASE_H * s
  local lx = (G.vw - lw) * 0.5
  local ly = (G.vh - lh) * 0.5
  G.lx, G.ly, G.lw, G.lh = lx, ly, lw, lh
  local r = G.rects
  local closeSize = math.max(30 * s, 28)
  setRect(r.close, lx + lw - closeSize - 12 * s, ly + 10 * s, closeSize, closeSize)
  local pad = 28 * s
  local gap = 10 * s
  setRect(r.input, lx + pad, ly + 146 * s, lw - 2 * pad, 48 * s)
  local rowY, btnH = ly + 230 * s, 42 * s
  local actW, pasteW = 156 * s, 96 * s
  local actX = lx + lw - pad - actW
  setRect(r.activate, actX, rowY, actW, btnH)
  setRect(r.paste, actX - gap - pasteW, rowY, pasteW, btnH)
  local linkY, linkH = ly + 304 * s, 46 * s
  local linkW = (lw - 2 * pad - gap) / 2
  setRect(r.discord, lx + pad, linkY, linkW, linkH)
  setRect(r.website, lx + pad + linkW + gap, linkY, linkW, linkH)
end

readXY = function(v)
  if v == nil then return nil, nil end
  local okX, x = pcall(indexKey, v, "X")
  local okY, y = pcall(indexKey, v, "Y")
  if okX and okY and type(x) == "number" and type(y) == "number" then return x, y end
  return nil, nil
end

local function readMouseLocation(uis)
  local loc = getMouseLocationMethod(uis)
  if loc == nil then return nil, nil end
  return loc.X, loc.Y
end
local function updateMouse()
  local uis = services.UserInputService
  if uis == nil then return end
  local ok, x, y = pcall(readMouseLocation, uis)
  if ok and type(x) == "number" and type(y) == "number" then
    G.mouseX = x
    G.mouseY = y
  end
end

local mouseDefaultResolved, mouseDefaultBehavior = false, nil
local function defaultMouseBehavior()
  if mouseDefaultResolved then return mouseDefaultBehavior end
  mouseDefaultResolved = true
  if EnumLib == nil then return nil end
  local okM, mb = pcall(indexKey, EnumLib, "MouseBehavior")
  if okM and mb ~= nil then
    local okD, def = pcall(indexKey, mb, "Default")
    if okD then mouseDefaultBehavior = def end
  end
  return mouseDefaultBehavior
end

local function mouseUnlock()
  local uis = services.UserInputService
  if uis == nil then return end
  if not G.mouseSaved then
    local okO, cur = pcall(indexKey, uis, "MouseBehavior")
    if okO then G.origMouseBehavior = cur end
    G.mouseSaved = true
  end
  local def = defaultMouseBehavior()
  if def == nil then return end
  local okC, cur = pcall(indexKey, uis, "MouseBehavior")
  if okC and cur ~= def then
    pcall(setFieldStrict, uis, "MouseBehavior", def)
  end
end

local function mouseRestore()
  if not G.mouseSaved then return end
  local uis = services.UserInputService
  if uis ~= nil and G.origMouseBehavior ~= nil then
    pcall(setFieldStrict, uis, "MouseBehavior", G.origMouseBehavior)
  end
  G.mouseSaved = false
end

local function updateHover()
  G.hoverClose = inRect(G.mouseX, G.mouseY, G.rects.close)
  if G.busy then
    G.hoverActivate = false
    G.hoverPaste = false
    G.hoverDiscord = false
    G.hoverWebsite = false
    return
  end
  G.hoverActivate = inRect(G.mouseX, G.mouseY, G.rects.activate)
  G.hoverPaste = inRect(G.mouseX, G.mouseY, G.rects.paste)
  G.hoverDiscord = inRect(G.mouseX, G.mouseY, G.rects.discord)
  G.hoverWebsite = inRect(G.mouseX, G.mouseY, G.rects.website)
end

local DIGIT_KEY_CHARS = {
  Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
  Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
  KeypadZero = "0", KeypadOne = "1", KeypadTwo = "2", KeypadThree = "3", KeypadFour = "4",
  KeypadFive = "5", KeypadSix = "6", KeypadSeven = "7", KeypadEight = "8", KeypadNine = "9",
}
local PUNCT_KEY_CHARS = {
  Minus = "-", Period = ".", Slash = "/", Space = " ", Semicolon = ";",
  Comma = ",", Quote = "'", LeftBracket = "[", RightBracket = "]", BackSlash = "\\", Equal = "=",
}
local function keyNameToChar(name)
  if name == nil then return nil end
  if #name == 1 then
    local b = string.byte(name, 1)
    if (b >= 65 and b <= 90) or (b >= 97 and b <= 122) then return string.upper(name) end
    return nil
  end
  local d = DIGIT_KEY_CHARS[name]
  if d ~= nil then return d end
  return PUNCT_KEY_CHARS[name]
end

local function ctrlDown()
  local uis = services.UserInputService
  if uis == nil or EnumLib == nil then return false end
  local okK, kc = pcall(indexKey, EnumLib, "KeyCode")
  if not okK or type(kc) ~= "table" then return false end
  local okL, left = pcall(indexKey, kc, "LeftControl")
  if okL and left ~= nil then
    local ok, down = pcall(isKeyDownMethod, uis, left)
    if ok and down == true then return true end
  end
  local okR, right = pcall(indexKey, kc, "RightControl")
  if okR and right ~= nil then
    local ok, down = pcall(isKeyDownMethod, uis, right)
    if ok and down == true then return true end
  end
  return false
end

local function setStatus(msg, kind)
  G.status = tostring(msg or "")
  G.statusKind = kind or "dim"
end

local function appendKeyChar(ch)
  if ch == nil or G.busy then return end
  if #G.keyInput >= 80 then return end
  G.keyInput = G.keyInput .. ch
  if G.statusKind == "error" or G.statusKind == "warn" then
    setStatus(DEFAULT_KEY_STATUS, "dim")
  end
end

local function pasteClipboard()
  if G.busy then return end
  local getClipboard = execFn("getclipboard", getclipboard)
  if type(getClipboard) ~= "function" then
    setStatus("Clipboard unavailable", "warn")
    return
  end
  local ok, txt = pcall(getClipboard)
  if not ok or type(txt) ~= "string" then
    setStatus("Clipboard unavailable", "warn")
    return
  end
  local clean = (txt:gsub("%s+", ""))
  if #clean == 0 then
    setStatus("Clipboard empty", "warn")
    return
  end
  local room = 80 - #G.keyInput
  if room > 0 then
    if #clean > room then clean = clean:sub(1, room) end
    G.keyInput = G.keyInput .. clean
  end
  setStatus("Pasted from clipboard", "dim")
end

local function readProvidedKey()
  local okBare, rawBare = pcall(function() return script_key end)
  if okBare and type(rawBare) == "string" and trim(rawBare) ~= "" then return trim(rawBare) end
  local g = loaderGenv()
  if g ~= nil then
    for _, name in ipairs({ "script_key", "ScriptKey", "SOLIS_SCRIPT_KEY" }) do
      local ok, v = pcall(function() return g[name] end)
      if ok and type(v) == "string" and trim(v) ~= "" then return trim(v) end
    end
  end
  for _, name in ipairs({ "script_key", "ScriptKey", "SOLIS_SCRIPT_KEY" }) do
    local ok, v = pcall(function() return _G[name] end)
    if ok and type(v) == "string" and trim(v) ~= "" then return trim(v) end
  end
  return nil
end

local function readSavedKey()
  local rf = execFn("readfile", readfile)
  if type(rf) ~= "function" then return nil end
  local ok, data = pcall(rf, KEY_FILE)
  if not ok or type(data) ~= "string" then return nil end
  data = trim(data)
  if data == "" or #data > 128 then return nil end
  if data:find("[^%w%-%._/]") ~= nil then return nil end
  return data
end

local function saveKey(key)
  local wf = execFn("writefile", writefile)
  if type(wf) ~= "function" then return false end
  return pcall(wf, KEY_FILE, key)
end

local function seedKey(key)
  pcall(function() script_key = key end)
  local g = loaderGenv()
  if g ~= nil then pcall(function() g.script_key = key end) end
end

local function urlEncode(s)
  s = tostring(s or "")
  return (s:gsub("[^%w%-_%.~]", function(c)
    return string.format("%%%02X", string.byte(c))
  end))
end

local function fetchText(url)

  local req = execAny("request", nil)
  if type(req) == "function" then
    local ok, res = pcall(req, {
      Url = url,
      Method = "GET",
      Headers = { ["Accept"] = "application/json, text/plain, */*" },
    })
    if ok and type(res) == "table" then
      local status = tonumber(res.StatusCode or res.Status or res.status_code or res.status or 200) or 200
      local body = res.Body or res.body or res.body_text or ""
      if type(body) == "string" and #body > 0 and status >= 200 and status < 400 then return body end
    end
  end

  local fn = execFn("HttpGet", HttpGet)
  if type(fn) == "function" then
    local ok, body = pcall(fn, url)
    if ok and type(body) == "string" and #body > 0 then return body end
  end

  if game_ ~= nil then
    local ok, body = pcall(function() return game_:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
  end
  return nil
end

local function validateKeyRemote(key)
  local url = KEY_API .. "?key=" .. urlEncode(key)
  local body = fetchText(url)
  if body == nil then return "error" end
  if body:find('"ok"%s*:%s*true') ~= nil then return "valid" end
  if body:find('"ok"%s*:%s*false') ~= nil then
    local err = body:match('"error"%s*:%s*"([^"]+)"') or ""
    if err == "bad_key" or err == "not_found" then return "invalid" end
    return "error"
  end
  return "error"
end

local DISCORD_CODE = DISCORD_INVITE:match("discord%.gg/([%w]+)") or DISCORD_INVITE:match("invite/([%w]+)") or "kH4M6N4A96"
local DISCORD_DEEPLINK = "discord://-/invite/" .. DISCORD_CODE
local DISCORD_DEEPLINK_MOBILE = "discord://invite/" .. DISCORD_CODE
local DISCORD_INTENT = "intent://discord.com/invite/" .. DISCORD_CODE
  .. "#Intent;scheme=https;package=com.discord;S.browser_fallback_url=" .. urlEncode(DISCORD_INVITE) .. ";end"
local openUrlNames = { "openurl", "open_url", "openUrl", "OpenUrl", "launchurl", "launch_url", "launchUrl", "openlink", "open_link", "openLink", "openExternal", "open_external" }
local openBrowserNames = { "openbrowser", "open_browser", "openBrowser", "OpenBrowser", "openBrowserWindow", "open_browser_window" }

local function tryExecutorOpen(names, url)
  for i = 1, #names do
    local v = envLookup(names[i])
    if type(v) == "function" then
      local ok, ret = pcall(v, url)
      if ok and ret ~= false then return true end
    end
  end
  return false
end

local function tryDiscordRpc()
  local reqFn = execAny("request", nil)
  if type(reqFn) ~= "function" then return false end
  local seed = 0
  pcall(function() seed = math.floor(os.clock() * 1000000) end)
  local nonce = tostring(seed) .. tostring(math.random(100000, 999999))
  local body = '{"cmd":"INVITE_BROWSER","args":{"code":"' .. DISCORD_CODE .. '"},"nonce":"' .. nonce .. '"}'
  local ok, res = pcall(reqFn, {
    Url = "http://127.0.0.1:6463/rpc?v=1",
    Method = "POST",
    Headers = { ["Content-Type"] = "application/json", ["Origin"] = "https://discord.com" },
    Body = body,
  })
  if not ok or type(res) ~= "table" then return false end
  local status = res.StatusCode or res.Status or res.status_code or res.status
  local okBody = tostring(res.Body or res.body or "")
  if okBody:find("4011", 1, true) ~= nil then return false end
  return res.Success == true or tonumber(status) == 200
end

local function tryMessageBusOpen(url)
  local ok, done = pcall(function()
    local mbs = getService("MessageBusService")
    if mbs == nil then return false end
    local getId = mbs.GetMessageId
    if type(getId) ~= "function" then return false end
    local mid = getId(mbs, "Linking", "openURLRequest")
    if type(mid) ~= "string" or #mid == 0 then return false end
    local publish = mbs.Publish
    if type(publish) ~= "function" then return false end
    publish(mbs, mid, { url = url })
    return true
  end)
  return ok and done == true
end

local function tryLinkingOpen(url)
  local okSvc, svc = pcall(getService, "LinkingService")
  if not okSvc or svc == nil then return false end
  local okCall, ret = pcall(function()
    local fn = svc.OpenUrl
    if type(fn) ~= "function" then return false end
    return fn(svc, url)
  end)
  return okCall and ret == true
end

local function tryShellOpen(url)
  local opened = false
  local esc = string.gsub(url, '"', '\\"')
  local okOs, oslib = pcall(function() return os end)
  if okOs and type(oslib) == "table" and type(oslib.execute) == "function" then
    local okExec, ret = pcall(oslib.execute, 'start "" "' .. esc .. '"')
    if okExec and ret ~= false then opened = true end
  end
  if not opened then
    local okIo, iolib = pcall(function() return io end)
    if okIo and type(iolib) == "table" and type(iolib.popen) == "function" then
      pcall(function()
        local h = iolib.popen('start "" "' .. esc .. '"', "r")
        if h ~= nil then
          opened = true
          pcall(function() h:close() end)
        end
      end)
    end
  end
  return opened
end

local function tryBrowserOpen(url)
  local opened = false
  local okGui, gui = pcall(getService, "GuiService")
  if okGui and gui ~= nil then
    local okCall, ret = pcall(function()
      local fn = gui.OpenBrowserWindow
      if type(fn) ~= "function" then return false end
      return fn(gui, url)
    end)
    if okCall and ret ~= false then opened = true end
  end
  if tryExecutorOpen(openBrowserNames, url) then opened = true end
  return opened
end

local function discordOpenTarget()
  local okSvc, uis = pcall(getService, "UserInputService")
  if okSvc and uis ~= nil then
    local okT, touch = pcall(function() return uis.TouchEnabled end)
    local okK, kb = pcall(function() return uis.KeyboardEnabled end)
    if okT and touch == true and not (okK and kb == true) then
      return DISCORD_DEEPLINK_MOBILE, true
    end
  end
  return DISCORD_DEEPLINK, false
end

local function openDiscordInviteApp()
  local appLink, mobile = discordOpenTarget()
  if mobile then
    if tryExecutorOpen(openUrlNames, appLink) then return true end
    if tryExecutorOpen(openUrlNames, DISCORD_INTENT) then return true end
    if tryLinkingOpen(appLink) then return true end
    if tryShellOpen(appLink) then return true end
    if tryBrowserOpen(DISCORD_INVITE) then return true end
    if tryExecutorOpen(openUrlNames, DISCORD_INVITE) then return true end
    return false
  end
  if tryDiscordRpc() then return true end
  if tryMessageBusOpen(appLink) then return true end
  if tryLinkingOpen(appLink) then return true end
  if tryShellOpen(appLink) then return true end
  if tryExecutorOpen(openUrlNames, appLink) then return true end
  if tryBrowserOpen(DISCORD_INVITE) then return true end
  if tryExecutorOpen(openUrlNames, DISCORD_INVITE) then return true end
  return false
end

local function copyText(text)
  local sc = execFn("setclipboard", setclipboard)
  if type(sc) ~= "function" then return false end
  local ok, ret = pcall(sc, text)
  return ok and ret ~= false
end

local function openWebsiteUrl()
  local copied = copyText(WEBSITE_URL)
  if tryExecutorOpen(openUrlNames, WEBSITE_URL) then return true, copied end
  if tryBrowserOpen(WEBSITE_URL) then return true, copied end
  if tryLinkingOpen(WEBSITE_URL) then return true, copied end
  if tryShellOpen(WEBSITE_URL) then return true, copied end
  return false, copied
end

local function drawCard(x, y, w, h, s, alpha, pulse, clock)
  local r = 18 * s
  local ck = clock or 0
  roundRect(x + 1 * s, y + 10 * s, w, h, r, C.BLACK, Z.SHADOW, 0.34 * alpha)
  roundRect(x - 1 * s, y - 1 * s, w + 2 * s, h + 2 * s, r + 1 * s, mixColor(C.BORDER, C.ACCENT, 0.06 + 0.05 * pulse), Z.BORDER, 0.95 * alpha)
  roundRect(x, y, w, h, r, C.BG_CARD, Z.BG, alpha)
  roundRect(x + 22 * s, y + 1.2 * s, w - 44 * s, 1 * s, 0.5 * s, C.BORDER_SOFT, Z.BG + 1, 0.55 * alpha)
  local notchIn = 0.5 + 0.5 * math.sin(ck * 1.5)
  roundRect(x + 24 * s, y - 0.4 * s, (34 + 8 * notchIn) * s, 2.4 * s, 1.2 * s, C.ACCENT, Z.ACCENT, 0.85 * alpha)
end

local function drawCloseX(alpha, hover)
  local s = G.scale
  local cr = G.rects.close
  local x, y, w, h = cr.x, cr.y, cr.w, cr.h
  if hover then
    roundRect(x - 1.5 * s, y - 1.5 * s, w + 3 * s, h + 3 * s, 10 * s, C.ACCENT, Z.CLOSE - 1, 0.55 * alpha)
    roundRect(x, y, w, h, 8 * s, C.CARD_HOVER, Z.CLOSE, 0.95 * alpha)
  else
    roundRect(x, y, w, h, 8 * s, C.CARD, Z.CLOSE, 0.42 * alpha)
  end
  local cx, cy = x + w * 0.5, y + h * 0.5
  local d = 4.4 * s
  local col = hover and C.TEXT or C.TEXT_DIM
  pLine(cx - d, cy - d, cx + d, cy + d, col, Z.CLOSE + 2, 1.6 * s, alpha)
  pLine(cx + d, cy - d, cx - d, cy + d, col, Z.CLOSE + 2, 1.6 * s, alpha)
end

local function drawButton(rect, label, primary, hover, s, alpha, disabled)
  local x, y, w, h = rect.x, rect.y, rect.w, rect.h
  local rad = 10 * s
  local a = disabled and (alpha * 0.55) or alpha
  if primary then
    local fill = hover and C.ACCENT_LIGHT or C.ACCENT
    roundRect(x, y, w, h, rad, fill, Z.BUTTON, a)
    pTextCentered(x + w * 0.5, y + (h - 13 * s) * 0.5 - 1.5 * s, label, 13 * s, C.ON_ACCENT, Z.BUTTON_TEXT, a)
  else
    roundRect(x, y, w, h, rad, hover and C.BORDER or C.BORDER_SOFT, Z.BUTTON, a)
    roundRect(x + 1.2 * s, y + 1.2 * s, w - 2.4 * s, h - 2.4 * s, rad - 1.2 * s, hover and C.CARD_HOVER or C.CARD, Z.BUTTON + 1, a)
    local tcol = hover and C.TEXT or C.TEXT_DIM
    pTextCentered(x + w * 0.5, y + (h - 13 * s) * 0.5 - 1.5 * s, label, 13 * s, tcol, Z.BUTTON_TEXT, a)
  end
end

local function drawLinkButton(rect, label, style, hover, s, alpha, disabled)
  local x, y, w, h = rect.x, rect.y, rect.w, rect.h
  local rad = 11 * s
  local a = disabled and (alpha * 0.55) or alpha
  if style == "discord" then
    if hover then
      roundRect(x - 1.5 * s, y - 1.5 * s, w + 3 * s, h + 3 * s, rad + 1.5 * s, C.DISCORD_LIGHT, Z.BUTTON - 1, 0.35 * a)
    end
    roundRect(x, y, w, h, rad, hover and C.DISCORD_LIGHT or C.DISCORD, Z.BUTTON, a)

    local gx, gy = x + 22 * s, y + h * 0.5
    pCircle(gx, gy, 7.5 * s, C.WHITE, Z.BUTTON + 1, 0.92 * a, true)
    pSquare(gx - 5.5 * s, gy + 4 * s, 5 * s, 5 * s, mixColor(C.DISCORD, C.WHITE, 0.9), Z.BUTTON + 1, a)
    pCircle(gx - 2.5 * s, gy, 1.1 * s, C.DISCORD, Z.BUTTON + 2, a, true)
    pCircle(gx, gy, 1.1 * s, C.DISCORD, Z.BUTTON + 2, a, true)
    pCircle(gx + 2.5 * s, gy, 1.1 * s, C.DISCORD, Z.BUTTON + 2, a, true)
    pTextCentered(x + w * 0.5 + 10 * s, y + (h - 13.5 * s) * 0.5 - 1.5 * s, label, 13.5 * s, C.WHITE, Z.BUTTON + 3, a)
  else
    roundRect(x, y, w, h, rad, hover and C.ACCENT or mixColor(C.BORDER, C.ACCENT, 0.55), Z.BUTTON, a)
    roundRect(x + 1.2 * s, y + 1.2 * s, w - 2.4 * s, h - 2.4 * s, rad - 1.2 * s, hover and C.CARD_HOVER or C.CARD, Z.BUTTON + 1, a)

    local kx, ky = x + 22 * s, y + h * 0.5
    pCircle(kx, ky - 1 * s, 4.2 * s, C.ACCENT_LIGHT, Z.BUTTON + 2, a, false, 1.6 * s)
    pLine(kx + 3.4 * s, ky + 2 * s, kx + 9 * s, ky + 7.6 * s, C.ACCENT_LIGHT, Z.BUTTON + 2, 1.6 * s, a)
    pLine(kx + 6.8 * s, ky + 5.4 * s, kx + 8.8 * s, ky + 3.4 * s, C.ACCENT_LIGHT, Z.BUTTON + 2, 1.4 * s, a)
    pTextCentered(x + w * 0.5 + 10 * s, y + (h - 13.5 * s) * 0.5 - 1.5 * s, label, 13.5 * s, C.ACCENT_LIGHT, Z.BUTTON + 3, a)
  end
end

local renderFrame
renderFrame = function()
  if not draw.ok then return end
  resetFrame()
  local s = G.scale
  local x, y, w, h = G.lx, G.ly, G.lw, G.lh
  local alpha = 1
  local pulse = 0.5 + 0.5 * math.sin(G.clock * 4.0)

  pSquare(0, 0, G.vw, G.vh, C.BACKDROP, Z.BACKDROP, alpha)
  drawCard(x, y, w, h, s, alpha, pulse, G.clock)

  drawLogo(x + 28 * s, y + 20 * s, 44 * s, alpha, Z.ICON + 1)
  pText(x + 84 * s, y + 23 * s, "SOLIS", 19 * s, C.TEXT, Z.TEXT, alpha)
  pText(x + 84 * s, y + 46 * s, UI_SUBTITLE, 10.5 * s, C.TEXT_DIM, Z.TEXT_DIM, alpha)
  drawCloseX(alpha, G.hoverClose)

  pText(x + 28 * s, y + 82 * s, "License required", 25 * s, C.TEXT, Z.TEXT, alpha)
  pText(x + 28 * s, y + 116 * s, "Paste your key to continue  -  or grab a free one below.", 12.5 * s, C.TEXT_DIM, Z.TEXT, alpha)

  local ir = G.rects.input
  local ix, iy, iw, ih = ir.x, ir.y, ir.w, ir.h
  roundRect(ix - 1.5 * s, iy - 1.5 * s, iw + 3 * s, ih + 3 * s, 11 * s, C.ACCENT_DEEP, Z.CARD + 1, (0.55 + 0.3 * pulse) * alpha)
  roundRect(ix, iy, iw, ih, 10 * s, mixColor(C.BORDER, C.ACCENT, 0.65), Z.CARD + 2, alpha)
  roundRect(ix + 1.5 * s, iy + 1.5 * s, iw - 3 * s, ih - 3 * s, 8.5 * s, C.BG, Z.CARD + 3, alpha)
  if #G.keyInput == 0 then
    pText(ix + 14 * s, iy + (ih - 14 * s) * 0.5 - 1 * s, "Paste or type your key…", 14 * s, C.TEXT_MUTED, Z.TEXT, alpha)
  else
    local shown = G.keyInput
    if #shown > 40 then shown = shown:sub(#shown - 39) end
    local shownObj = pText(ix + 14 * s, iy + (ih - 15 * s) * 0.5 - 1 * s, shown, 15 * s, C.TEXT, Z.TEXT, alpha)
    if not G.busy and (G.clock * 2) % 1 < 0.55 then
      local cx = ix + 14 * s + textWidthOf(shownObj, shown, 15 * s) + 2 * s
      roundRect(cx, iy + 13 * s, 1.8 * s, ih - 26 * s, 0.9 * s, C.ACCENT, Z.TEXT, alpha)
    end
  end

  local scol = C.TEXT_DIM
  if G.statusKind == "error" then scol = C.DANGER
  elseif G.statusKind == "ok" then scol = C.SUCCESS
  elseif G.statusKind == "warn" then scol = C.WARN
  elseif G.statusKind == "dim" then scol = C.TEXT_DIM end
  pCircle(ix + 4 * s, iy + ih + 14 * s, 2.6 * s, scol, Z.TEXT, 0.9 * alpha, true)
  pText(ix + 12 * s, iy + ih + 7 * s, G.status or "", 12 * s, scol, Z.TEXT, alpha)

  drawButton(G.rects.paste, "Paste", false, G.hoverPaste, s, alpha, G.busy)
  drawButton(G.rects.activate, G.busy and G.busyLabel or "Activate", true, G.hoverActivate, s, alpha, G.busy)

  local divY = y + 290 * s
  local pad = 28 * s
  local midX = x + w * 0.5
  pLine(x + pad, divY, midX - 46 * s, divY, C.BORDER_SOFT, Z.TEXT_DIM, 1 * s, 0.85 * alpha)
  pLine(midX + 46 * s, divY, x + w - pad, divY, C.BORDER_SOFT, Z.TEXT_DIM, 1 * s, 0.85 * alpha)
  pTextCentered(midX, divY - 6 * s, UI_DIVIDER, 10 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha)

  drawLinkButton(G.rects.discord, UI_BTN_DISCORD, "discord", G.hoverDiscord, s, alpha, G.busy)
  drawLinkButton(G.rects.website, UI_BTN_WEBSITE, "website", G.hoverWebsite, s, alpha, G.busy)

  pTextCentered(midX, y + 362 * s, UI_NOTE, 10.5 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha)
  pTextCentered(midX, y + h - 26 * s, UI_FOOTER, 10 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha)
  hideUnused()
end

local function clickDiscord()
  if G.busy then return end
  local opened = openDiscordInviteApp()
  local copied = copyText(DISCORD_INVITE)
  if opened then
    setStatus("Opening Discord  -  invite copied: " .. DISCORD_INVITE, "ok")
  elseif copied then
    setStatus("Discord invite copied  -  paste it in your browser to join", "ok")
  else
    setStatus("Join the community: " .. DISCORD_INVITE, "dim")
  end
end

local function clickWebsite()
  if G.busy then return end
  local opened, copied = openWebsiteUrl()
  if opened then
    setStatus("Opening solishub.xyz/free  -  link copied", "ok")
  elseif copied then
    setStatus("Link copied  -  open solishub.xyz/free in your browser", "ok")
  else
    setStatus("Get a free key at solishub.xyz/free", "dim")
  end
end

local function prepareMainLoader()
  local src = nil
  local firstErr = nil
  local urls = { MAIN_LOADER_URL }
  if type(FALLBACK_LOADER_URL) == "string" and FALLBACK_LOADER_URL ~= "" and FALLBACK_LOADER_URL ~= MAIN_LOADER_URL then
    urls[2] = FALLBACK_LOADER_URL
  end
  for i = 1, #urls do
    local ok, body = pcall(fetchText, urls[i])
    if ok and type(body) == "string" and #body > 0 then
      src = body
      break
    end
    firstErr = ok and "empty response" or tostring(body)
  end
  if src == nil then
    return nil, "Couldn't load SOLIS  -  check your connection & try again"
  end
  local ls = execFn("loadstring", loadstring) or execFn("load", load)
  if type(ls) ~= "function" then
    return nil, "Couldn't load SOLIS  -  loadstring unavailable"
  end
  local okC, chunk, cerr = pcall(ls, src, "=SolisAdvertMain")
  if not okC or type(chunk) ~= "function" then
    return nil, "Couldn't load SOLIS: " .. firstLine(chunk or cerr or "compile error")
  end
  return chunk
end

local loopConn, loopKind, inputConns = nil, nil, {}
local cleanupGate, enterGate, stepFrame
local activeTouch, usingTouch = nil, false
local handleKey, handlePointerClick

local function stopLoop()
  if loopConn ~= nil then
    pcall(disconnectConn, loopConn)
    loopConn = nil
  end
  loopKind = nil
end
local function startLoop()
  if loopConn ~= nil or not G.running then return end
  local rs = services.RunService
  if rs == nil then return end
  local sigR = pcall(indexKey, rs, "RenderStepped")
  local sigRT = select(2, pcall(indexKey, rs, "RenderStepped"))
  if sigR and type(sigRT) == "table" then
    local ok, conn = pcall(connectSignal, sigRT, function(dt) stepFrame(dt) end)
    if ok and conn ~= nil then loopConn = conn; loopKind = "RenderStepped"; return end
  end
  local sigH = select(2, pcall(indexKey, rs, "Heartbeat"))
  if type(sigH) == "table" then
    local ok, conn = pcall(connectSignal, sigH, function(dt) stepFrame(dt) end)
    if ok and conn ~= nil then loopConn = conn; loopKind = "Heartbeat" end
  end
end

local function stepLogic(dt)
  G.clock = G.clock + dt
  G.t = G.t + dt
  if G.clock >= (G.viewportCheckAt or 0) then
    updateViewport()
    G.viewportCheckAt = G.clock + 0.25
  end
  if not usingTouch then updateMouse() end
  computeLayout()
  updateHover()
  mouseUnlock()
end

stepFrame = function(dt)
  if not G.running then return end
  dt = clamp(tonumber(dt) or (1 / 60), 0.0005, 0.15)
  local ok, err = xpcall(stepLogic, debugTrace, dt)
  if not ok then G.lastError = tostring(err) end
  local ok2, err2 = xpcall(renderFrame, debugTrace)
  if not ok2 then G.lastError = tostring(err2) end
end

local function handleInputBeganInner(input)
  if EnumLib == nil then return end
  local uit = select(2, pcall(indexKey, input, "UserInputType"))
  local ui = select(2, pcall(indexKey, EnumLib, "UserInputType"))
  if type(ui) ~= "table" then return end
  local touchT = select(2, pcall(indexKey, ui, "Touch"))
  local mouseT = select(2, pcall(indexKey, ui, "MouseButton1"))
  local keyT = select(2, pcall(indexKey, ui, "Keyboard"))
  if uit == touchT then
    if activeTouch == nil then
      activeTouch = input
      usingTouch = true
      local x, y = readXY(select(2, pcall(indexKey, input, "Position")))
      if x ~= nil then
        G.mouseX, G.mouseY = x, y
        updateHover()
        handlePointerClick(G.mouseX, G.mouseY)
      end
    end
  elseif uit == mouseT then
    updateMouse()
    handlePointerClick(G.mouseX, G.mouseY)
  elseif uit == keyT then
    local kc = select(2, pcall(indexKey, input, "KeyCode"))
    local name = type(kc) == "table" and select(2, pcall(indexKey, kc, "Name")) or nil
    if type(name) == "string" then handleKey(name) end
  end
end

local function onInputBegan(input, gameProcessed)
  if not G.running or input == nil or gameProcessed == true then return end
  local ok, err = pcall(handleInputBeganInner, input)
  if not ok then G.lastError = tostring(err) end
end

local function handleInputChangedInner(input, gameProcessed)
  if gameProcessed == true then return end
  local uit = select(2, pcall(indexKey, input, "UserInputType"))
  local ui = EnumLib ~= nil and select(2, pcall(indexKey, EnumLib, "UserInputType")) or nil
  if type(ui) ~= "table" then return end
  local mouseMoveT = select(2, pcall(indexKey, ui, "MouseMovement"))
  local touchT = select(2, pcall(indexKey, ui, "Touch"))
  if uit == mouseMoveT and not usingTouch then
    updateMouse()
  elseif uit == touchT then
    if activeTouch == nil or input == activeTouch then
      activeTouch = activeTouch or input
      usingTouch = true
      local x, y = readXY(select(2, pcall(indexKey, input, "Position")))
      if x ~= nil then G.mouseX, G.mouseY = x, y end
    elseif activeTouch ~= nil then
      local ax, ay = readXY(select(2, pcall(indexKey, activeTouch, "Position")))
      local x, y = readXY(select(2, pcall(indexKey, input, "Position")))
      if x ~= nil and ax ~= nil and math.abs(x - ax) <= 2 and math.abs(y - ay) <= 2 then
        activeTouch = input
        usingTouch = true
        G.mouseX, G.mouseY = x, y
      end
    end
  end
end

local function onInputChanged(input, gameProcessed)
  if not G.running or input == nil then return end
  local ok, err = pcall(handleInputChangedInner, input, gameProcessed)
  if not ok then G.lastError = tostring(err) end
end

local function handleInputEndedInner(input)
  local uit = select(2, pcall(indexKey, input, "UserInputType"))
  local ui = EnumLib ~= nil and select(2, pcall(indexKey, EnumLib, "UserInputType")) or nil
  if type(ui) ~= "table" then return end
  local touchT = select(2, pcall(indexKey, ui, "Touch"))
  if uit == touchT then
    if activeTouch == nil or input == activeTouch then
      activeTouch = nil
      usingTouch = false
    elseif activeTouch ~= nil then
      local ax, ay = readXY(select(2, pcall(indexKey, activeTouch, "Position")))
      local x, y = readXY(select(2, pcall(indexKey, input, "Position")))
      if x ~= nil and ax ~= nil and math.abs(x - ax) <= 2 and math.abs(y - ay) <= 2 then
        activeTouch = nil
        usingTouch = false
      end
    end
  end
end

local function onInputEnded(input, gameProcessed)
  if not G.running or input == nil then return end
  local ok, err = pcall(handleInputEndedInner, input)
  if not ok then G.lastError = tostring(err) end
end

local function connectInputs()
  if #inputConns > 0 then return end
  local uis = services.UserInputService
  if uis == nil then return end
  local sigB = select(2, pcall(indexKey, uis, "InputBegan"))
  if type(sigB) == "table" then
    local ok, conn = pcall(connectSignal, sigB, onInputBegan)
    if ok and conn ~= nil then inputConns[#inputConns + 1] = conn end
  end
  local sigC = select(2, pcall(indexKey, uis, "InputChanged"))
  if type(sigC) == "table" then
    local ok, conn = pcall(connectSignal, sigC, onInputChanged)
    if ok and conn ~= nil then inputConns[#inputConns + 1] = conn end
  end
  local sigE = select(2, pcall(indexKey, uis, "InputEnded"))
  if type(sigE) == "table" then
    local ok, conn = pcall(connectSignal, sigE, onInputEnded)
    if ok and conn ~= nil then inputConns[#inputConns + 1] = conn end
  end
end

local function disconnectInputs()
  for i = 1, #inputConns do pcall(disconnectConn, inputConns[i]) end
  for i = #inputConns, 1, -1 do inputConns[i] = nil end
  activeTouch = nil
  usingTouch = false
end

local api = {
  version = VERSION,
  validate = validateKeyRemote,
  KEY_FILE = KEY_FILE,
  WEBSITE_URL = WEBSITE_URL,
  DISCORD_INVITE = DISCORD_INVITE,
}
api.getState = function() return G end
api.setKey = function(k) G.keyInput = trim(k); return api end
api.getInput = function() return G.keyInput end

local function exposeHandle()
  local g = loaderGenv()
  if g ~= nil then pcall(function() g.SolisAdvert = api end) end
end
local function unexposeHandle()
  local g = loaderGenv()
  if g ~= nil then
    local ok, cur = pcall(function() return g.SolisAdvert end)
    if ok and cur == api then pcall(function() g.SolisAdvert = nil end) end
  end
end

local function setBusy(label)
  G.busy = label ~= nil
  G.busyLabel = label or "Checking…"
end

cleanupGate = function()
  G.running = false
  stopLoop()
  disconnectInputs()
  destroyAllDrawings()
  mouseRestore()
  unexposeHandle()
  G.mode = "closed"
end

enterGate = function(statusMsg, kind)
  probeDraw()
  collectServices()
  updateViewport()
  layoutW, layoutH, layoutScale = nil, nil, nil
  computeLayout()
  G.mode = "key"
  G.running = true
  G.t = 0
  G.viewportCheckAt = 0
  G.mouseSaved = false
  G.origMouseBehavior = nil
  G.keyInput = ""
  setBusy(nil)
  setStatus(statusMsg or DEFAULT_KEY_STATUS, kind or "dim")
  updateMouse()
  updateHover()
  connectInputs()
  startLoop()
  exposeHandle()
  local ok, err = xpcall(renderFrame, debugTrace)
  if not ok then G.lastError = tostring(err) end
end

local function finishWithChunk(chunk, key)
  saveKey(key)
  seedKey(key)
  if G.running then cleanupGate() end
  G.mode = "launching"
  local ok, err = xpcall(chunk, debugTrace)
  if ok then
    G.mode = "launched"
    G.launchAttempts = G.launchAttempts + 1
    G.lastError = nil
    return true
  end
  G.lastError = firstLine(err)
  enterGate("Launch failed: " .. firstLine(err), "error")
  return false
end

local function submitKey()
  if G.busy or G.mode ~= "key" or not G.running then return end
  local key = trim(G.keyInput)
  if key == "" then
    setStatus("Enter a license key", "warn")
    renderFrame()
    return
  end
  if #key < 4 then
    setStatus("Invalid or expired key  -  get a free key below", "error")
    renderFrame()
    return
  end
  setBusy("Checking…")
  setStatus("Checking key…", "dim")
  renderFrame()
  local verdict = "error"
  local okV, res = pcall(validateKeyRemote, key)
  if okV and type(res) == "string" then verdict = res end
  if verdict == "invalid" then
    setBusy(nil)
    setStatus("Invalid or expired key  -  get a free key below", "error")
    renderFrame()
    return
  end
  if verdict == "valid" then
    setStatus("Key accepted  -  loading SOLIS…", "ok")
  else
    setStatus("Couldn't reach the key server  -  loading SOLIS…", "ok")
  end
  setBusy("Loading…")
  renderFrame()
  local chunk, err = prepareMainLoader()
  if chunk == nil then
    setBusy(nil)
    setStatus(err or "Couldn't load SOLIS  -  try again", "error")
    renderFrame()
    return
  end
  finishWithChunk(chunk, key)
end

api.submit = function() submitKey() end
api.launch = function() submitKey() end

local function closeGate()
  if G.mode == "closed" then return end
  cleanupGate()
end
api.close = function() closeGate() end

handleKey = function(name)
  if name == nil then return end
  if name == "Escape" or name == "RightShift" then
    closeGate()
    return
  end
  if G.mode ~= "key" then return end
  if name == "Backspace" then
    if not G.busy and #G.keyInput > 0 then
      G.keyInput = G.keyInput:sub(1, #G.keyInput - 1)
      if #G.keyInput == 0 then setStatus(DEFAULT_KEY_STATUS, "dim") end
    end
  elseif name == "Return" or name == "KeypadEnter" then
    submitKey()
  elseif name == "V" and ctrlDown() then
    pasteClipboard()
  else
    appendKeyChar(keyNameToChar(name))
  end
end

handlePointerClick = function(px, py)
  if not G.running or G.mode == "closed" or G.mode == "launched" then return end
  if inRect(px, py, G.rects.close) then closeGate(); return end
  if G.mode ~= "key" or G.busy then return end
  if inRect(px, py, G.rects.activate) then submitKey()
  elseif inRect(px, py, G.rects.paste) then pasteClipboard()
  elseif inRect(px, py, G.rects.discord) then clickDiscord()
  elseif inRect(px, py, G.rects.website) then clickWebsite()
  end
end

local function start()
  probeDraw()
  collectServices()
  updateViewport()
  local bootMsg, bootKind = nil, "dim"

  local provided = readProvidedKey()
  if provided ~= nil then
    pcall(seedKey, provided)
    local chunk, err = prepareMainLoader()
    if chunk ~= nil then
      pcall(saveKey, provided)
      G.mode = "launching"
      local ok, runErr = xpcall(chunk, debugTrace)
      if ok then
        G.mode = "launched"
        G.launchAttempts = 1
        return api
      end
      bootMsg = "Launch failed: " .. firstLine(runErr)
      bootKind = "error"
    else
      bootMsg = err or "Couldn't load SOLIS  -  check your connection & try again"
      bootKind = "error"
    end
  else

    local saved = readSavedKey()
    if saved ~= nil then
      local okV, verdict = pcall(validateKeyRemote, saved)
      if not okV or verdict ~= "invalid" then
        pcall(seedKey, saved)
        local chunk, err = prepareMainLoader()
        if chunk ~= nil then
          G.mode = "launching"
          local ok, runErr = xpcall(chunk, debugTrace)
          if ok then
            G.mode = "launched"
            G.launchAttempts = 1
            return api
          end
          bootMsg = "Launch failed: " .. firstLine(runErr)
          bootKind = "error"
        else
          bootMsg = err or "Couldn't load SOLIS  -  check your connection & try again"
          bootKind = "error"
        end
      else
        bootMsg = "Saved key expired  -  enter a new key or get one below"
        bootKind = "warn"
      end
    end
  end

  enterGate(bootMsg, bootKind)
  return api
end

return start()
