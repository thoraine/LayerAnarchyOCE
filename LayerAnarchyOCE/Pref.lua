local _, LA = ...

-- Preferred Play language/location matching and persistent cross-region bounce memory.
-- Outside a group, WoW Forever routes players back to their Preferred Play shard pool;
-- while autoLeave is on we skip/decline known-mismatched and previously bounced hosts.
local Pref = {}
LA.Pref = Pref

local DAY = 86400
local PREF_KEEP, PREF_MAX = 7 * DAY, 9999
local BOUNCE_KEEP, BOUNCE_MAX = 7 * DAY, 300
local EMPTY = {}

local prefRequested, prefLogged
local livePrefs = {}

local function wholePref(v) return type(v) == "number" and v >= 0 and v <= PREF_MAX and v % 1 == 0 end

local function pruneBounced(b, now)
  local cutoff, keys = now - BOUNCE_KEEP, {}
  for key, e in pairs(b) do
    if type(e) ~= "table" or not e.at or e.at < cutoff then
      b[key] = nil
    else
      keys[#keys + 1] = key
    end
  end
  if #keys <= BOUNCE_MAX then return end
  table.sort(keys, function(x, y) return b[x].at > b[y].at end)
  for i = BOUNCE_MAX + 1, #keys do b[keys[i]] = nil end
end

function Pref.Init()
  local db = LA.db
  if not db then return end
  db.bounced = db.bounced or {}
  pruneBounced(db.bounced, time())
end

function Pref.Own()
  if not (C_AccountServices and C_AccountServices.GetPreferredPlaySettings) then return nil end
  local loaded, lang, loc = C_AccountServices.GetPreferredPlaySettings()
  loaded, lang, loc = LA.Safe(loaded), LA.Safe(lang), LA.Safe(loc)
  if loaded == true and wholePref(lang) and wholePref(loc) then
    local pair = ("%d.%d"):format(lang, loc)
    if prefLogged ~= pair then
      prefLogged = pair
      LA.Log("pref", pair)
    end
    return pair
  end
  if not prefRequested then
    prefRequested = true
    pcall(C_AccountServices.RequestPreferredPlaySettings)
  end
end

function Pref.Strict() return LA.Setting("autoLeave") == true end

function Pref.Match(pair)
  local mine = Pref.Own()
  if not (mine and pair) then return nil end
  return pair == mine
end

function Pref.Of(key)
  if not key then return nil end
  local now = time()
  local live = livePrefs[key]
  if live and now - live.at <= PREF_KEEP then return live.pref end
  local ls = LA.db and LA.db.nets and LA.db.nets.layerswap
  local e = ls and ls.book and ls.book[key]
  if e and e.pref and now - (e.prefAt or 0) <= PREF_KEEP then return e.pref end
end

function Pref.Status(key)
  local m = Pref.Match(Pref.Of(key))
  if m == true then return "match" end
  if m == false then return "mismatch" end
  return "unknown"
end

function Pref.ClearBounce(key)
  local b = key and LA.db and LA.db.bounced
  if b then b[key] = nil end
end

function Pref.Remember(key, pair)
  if not (key and pair) then return end
  livePrefs[key] = { pref = pair, at = time() }
  if Pref.Match(pair) == true then Pref.ClearBounce(key) end
end

function Pref.NoteBounce(key)
  local b = key and LA.db and LA.db.bounced
  if not b then return end
  local now = time()
  b[key] = { at = now, pref = Pref.Own() }
  pruneBounced(b, now)
end

function Pref.Bounced(key)
  local b = key and LA.db and LA.db.bounced
  local e = b and b[key]
  if type(e) ~= "table" or not e.at then return false end
  if time() - e.at >= BOUNCE_KEEP then
    b[key] = nil
    return false
  end
  local mine = Pref.Own()
  if mine and e.pref and e.pref ~= mine then return false end
  return true
end

function Pref.Blocked(key)
  if not key then return false end
  local status = Pref.Status(key)
  if status == "mismatch" then return true end
  if status == "match" then return false end
  return Pref.Bounced(key)
end

function Pref.Summary()
  local mine, now = Pref.Own(), time()
  local matched, mismatched, bouncedN = 0, 0, 0
  local ls = LA.db and LA.db.nets and LA.db.nets.layerswap
  for _, e in pairs(ls and ls.book or EMPTY) do
    if e.pref and now - (e.prefAt or 0) <= PREF_KEEP then
      if mine and e.pref == mine then matched = matched + 1
      elseif mine then mismatched = mismatched + 1 end
    end
  end
  for key in pairs(LA.db and LA.db.bounced or EMPTY) do
    if Pref.Bounced(key) then bouncedN = bouncedN + 1 end
  end
  local mode = Pref.Strict() and "strict region match" or "any region – auto-leave off"
  return ("%s (%s) · cached %d matching, %d other region · %d bounced remembered"):format(
    mine or "unknown", mode, matched, mismatched, bouncedN)
end
