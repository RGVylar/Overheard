local _, ns = ...
local L = ns.L

local WIDTH, HEIGHT = 820, 480
local LIST_W, ROW_H, ROWS = 270, 34, 11

local frame, rows, scroll, list, editBox, empty, logCheck, anonCheck, deleteBtn
local selected

local function classColor(class)
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  return c and c.colorStr and ("|c" .. c.colorStr) or "|cffffffff"
end

local function rowText(conv)
  local name = ns.Namer(conv)
  local who = {}
  local order = {}
  for n, p in pairs(conv.people) do order[#order + 1] = { n = n, p = p } end
  table.sort(order, function(a, b) return a.p.n > b.p.n end)
  for i = 1, math.min(3, #order) do
    who[#who + 1] = classColor(order[i].p.class) .. name(order[i].n, false) .. "|r"
  end
  if #order > 3 then who[#who + 1] = "+" .. (#order - 3) end
  local stars = #conv.marks > 0 and ("  |cffffd100★" .. #conv.marks .. "|r") or ""
  local top = date(L.TITLE_TIME, conv.start) .. "  |cff999999" .. (conv.zone or "") .. "|r" .. stars
  local bottom = table.concat(who, ", ") .. "  |cff999999" .. L.MESSAGES:format(#conv.lines) .. "|r"
  return top, bottom
end

local function showTranscript()
  if selected then
    editBox:SetText(ns.Transcript(selected))
    editBox:SetCursorPosition(0)
    deleteBtn:Enable()
  else
    editBox:SetText(L.PICK)
    deleteBtn:Disable()
  end
end

local function refresh()
  if not frame or not frame:IsShown() then return end
  local convs = ns.Conversations()
  -- Newest first.
  local view = {}
  for i = #convs, 1, -1 do view[#view + 1] = convs[i] end

  local found = false
  for _, c in ipairs(view) do if c == selected then found = true end end
  if not found then selected = nil end

  FauxScrollFrame_Update(scroll, #view, ROWS, ROW_H)
  local offset = FauxScrollFrame_GetOffset(scroll)
  for i = 1, ROWS do
    local row = rows[i]
    local conv = view[i + offset]
    if conv then
      local top, bottom = rowText(conv)
      row.top:SetText(top)
      row.bottom:SetText(bottom)
      row.conv = conv
      row:Show()
      if conv == selected then row:LockHighlight() else row:UnlockHighlight() end
    else
      row.conv = nil
      row:Hide()
    end
  end
  empty:SetShown(#view == 0)

  local s = ns.Settings()
  logCheck:SetChecked(s.autoChatLog)
  anonCheck:SetChecked(s.anonymize)
  showTranscript()
end

local function check(parent, label, onClick)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb.label = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  cb.label:SetText(label)
  cb:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
  return cb
end

local function build()
  frame = CreateFrame("Frame", "OverheardFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetPoint("CENTER")
  frame:SetFrameStrata("HIGH")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetClampedToScreen(true)
  frame:Hide()
  tinsert(UISpecialFrames, "OverheardFrame")

  frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  frame.title:SetPoint("TOP", 0, -5)
  frame.title:SetText("Overheard")

  -- Conversation list (left).
  list = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  list:SetPoint("TOPLEFT", 10, -30)
  list:SetSize(LIST_W, ROWS * ROW_H + 4)

  scroll = CreateFrame("ScrollFrame", "OverheardListScroll", list, "FauxScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 0, -2)
  scroll:SetPoint("BOTTOMRIGHT", -24, 2)
  scroll:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset, ROW_H, refresh)
  end)

  rows = {}
  for i = 1, ROWS do
    local row = CreateFrame("Button", nil, list)
    row:SetSize(LIST_W - 26, ROW_H)
    row:SetPoint("TOPLEFT", 2, -2 - (i - 1) * ROW_H)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.top = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.top:SetPoint("TOPLEFT", 4, -3)
    row.top:SetPoint("RIGHT", -4, 0)
    row.top:SetJustifyH("LEFT")
    row.bottom = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.bottom:SetPoint("BOTTOMLEFT", 4, 4)
    row.bottom:SetPoint("RIGHT", -4, 0)
    row.bottom:SetJustifyH("LEFT")
    row:SetScript("OnClick", function(self)
      selected = self.conv
      refresh()
    end)
    rows[i] = row
  end

  empty = list:CreateFontString(nil, "OVERLAY", "GameFontDisable")
  empty:SetPoint("CENTER", -12, 0)
  empty:SetWidth(LIST_W - 40)
  empty:SetText(L.EMPTY)

  -- Transcript (right): a read-only box you can select and copy from.
  local textScroll = CreateFrame("ScrollFrame", "OverheardTextScroll", frame, "UIPanelScrollFrameTemplate")
  textScroll:SetPoint("TOPLEFT", list, "TOPRIGHT", 12, -2)
  textScroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -32, 72)

  editBox = CreateFrame("EditBox", nil, textScroll)
  editBox:SetMultiLine(true)
  editBox:SetAutoFocus(false)
  editBox:SetFontObject(ChatFontNormal)
  editBox:SetWidth(WIDTH - LIST_W - 70)
  editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  editBox:SetScript("OnTextChanged", function(self, userInput)
    if userInput then showTranscript() end -- read-only
  end)
  if ScrollingEdit_OnCursorChanged then
    editBox:SetScript("OnCursorChanged", ScrollingEdit_OnCursorChanged)
    editBox:SetScript("OnUpdate", function(self, elapsed) ScrollingEdit_OnUpdate(self, elapsed, textScroll) end)
  end
  textScroll:SetScrollChild(editBox)
  textScroll:EnableMouse(true)
  textScroll:SetScript("OnMouseDown", function() editBox:SetFocus() end)

  local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  hint:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 16)
  hint:SetText(L.COPY_HINT)

  -- Bottom bar.
  logCheck = check(frame, L.AUTO_LOG, function(on)
    ns.Settings().autoChatLog = on
    ns.SetChatLog(on)
  end)
  logCheck:SetPoint("BOTTOMLEFT", 12, 10)

  anonCheck = check(frame, L.ANON, function(on)
    ns.Settings().anonymize = on
    refresh()
  end)
  anonCheck:SetPoint("LEFT", logCheck.label, "RIGHT", 16, 0)

  local markBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  markBtn:SetSize(120, 22)
  markBtn:SetPoint("TOPLEFT", textScroll, "BOTTOMLEFT", -2, -8)
  markBtn:SetText(L.MARK_BUTTON)
  markBtn:SetScript("OnClick", function() ns.Mark() end)

  deleteBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  deleteBtn:SetSize(90, 22)
  deleteBtn:SetPoint("LEFT", markBtn, "RIGHT", 8, 0)
  deleteBtn:SetText(L.DELETE)
  deleteBtn:SetScript("OnClick", function()
    if selected then
      ns.Delete(selected)
      selected = nil
      refresh()
    end
  end)

  frame:SetScript("OnShow", refresh)
end

function ns.ToggleWindow()
  if not frame then build() end
  frame:SetShown(not frame:IsShown())
end

ns.OnChange(refresh)
