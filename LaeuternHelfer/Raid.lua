-- Läutern-Helfer – Schlachtzugs-Modul (NEU 1.2.0)
-- Kompakte Raid-Ansicht fuer 10, 25 und 40 Spieler: je Person nur Name und
-- die beiden Symbole (Läutern / Segen der Freiheit) – ohne Lebensbalken,
-- gedacht fuer Schadens-Paladine. 8 Gruppen und eine Tank-Gruppe, jede
-- einzeln verschiebbar. Benutzt WoWs eigene Gruppenrahmen (SecureGroupHeader),
-- damit Spieler auch im Kampf zuverlaessig erscheinen und verschwinden.

local ADDON, ns = ...
local R = {}
ns.Raid = R

local A -- Schnittstelle aus LaeuternHelfer.lua (wird in R.Init gesetzt)

-- Kachelgroessen je Ansicht
local PRESETS = {
  [10] = { w = 120, h = 26 },
  [25] = { w = 106, h = 24 },
  [40] = { w = 94,  h = 22 },
}
local SPACING = 2
local GROUP_GAP = 8

local KEYS = { "tank", "1", "2", "3", "4", "5", "6", "7", "8" }
local headers, anchors = {}, {}
local tiles = {}          -- alle geschmueckten Kacheln (echte und Test-Kacheln)
local dummies = {}        -- Test-Kacheln je Gruppe
local rstate, rdirty = {}, {}
local testRaid = nil
local curPreset = 25
local EMPTY = {}

local function db() return LaeuternHelferDB end

------------------------------------------------------------
-- Welche Ansicht gilt gerade?
------------------------------------------------------------
local function GroupSize()
  local n = A.plain(A.try(GetNumGroupMembers)) or A.plain(A.try(GetNumRaidMembers)) or 0
  return type(n) == "number" and n or 0
end

local function WantedPreset()
  if testRaid then return testRaid end
  local m = db().raidMode
  if m == "10" or m == "25" or m == "40" then return tonumber(m) end
  local n = GroupSize()
  if n <= 10 then return 10 elseif n <= 25 then return 25 end
  return 40
end

------------------------------------------------------------
-- Anker (verschiebbarer Griff je Gruppe)
------------------------------------------------------------
local function GroupLabel(key)
  if key == "tank" then return "Tanks" end
  return (A.IS_DE() and "Gruppe " or "Group ") .. key
end

local function DefaultPos(key, p)
  local x0, y0 = 320, -160
  if key == "tank" then return x0 - (p.w + GROUP_GAP * 3), y0 end
  local i = tonumber(key)
  return x0 + (i - 1) * (p.w + GROUP_GAP), y0
end

local function PlaceAnchor(a)
  a:ClearAllPoints()
  local saved = db().raidPos and db().raidPos[a.key]
  if saved then
    a:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", saved[1], saved[2])
  else
    local x, y = DefaultPos(a.key, PRESETS[curPreset])
    a:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
  end
end

local function MakeAnchor(key)
  local a = CreateFrame("Frame", "LaeuternHelferRaidAnchor" .. key, UIParent)
  a:SetSize(10, 10)
  a:SetMovable(true)
  a:SetClampedToScreen(true)
  a.key = key

  local h = CreateFrame("Frame", nil, a)
  h:SetPoint("BOTTOMLEFT", a, "TOPLEFT", 0, 3)
  h:SetSize(76, 14)
  local bg = h:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.1, 0.3, 0.6, 0.85)
  local acc = h:CreateTexture(nil, "ARTWORK")
  acc:SetPoint("TOPLEFT")
  acc:SetPoint("BOTTOMLEFT")
  acc:SetWidth(2)
  if key == "tank" then acc:SetColorTexture(0.95, 0.78, 0.30, 1) else acc:SetColorTexture(0.6, 0.85, 1, 1) end
  local fs = h:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  fs:SetPoint("LEFT", 6, 0)
  pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, 9, "")
  fs:SetText(GroupLabel(key))
  h.label = fs
  h:EnableMouse(true)
  h:RegisterForDrag("LeftButton")
  h:SetScript("OnDragStart", function()
    if not db().locked and not InCombatLockdown() then a:StartMoving() end
  end)
  h:SetScript("OnDragStop", function()
    a:StopMovingOrSizing()
    db().raidPos = db().raidPos or {}
    db().raidPos[key] = { a:GetLeft(), a:GetTop() }
    PlaceAnchor(a)
  end)
  h:SetScript("OnMouseUp", function(_, btn)
    if btn == "RightButton" and LaeuternHelferOpenOptions then LaeuternHelferOpenOptions() end
  end)
  a.handle = h
  return a
end

------------------------------------------------------------
-- Kachel schmuecken: Name + zwei Symbole
------------------------------------------------------------
local function Decorate(b, secure)
  if b.lhDone then return end
  b.lhDone = true

  b.bg = b:CreateTexture(nil, "BACKGROUND")
  b.bg:SetAllPoints()
  b.bg:SetColorTexture(0, 0, 0, 0.55)

  b.strip = b:CreateTexture(nil, "BORDER")
  b.strip:SetPoint("TOPLEFT")
  b.strip:SetPoint("BOTTOMLEFT")
  b.strip:SetWidth(2)
  b.strip:SetColorTexture(1, 1, 1, 0.3)

  b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.name:SetPoint("LEFT", b, "LEFT", 6, 0)
  b.name:SetJustifyH("LEFT")
  b.name:SetWordWrap(false)
  b.name:SetShadowColor(0, 0, 0, 0.9)
  b.name:SetShadowOffset(1, -1)

  local base = (b:GetName() or ("LaeuternHelferRaidTile" .. #tiles + 1))
  b.disp = A.MakeIcon(b, base .. "Disp", A.TEX.purify)
  b.move = A.MakeIcon(b, base .. "Move", A.TEX.freedom)
  b.disp.kind, b.move.kind = "disp", "move"
  for _, ic in ipairs({ b.disp, b.move }) do
    ic:SetFrameLevel(b:GetFrameLevel() + 2)
    ic.border:ClearAllPoints()
    ic.border:SetPoint("TOPLEFT", -1, 1)
    ic.border:SetPoint("BOTTOMRIGHT", 1, -1)
    ic.glow:ClearAllPoints()
    ic.glow:SetPoint("TOPLEFT", -1, 1)
    ic.glow:SetPoint("BOTTOMRIGHT", 1, -1)
    pcall(ic.count.SetFont, ic.count, STANDARD_TEXT_FONT, 8, "OUTLINE")
    if secure then ic:SetAttribute("useparent-unit", true) end
  end
  -- NEU: Aura-Container unter dem Laeutern-Symbol (zeigt Debuffs auch im Kampf)
  if A.AttachAuraBox then A.AttachAuraBox(b.disp) end

  if secure then
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:HookScript("OnEnter", function(self)
      if not db().tooltip then return end
      local u = self:GetAttribute("unit")
      if not u then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      if A.Forced() or not pcall(GameTooltip.SetUnit, GameTooltip, u) then
        GameTooltip:SetText(A.plain(A.try(UnitName, u)) or "?")
      end
      GameTooltip:AddLine(A.TipName(), 0.6, 0.8, 1)
      GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  end
  b.secure = secure
  tiles[#tiles + 1] = b
end

-- Groesse einer Kachel und ihrer Symbole (nur ausserhalb des Kampfes)
local function SizeTile(b, p)
  b:SetSize(p.w, p.h)
  local isz = p.h - 4
  b.move:SetSize(isz, isz)
  b.disp:SetSize(isz, isz)
  b.move:ClearAllPoints()
  b.move:SetPoint("RIGHT", b, "RIGHT", -2, 0)
  b.disp:ClearAllPoints()
  b.disp:SetPoint("RIGHT", b.move, "LEFT", -3, 0)
  pcall(b.name.SetFont, b.name, STANDARD_TEXT_FONT, p.h >= 24 and 11 or 10, "")
  b.name:SetPoint("RIGHT", b.disp, "LEFT", -3, 0)
end

-- Klick-Belegung einer echten Kachel (nur ausserhalb des Kampfes)
local function BindTile(b)
  if not b.secure then return end
  local ty, mt = A.NameClick("mouseover")
  b:SetAttribute("type1", ty)
  b:SetAttribute("macrotext1", mt)
  local cache, SPELL = A.cache, A.SPELL
  if cache.disp then
    b.disp:SetAttribute("type1", "spell")
    b.disp:SetAttribute("spell1", cache.disp)
  else
    b.disp:SetAttribute("type1", nil)
  end
  b.disp:SetAttribute("type2", "spell")
  b.disp:SetAttribute("spell2", SPELL.freedom)
  b.move:SetAttribute("type", "spell")
  b.move:SetAttribute("spell", SPELL.freedom)
end

------------------------------------------------------------
-- Gruppen-Header
------------------------------------------------------------
local function MakeHeader(key)
  local h = CreateFrame("Frame", "LaeuternHelferRaidHeader" .. key, UIParent, "SecureGroupHeaderTemplate")
  h.key = key
  h:SetAttribute("template", "SecureUnitButtonTemplate")
  h:SetAttribute("templateType", "Button")
  h:SetAttribute("showRaid", true)
  h:SetAttribute("showParty", false)
  h:SetAttribute("showPlayer", true)
  h:SetAttribute("showSolo", false)
  if key == "tank" then
    h:SetAttribute("groupFilter", "MAINTANK,TANK")
    h:SetAttribute("unitsPerColumn", 8)
  else
    h:SetAttribute("groupFilter", key)
    h:SetAttribute("unitsPerColumn", 5)
  end
  h:SetAttribute("maxColumns", 1)
  h:SetAttribute("point", "TOP")
  h:SetAttribute("yOffset", -SPACING)
  h:SetAttribute("sortMethod", "INDEX")
  local p = PRESETS[curPreset]
  h:SetAttribute("tileW", p.w)
  h:SetAttribute("tileH", p.h)
  h:SetAttribute("initialConfigFunction", [[
    local hdr = self:GetParent()
    self:SetWidth(hdr:GetAttribute("tileW"))
    self:SetHeight(hdr:GetAttribute("tileH"))
  ]])
  h:SetPoint("TOPLEFT", anchors[key], "TOPLEFT")
  return h
end

local function HeaderChildren(h)
  local list = {}
  for i = 1, 40 do
    local c = h:GetAttribute("child" .. i)
    if not c then break end
    list[#list + 1] = c
  end
  return list
end

-- Kacheln im Voraus anlegen, damit sie auch im Kampf fertig geschmueckt sind
local function PrecreateChildren(h)
  local n = (h.key == "tank") and 8 or 5
  h:SetAttribute("startingIndex", -(n - 1))
  h:Show()
  h:SetAttribute("startingIndex", 1)
end

------------------------------------------------------------
-- Test-Kacheln (Fake-Raid)
------------------------------------------------------------
local FAKE_CLASSES = { "WARRIOR", "PRIEST", "MAGE", "ROGUE", "DRUID", "HUNTER", "WARLOCK", "PALADIN", "SHAMAN" }
local FAKE_NAMES = { "Thorgar", "Lyria", "Brakk", "Selina", "Morvan", "Ivy", "Kaelor", "Nessa", "Duran", "Fenja",
  "Grom", "Aleri", "Torin", "Mira", "Vex", "Orla", "Bran", "Sila", "Ragna", "Tilo" }

local function FakeData(g, i)
  local n = (g - 1) * 5 + i
  local d = { name = FAKE_NAMES[((n * 7) % #FAKE_NAMES) + 1], class = FAKE_CLASSES[((n * 5) % #FAKE_CLASSES) + 1] }
  if n % 13 == 6 then d.dead = true end
  if n % 6 == 2 then d.lh = { disp = { kind = (n % 4 == 0) and "Disease" or "Poison",
    icon = (n % 4 == 0) and A.TEX.Disease or A.TEX.Poison }, dispCount = 1 } end
  if n % 10 == 7 then d.lh = d.lh or {}; d.lh.move = { kind = "Move", icon = A.TEX.Move } end
  if n % 17 == 9 then d.lh = d.lh or {}; d.lh.disp = { kind = "Magic", icon = A.TEX.Magic }; d.lh.dispCount = 2 end
  return d
end

local function ShowDummies()
  for _, key in ipairs(KEYS) do
    dummies[key] = dummies[key] or {}
    local count = 0
    if testRaid then
      if key == "tank" then
        count = db().raidTanks and 2 or 0
      else
        count = (tonumber(key) <= math.ceil(testRaid / 5)) and 5 or 0
      end
    end
    local p = PRESETS[curPreset]
    for i = 1, 8 do
      local b = dummies[key][i]
      if i <= count then
        if not b then
          b = CreateFrame("Button", nil, anchors[key])
          Decorate(b, false)
          dummies[key][i] = b
        end
        SizeTile(b, p)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", anchors[key], "TOPLEFT", 0, -((i - 1) * (p.h + SPACING)))
        b.fake = (key == "tank") and { name = "Tank " .. i, class = "WARRIOR",
          lh = (i == 1) and { move = { kind = "Move", icon = A.TEX.Move } } or nil }
          or FakeData(tonumber(key), i)
        b:Show()
      elseif b then
        b:Hide()
        b.fake = nil
      end
    end
  end
end

------------------------------------------------------------
-- Layout, Sichtbarkeit, Belegung (nur ausserhalb des Kampfes)
------------------------------------------------------------
function R.Sync()
  if not A or InCombatLockdown() then if A then A.SetPending() end return end
  local old = curPreset
  curPreset = WantedPreset()
  local p = PRESETS[curPreset]
  local mode = db().raidMode

  for _, key in ipairs(KEYS) do
    local h = headers[key]
    h:SetAttribute("tileW", p.w)
    h:SetAttribute("tileH", p.h)
    for _, c in ipairs(HeaderChildren(h)) do
      Decorate(c, true)
      SizeTile(c, p)
      BindTile(c)
    end
    local show
    if mode == "party" then
      show = "hide"
    elseif key == "tank" and not db().raidTanks then
      show = "hide"
    elseif testRaid then
      show = "hide" -- im Test zeigen die Test-Kacheln
    else
      show = "[group:raid] show; hide"
    end
    RegisterStateDriver(h, "visibility", show)
  end

  -- Gruppenanzeige im Schlachtzug ausblenden
  if A.bar then
    if mode == "party" or testRaid then
      RegisterStateDriver(A.bar, "visibility", testRaid and "hide" or "show")
    else
      RegisterStateDriver(A.bar, "visibility", "[group:raid] hide; show")
    end
  end

  if old ~= curPreset then
    for _, a in pairs(anchors) do PlaceAnchor(a) end
  end
  for key, a in pairs(anchors) do a.handle.label:SetText(GroupLabel(key)) end
  ShowDummies()
  R.ApplyLock()
end

function R.ApplyLock()
  if not A then return end
  local unlocked = not db().locked or testRaid
  local inRaid = A.plain(A.try(IsInRaid)) or (GroupSize() > 5)
  for key, a in pairs(anchors) do
    local active = (db().raidMode ~= "party") and (inRaid or testRaid) and (key ~= "tank" or db().raidTanks)
    a.handle:SetShown(unlocked and active and true or false)
  end
end

function R.ApplyScale()
  if not A or InCombatLockdown() then return end
  for _, a in pairs(anchors) do a:SetScale(db().scale) end
  for _, h in pairs(headers) do h:SetScale(db().scale) end
end

function R.ResetPositions()
  db().raidPos = nil
  for _, a in pairs(anchors) do PlaceAnchor(a) end
end

function R.SetTest(n)
  testRaid = n
  local ok, err = pcall(R.Sync)
  if not ok then A.ShowError("Raid-Test", err) end
end
function R.GetTest() return testRaid end

------------------------------------------------------------
-- Debuffs lesen
------------------------------------------------------------
function R.MarkAura(unit) rdirty[unit] = true end

function R.Scan(full)
  if not A then return end
  local mine = rdirty.player
  for _, b in ipairs(tiles) do
    if b.secure and b:IsVisible() then
      local u = b:GetAttribute("unit")
      -- UNIT_AURA fuer dich kommt als "player", nicht als "raidN"
      local me = rdirty.player and A.plain(A.try(UnitIsUnit, u, "player"))
      if u and (full or rdirty[u] or me) then
        rdirty[u] = nil
        local ok, st = pcall(A.ScanUnit, u)
        rstate[u] = ok and st or EMPTY
      end
    end
  end
  if mine then rdirty.player = nil end
end

------------------------------------------------------------
-- Zeichnen
------------------------------------------------------------
local function DrawTile(b, warns, seen)
  local d = db()
  local u = b.secure and b:GetAttribute("unit") or nil
  local fake = b.fake
  if not fake and not u then return end

  local name, cls, dead, offline, st
  if fake then
    name, cls, dead = fake.name, fake.class, fake.dead
    st = fake.lh or EMPTY
  else
    name = A.plain(A.try(UnitName, u))
    local _, c = A.try(UnitClass, u)
    cls = A.plain(c)
    offline = A.plain(A.try(UnitIsConnected, u)) == false
    dead = A.plain(A.try(UnitIsDeadOrGhost, u)) and true or false
    st = rstate[u] or EMPTY
  end

  if type(name) == "string" then b.name:SetText(name) elseif u then pcall(b.name.SetText, b.name, (UnitName(u))) end
  local cc = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
  if dead or offline then
    b.name:SetTextColor(0.55, 0.55, 0.55)
    b.strip:SetColorTexture(0.4, 0.4, 0.4, 0.6)
    st = EMPTY
  else
    if cc then b.name:SetTextColor(cc.r, cc.g, cc.b) else b.name:SetTextColor(1, 0.82, 0) end
    if cc then b.strip:SetColorTexture(cc.r, cc.g, cc.b, 0.9) end
  end

  local cache = A.cache
  b.disp.unit, b.move.unit = u or "player", u or "player"
  local dispOn = (cache.disp ~= nil) and (d.poison or d.disease or (d.magic and cache.magic))
  local moveOn = d.move and true or false
  local s1 = A.DrawIcon(b.disp, st.disp, cache.disp, cache.disp ~= nil, dispOn, u or "player", st.dispCount)
  local s2 = A.DrawIcon(b.move, st.move, A.SPELL.freedom, (cache.freedom or fake) and true or false, moveOn, u or "player")

  if (st.disp and dispOn) or (st.move and moveOn) then
    b.bg:SetColorTexture(0.05, 0.25, 0.05, 0.75)
  elseif dead then
    b.bg:SetColorTexture(0.15, 0.05, 0.05, 0.6)
  else
    b.bg:SetColorTexture(0, 0, 0, 0.55)
  end

  -- Warnungen (jede Person nur einmal, auch wenn sie zusaetzlich bei den Tanks steht)
  local key = u or ("fake" .. tostring(b))
  if seen[key] then return end
  seen[key] = true
  local label = type(name) == "string" and name or "?"
  if s1 then warns[#warns + 1] = { key = key .. ":disp", kind = "disp", unit = u, d = st.disp, boss = ns.LH.IsBoss(st.disp), text = A.T.W_DISP:format(label) .. A.Suffix(s1) } end
  if s2 then warns[#warns + 1] = { key = key .. ":move", kind = "move", boss = ns.LH.IsBoss(st.move), text = A.T.W_MOVE:format(label) .. A.Suffix(s2) } end
end

function R.Draw(warns)
  if not A then return end
  local seen = {}
  for _, b in ipairs(tiles) do
    if b:IsVisible() then
      local ok, err = pcall(DrawTile, b, warns, seen)
      if not ok then error(err, 0) end
    end
  end
end

------------------------------------------------------------
-- Start
------------------------------------------------------------
function R.Init(api)
  A = api
  local d = db()
  if d.raidMode == nil then d.raidMode = "auto" end
  if d.raidTanks == nil then d.raidTanks = true end
  curPreset = WantedPreset()
  for _, key in ipairs(KEYS) do
    anchors[key] = MakeAnchor(key)
    PlaceAnchor(anchors[key])
  end
  for _, key in ipairs(KEYS) do
    headers[key] = MakeHeader(key)
    PrecreateChildren(headers[key])
  end
  R.ApplyScale()
  R.Sync()
  R.ready = true
end
