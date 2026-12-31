local function solisFetch(url)
  local ok, body = pcall(function()
    return game:HttpGet(url)
  end)
  if ok and type(body) == "string" and #body > 0 then
    return body
  end
  return nil
end

local function solisRun(src)
  if type(src) ~= "string" or #src == 0 then
    return false
  end
  local okLoad, chunk = pcall(function()
    if type(loadstring) == "function" then
      return loadstring(src, "=SOLIS")
    end
    return load(src, "=SOLIS")
  end)
  if not okLoad or type(chunk) ~= "function" then
    return false
  end
  local ok, err = pcall(chunk)
  if not ok then
    local log = warn or print
    if type(log) == "function" then
      log("[SOLIS] " .. tostring(err))
    end
  end
  return ok
end

local sourceUrl = table.concat({
  "https",
  "://",
  "api",
  ".luarmor",
  ".net",
  "/files/v4/loaders/",
  "9e0d2c82cf62b0042d033443f8d8aa4e",
  ".lua",
})

local body = solisFetch(sourceUrl)
if body then
  solisRun(body)
else
  local log = warn or print
  if type(log) == "function" then
    log("[SOLIS] loader download failed - check your connection and try again")
  end
end
