local LUARMOR = {
  supes = "https://api.luarmor.net/files/v4/loaders/69ad869496e122c261a24fb265dfcade.lua",
  dropzone = "https://api.luarmor.net/files/v4/loaders/bf9c02b913c9fe677d60e292139a68f5.lua",
  helmetcam = "https://api.luarmor.net/files/v4/loaders/d3d14a4971703cc4f61f195d98da23f3.lua",
}

local VERSION = "1.0"

local EMBEDDED = EMBEDDED or {}

local LUARMOR = LUARMOR or {}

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
local function easeOutBack(t)
  t = clamp01(t)
  local c1 = 1.70158
  local u = t - 1
  return 1 + (c1 + 1) * u * u * u + c1 * u * u
end
local function easeInOutCubic(t)
  t = clamp01(t)
  if t < 0.5 then return 4 * t * t * t end
  local u = -2 * t + 2
  return 1 - (u * u * u) * 0.5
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
local function findFirstChildMethod(self, name) return self:FindFirstChild(name) end
local function getAttributeMethod(self, name) return self:GetAttribute(name) end
local function getMouseLocationMethod(self) return self:GetMouseLocation() end
local function getGuiInsetMethod(self) return self:GetGuiInset() end
local function isKeyDownMethod(self, kc) return self:IsKeyDown(kc) end
local function callDestroyOn(o) o:Destroy() end
local function callRemoveOn(o) o:Remove() end
local setRenderPropFn = nil
local function setRenderPropertyZ(o, v) setRenderPropFn(o, "ZIndex", v) end
local function hookTrace(err) return tostring(err) end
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
local function mixColor(a, b, t)
  if a == nil then return b end
  if b == nil then return a end
  t = clamp01(t)
  local ar = tonumber(a.R) or 0
  local ag = tonumber(a.G) or 0
  local ab = tonumber(a.B) or 0
  local br = tonumber(b.R) or 0
  local bg = tonumber(b.G) or 0
  local bb = tonumber(b.B) or 0
  local r = ar + (br - ar) * t
  local g = ag + (bg - ag) * t
  local bl = ab + (bb - ab) * t
  if Color3Lib ~= nil and type(Color3Lib.fromRGB) == "function" then
    local ok, c = pcall(Color3Lib.fromRGB, math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(bl * 255 + 0.5))
    if ok and c ~= nil then return c end
  end
  return { R = r, G = g, B = bl }
end
local function v2(x, y)
  if Vector2Lib ~= nil and type(Vector2Lib.new) == "function" then
    local ok, v = pcall(Vector2Lib.new, x, y)
    if ok and v ~= nil then return v end
  end
  return { X = x, Y = y }
end

local C = {
  BLACK = rgb(0, 0, 0),
  WHITE = rgb(255, 255, 255),
  BG = rgb(15, 15, 23),
  INK = rgb(15, 11, 18),
  BG_DEEP = rgb(10, 7, 13),
  BG_CARD = rgb(23, 17, 28),
  BACKDROP = rgb(8, 6, 11),
  CARD = rgb(31, 23, 39),
  CARD_HOVER = rgb(39, 29, 50),
  CARD_HI = rgb(44, 32, 55),
  BORDER = rgb(47, 36, 57),
  BORDER_SOFT = rgb(37, 28, 47),
  TRACK = rgb(31, 23, 39),
  ACCENT = rgb(244, 143, 184),
  ACCENT_LIGHT = rgb(255, 179, 209),
  ACCENT_DEEP = rgb(112, 56, 84),
  ACCENT_SOFT = rgb(56, 33, 48),
  TEXT = rgb(244, 244, 245),
  TEXT_DIM = rgb(161, 161, 170),
  TEXT_MUTED = rgb(116, 116, 128),
  SUCCESS = rgb(95, 227, 161),
  DANGER = rgb(247, 123, 132),
  DANGER_SOFT = rgb(58, 30, 41),
  WARN = rgb(255, 197, 99),
}
local Z = {
  BACKDROP = 20, BACKDROP_GLOW = 21, AMBIENT = 22,
  SHADOW = 40, GLOW = 41, BORDER = 42, BG = 44, PARTICLE = 45, ACCENT = 46,
  TRACK = 47, FILL = 48, SHIMMER = 49, CARD = 50, CARD_BORDER = 51,
  ICON = 52, TEXT_DIM = 53, TEXT = 55, CLOSE = 56, BUTTON = 57, BUTTON_TEXT = 58, OVERLAY = 60,
}

local Z_OFFSET = 2000

local LOGO_PALETTE = {
  rgb(200, 130, 165),
  rgb(243, 166, 203),
  rgb(255, 228, 238),
}
local LOGO_RLE = {
  {2,15,4,0},{3,10,2,0},{3,12,3,1},{3,15,2,2},{3,17,2,1},{3,19,3,0},{4,8,1,0},{4,9,6,1},{4,15,2,0},{5,6,1,0},
  {5,7,6,1},{5,13,1,0},{6,5,6,1},{6,11,1,0},{7,4,6,1},{8,3,1,0},{8,4,6,1},{9,3,1,0},{9,4,7,1},{9,11,2,0},
  {10,4,9,1},{10,13,1,2},{10,14,2,1},{10,16,2,0},{11,4,1,0},{11,5,5,1},{11,10,1,0},{11,13,1,0},{11,14,5,1},
  {11,19,1,0},{12,6,2,0},{12,8,2,1},{12,10,1,0},{12,13,1,0},{12,14,6,1},{12,20,1,0},{13,10,3,0},{13,13,1,2},
  {13,14,3,1},{13,17,1,2},{13,18,3,1},{14,12,5,1},{14,17,2,2},{14,19,2,1},{15,12,5,1},{15,17,3,2},{15,20,1,0},
  {16,11,1,0},{16,12,4,1},{16,16,4,2},{17,10,1,0},{17,11,4,1},{17,15,4,2},{17,19,1,0},{18,8,1,0},{18,9,5,1},
  {18,14,3,2},{18,17,1,1},{19,5,2,0},{19,7,5,1},{19,12,3,2},{19,15,1,1},{19,16,1,0},{20,2,1,0},{20,3,2,1},
  {20,5,1,2},{20,6,4,1},{20,10,2,2},{20,12,1,1},{20,13,1,0},{21,4,5,0},
}

local AMBIENT = {}
do
  for i = 1, 10 do
    AMBIENT[i] = {
      ((i * 29 + 11) % 101) / 100,
      ((i * 61 + 3) % 103) / 101,
      0.010 + (i % 3) * 0.006,
      0.35 + (i % 4) * 0.22,
      i * 2.1,
      0.016 + (i % 2) * 0.012,
      0.9 + (i % 3) * 0.45,
    }
  end
end

local GAMES = {
  { id = "dropzone", name = "DROPZONE", module = "Dropzone", file = "Dropzone",
    desc1 = "Tactical extraction FPS", desc2 = "Loot · Silent aim · ESP" },
  { id = "helmetcam", name = "HELMETCAM", module = "Helmetcam", file = "Helmetcam",
    desc1 = "Bodycam tactical shooter", desc2 = "Aim · Trigger · ESP" },
  { id = "supes", name = "SUPES", module = "Supes", file = "Supes",
    desc1 = "Superpowered city sandbox", desc2 = "Powers · ESP · Farm" },
}
local GAME_BY_ID = {}
for i = 1, #GAMES do GAME_BY_ID[GAMES[i].id] = GAMES[i] end

local DETECT = {
  places = {
    [97410220632721] = "dropzone",
    [116409709288055] = "dropzone",
    [124079485347539] = "helmetcam",
    [83200528182906] = "supes",
  },
  universes = {
    [10769850944] = "dropzone",
  },
}

local KeyGate = {
  enabled = false,
  validate = function(key, cb)
    if type(cb) == "function" then cb(true) end
  end,
  endpoint = "",
}

local DETECT_AT = 0.42
local FOUND_END = 1.35
local LOAD_END = 2.35
local SPLASH_END = 3.30
local UNSUPPORTED_AT = 1.30
local FADE_DUR = 0.42
local STATUS_FADE = 0.20

local draw = {
  ok = false,
  rawIsOpacity = false,
  textSizeProp = "TextSize",
  textBoundsOk = false,
  pool = { Square = {}, Circle = {}, Line = {}, Text = {} },
  used = { Square = 0, Circle = 0, Line = 0, Text = 0 },
  bad = {},

  cache = {},

  measure = {},
  writes = 0,
  skipped = 0,
}

local LOADER_EXEC_ALIASES = {
  setrenderproperty = { "setrenderproperty", "set_render_property" },
  getrenderproperty = { "getrenderproperty", "get_render_property" },
  readfile = { "readfile", "read_file" },
  isfile = { "isfile", "is_file" },
  writefile = { "writefile", "write_file" },
  getclipboard = { "getclipboard", "get_clipboard" },
  loadstring = { "loadstring" },
  load = { "load" },
  Drawing = { "Drawing", "drawing" },
}
local function loaderGenv()
  if type(getgenv) ~= "function" then return nil end
  local ok, g = pcall(getgenv)
  if ok and type(g) == "table" then return g end
  return nil
end
local function loaderEnvLookup(alias)
  local g = loaderGenv()
  local function tryTable(t)
    if type(t) ~= "table" then return nil end
    local ok, v = pcall(function() return t[alias] end)
    if ok and v ~= nil then return v end
    return nil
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
local function loaderExecAny(name, bare)
  if bare ~= nil then return bare end
  local names = LOADER_EXEC_ALIASES[name] or { name }
  for i = 1, #names do
    local v = loaderEnvLookup(names[i])
    if v ~= nil then return v end
  end
  return nil
end
local function loaderExecFn(name, bare)
  if type(bare) == "function" then return bare end
  local v = loaderExecAny(name, nil)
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

setRenderPropFn = loaderExecFn("setrenderproperty", setrenderproperty)

local function probeDraw()
  draw.ok = false
  draw.rawIsOpacity = true
  draw.textSizeProp = "TextSize"
  draw.textBoundsOk = false
  draw.bad = {}
  draw.cache = {}
  draw.measure = {}
  if DrawingLib == nil or type(DrawingLib.new) ~= "function" then
    local resolved = loaderExecAny("Drawing", Drawing)
    if resolved ~= nil then DrawingLib = resolved end
  end
  if DrawingLib == nil or type(DrawingLib.new) ~= "function" then return end

  local okT, probeT = pcall(newDrawingRaw, DrawingLib, "Text")
  if okT and probeT ~= nil then
    local okW = pcall(setFieldStrict, probeT, "TextSize", 13)
    local okR, back = pcall(indexKey, probeT, "TextSize")
    if not (okW and okR and back == 13) then
      okW = pcall(setFieldStrict, probeT, "Size", 13)
      okR, back = pcall(indexKey, probeT, "Size")
      if okW and okR and back == 13 then
        draw.textSizeProp = "Size"
      end
    end

    pcall(setFieldStrict, probeT, "Size", 13)
    pcall(setFieldStrict, probeT, "TextSize", 13)

    pcall(setFieldStrict, probeT, "Text", "SOLIS")
    local okB, b = pcall(indexKey, probeT, "TextBounds")
    if okB and b ~= nil then
      local bx, by = readXY(b)
      if type(bx) == "number" and type(by) == "number" and bx > 0 and by > 0 then
        draw.textBoundsOk = true
      end
    end

    pcall(setFieldStrict, probeT, "Text", "")
    removeRaw(probeT)
  end

  local okS, probeS = pcall(newDrawingRaw, DrawingLib, "Square")
  if okS and probeS ~= nil then
    local okD, def = pcall(indexKey, probeS, "Transparency")
    draw.rawIsOpacity = not (okD and def == 0)
    removeRaw(probeS)
  end

  draw.ok = true
end

local function rawAlpha(alpha)
  alpha = clamp01(alpha or 0)
  if draw.rawIsOpacity then return alpha end
  return 1 - alpha
end

local function safeSet(o, kind, key, value)
  if o == nil then return end
  local badK = draw.bad[kind]
  if badK == nil then badK = {}; draw.bad[kind] = badK end
  local cache = draw.cache[o]
  if cache == nil then cache = {}; draw.cache[o] = cache end
  if kind == "Text" and key == "TextSize" then

    local n = tonumber(value) or value
    for _, prop in ipairs({ "TextSize", "Size" }) do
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
  local zFallback = (mappedKey == "ZIndex" and setRenderPropFn ~= nil)
  if badK[mappedKey] then
    if not zFallback then return end
  else
    local old = cache[mappedKey]
    if old ~= nil and sameValue(old, value) then
      draw.skipped += 1
      return
    end
  end
  if mappedKey == "ZIndex" then
    if zFallback then
      local ok2 = pcall(setRenderPropertyZ, o, value)
      if ok2 then
        cache[mappedKey] = value
        draw.writes += 1
      else
        badK[mappedKey] = true
      end
      return
    end
    local ok = pcall(setFieldStrict, o, "ZIndex", value)
    if ok then
      cache[mappedKey] = value
      draw.writes += 1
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
  local n = draw.used[kind] + 1
  draw.used[kind] = n
  local bucket = draw.pool[kind]
  local o = bucket[n]
  if o == nil then
    local ok, raw = pcall(newDrawingRaw, DrawingLib, kind)
    if not ok or raw == nil then return nil end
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

local function writeTextCore(o, str, size, color, z, alpha, outline, outlineColor)
  str = tostring(str or "")
  local pxSize = math.max(7, math.floor((size or 12) + 0.5))
  safeSet(o, "Text", "Text", str)
  safeSet(o, "Text", "TextSize", pxSize)
  safeSet(o, "Text", "Color", color)
  safeSet(o, "Text", "Center", false)
  safeSet(o, "Text", "Outline", outline == true)
  safeSet(o, "Text", "OutlineColor", outlineColor or color)
  safeSet(o, "Text", "Transparency", rawAlpha(alpha))
  safeSet(o, "Text", "ZIndex", z)
  return str, pxSize
end

local function textWidth(str, size)
  return #tostring(str or "") * size * 0.56
end

local function measureText(o, str, pxSize)
  str = tostring(str or "")
  local mkey = pxSize .. "\0" .. str
  local m = draw.measure[o]
  if m ~= nil and m.key == mkey then return m.w end
  local w
  if draw.textBoundsOk then
    local okB, b = pcall(indexKey, o, "TextBounds")
    if okB and b ~= nil then
      local bx = readXY(b)
      if type(bx) == "number" and bx > 0 then w = bx end
    end
  end
  if w == nil then w = textWidth(str, pxSize) end
  draw.measure[o] = { key = mkey, w = w }
  return w
end

local function pText(x, y, str, size, color, z, alpha, center, outline, outlineColor)
  local o = nextObj("Text")
  if o == nil then return nil end
  local s, pxSize = tostring(str or ""), math.max(7, math.floor((size or 12) + 0.5))
  safeSet(o, "Text", "Text", s)
  safeSet(o, "Text", "TextSize", pxSize)
  safeSet(o, "Text", "Color", color)
  safeSet(o, "Text", "Center", center == true)
  safeSet(o, "Text", "Outline", outline == true)
  safeSet(o, "Text", "OutlineColor", outlineColor or color)
  safeSet(o, "Text", "Transparency", rawAlpha(alpha))
  safeSet(o, "Text", "ZIndex", z)
  safeSet(o, "Text", "Position", v2(x, y))
  return o
end

local function pTextCentered(cx, y, str, size, color, z, alpha, outline, outlineColor)
  local o = nextObj("Text")
  if o == nil then return nil end
  local s, pxSize = writeTextCore(o, str, size, color, z, alpha, outline, outlineColor)
  local w = measureText(o, s, pxSize)
  safeSet(o, "Text", "Position", v2(cx - w * 0.5, y))
  return o
end

local function pTextRight(rx, y, str, size, color, z, alpha, outline, outlineColor)
  local o = nextObj("Text")
  if o == nil then return nil end
  local s, pxSize = writeTextCore(o, str, size, color, z, alpha, outline, outlineColor)
  local w = measureText(o, s, pxSize)
  safeSet(o, "Text", "Position", v2(rx - w, y))
  return o
end

local function textWidthOf(o, str, size)
  if o == nil then return textWidth(str, size) end
  local pxSize = math.max(7, math.floor((size or 12) + 0.5))
  local s = tostring(str or "")

  return measureText(o, s, pxSize)
end

local function roundRect(x, y, w, h, r, color, z, alpha)
  if w <= 0 or h <= 0 then return end
  r = math.min(r or 0, w * 0.5, h * 0.5)
  if r <= 0.5 then
    pSquare(x, y, w, h, color, z, alpha)
    return
  end
  if r * 2 >= h and w >= h then
    pSquare(x + r, y, w - 2 * r, h, color, z, alpha)
    pCircle(x + r, y + r, r, color, z, alpha, true)
    pCircle(x + w - r, y + r, r, color, z, alpha, true)
    return
  end

  pSquare(x, y + r, w, h - 2 * r, color, z, alpha)
  pSquare(x + r, y, w - 2 * r, r, color, z, alpha)
  pSquare(x + r, y + h - r, w - 2 * r, r, color, z, alpha)
  pCircle(x + r, y + r, r, color, z, alpha, true)
  pCircle(x + w - r, y + r, r, color, z, alpha, true)
  pCircle(x + r, y + h - r, r, color, z, alpha, true)
  pCircle(x + w - r, y + h - r, r, color, z, alpha, true)
end

local function borderRect(x, y, w, h, r, border, fill, z, alphaBorder, alphaFill, bw)
  bw = bw or 1
  roundRect(x, y, w, h, r, border, z, alphaBorder)
  roundRect(x + bw, y + bw, w - bw * 2, h - bw * 2, math.max(0, r - bw), fill, z + 1, alphaFill)
end

local function drawBracket(x, y, dx, dy, len, color, z, thickness, alpha)
  pLine(x, y, x + dx * len, y, color, z, thickness, alpha)
  pLine(x, y, x, y + dy * len, color, z, thickness, alpha)
end

local function drawLogo(x, y, size, alpha, pulse, clock)
  local cx = x + size * 0.5
  local cy = y + size * 0.5
  local ck = clock or 0
  local breathe = 0.5 + 0.5 * math.sin(ck * 1.7)

  pCircle(cx, cy, size * 0.84, C.ACCENT_DEEP, Z.BG + 1, (0.18 + 0.05 * breathe) * alpha, true)
  pCircle(cx, cy, size * 0.63, C.ACCENT_SOFT, Z.BG + 1, (0.28 + 0.07 * breathe) * alpha, true)

  pCircle(cx, cy, size * (0.67 + 0.012 * breathe), C.ACCENT, Z.ACCENT, (0.24 + 0.14 * breathe) * alpha, false, math.max(1, size * 0.014))
  pCircle(cx, cy, size * (0.83 + 0.018 * breathe), C.ACCENT, Z.ACCENT, (0.10 + 0.07 * breathe) * alpha, false, math.max(1, size * 0.010))
  local p1 = (ck * 0.32) % 1
  pCircle(cx, cy, size * (0.70 + 0.36 * p1), C.ACCENT_LIGHT, Z.ACCENT, (0.20 * (1 - p1) * (1 - p1)) * alpha, false, math.max(1, size * 0.010))

  local r = size * 0.24
  roundRect(x - 1.2, y - 1.2, size + 2.4, size + 2.4, r + 1.2, mixColor(C.BORDER, C.ACCENT, 0.26 + 0.16 * breathe), Z.CARD, 0.95 * alpha)
  roundRect(x, y, size, size, r, mixColor(C.CARD, C.CARD_HI, 0.22 + 0.18 * breathe), Z.CARD + 1, alpha)

  local inner = size * 0.76
  local cell = inner / 24
  local x0 = x + (size - inner) * 0.5
  local y0 = y + (size - inner) * 0.5
  for i = 1, #LOGO_RLE do
    local e = LOGO_RLE[i]
    pSquare(x0 + e[2] * cell, y0 + e[1] * cell, e[3] * cell + 0.6, cell + 0.6, LOGO_PALETTE[e[4] + 1], Z.ICON, alpha)
  end

  local tw = 0.5 + 0.5 * math.sin(ck * 2.6 + 0.6)
  local sx = x + size * 0.82
  local sy = y + size * 0.16
  local sr = size * (0.016 + 0.010 * tw)
  local twA = (0.35 + 0.55 * tw) * alpha
  pLine(sx - sr * 1.9, sy, sx + sr * 1.9, sy, C.WHITE, Z.TEXT, math.max(1, size * 0.018), twA)
  pLine(sx, sy - sr * 1.9, sx, sy + sr * 1.9, C.WHITE, Z.TEXT, math.max(1, size * 0.018), twA)
  pCircle(sx, sy, size * (0.026 + 0.020 * tw), C.ACCENT_LIGHT, Z.TEXT, (0.45 + 0.45 * tw) * alpha, true)
end

local services = {
  UserInputService = nil,
  RunService = nil,
  GuiService = nil,
  Players = nil,
  ReplicatedStorage = nil,
  Workspace = nil,
}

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
  services.Players = getService("Players")
  services.ReplicatedStorage = getService("ReplicatedStorage")
  services.Workspace = workspace_ or getService("Workspace")
end

local function zeroRect(r) r.x = 0; r.y = 0; r.w = 0; r.h = 0 end
local function setRect(r, x, y, w, h) r.x = x; r.y = y; r.w = w; r.h = h end
local function inRect(px, py, r)
  return r ~= nil and r.w > 0 and r.h > 0 and px >= r.x and px <= r.x + r.w and py >= r.y and py <= r.y + r.h
end

local S = {
  mode = "splash",
  t = 0, clock = 0, splashT = 0,
  detected = false, detectedGame = nil, detectedSource = nil,
  placeId = nil, gameId = nil,
  pendingGame = nil, skip = false,
  fadeFrom = nil, fadeNext = nil, fade = 0,
  progress = 0, status = "Detecting game…",
  hoverCard = 0, hoverClose = false, hoverActivate = false, hoverPaste = false, hoverCloseBtn = false,
  mouseX = 0, mouseY = 0,
  vw = 1920, vh = 1080, scale = 1,
  lx = 0, ly = 0, lw = 0, lh = 0,
  statusPrev = "", statusAnim = 1,
  keyInput = "", keyStatus = "Enter your license key", keyStatusKind = "dim",
  keyWait = false, keyResult = nil, keyResultMsg = nil, keyToken = 0, keyValidated = false,
  errorMsg = "", errorLines = {}, errorCount = 0,
  lastError = nil, lastRuntimeError = nil,
  launchedGame = nil, launchedSource = nil, launchCount = 0,
  running = false, mouseSaved = false, origMouseBehavior = nil,
  rects = {
    close = { x = 0, y = 0, w = 0, h = 0 },
    closeBtn = { x = 0, y = 0, w = 0, h = 0 },
    activate = { x = 0, y = 0, w = 0, h = 0 },
    paste = { x = 0, y = 0, w = 0, h = 0 },
    input = { x = 0, y = 0, w = 0, h = 0 },
    cards = {
      { x = 0, y = 0, w = 0, h = 0 },
      { x = 0, y = 0, w = 0, h = 0 },
      { x = 0, y = 0, w = 0, h = 0 },
    },
  },
}

local function renderBackdrop(appear, alphaMul, pulse, clock)
  local s = S.scale
  local vw, vh = S.vw, S.vh
  local a = clamp01(appear) * alphaMul
  local c = clock or 0
  local cx, cy = S.lx + S.lw * 0.5, S.ly + S.lh * 0.46
  local base = math.min(vw, vh)
  pSquare(0, 0, vw, vh, C.INK, Z.BACKDROP, 0.86 * a)
  local breathe = 0.5 + 0.5 * math.sin(c * 1.05)

  pCircle(cx, cy, base * (0.62 + 0.020 * breathe), C.ACCENT_DEEP, Z.BACKDROP_GLOW, (0.055 + 0.015 * pulse) * a, true)
  pCircle(cx, cy, base * (0.50 + 0.018 * breathe), C.ACCENT_DEEP, Z.BACKDROP_GLOW, (0.065 + 0.015 * pulse) * a, true)
  pCircle(cx, cy, base * (0.38 + 0.015 * breathe), C.ACCENT_SOFT, Z.BACKDROP_GLOW, (0.10 + 0.03 * pulse) * a, true)
  pCircle(cx, cy, base * (0.27 + 0.012 * breathe), C.ACCENT_SOFT, Z.BACKDROP_GLOW, (0.14 + 0.04 * pulse) * a, true)
  for i = 1, #AMBIENT do
    local p = AMBIENT[i]
    local yy = (p[2] - c * p[3]) % 1
    if yy < 0 then yy = yy + 1 end
    local fx = clamp(p[1] + math.sin(c * p[4] + p[5]) * p[6], 0.02, 0.98)
    local px = fx * vw
    local py = clamp(0.04 + yy * 0.92, 0.02, 0.98) * vh
    local tw = 0.5 + 0.5 * math.sin(c * p[4] * 1.2 + p[5] * 2)
    local col = (i % 3 == 0) and C.ACCENT_LIGHT or C.ACCENT
    pCircle(px, py, p[7] * s * (0.8 + 0.3 * tw), col, Z.AMBIENT, (0.05 + 0.12 * tw) * a, true)
  end
end

local function childOf(parent, name)
  if parent == nil then return nil end
  local ok, c = pcall(findFirstChildMethod, parent, name)
  if ok and c ~= nil then return c end
  return nil
end
local function attrOf(inst, name)
  if inst == nil then return nil end
  local ok, v = pcall(getAttributeMethod, inst, name)
  if ok then return v end
  return nil
end
local function safeIndex(t, k)
  if t == nil then return nil end
  local ok, v = pcall(indexKey, t, k)
  if ok then return v end
  return nil
end

local function heuristicDetect(ws, rs, players)

  local ents = childOf(ws, "Entities")
  if ents ~= nil then
    local map = childOf(ws, "Map")
    if childOf(map, "Tangible") ~= nil then return "supes" end
    local lp = safeIndex(players, "LocalPlayer")
    local ps = childOf(lp, "PlayerScripts")
    local client = childOf(ps, "Client")
    if childOf(client, "Main") ~= nil then return "supes" end
  end

  local role = attrOf(ws, "PlaceRole")
  if role == "Lobby" or role == "Match" then return "dropzone" end
  local assets = childOf(rs, "Assets")
  if assets ~= nil and attrOf(assets, "OnDemand") == true
    and childOf(ws, "DeployFX") ~= nil and childOf(ws, "Crates") ~= nil
    and childOf(ws, "Projectiles") ~= nil then
    return "dropzone"
  end

  local client = childOf(rs, "Client")
  if client ~= nil and childOf(client, "UI") ~= nil and childOf(client, "Services") ~= nil
    and childOf(client, "Data") ~= nil then
    return "helmetcam"
  end
  return nil
end

local function detectGame()
  local placeId, gameId = nil, nil
  if game_ ~= nil then
    local okP, p = pcall(indexKey, game_, "PlaceId")
    if okP and type(p) == "number" then placeId = p end
    local okG, g = pcall(indexKey, game_, "GameId")
    if okG and type(g) == "number" then gameId = g end
  end
  local info = { placeId = placeId, gameId = gameId }
  if placeId ~= nil then
    local byPlace = DETECT.places[placeId]
    if byPlace ~= nil then return byPlace, "place:" .. tostring(placeId), info end
  end
  if gameId ~= nil then
    local byUni = DETECT.universes[gameId]
    if byUni ~= nil then return byUni, "universe:" .. tostring(gameId), info end
  end
  local ws = services.Workspace or workspace_
  local rs = services.ReplicatedStorage
  local players = services.Players
  local heuristic = heuristicDetect(ws, rs, players)
  if heuristic ~= nil then return heuristic, "heuristic:" .. heuristic, info end
  return nil, "unknown", info
end

local FILE_PREFIXES = { "Solis/games/", "Solis_", "games/", "" }

local function resolveSource(gameId)
  if gameId == nil then return nil, "unknown" end
  local embedded = EMBEDDED[gameId]
  if type(embedded) == "string" and #embedded > 0 then
    return embedded, "embedded"
  end
  local remoteUrl = LUARMOR[gameId]
  if type(remoteUrl) == "string" and #remoteUrl > 0 then

    local httpName = "Http" .. "Get"
    local fetch = "do local __g=(getgenv and getgenv()) or {}; "
      .. "if script_key == nil then script_key = __g.script_key end; "
      .. "if script_key ~= nil then __g.script_key = script_key end; "
      .. "local __url=" .. string.format("%q", remoteUrl) .. "; local __src=nil; "
      .. "local __gf=game and game['" .. httpName .. "']; "
      .. "if type(__gf)=='function' then local __ok,__r=pcall(game['" .. httpName .. "'], game, __url); "
      .. "if __ok and type(__r)=='string' and #__r>0 then __src=__r end end; "
      .. "if not __src then local __hf=__g['" .. httpName .. "']; "
      .. "if type(__hf)=='function' then local __ok,__r=pcall(__hf, __url); if __ok and type(__r)=='string' and #__r>0 then __src=__r end end end; "
      .. "if not __src then local __hf2=__g['" .. httpName .. "Async']; "
      .. "if type(__hf2)=='function' then local __ok,__r=pcall(__hf2, __url); if __ok and type(__r)=='string' and #__r>0 then __src=__r end end end; "
      .. "if type(__src)=='string' and #__src>0 then local __ls=loadstring or load; "
      .. "if type(__ls)=='function' then local __ok,__fn=pcall(__ls, __src); if __ok and type(__fn)=='function' then __fn() end end end end"
    return fetch, "luarmor"
  end
  local g = GAME_BY_ID[gameId]
  if g == nil then return nil, "unknown" end
  local rf = loaderExecFn("readfile", readfile)
  local isf = loaderExecFn("isfile", isfile)
  if type(rf) ~= "function" then return nil, "missing" end
  local names = { g.file, string.lower(g.file) }
  for n = 1, #names do
    local base = names[n]
    for p = 1, #FILE_PREFIXES do
      local path = FILE_PREFIXES[p] .. base .. ".lua"
      local exists = true
      if type(isf) == "function" then
        local okI, isF = pcall(isf, path)
        exists = okI and isF == true
      end
      if exists then
        local okR, data = pcall(rf, path)
        if okR and type(data) == "string" and #data > 0 then
          return data, path
        end
      end
    end
  end
  return nil, "missing"
end

local LAUNCHER_FILES = { "Solis_AllInOne.lua", "SolisLoader.lua", "Solis_Loader.lua" }
local function publishLauncher(gameId, origin)
  if type(getgenv) ~= "function" then return end
  local okG, g = pcall(getgenv)
  if not okG or type(g) ~= "table" then return end
  local info = { version = "1.0", game = gameId, origin = origin }
  if type(origin) == "string" and origin ~= "embedded" and origin ~= "luarmor" and origin ~= "missing" then
    info.path = origin
  end
  local url = LUARMOR[gameId]
  if type(url) == "string" and #url > 0 then info.luarmorUrl = url end
  local files = {}
  for i = 1, #LAUNCHER_FILES do files[i] = LAUNCHER_FILES[i] end
  info.loaderFiles = files
  pcall(function() g.SOLIS_LAUNCHER = info end)
end

local function updateViewport()
  local vw, vh = 1920, 1080
  local ws = services.Workspace or workspace_
  if ws ~= nil then
    local okC, cam = pcall(indexKey, ws, "CurrentCamera")
    if okC and cam ~= nil then
      local okV, vs = pcall(indexKey, cam, "ViewportSize")
      if okV and vs ~= nil then
        local okX, x = pcall(indexKey, vs, "X")
        local okY, y = pcall(indexKey, vs, "Y")
        if okX and okY and type(x) == "number" and type(y) == "number" and x >= 64 and y >= 64 then
          vw, vh = x, y
        end
      end
    end
  end
  S.vw = vw
  S.vh = vh
  S.scale = clamp(math.min(vw / 1280, vh / 720), 0.6, 1.3)
end

local function activeScreen()
  if S.mode == "fading" then return S.fadeFrom end
  return S.mode
end

local function computeLayout(screen)
  local s = S.scale
  local baseW, baseH
  if screen == "unsupported" then
    baseW, baseH = 820, 480
  elseif screen == "key" then
    baseW, baseH = 600, 380
  elseif screen == "error" then
    baseW, baseH = 600, 350
  else
    baseW, baseH = 680, 420
  end
  local lw, lh = baseW * s, baseH * s
  local lx = (S.vw - lw) * 0.5
  local ly = (S.vh - lh) * 0.5
  S.lx, S.ly, S.lw, S.lh = lx, ly, lw, lh

  local r = S.rects
  zeroRect(r.closeBtn)
  zeroRect(r.activate)
  zeroRect(r.paste)
  zeroRect(r.input)
  setRect(r.close, lx + lw - 44 * s, ly + 12 * s, 30 * s, 30 * s)
  if screen == "unsupported" then
    local pad, gap = 26 * s, 14 * s
    local cw = (lw - 2 * pad - 2 * gap) / 3
    local ch = 178 * s
    local cy = ly + 164 * s
    for i = 1, 3 do
      setRect(r.cards[i], lx + pad + (i - 1) * (cw + gap), cy, cw, ch)
    end
  elseif screen == "key" then
    local pad = 26 * s
    local btnH = 40 * s
    local actW = 130 * s
    local pasteW = 96 * s
    local gap = 10 * s
    local by = ly + 250 * s
    local actX = lx + lw - pad - actW
    setRect(r.activate, actX, by, actW, btnH)
    setRect(r.paste, actX - gap - pasteW, by, pasteW, btnH)
    setRect(r.input, lx + pad, ly + 150 * s, lw - 2 * pad, 48 * s)
  elseif screen == "error" then
    local bw, bh = 156 * s, 38 * s
    setRect(r.closeBtn, lx + (lw - bw) * 0.5, ly + lh - 100 * s, bw, bh)
  end
end

local function drawCard(x, y, w, h, s, alpha, pulse, clock)
  local r = 22 * s
  local ck = clock or 0

  roundRect(x - 18 * s, y - 10 * s, w + 36 * s, h + 34 * s, r + 12 * s, C.ACCENT_DEEP, Z.GLOW, (0.10 + 0.05 * pulse) * alpha)
  roundRect(x - 6 * s, y - 4 * s, w + 12 * s, h + 12 * s, r + 5 * s, C.ACCENT_SOFT, Z.GLOW, (0.18 + 0.06 * pulse) * alpha)
  roundRect(x + 2 * s, y + 16 * s, w, h, r + 2 * s, C.BLACK, Z.SHADOW, 0.42 * alpha)

  local bcol = mixColor(C.BORDER, C.ACCENT, 0.14 + 0.14 * pulse)
  roundRect(x - 1.5 * s, y - 1.5 * s, w + 3 * s, h + 3 * s, r + 1.5 * s, bcol, Z.BORDER, 0.95 * alpha)
  roundRect(x, y, w, h, r, C.BG_CARD, Z.BG, alpha)

  roundRect(x + 1.5 * s, y + 1.5 * s, w - 3 * s, 84 * s, math.max(0, r - 1.5 * s), C.CARD, Z.BG + 1, 0.50 * alpha)
  roundRect(x + 1.5 * s, y + h - 36 * s, w - 3 * s, 34.5 * s, math.max(0, r - 1.5 * s), mixColor(C.BG_CARD, C.BG, 0.65), Z.BG + 1, 0.55 * alpha)

  roundRect(x + 24 * s, y + 0.8 * s, w - 48 * s, 1.2 * s, 0.6 * s, C.BORDER, Z.BG + 1, 0.85 * alpha)
  local ph = (ck * 0.17) % 1
  local sweepW = 132 * s
  local sweepA = math.sin(ph * math.pi)
  if sweepA < 0 then sweepA = -sweepA end
  local sweepX = x + 24 * s + ph * (w - 48 * s - sweepW)
  roundRect(sweepX, y + 0.4 * s, sweepW, 1.8 * s, 0.9 * s, C.ACCENT_LIGHT, Z.ACCENT, 0.50 * sweepA * alpha)
end

local function drawCloseX(dy, alpha, hover)
  local s = S.scale
  local cr = S.rects.close
  local x, y, w, h = cr.x, cr.y + (dy or 0), cr.w, cr.h
  if hover then
    roundRect(x - 1.5 * s, y - 1.5 * s, w + 3 * s, h + 3 * s, 9 * s, C.ACCENT, Z.CLOSE - 1, 0.6 * alpha)
    roundRect(x, y, w, h, 8 * s, mixColor(C.CARD, C.ACCENT, 0.38), Z.CLOSE, 0.9 * alpha)
  end
  local cx, cy = x + w * 0.5, y + h * 0.5
  local d = 4.6 * s
  local col = hover and C.WHITE or C.TEXT_DIM
  pLine(cx - d, cy - d, cx + d, cy + d, col, Z.CLOSE + 2, 1.7 * s, alpha)
  pLine(cx + d, cy - d, cx - d, cy + d, col, Z.CLOSE + 2, 1.7 * s, alpha)
end

local function drawGameIcon(id, cx, cy, s, color, z, alpha)
  local function L(ax, ay, bx, by, th)
    pLine(cx + ax * s, cy + ay * s, cx + bx * s, cy + by * s, color, z, (th or 1.6) * s, alpha)
  end
  if id == "dropzone" then
    pCircle(cx, cy, 7.5 * s, color, z, alpha, false, 1.6 * s)
    pCircle(cx, cy, 1.8 * s, color, z, alpha, true)
    L(0, -10.5, 0, -6.5); L(0, 6.5, 0, 10.5); L(-10.5, 0, -6.5, 0); L(6.5, 0, 10.5, 0)
  elseif id == "helmetcam" then
    pCircle(cx, cy, 8.5 * s, color, z, alpha, false, 1.6 * s)
    pCircle(cx, cy, 3.0 * s, color, z, alpha, true)
    L(-11.5, 0, -7.5, 0); L(7.5, 0, 11.5, 0); L(0, -11.5, 0, -7.5); L(0, 7.5, 0, 11.5)
  else
    L(2, -8, -3, 0); L(-3, 0, 1, 0); L(1, 0, -2, 8); L(-2, 8, 4, -1); L(4, -1, 0, -1)
  end
end

local function drawButton(rect, dy, label, primary, hover, s, alpha)
  local x, y, w, h = rect.x, rect.y + (dy or 0), rect.w, rect.h
  local rad = 9 * s
  if hover then
    roundRect(x - 2 * s, y - 2 * s, w + 4 * s, h + 4 * s, rad + 2 * s, primary and C.ACCENT or C.BORDER, Z.BUTTON - 1, 0.45 * alpha)
  end
  local border = primary and (hover and C.ACCENT_LIGHT or C.ACCENT) or (hover and C.BORDER or C.BORDER_SOFT)
  local fill = primary and (hover and C.ACCENT_LIGHT or C.ACCENT) or (hover and C.CARD_HOVER or C.CARD)
  roundRect(x, y, w, h, rad, border, Z.BUTTON, alpha)
  roundRect(x + 1.5 * s, y + 1.5 * s, w - 3 * s, h - 3 * s, rad - 1.5 * s, fill, Z.BUTTON + 1, alpha)
  local tcol = primary and C.BG or (hover and C.WHITE or C.TEXT)
  local size = 13 * s
  pTextCentered(x + w * 0.5, y + (h - size) * 0.5 - 1.5 * s, label, size, tcol, Z.BUTTON_TEXT, alpha)
end

local function renderSplash(alphaMul)
  local s = S.scale
  local x, y, w, h = S.lx, S.ly, S.lw, S.lh
  local st = S.splashT or 0
  local clock = S.clock or 0
  local appear = easeOutCubic(clamp01(st / 0.38))
  local dy = (1 - appear) * 26 * s
  local alpha = appear * alphaMul
  local pulse = 0.5 + 0.5 * math.sin(clock * 2.2)
  local breathe = 0.5 + 0.5 * math.sin(clock * 1.45)
  local bx, by = x, y + dy

  drawCard(bx, by, w, h, s, alpha, pulse, clock)

  local lic = (KeyGate.enabled == true) and "license: required" or "license: active"
  local licCol = (KeyGate.enabled == true) and C.WARN or C.SUCCESS
  pCircle(bx + 25 * s, by + 23.5 * s, (4.8 + 0.6 * breathe) * s, licCol, Z.TEXT_DIM, 0.16 * alpha, true)
  pCircle(bx + 25 * s, by + 23.5 * s, 2.5 * s, licCol, Z.TEXT_DIM + 1, alpha, true)
  pText(bx + 34 * s, by + 17 * s, lic, 10.5 * s, C.TEXT_DIM, Z.TEXT_DIM + 1, alpha)
  drawCloseX(dy, alpha, S.hoverClose)

  local logoS = 64 * s
  local logoX = bx + (w - logoS) * 0.5
  local logoY = by + 28 * s
  local logoT = clamp01((st - 0.02) / 0.46)
  local logoScale = 0.86 + 0.14 * easeOutCubic(logoT)
  local logoA = easeOutCubic(clamp01((st - 0.02) / 0.30)) * alpha
  local ls = logoS * logoScale
  drawLogo(logoX + (logoS - ls) * 0.5, logoY + (logoS - ls) * 0.5, ls, logoA, pulse, clock)

  local titleIn = easeOutCubic(clamp01((st - 0.08) / 0.30))
  local titleDy = (1 - titleIn) * 14 * s
  pTextCentered(bx + w * 0.5, by + 108 * s + titleDy, "SOLIS", 46 * s, C.TEXT, Z.TEXT, titleIn * alpha, true,
    mixColor(C.ACCENT_DEEP, C.ACCENT, 0.42 + 0.20 * breathe))
  local subIn = easeOutCubic(clamp01((st - 0.15) / 0.28))
  local subDy = (1 - subIn) * 10 * s
  pTextCentered(bx + w * 0.5, by + 160 * s + subDy, "multi-game hub  ·  v" .. VERSION, 13 * s, C.TEXT_DIM, Z.TEXT_DIM, subIn * alpha)

  local divIn = easeOutCubic(clamp01((st - 0.20) / 0.36))
  local divY = by + 188 * s
  local divA = divIn * alpha
  local trackW = 236 * s
  roundRect(bx + (w - trackW) * 0.5, divY, trackW, 1.4 * s, 0.7 * s, C.BORDER, Z.ACCENT, 0.85 * divA)
  local accentW = (44 + 52 * divIn) * s
  roundRect(bx + (w - accentW) * 0.5, divY - 0.3 * s, accentW, 2.0 * s, 1.0 * s, C.ACCENT, Z.ACCENT + 1, divA)

  local badgeIn = easeOutCubic(clamp01((st - 0.24) / 0.32))
  local badgeW, badgeH = 230 * s, 28 * s
  local badgeX = bx + (w - badgeW) * 0.5
  local badgeY = by + 200 * s + (1 - badgeIn) * 10 * s
  local badgeA = badgeIn * alpha
  local badgeText = "SCANNING GAME"
  local badgeCol = C.ACCENT
  if S.detected then
    if S.detectedGame ~= nil then
      local g = GAME_BY_ID[S.detectedGame]
      badgeText = (g ~= nil and g.name or string.upper(tostring(S.detectedGame))) .. " DETECTED"
      badgeCol = C.SUCCESS
    else
      badgeText = "UNSUPPORTED GAME"
      badgeCol = C.WARN
    end
  end
  local detFlash = 0
  if S.detected then
    detFlash = clamp01(1 - (st - DETECT_AT) / 0.42)
  end
  roundRect(badgeX - 2.5 * s, badgeY - 2.5 * s, badgeW + 5 * s, badgeH + 5 * s, badgeH * 0.5 + 2.5 * s, badgeCol, Z.CARD - 1, 0.34 * detFlash * badgeA)
  roundRect(badgeX, badgeY, badgeW, badgeH, badgeH * 0.5, mixColor(C.BORDER, badgeCol, 0.30 + 0.22 * breathe + 0.22 * detFlash), Z.CARD, 0.95 * badgeA)
  roundRect(badgeX + 1.2 * s, badgeY + 1.2 * s, badgeW - 2.4 * s, badgeH - 2.4 * s, (badgeH - 2.4 * s) * 0.5, C.CARD, Z.CARD + 1, badgeA)
  local badgeSize = 10.5 * s
  local badgePx = math.max(7, math.floor(badgeSize + 0.5))
  local badgeTextW = #badgeText * badgePx * 0.56
  local badgeGroupW = 6 * s + 8 * s + badgeTextW
  local badgeGroupX = bx + (w - badgeGroupW) * 0.5
  local dotX, dotY = badgeGroupX + 3 * s, badgeY + badgeH * 0.5
  pCircle(dotX, dotY, (5.6 + 1.6 * breathe) * s, badgeCol, Z.ICON, 0.16 * badgeA, true)
  pCircle(dotX, dotY, 3.0 * s, badgeCol, Z.ICON, badgeA, true)
  pText(badgeGroupX + 14 * s, badgeY + (badgeH - badgePx) * 0.5 - 1.5 * s, badgeText, badgeSize, C.TEXT, Z.TEXT, badgeA)

  local pbIn = easeOutCubic(clamp01((st - 0.28) / 0.32))
  local pbA = pbIn * alpha
  local pbDy = (1 - pbIn) * 10 * s
  local padX = 56 * s
  local barX = bx + padX
  local barW2 = w - 2 * padX
  local pbY = by + 250 * s + pbDy
  local pbH = 6 * s
  local progress = clamp01(S.progress or 0)
  local innerPad = 1 * s
  local innerW = barW2 - 2 * innerPad
  local innerH = pbH - 2 * innerPad
  roundRect(barX - 1 * s, pbY - 1 * s, barW2 + 2 * s, pbH + 2 * s, pbH * 0.5 + 1 * s, C.BORDER, Z.TRACK - 1, 0.70 * pbA)
  roundRect(barX, pbY, barW2, pbH, pbH * 0.5, C.TRACK, Z.TRACK, pbA)
  local fillW = math.max(innerH, innerW * progress)
  local fillOn = (progress > 0.004) and 1 or 0
  local fillA = pbA * fillOn
  local fillX = barX + innerPad
  local fillY = pbY + innerPad
  roundRect(fillX - 1 * s, fillY - 1 * s, fillW + 2 * s, innerH + 2 * s, (innerH + 2 * s) * 0.5, C.ACCENT_DEEP, Z.TRACK, 0.35 * fillA)
  roundRect(fillX, fillY, fillW, innerH, innerH * 0.5, C.ACCENT, Z.FILL, fillA)
  local tipW = math.min(fillW, 78 * s)
  roundRect(fillX + fillW - tipW, fillY, tipW, innerH, innerH * 0.5, C.ACCENT_LIGHT, Z.FILL, 0.36 * fillA)
  local shineW = 46 * s
  local phase = (st % 1.5) / 1.5
  local su = clamp01((phase - 0.12) / 0.76)
  local shineFade = math.sin(su * math.pi)
  if shineFade < 0 then shineFade = -shineFade end
  local shineMax = math.max(0, fillW - shineW - 2 * s)
  local shineX = fillX + 1 * s + su * shineMax
  local shineVis = math.min(shineW, math.max(innerH, fillW - 2 * s))
  roundRect(shineX, fillY, shineVis, innerH, innerH * 0.5, C.WHITE, Z.SHIMMER, 0.38 * shineFade * fillA)
  local hx = fillX + math.min(fillW, innerW)
  local hy = pbY + pbH * 0.5
  pCircle(hx, hy, (5.6 + 1.0 * pulse) * s, C.ACCENT_LIGHT, Z.SHIMMER, 0.16 * fillA, true)
  pCircle(hx, hy, 2.2 * s, C.WHITE, Z.SHIMMER + 1, 0.85 * fillA, true)

  local rowIn = easeOutCubic(clamp01((st - 0.32) / 0.32))
  local rowA = rowIn * alpha
  local rowY = by + 264 * s + (1 - rowIn) * 10 * s
  local anim = easeOutCubic(clamp01(S.statusAnim or 1))
  local lineSize = 13.5 * s
  local prevAnim = 1 - anim
  local prevStr = (anim < 1) and (S.statusPrev or "") or ""
  pText(barX, rowY - anim * 5 * s, prevStr, lineSize, C.TEXT_DIM, Z.TEXT_DIM, rowA * prevAnim)
  pText(barX, rowY + (1 - anim) * 5 * s, S.status or "Detecting game…", lineSize, C.TEXT, Z.TEXT, rowA * anim)
  local pct = tostring(math.floor(progress * 100 + 0.5)) .. "%"
  pTextRight(barX + barW2, rowY + (1 - anim) * 5 * s, pct, lineSize, C.ACCENT, Z.TEXT, rowA * anim)

  local hintIn = easeOutCubic(clamp01((st - 0.62) / 0.36))
  local hintPulse = 0.68 + 0.32 * (0.5 + 0.5 * math.sin(st * 2.1))
  pTextCentered(bx + w * 0.5, by + 304 * s, "click or press SPACE to skip", 10.5 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha * hintIn * hintPulse)

  local sepIn = easeOutCubic(clamp01((st - 0.72) / 0.34))
  local sepA = sepIn * alpha
  local sepY = by + 336 * s
  local sepX0 = bx + 56 * s
  local sepSpan = w - 112 * s
  pLine(sepX0, sepY, sepX0 + sepSpan * 0.26, sepY, C.BORDER, Z.TEXT_DIM, 1 * s, 0.55 * sepA)
  pLine(sepX0 + sepSpan * 0.26, sepY, sepX0 + sepSpan * 0.42, sepY, C.BORDER, Z.TEXT_DIM, 1 * s, 0.85 * sepA)
  pLine(sepX0 + sepSpan * 0.42, sepY, sepX0 + sepSpan * 0.58, sepY, C.ACCENT, Z.TEXT_DIM, 1 * s, 0.75 * sepA)
  pLine(sepX0 + sepSpan * 0.58, sepY, sepX0 + sepSpan * 0.74, sepY, C.BORDER, Z.TEXT_DIM, 1 * s, 0.85 * sepA)
  pLine(sepX0 + sepSpan * 0.74, sepY, sepX0 + sepSpan, sepY, C.BORDER, Z.TEXT_DIM, 1 * s, 0.55 * sepA)
  local linksIn = easeOutCubic(clamp01((st - 0.78) / 0.36))
  local linksDy = (1 - linksIn) * 6 * s
  pTextCentered(bx + w * 0.5, by + 348 * s + linksDy, "solishub.xyz · discord.gg/kH4M6N4A96", 11.5 * s, C.ACCENT, Z.TEXT, linksIn * alpha)
  local metaIn = easeOutCubic(clamp01((st - 0.86) / 0.34))
  local metaDy = (1 - metaIn) * 6 * s
  pTextCentered(bx + w * 0.5, by + 374 * s + metaDy, "Solis Loader v" .. VERSION .. "  ·  RightShift closes", 10.5 * s, C.TEXT_MUTED, Z.TEXT_DIM, metaIn * alpha)
end

local function renderUnsupported(alphaMul)
  local s = S.scale
  local x, y, w, h = S.lx, S.ly, S.lw, S.lh
  local st = (S.mode == "fading") and 10 or S.t
  local appear = easeOutCubic(clamp01(st / 0.32))
  local dy = (1 - appear) * 28 * s
  local alpha = appear * alphaMul
  local pulse = 0.5 + 0.5 * math.sin(S.clock * 4.2)
  local bx, by = x, y + dy

  drawCard(bx, by, w, h, s, alpha, pulse, S.clock)
  drawLogo(bx + 26 * s, by + 22 * s, 44 * s, alpha, pulse, S.clock)
  pText(bx + 82 * s, by + 25 * s, "SOLIS", 18 * s, C.TEXT, Z.TEXT, alpha, false, true, mixColor(C.BG_CARD, C.ACCENT, 0.5))
  pText(bx + 82 * s, by + 47 * s, "multi-game hub  ·  v" .. VERSION, 10.5 * s, C.TEXT_DIM, Z.TEXT_DIM, alpha)
  drawCloseX(dy, alpha, S.hoverClose)

  pText(bx + 26 * s, by + 84 * s, "Unsupported game", 24 * s, C.TEXT, Z.TEXT, alpha)
  local pid = S.placeId ~= nil and tostring(math.floor(S.placeId + 0.5)) or "unknown"
  pText(bx + 26 * s, by + 118 * s, "PlaceId: " .. pid, 13 * s, C.TEXT_DIM, Z.TEXT, alpha)

  for i = 1, 3 do
    local g = GAMES[i]
    local r = S.rects.cards[i]
    local hover = (S.hoverCard == i)
    local lift = hover and -4 * s or 0
    local cx, cy, cw, ch = r.x, r.y + dy + lift, r.w, r.h
    local rad = 14 * s
    if hover then
      roundRect(cx - 2 * s, cy - 2 * s, cw + 4 * s, ch + 4 * s, rad + 2 * s, C.ACCENT, Z.CARD_BORDER - 1, 0.45 * alpha)
    end
    roundRect(cx, cy, cw, ch, rad, hover and C.ACCENT or C.BORDER, Z.CARD_BORDER, (hover and 0.95 or 0.8) * alpha)
    roundRect(cx + 1.5 * s, cy + 1.5 * s, cw - 3 * s, ch - 3 * s, rad - 1.5 * s, hover and C.CARD_HOVER or C.CARD, Z.CARD + 1, alpha)
    if hover then
      roundRect(cx + cw * 0.5 - 22 * s, cy + 1.5 * s, 44 * s, 3 * s, 1.5 * s, C.ACCENT_LIGHT, Z.CARD + 2, alpha)
    end

    local chipX, chipY, chipW, chipH = cx + 14 * s, cy + 14 * s, 26 * s, 22 * s
    roundRect(chipX, chipY, chipW, chipH, 6 * s, hover and C.ACCENT or C.ACCENT_SOFT, Z.CARD + 2, (hover and 0.95 or 1) * alpha)
    roundRect(chipX + 1.2 * s, chipY + 1.2 * s, chipW - 2.4 * s, chipH - 2.4 * s, 5 * s, hover and C.ACCENT_SOFT or C.BG_CARD, Z.CARD + 3, alpha)
    pTextCentered(chipX + chipW * 0.5, chipY + 4.2 * s, tostring(i), 11.5 * s, hover and C.ACCENT_LIGHT or C.ACCENT, Z.TEXT, alpha)
    drawGameIcon(g.id, cx + cw - 30 * s, cy + 28 * s, s, hover and C.ACCENT_LIGHT or C.TEXT_DIM, Z.ICON, alpha)
    pText(cx + 14 * s, cy + 48 * s, g.name, 18 * s, hover and C.WHITE or C.TEXT, Z.TEXT, alpha)
    pText(cx + 14 * s, cy + 80 * s, g.desc1, 11.5 * s, C.TEXT_DIM, Z.TEXT, alpha)
    pText(cx + 14 * s, cy + 98 * s, g.desc2, 11 * s, C.TEXT_MUTED, Z.TEXT, alpha)
    local lcol = hover and C.ACCENT_LIGHT or C.ACCENT
    pText(cx + 14 * s, cy + ch - 34 * s, "LAUNCH  >", 11 * s, lcol, Z.TEXT, alpha)
    roundRect(cx + 14 * s, cy + ch - 15 * s, (hover and 64 or 40) * s, 2 * s, 1 * s, C.ACCENT, Z.ACCENT, alpha)
  end

  pTextCentered(bx + w * 0.5, by + 360 * s, "Click a card or press 1 / 2 / 3 to launch a game manually", 11.5 * s, C.TEXT_DIM, Z.TEXT, alpha)
  pTextCentered(bx + w * 0.5, by + h - 30 * s, "Solis Loader v" .. VERSION .. "  ·  RightShift closes", 10.5 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha)
end

local function renderKey(alphaMul)
  local s = S.scale
  local x, y, w, h = S.lx, S.ly, S.lw, S.lh
  local st = (S.mode == "fading") and 10 or S.t
  local appear = easeOutCubic(clamp01(st / 0.30))
  local dy = (1 - appear) * 22 * s
  local alpha = appear * alphaMul
  local pulse = 0.5 + 0.5 * math.sin(S.clock * 4.0)
  local bx, by = x, y + dy

  drawCard(bx, by, w, h, s, alpha, pulse, S.clock)
  drawLogo(bx + 26 * s, by + 22 * s, 44 * s, alpha, pulse, S.clock)
  pText(bx + 82 * s, by + 25 * s, "SOLIS", 18 * s, C.TEXT, Z.TEXT, alpha, false, true, mixColor(C.BG_CARD, C.ACCENT, 0.5))
  pText(bx + 82 * s, by + 47 * s, "license  ·  v" .. VERSION, 10.5 * s, C.TEXT_DIM, Z.TEXT_DIM, alpha)
  drawCloseX(dy, alpha, S.hoverClose)

  pText(bx + 26 * s, by + 86 * s, "License activation", 24 * s, C.TEXT, Z.TEXT, alpha)
  pText(bx + 26 * s, by + 120 * s, "Enter your license key to unlock SOLIS", 12.5 * s, C.TEXT_DIM, Z.TEXT, alpha)

  local ir = S.rects.input
  local ix, iy, iw, ih = ir.x, ir.y + dy, ir.w, ir.h
  roundRect(ix - 1.5 * s, iy - 1.5 * s, iw + 3 * s, ih + 3 * s, 11 * s, C.ACCENT_DEEP, Z.CARD + 1, (0.55 + 0.3 * pulse) * alpha)
  roundRect(ix, iy, iw, ih, 10 * s, mixColor(C.BORDER, C.ACCENT, 0.65), Z.CARD + 2, alpha)
  roundRect(ix + 1.5 * s, iy + 1.5 * s, iw - 3 * s, ih - 3 * s, 8.5 * s, C.BG, Z.CARD + 3, alpha)
  if #S.keyInput == 0 then
    pText(ix + 14 * s, iy + (ih - 14 * s) * 0.5 - 1 * s, "Paste or type your key…", 14 * s, C.TEXT_MUTED, Z.TEXT, alpha)
  else
    local shown = S.keyInput
    if #shown > 34 then shown = shown:sub(#shown - 33) end
    local shownObj = pText(ix + 14 * s, iy + (ih - 15 * s) * 0.5 - 1 * s, shown, 15 * s, C.TEXT, Z.TEXT, alpha)
    if not S.keyWait and (S.clock * 2) % 1 < 0.55 then
      local cx = ix + 14 * s + textWidthOf(shownObj, shown, 15 * s) + 2 * s
      roundRect(cx, iy + 13 * s, 1.8 * s, ih - 26 * s, 0.9 * s, C.ACCENT, Z.TEXT, alpha)
    end
  end

  local scol = C.TEXT_DIM
  if S.keyStatusKind == "error" then scol = C.DANGER
  elseif S.keyStatusKind == "ok" then scol = C.SUCCESS
  elseif S.keyStatusKind == "warn" then scol = C.WARN end
  pText(ix, by + 210 * s, S.keyStatus, 12 * s, scol, Z.TEXT, alpha)

  drawButton(S.rects.paste, dy, "Paste", false, S.hoverPaste, s, alpha)
  drawButton(S.rects.activate, dy, "Activate", true, S.hoverActivate, s, alpha)

  pTextCentered(bx + w * 0.5, by + h - 28 * s, "Solis Loader v" .. VERSION .. "  ·  Ctrl+V paste  ·  Enter activate  ·  Esc close", 10 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha)
end

local function renderError(alphaMul)
  local s = S.scale
  local x, y, w, h = S.lx, S.ly, S.lw, S.lh
  local st = (S.mode == "fading") and 10 or S.t
  local appear = easeOutCubic(clamp01(st / 0.26))
  local dy = (1 - appear) * 22 * s
  local alpha = appear * alphaMul
  local pulse = 0.5 + 0.5 * math.sin(S.clock * 4.2)
  local bx, by = x, y + dy

  drawCard(bx, by, w, h, s, alpha, pulse, S.clock)
  pCircle(bx + 34 * s, by + 40 * s, 5 * s, C.DANGER, Z.TEXT, alpha, true)
  pCircle(bx + 34 * s, by + 40 * s, (8 + 2 * pulse) * s, C.DANGER, Z.TEXT, 0.3 * alpha, false, 1.3 * s)
  pText(bx + 50 * s, by + 28 * s, "Launch failed", 20 * s, C.TEXT, Z.TEXT, alpha)
  drawCloseX(dy, alpha, S.hoverClose)

  for i = 1, S.errorCount do
    local ly2 = by + 82 * s + (i - 1) * 19 * s
    local col = (i == 1) and C.ACCENT_LIGHT or C.TEXT_DIM
    pText(bx + 26 * s, ly2, S.errorLines[i], 12.5 * s, col, Z.TEXT, alpha)
  end

  drawButton(S.rects.closeBtn, dy, "Close", true, S.hoverCloseBtn, s, alpha)
  pTextCentered(bx + w * 0.5, by + h - 28 * s, "Solis Loader v" .. VERSION .. "  ·  Esc closes", 10.5 * s, C.TEXT_MUTED, Z.TEXT_DIM, alpha)
end

local function renderFrame()
  if not S.running and S.mode ~= "error" then return end
  if not draw.ok then return end
  resetFrame()
  local screen = activeScreen()
  computeLayout(screen)
  local alphaMul = 1
  if S.mode == "fading" then alphaMul = 1 - easeOutCubic(clamp01(S.fade)) end
  local bT
  if screen == "splash" then
    bT = S.splashT or 0
  elseif S.mode == "fading" then
    bT = 10
  else
    bT = S.t
  end
  local bPulse = 0.5 + 0.5 * math.sin((bT or 0) * 4.6)
  renderBackdrop(easeOutCubic(clamp01((bT or 0) / 0.30)), alphaMul, bPulse, S.clock)
  if screen == "splash" then
    renderSplash(alphaMul)
  elseif screen == "unsupported" then
    renderUnsupported(alphaMul)
  elseif screen == "key" then
    renderKey(alphaMul)
  elseif screen == "error" then
    renderError(alphaMul)
  end
  hideUnused()
end

readXY = function(v)
  if v == nil then return nil, nil end
  local okX, x = pcall(indexKey, v, "X")
  local okY, y = pcall(indexKey, v, "Y")
  if okX and okY and type(x) == "number" and type(y) == "number" then return x, y end
  return nil, nil
end

local function insetOffset()
  local gui = services.GuiService
  if gui ~= nil then
    local ok, inset = pcall(getGuiInsetMethod, gui)
    if ok and inset ~= nil then
      local ix, iy = readXY(inset)
      return ix or 0, iy or 0
    end
  end
  return 0, 0
end

local function updateMouse()
  local uis = services.UserInputService
  if uis == nil then return end
  local ok, loc = pcall(getMouseLocationMethod, uis)
  if ok and loc ~= nil then
    local x, y = readXY(loc)
    if x ~= nil then
      local ix, iy = insetOffset()
      S.mouseX = x - ix
      S.mouseY = y - iy
    end
  end
end

local function mouseUnlock()
  local uis = services.UserInputService
  if uis == nil then return end
  if not S.mouseSaved then
    local okO, cur = pcall(indexKey, uis, "MouseBehavior")
    if okO then S.origMouseBehavior = cur end
    S.mouseSaved = true
  end
  if EnumLib == nil then return end
  local okM, mb = pcall(indexKey, EnumLib, "MouseBehavior")
  if not okM or mb == nil then return end
  local okD, def = pcall(indexKey, mb, "Default")
  if not okD or def == nil then return end
  local okC, cur = pcall(indexKey, uis, "MouseBehavior")
  if okC and cur ~= def then
    pcall(setFieldStrict, uis, "MouseBehavior", def)
  end
end

local function mouseRestore()
  if not S.mouseSaved then return end
  local uis = services.UserInputService
  if uis ~= nil and S.origMouseBehavior ~= nil then
    pcall(setFieldStrict, uis, "MouseBehavior", S.origMouseBehavior)
  end
  S.mouseSaved = false
end

local function updateHover(screen)
  S.hoverCard = 0
  S.hoverClose = false
  S.hoverActivate = false
  S.hoverPaste = false
  S.hoverCloseBtn = false
  if S.mode == "fading" then return end
  local mx, my = S.mouseX, S.mouseY
  if inRect(mx, my, S.rects.close) then S.hoverClose = true end
  if screen == "unsupported" then
    for i = 1, 3 do
      if inRect(mx, my, S.rects.cards[i]) then S.hoverCard = i end
    end
  elseif screen == "key" then
    S.hoverActivate = inRect(mx, my, S.rects.activate)
    S.hoverPaste = inRect(mx, my, S.rects.paste)
  elseif screen == "error" then
    S.hoverCloseBtn = inRect(mx, my, S.rects.closeBtn)
  end
end

local DIGIT_KEY_CHARS = {
  Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
  Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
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
  local kc = safeIndex(EnumLib, "KeyCode")
  if kc == nil then return false end
  local left = safeIndex(kc, "LeftControl")
  if left ~= nil then
    local ok, down = pcall(isKeyDownMethod, uis, left)
    if ok and down == true then return true end
  end
  local right = safeIndex(kc, "RightControl")
  if right ~= nil then
    local ok, down = pcall(isKeyDownMethod, uis, right)
    if ok and down == true then return true end
  end
  return false
end

local stopLoop, startLoop, connectInputs, disconnectInputs, exposeHandle, unexposeHandle
local launchNow, closeLoader, showError

local api = {
  version = VERSION,
  KeyGate = KeyGate,
  DETECT = DETECT,
  GAMES = GAMES,
  EMBEDDED = EMBEDDED,
}

exposeHandle = function()
  if type(getgenv) ~= "function" then return end
  local ok, g = pcall(getgenv)
  if ok and type(g) == "table" then
    g.SolisLoader = api
  end
end

unexposeHandle = function()
  if type(getgenv) ~= "function" then return end
  local ok, g = pcall(getgenv)
  if ok and type(g) == "table" and g.SolisLoader == api then
    g.SolisLoader = nil
  end
end

local function onKeyValidated(token, ok, msg)
  if S.keyToken ~= token then return end
  S.keyResult = (ok == true)
  S.keyResultMsg = msg
end

local function submitKey()
  if S.keyWait then return end
  local key = trim(S.keyInput)
  if key == "" then
    S.keyStatus = "Enter a license key"
    S.keyStatusKind = "warn"
    return
  end
  S.keyWait = true
  S.keyStatus = "Checking…"
  S.keyStatusKind = "dim"
  S.keyToken = S.keyToken + 1
  local token = S.keyToken
  local validate = KeyGate.validate
  if type(validate) ~= "function" then
    onKeyValidated(token, true)
    return
  end
  local cb = function(ok, msg) onKeyValidated(token, ok, msg) end
  local ok, err = pcall(validate, key, cb)
  if not ok then
    S.keyWait = false
    S.keyResult = false
    S.keyResultMsg = "Validation error: " .. firstLine(err)
  end
end

local function pasteClipboard()
  if S.mode ~= "key" then return end
  local getClipboard = loaderExecFn("getclipboard", getclipboard)
  if type(getClipboard) ~= "function" then
    S.keyStatus = "Clipboard unavailable"
    S.keyStatusKind = "warn"
    return
  end
  local ok, txt = pcall(getClipboard)
  if not ok or type(txt) ~= "string" then
    S.keyStatus = "Clipboard unavailable"
    S.keyStatusKind = "warn"
    return
  end
  local clean = (txt:gsub("%s+", ""))
  if #clean == 0 then
    S.keyStatus = "Clipboard empty"
    S.keyStatusKind = "warn"
    return
  end
  local room = 64 - #S.keyInput
  if room > 0 then
    if #clean > room then clean = clean:sub(1, room) end
    S.keyInput = S.keyInput .. clean
  end
  S.keyStatus = "Pasted from clipboard"
  S.keyStatusKind = "dim"
end

local function appendKeyChar(ch)
  if ch == nil then return end
  if #S.keyInput >= 64 then return end
  S.keyInput = S.keyInput .. ch
  if S.keyStatusKind == "error" then
    S.keyStatus = "Enter your license key"
    S.keyStatusKind = "dim"
  end
end

local function splashProgress(t, detected, gameId)
  if not detected then return lerp(0, 0.18, easeOutCubic(clamp01(t / DETECT_AT))) end
  if gameId == nil then return lerp(0.18, 0.55, easeInOutCubic(clamp01((t - DETECT_AT) / (UNSUPPORTED_AT - DETECT_AT)))) end
  if t < FOUND_END then return lerp(0.18, 0.52, easeInOutCubic(clamp01((t - DETECT_AT) / (FOUND_END - DETECT_AT)))) end
  if t < LOAD_END then return lerp(0.52, 0.86, easeInOutCubic(clamp01((t - FOUND_END) / (LOAD_END - FOUND_END)))) end
  return lerp(0.86, 1.0, easeOutCubic(clamp01((t - LOAD_END) / (SPLASH_END - LOAD_END))))
end

local function splashStatus(t, detected, gameId)
  if not detected then return "Detecting game…" end
  if gameId == nil then return "Unsupported game" end
  local g = GAME_BY_ID[gameId]
  local name = g ~= nil and g.name or string.upper(tostring(gameId))
  local module = g ~= nil and g.module or tostring(gameId)
  if t < FOUND_END then return "Found " .. name end
  if t < LOAD_END then return "Loading " .. module .. "…" end
  return "Launching…"
end

local function runDetect()
  S.detected = true
  local gameId, source, info = detectGame()
  S.detectedGame = gameId
  S.detectedSource = source
  if info ~= nil then
    S.placeId = info.placeId
    S.gameId = info.gameId
  end
end

local function setMode(m)
  S.mode = m
  S.t = 0
  S.skip = false
  S.hoverCard = 0
  S.hoverClose = false
  S.hoverActivate = false
  S.hoverPaste = false
  S.hoverCloseBtn = false
  if m == "splash" then
    S.splashT = 0
    S.detected = false
    S.detectedGame = nil
    S.detectedSource = nil
    S.progress = 0
    S.status = "Detecting game…"
    S.statusPrev = ""
    S.statusAnim = 1
  elseif m == "key" then
    S.keyInput = ""
    S.keyStatus = "Enter your license key"
    S.keyStatusKind = "dim"
    S.keyWait = false
    S.keyResult = nil
    S.keyResultMsg = nil
  elseif m == "error" then
    S.fade = 0
  end
end

local function beginFade(from, nextMode)
  S.fadeFrom = from
  S.fadeNext = nextMode
  S.mode = "fading"
  S.t = 0
  S.fade = 0
end

local function chooseGame(gameId)
  if gameId == nil then return end
  if S.mode == "fading" or S.mode == "closed" or S.mode == "launched" then return end
  if GAME_BY_ID[gameId] == nil then return end
  S.pendingGame = gameId
  local nextMode = (KeyGate.enabled == true and not S.keyValidated) and "key" or "launch"
  beginFade(activeScreen(), nextMode)
end

local function wrapErrorLines(msg)
  S.errorCount = 0
  local text = (tostring(msg or "Failed to load"):gsub("[\r\n]+", " "))
  local maxLines, maxChars = 5, 58
  local pos = 1
  local len = #text
  while pos <= len and S.errorCount < maxLines do
    local remaining = len - pos + 1
    local line
    if remaining <= maxChars then
      line = text:sub(pos)
      pos = len + 1
    else
      line = text:sub(pos, pos + maxChars - 1)
      local sp = line:match(".*()%s")
      if sp ~= nil and sp > 18 then
        line = line:sub(1, sp - 1)
        pos = pos + sp
      else
        pos = pos + maxChars
      end
    end
    S.errorCount = S.errorCount + 1
    S.errorLines[S.errorCount] = line
  end
  for i = S.errorCount + 1, #S.errorLines do S.errorLines[i] = nil end
end

showError = function(msg)
  S.errorMsg = msg
  wrapErrorLines(msg)
  S.mode = "error"
  S.t = 0
  S.fade = 0
  S.hoverCard = 0
  S.hoverCloseBtn = false
  S.skip = false
  if not S.running then
    S.running = true
    connectInputs()
    startLoop()
    exposeHandle()
    mouseUnlock()
  end
end

launchNow = function(gameId)
  gameId = gameId or S.pendingGame or S.detectedGame
  if gameId == nil or GAME_BY_ID[gameId] == nil then
    showError("Failed to load: unknown game '" .. tostring(gameId) .. "'")
    return false
  end
  local src, origin = resolveSource(gameId)
  if type(src) ~= "string" or #src == 0 then
    showError("Failed to load: " .. GAME_BY_ID[gameId].module .. " script not found")
    return false
  end
  local ls = loaderExecFn("loadstring", loadstring) or loaderExecFn("load", load)
  if type(ls) ~= "function" then ls = load end
  if type(ls) ~= "function" then
    showError("Failed to load: loadstring unavailable")
    return false
  end
  local okC, chunk, cerr = pcall(ls, src, "=Solis_" .. gameId)
  if not okC then
    showError("Failed to load: " .. firstLine(chunk))
    return false
  end
  if type(chunk) ~= "function" then
    showError("Failed to load: " .. firstLine(cerr or "compile error"))
    return false
  end
  S.pendingGame = gameId
  S.launchedSource = origin

  publishLauncher(gameId, origin)

  S.running = false
  stopLoop()
  disconnectInputs()
  destroyAllDrawings()
  mouseRestore()
  unexposeHandle()
  S.mode = "launching"
  local function finishLaunch()
    local okR, rerr = xpcall(chunk, debugTrace)
    if okR then
      S.mode = "launched"
      S.t = 0
      S.launchedGame = gameId
      S.launchCount = S.launchCount + 1
      return true
    end
    S.lastRuntimeError = tostring(rerr)
    showError("Failed to load: " .. firstLine(rerr))
    return false
  end

  if type(task) == "table" and type(task.defer) == "function" then
    local okD = pcall(task.defer, finishLaunch)
    if okD then return true end
  end
  return finishLaunch()
end

closeLoader = function()
  if S.mode == "closed" then return end
  S.running = false
  stopLoop()
  disconnectInputs()
  destroyAllDrawings()
  mouseRestore()
  unexposeHandle()
  S.mode = "closed"
  S.t = 0
end

api.launch = function(gameId) return launchNow(gameId) end
api.close = function() return closeLoader() end
api.detect = function() return detectGame() end
api.resolveSource = function(gameId) return resolveSource(gameId) end
api.getState = function() return S end
api.render = function() return renderFrame() end

local function handleKey(name)
  if name == nil then return end
  if name == "Escape" or name == "RightShift" then
    closeLoader()
    return
  end
  if S.mode == "fading" then return end
  local screen = S.mode
  if screen == "splash" then
    if name == "Space" or name == "Return" or name == "KeypadEnter" then S.skip = true end
  elseif screen == "unsupported" then
    if name == "One" or name == "KeypadOne" then chooseGame(GAMES[1].id)
    elseif name == "Two" or name == "KeypadTwo" then chooseGame(GAMES[2].id)
    elseif name == "Three" or name == "KeypadThree" then chooseGame(GAMES[3].id)
    end
  elseif screen == "key" then
    if name == "Backspace" then
      if #S.keyInput > 0 then S.keyInput = S.keyInput:sub(1, #S.keyInput - 1) end
      if #S.keyInput == 0 then
        S.keyStatus = "Enter your license key"
        S.keyStatusKind = "dim"
      end
    elseif name == "Return" or name == "KeypadEnter" then
      submitKey()
    elseif name == "V" and ctrlDown() then
      pasteClipboard()
    else
      appendKeyChar(keyNameToChar(name))
    end
  elseif screen == "error" then
    if name == "Return" or name == "KeypadEnter" or name == "Space" then closeLoader() end
  end
end

local function handlePointerClick(px, py)
  if S.mode == "fading" or S.mode == "closed" or S.mode == "launched" then return end
  if inRect(px, py, S.rects.close) then closeLoader(); return end
  local screen = S.mode
  if screen == "splash" then
    S.skip = true
  elseif screen == "unsupported" then
    for i = 1, 3 do
      if inRect(px, py, S.rects.cards[i]) then chooseGame(GAMES[i].id); return end
    end
  elseif screen == "key" then
    if inRect(px, py, S.rects.activate) then submitKey()
    elseif inRect(px, py, S.rects.paste) then pasteClipboard() end
  elseif screen == "error" then
    if inRect(px, py, S.rects.closeBtn) then closeLoader() end
  end
end

local activeTouch = nil
local usingTouch = false

local function handleInputBeganInner(input)
  if EnumLib == nil then return end
  local uit = safeIndex(input, "UserInputType")
  local ui = safeIndex(EnumLib, "UserInputType")
  if ui == nil then return end
  if uit == safeIndex(ui, "Touch") then

    if activeTouch == nil then
      activeTouch = input
      usingTouch = true
      local x, y = readXY(safeIndex(input, "Position"))
      if x ~= nil then
        local ix, iy = insetOffset()
        S.mouseX, S.mouseY = x - ix, y - iy
        updateHover(activeScreen())
        handlePointerClick(S.mouseX, S.mouseY)
      end
    end
  elseif uit == safeIndex(ui, "MouseButton1") then
    updateMouse()
    handlePointerClick(S.mouseX, S.mouseY)
  elseif uit == safeIndex(ui, "Keyboard") then
    local kc = safeIndex(input, "KeyCode")
    local name = kc ~= nil and safeIndex(kc, "Name") or nil
    if name ~= nil then handleKey(name) end
  end
end

local function onInputBegan(input, gameProcessed)
  if not S.running or input == nil then return end
  local ok, err = pcall(handleInputBeganInner, input)
  if not ok then S.lastError = tostring(err) end
end

local function handleInputChangedInner(input)
  local uit = safeIndex(input, "UserInputType")
  local ui = safeIndex(EnumLib, "UserInputType")
  if ui == nil then return end
  if uit == safeIndex(ui, "MouseMovement") and not usingTouch then
    updateMouse()
  elseif uit == safeIndex(ui, "Touch") then
    if activeTouch == nil or input == activeTouch then
      activeTouch = activeTouch or input
      usingTouch = true
      local x, y = readXY(safeIndex(input, "Position"))
      if x ~= nil then
        local ix, iy = insetOffset()
        S.mouseX, S.mouseY = x - ix, y - iy
      end
    end
  end
end

local function onInputChanged(input, gameProcessed)
  if not S.running or input == nil then return end
  local ok, err = pcall(handleInputChangedInner, input)
  if not ok then S.lastError = tostring(err) end
end

local function handleInputEndedInner(input)
  local uit = safeIndex(input, "UserInputType")
  local ui = EnumLib ~= nil and safeIndex(EnumLib, "UserInputType") or nil
  if ui ~= nil and uit == safeIndex(ui, "Touch") then
    if activeTouch == nil or input == activeTouch then
      activeTouch = nil
      usingTouch = false
    end
  end
end

local function onInputEnded(input, gameProcessed)
  if not S.running or input == nil then return end
  local ok, err = pcall(handleInputEndedInner, input)
  if not ok then S.lastError = tostring(err) end
end

local inputConns = {}
connectInputs = function()
  if #inputConns > 0 then return end
  local uis = services.UserInputService
  if uis == nil then return end
  local sigB = safeIndex(uis, "InputBegan")
  if sigB ~= nil then
    local ok, conn = pcall(connectSignal, sigB, onInputBegan)
    if ok and conn ~= nil then inputConns[#inputConns + 1] = conn end
  end
  local sigC = safeIndex(uis, "InputChanged")
  if sigC ~= nil then
    local ok, conn = pcall(connectSignal, sigC, onInputChanged)
    if ok and conn ~= nil then inputConns[#inputConns + 1] = conn end
  end
  local sigE = safeIndex(uis, "InputEnded")
  if sigE ~= nil then
    local ok, conn = pcall(connectSignal, sigE, onInputEnded)
    if ok and conn ~= nil then inputConns[#inputConns + 1] = conn end
  end
end

disconnectInputs = function()
  for i = 1, #inputConns do pcall(disconnectConn, inputConns[i]) end
  for i = #inputConns, 1, -1 do inputConns[i] = nil end
end

local function stepLogic(dt)
  S.clock = S.clock + dt
  updateViewport()

  if not usingTouch then updateMouse() end
  local screen = activeScreen()
  computeLayout(screen)
  updateHover(screen)
  mouseUnlock()

  local mode = S.mode
  if mode == "splash" then
    S.t = S.t + dt
    S.splashT = S.t
    if not S.detected and (S.splashT >= DETECT_AT or S.skip) then runDetect() end
    S.progress = splashProgress(S.splashT, S.detected, S.detectedGame)
    local newStatus = splashStatus(S.splashT, S.detected, S.detectedGame)
    if newStatus ~= S.status then
      S.statusPrev = S.status
      S.statusAnim = 0
    end
    S.status = newStatus
    S.statusAnim = clamp01((S.statusAnim or 1) + dt / STATUS_FADE)
    if S.detected then
      if S.detectedGame ~= nil then
        if S.skip or S.splashT >= SPLASH_END then
          S.progress = 1
          if S.status ~= "Launching…" then
            S.statusPrev = S.status
            S.statusAnim = 0
            S.status = "Launching…"
          end
          S.pendingGame = S.detectedGame
          local nextMode = (KeyGate.enabled == true and not S.keyValidated) and "key" or "launch"
          beginFade("splash", nextMode)
        end
      else
        if S.skip or S.splashT >= UNSUPPORTED_AT then
          beginFade("splash", "unsupported")
        end
      end
    end
  elseif mode == "fading" then
    S.t = S.t + dt
    S.statusAnim = clamp01((S.statusAnim or 1) + dt / 0.18)
    S.fade = clamp01(S.t / FADE_DUR)
    if S.fade >= 1 then
      local nxt = S.fadeNext
      if nxt == "launch" then
        launchNow(S.pendingGame)
      elseif nxt == "key" then
        setMode("key")
      elseif nxt == "unsupported" then
        setMode("unsupported")
      end
    end
  elseif mode == "unsupported" then
    S.t = S.t + dt
  elseif mode == "key" then
    S.t = S.t + dt
    if S.keyResult ~= nil then
      local accepted = S.keyResult
      local msg = S.keyResultMsg
      S.keyResult = nil
      S.keyResultMsg = nil
      S.keyWait = false
      if accepted then
        S.keyValidated = true
        S.keyStatus = "Key accepted"
        S.keyStatusKind = "ok"
        S.pendingGame = S.pendingGame or S.detectedGame
        if S.pendingGame ~= nil then beginFade("key", "launch") end
      else
        S.keyStatus = msg ~= nil and tostring(msg) or "Invalid key"
        S.keyStatusKind = "error"
      end
    end
  elseif mode == "error" then
    S.t = S.t + dt
  end
end

local renderConn = nil
local renderKind = nil
local function stepFrame(dt)
  if not S.running then return end
  dt = clamp(tonumber(dt) or (1 / 60), 0.0005, 0.15)
  local ok, err = xpcall(stepLogic, debugTrace, dt)
  if not ok then S.lastError = tostring(err) end
  if S.running or S.mode == "error" then
    local ok2, err2 = xpcall(renderFrame, debugTrace)
    if not ok2 then S.lastError = tostring(err2) end
  end
end
local function onRenderStepped(dt) stepFrame(dt) end
local function onHeartbeat(dt) stepFrame(dt) end

stopLoop = function()
  if renderConn ~= nil then
    pcall(disconnectConn, renderConn)
    renderConn = nil
  end
  renderKind = nil
end

startLoop = function()
  if renderConn ~= nil or not S.running then return end
  local rs = services.RunService
  if rs == nil then return end
  local sigR = safeIndex(rs, "RenderStepped")
  if sigR ~= nil then
    local ok, conn = pcall(connectSignal, sigR, onRenderStepped)
    if ok and conn ~= nil then
      renderConn = conn
      renderKind = "RenderStepped"
      return
    end
  end
  local sigH = safeIndex(rs, "Heartbeat")
  if sigH ~= nil then
    local ok, conn = pcall(connectSignal, sigH, onHeartbeat)
    if ok and conn ~= nil then
      renderConn = conn
      renderKind = "Heartbeat"
    end
  end
end

local function start()
  probeDraw()
  collectServices()
  S.running = true
  S.mode = "splash"
  S.t = 0
  S.clock = 0
  S.splashT = 0
  S.detected = false
  S.detectedGame = nil
  S.detectedSource = nil
  S.placeId = nil
  S.gameId = nil
  S.pendingGame = nil
  S.skip = false
  S.fade = 0
  S.progress = 0
  S.status = "Detecting game…"
  S.statusPrev = ""
  S.statusAnim = 1
  S.launchCount = 0
  S.launchedGame = nil
  S.launchedSource = nil
  S.lastError = nil
  updateViewport()
  computeLayout("splash")
  mouseUnlock()
  connectInputs()
  startLoop()
  exposeHandle()
  local ok, err = xpcall(renderFrame, debugTrace)
  if not ok then S.lastError = tostring(err) end
  return api
end

return start()
