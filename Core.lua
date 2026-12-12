local ADDON, ns = ...
local L = ns.L

local DEFAULTS = {
  autoChatLog = true,  -- turn on /chatlog at login
  anonymize = false,   -- hide other players' names in the window
  gap = 300,           -- seconds of silence that end a conversation
  engaged = 60,        -- in /say, someone must talk within this many seconds of you to count
  minMine = 2,         -- lines you must say for a conversation to be kept
  minTheirs = 2,       -- lines the others must say
  maxConversations = 300,
  maxLines = 2000,
  channels = { SAY = true, YELL = false, PARTY = true, RAID = true, WHISPER = true, GUILD = false },
}

-- Channels where anyone nearby can talk: lines from people who never talk with you are dropped.
local PUBLIC = { SAY = true, YELL = true, GUILD = true }

local EVENTS = {
  CHAT_MSG_SAY = "SAY",
  CHAT_MSG_YELL = "YELL",
  CHAT_MSG_PARTY = "PARTY",
  CHAT_MSG_PARTY_LEADER = "PARTY",
  CHAT_MSG_RAID = "RAID",
  CHAT_MSG_RAID_LEADER = "RAID",
  CHAT_MSG_WHISPER = "WHISPER",
  CHAT_MSG_WHISPER_INFORM = "WHISPER",
  CHAT_MSG_GUILD = "GUILD",
}

local db, current
local listeners = {}

local function say(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffOverheard:|r " .. msg)
end
ns.say = say

local function short(name)
  if not name or name == "" then return "?" end
  if Ambiguate then return Ambiguate(name, "none") end
  return (name:gsub("%-.*$", ""))
end

function ns.OnChange(fn) listeners[#listeners + 1] = fn end
local function changed() for _, fn in ipairs(listeners) do pcall(fn) end end

-- Drop the noise from a finished conversation and decide whether to keep it.
local function finish(conv)
  if not conv or not conv.open then return end
  conv.open = nil

  local mine = {}
  for _, l in ipairs(conv.lines) do
    if l.me then mine[#mine + 1] = l.t end
  end
  local function engaged(t)
    for _, m in ipairs(mine) do
      if math.abs(m - t) <= db.settings.engaged then return true end
    end
    return false
  end

  -- Party, raid and whispers are always kept. In public channels someone counts only if they said
  -- at least two things and one of them came right before or after something you said.
  local count, near, private = {}, {}, {}
  for _, l in ipairs(conv.lines) do
    if not l.me then
      count[l.who] = (count[l.who] or 0) + 1
      if not PUBLIC[l.ch] then private[l.who] = true
      elseif engaged(l.t) then near[l.who] = true end
    end
  end
  local talkedBack = {}
  for who, n in pairs(count) do
    if private[who] or (near[who] and n >= 2) then talkedBack[who] = true end
  end

  local kept, people, theirs = {}, {}, 0
  for _, l in ipairs(conv.lines) do
    if l.me or talkedBack[l.who] then
      kept[#kept + 1] = l
      if not l.me then
        theirs = theirs + 1
        local p = people[l.who] or { n = 0, class = conv.people[l.who] and conv.people[l.who].class }
        p.n = p.n + 1
        people[l.who] = p
      end
    end
  end
  conv.lines, conv.people = kept, people

  local keep = (#mine >= db.settings.minMine and theirs >= db.settings.minTheirs) or #conv.marks > 0
  if not keep then
    for i = #db.conversations, 1, -1 do
      if db.conversations[i] == conv then table.remove(db.conversations, i) break end
    end
  end
end

local function start(t)
  local conv = {
    id = t .. "-" .. math.random(1000, 9999),
    start = t, last = t, open = true,
    char = UnitName("player"),
    realm = GetRealmName(),
    zone = GetRealZoneText() or GetZoneText() or "",
    lines = {}, people = {}, marks = {},
  }
  table.insert(db.conversations, conv)
  while #db.conversations > db.settings.maxConversations do
    table.remove(db.conversations, 1)
  end
  return conv
end

-- The conversation going on now; a new one starts after enough silence.
local function live(t)
  if current and current.open and t - current.last <= db.settings.gap then return current end
  if current then finish(current) end
  current = start(t)
  return current
end

local function record(event, text, sender, guid)
  local ch = EVENTS[event]
  if not ch or not db.settings.channels[ch] then return end
  if not text or text == "" then return end

  local me = (event == "CHAT_MSG_WHISPER_INFORM") or (guid and guid == UnitGUID("player"))
    or short(sender) == UnitName("player")
  local who = me and UnitName("player") or short(sender)

  local t = time()
  local conv = live(t)
  conv.last = t
  if #conv.lines < db.settings.maxLines then
    local line = { t = t, ch = ch, who = who, me = me or nil, text = text }
    if event == "CHAT_MSG_WHISPER_INFORM" then line.to = short(sender) end
    conv.lines[#conv.lines + 1] = line
  end
  if not me and not conv.people[who] then
    local class
    if guid and GetPlayerInfoByGUID then
      local ok, _, englishClass = pcall(GetPlayerInfoByGUID, guid)
      if ok then class = englishClass end
    end
    conv.people[who] = { n = 0, class = class }
  end
  changed()
end

-- Public API --------------------------------------------------------------

function ns.Conversations()
  return db and db.conversations or {}
end

function ns.Settings()
  return db.settings
end

function ns.Delete(conv)
  for i = #db.conversations, 1, -1 do
    if db.conversations[i] == conv then table.remove(db.conversations, i) end
  end
  if current == conv then current = nil end
  changed()
end

function ns.SetChatLog(on)
  if LoggingChat() ~= on then LoggingChat(on) end
  say(on and L.LOG_ON or L.LOG_OFF)
  changed()
end

function ns.Mark(note)
  local t = time()
  if note == "" then note = nil end
  local conv = live(t)
  local mark = { t = t, note = note }
  conv.marks[#conv.marks + 1] = mark
  -- A flat list too, for tools that read the SavedVariables to cut recordings.
  db.marks[#db.marks + 1] = { t = t, date = date("%Y-%m-%d %H:%M:%S", t), zone = GetRealZoneText() or "",
    char = UnitName("player"), note = note, conversation = conv.id }
  if SOUNDKIT and SOUNDKIT.MAP_PING then PlaySound(SOUNDKIT.MAP_PING) end
  local hour = date("%H:%M:%S", t)
  say(note and L.MARKED_NOTE:format(hour, note) or L.MARKED:format(hour))
  changed()
end

-- Names as the window shows them: real, or "Player 1", "Player 2"...
function ns.Namer(conv)
  local anon = db.settings.anonymize
  local map, n = {}, 0
  return function(name, isMe)
    if isMe then return anon and L.ME or name end
    if not anon then return name end
    if not map[name] then n = n + 1 map[name] = L.PLAYER_N:format(n) end
    return map[name]
  end
end

function ns.Transcript(conv)
  local name = ns.Namer(conv)
  local out = {}
  local endT = conv.last or conv.start
  out[1] = ("%s – %s · %s"):format(date(L.TITLE_TIME, conv.start), date("%H:%M", endT), conv.zone or "")
  out[2] = ""

  -- Lines and marks together, in time order.
  local items = {}
  for _, l in ipairs(conv.lines) do items[#items + 1] = { t = l.t, line = l } end
  for _, m in ipairs(conv.marks) do items[#items + 1] = { t = m.t, mark = m, after = true } end
  table.sort(items, function(a, b)
    if a.t ~= b.t then return a.t < b.t end
    return (a.after and 1 or 0) < (b.after and 1 or 0)
  end)

  for _, it in ipairs(items) do
    local stamp = date("%H:%M:%S", it.t)
    if it.mark then
      out[#out + 1] = ("[%s] ★ %s%s"):format(stamp, L.MARK, it.mark.note and (": " .. it.mark.note) or "")
    else
      local l = it.line
      local who = name(l.who, l.me)
      if l.to then who = who .. " → " .. name(l.to, false) end
      out[#out + 1] = ("[%s] %s: %s"):format(stamp, who, l.text)
    end
  end
  return table.concat(out, "\n")
end

-- Globals for key bindings and the addon compartment.
function Overheard_Mark() ns.Mark() end
function Overheard_Toggle() if ns.ToggleWindow then ns.ToggleWindow() end end

-- Events ----------------------------------------------------------------------

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_LOGOUT")
for event in pairs(EVENTS) do frame:RegisterEvent(event) end

frame:SetScript("OnEvent", function(_, event, ...)
  if event == "ADDON_LOADED" then
    if ... ~= ADDON then return end
    OverheardDB = OverheardDB or {}
    db = OverheardDB
    db.version = 1
    db.conversations = db.conversations or {}
    db.marks = db.marks or {}
    db.settings = db.settings or {}
    for k, v in pairs(DEFAULTS) do
      if db.settings[k] == nil then db.settings[k] = v end
    end
    for k, v in pairs(DEFAULTS.channels) do
      if db.settings.channels[k] == nil then db.settings.channels[k] = v end
    end
    -- Anything left open by a crash or a /reload is closed now.
    for i = #db.conversations, 1, -1 do finish(db.conversations[i]) end
  elseif event == "PLAYER_LOGIN" then
    if db.settings.autoChatLog and not LoggingChat() then LoggingChat(true) end
  elseif event == "PLAYER_LOGOUT" then
    if current then finish(current) end
  else
    local text, sender = ...
    local guid = select(12, ...)
    record(event, text, sender, guid)
  end
end)

-- Slash commands ------------------------------------------------------------------

SLASH_OVERHEARD1 = "/overheard"
SLASH_OVERHEARD2 = "/heard"
SLASH_OVERHEARD3 = "/ohf"
SlashCmdList.OVERHEARD = function(msg)
  local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = cmd:lower()
  if cmd == "" then
    Overheard_Toggle()
  elseif cmd == "mark" then
    ns.Mark(rest)
  elseif cmd == "log" then
    if rest == "on" then ns.SetChatLog(true)
    elseif rest == "off" then ns.SetChatLog(false)
    else say(LoggingChat() and L.LOG_ON or L.LOG_OFF) end
  elseif cmd == "anon" then
    db.settings.anonymize = (rest == "on") or (rest ~= "off" and not db.settings.anonymize)
    changed()
  else
    for _, line in ipairs(L.HELP) do say(line) end
  end
end
