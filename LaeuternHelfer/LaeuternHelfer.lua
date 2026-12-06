-- Laeutern-Helfer fuer WoW Forever – von Goromier
-- Zeigt fuer dich und deine Gruppe, wann Gift oder Krankheit (mit
-- Reinigung des Glaubens auch Magie) zu laeutern ist und wann eine
-- Bewegungseinschraenkung mit Segen der Freiheit entfernt werden kann.
-- Ein Klick auf das Symbol wirkt den passenden Zauber auf diese Person.
-- Befehl im Spiel: /lh

local ADDON, ns = ...
local LH = CreateFrame("Frame", "LaeuternHelferCore")

local VERSION = "1.2.1"
local DISCORD = "https://discord.gg/uEaAeNwx8R"

-- Tastaturbelegung (Bindings.xml): naechsten Toten wiederbeleben
BINDING_HEADER_LAEUTERNHELFER = "Läutern-Helfer"
_G["BINDING_NAME_CLICK LaeuternHelferResButton:LeftButton"] =
  (GetLocale and GetLocale() == "deDE") and "Nächsten Toten wiederbeleben" or "Resurrect next dead player"

------------------------------------------------------------
-- Sprache
------------------------------------------------------------
local IS_DE = (GetLocale and GetLocale() == "deDE")

local T_DE = {
  DRAG = "Läutern-Helfer – hier ziehen  (/lh)", DRAGWARN = "Warnung – hier ziehen",
  COL_DISP = "Läutern", COL_MOVE = "Freiheit",
  ME = "Ich", PARTY = "Gruppe %d",
  W_DISP = "LÄUTERN: %s", W_MOVE = "FREIHEIT: %s",
  Poison = "Gift", Disease = "Krankheit", Magic = "Magie", UNKNOWN = "bannbar", Move = "verlangsamt",
  TIP_L = "Linksklick: %s", TIP_R = "Rechtsklick: %s", TIP_NAME = "Klick: als Ziel wählen",
  NOT_LEARNED = "Noch nicht gelernt",
  AFTERCOMBAT = "Wird nach dem Kampf übernommen.",
  LOADED = "geladen. Tippe /lh für das Menü.",
  OPT_TITLE = "Läutern-Helfer – Einstellungen",
  SEC_SHOW = "Anzeige", SEC_DEBUFF = "Was soll angezeigt werden?", SEC_ALERT = "Warnungen",
  SEC_LIST = "Eigene Bewegungs-Debuffs (Name genau wie im Spiel)",
  O_locked = "Fenster sperren",
  O_showSelf = "Mich selbst anzeigen",
  O_showParty = "Gruppenmitglieder anzeigen",
  O_hideEmpty = "Leere Symbole ganz ausblenden (statt abdunkeln)",
  O_tooltip = "Tooltip beim Drüberfahren",
  O_poison = "Gift (Läutern)",
  O_disease = "Krankheit (Läutern)",
  O_magic = "Magie (nur mit Reinigung des Glaubens)",
  O_useCleanse = "Reinigung des Glaubens benutzen, sobald gelernt",
  O_move = "Bewegungseinschränkungen (Segen der Freiheit)",
  O_warn = "Große Warnung in der Bildschirmmitte",
  O_sound = "Warnton bei neuem Debuff",
  SCALE = "Größe:", ADD = "Hinzufügen", CLEAR = "Liste leeren", EMPTYLIST = "(keine eigenen Einträge)",
  TEST_ON = "Testmodus an", TEST_OFF = "Testmodus aus", RESET = "Positionen zurücksetzen",
  OPENMENU = "Läutern-Helfer-Menü öffnen",
  TEST_MSG_ON = "Testmodus an – Beispiel-Debuffs werden angezeigt. Endet automatisch im Kampf.",
  TEST_MSG_OFF = "Testmodus aus.",
  TIP_NAME_RES = "Klick: als Ziel wählen – Tote: Erlösung",
  DEAD = "TOT",
  SEC_RAID = "Schlachtzug", RAIDMODE = "Anzeige-Modus:", O_raidTanks = "Eigene Tank-Gruppe (Haupttanks und Tank-Rolle)",
  RM_auto = "Automatisch", RM_party = "Nur Gruppe (5)", RM_10 = "Raid 10", RM_25 = "Raid 25", RM_40 = "Raid 40",
  RAIDTEST = "Raid-Test", RAIDTEST_ON = "Fake-Schlachtzug mit %d Spielern – Gruppen am Griff einzeln verschieben. Endet automatisch im Kampf.",
  SEC_RES = "Wiederbeleben",
  O_autoRes = "Klick auf Tote wirkt Erlösung (ohne Ziel wählen)",
  O_resButton = "Knopf „Nächsten Toten wiederbeleben“ (außerhalb des Kampfes)",
  RES_BTN = "Wiederbeleben: %s", RES_DRAG = "Wiederbeleben – hier ziehen", RES_NONE = "Keiner tot",
  RES_TIP = "Klick wirkt Erlösung auf den nächsten toten Mitspieler.\nTaste dafür: Esc > Optionen > Tastaturbelegung > Läutern-Helfer.",
  LANG = "Sprache:", LANG_auto = "Automatisch (wie das Spiel)", LANG_de = "Deutsch", LANG_en = "English",
  LANG_RELOAD = "Sprache wird nach /reload übernommen.",
  FAR = "  (zu weit)", CD = "  (Abklingzeit)",
  DISCORD_BTN = "Discord: Hilfe, Bugs & Ideen",
  DISCORD_MSG = "Hilfe, Bugs & Ideen auf Discord: ",
  DISCORD_NOTICE = "Hilfe, Bugs & Ideen auf unserem Discord: %s  (/lh discord)",
  DISCORD_POPUP = "Discord-Server |cff4fb3ffForever-Addons|r\nHilfe, Bugs & Ideen\n\nLink mit Strg+C kopieren und im Browser öffnen:",
  WN_TITLE = "Was ist neu im Läutern-Helfer?", WN_CLOSE = "Schließen", WN_NEVER = "Nicht mehr anzeigen",
  WN_HINT = "Jederzeit wieder öffnen mit /lh neu",
  WN_TEXT = "|cffffd100Schlachtzug für 10, 25 und 40 Spieler|r\n"
    .. "Kompakte Raid-Ansicht nur mit Name und Bann-Symbolen, ohne Lebensbalken. Jede Gruppe einzeln verschiebbar, eigene Tank-Gruppe. Ausprobieren mit /lh test 25.\n\n"
    .. "|cffffd100Wiederbeleben per Klick|r\n"
    .. "Klick auf einen Toten wirkt Erlösung, ohne ihn anzuwählen. Außerhalb des Kampfes erscheint der Knopf \"Nächsten Toten wiederbeleben\" (eigene Taste unter Tastaturbelegung).\n\n"
    .. "|cffffd100Sprache wählbar|r\n"
    .. "Deutsch oder English im Menü (/lh) oder mit /lh lang en, unabhängig vom Spiel-Client.\n\n"
    .. "|cffffd100Dieses Fenster|r\n"
    .. "Erscheint nach jedem Update mit den Neuerungen.",
}
local T_EN = {
  DRAG = "Paladin Debuffer – drag here  (/lh)", DRAGWARN = "Warning – drag here",
  COL_DISP = "Purify", COL_MOVE = "Freedom",
  ME = "Me", PARTY = "Party %d",
  W_DISP = "PURIFY: %s", W_MOVE = "FREEDOM: %s",
  Poison = "Poison", Disease = "Disease", Magic = "Magic", UNKNOWN = "dispellable", Move = "slowed",
  TIP_L = "Left-click: %s", TIP_R = "Right-click: %s", TIP_NAME = "Click: target",
  NOT_LEARNED = "Not learned yet",
  AFTERCOMBAT = "Will be applied after combat.",
  LOADED = "loaded. Type /lh for the menu.",
  OPT_TITLE = "Paladin Debuffer – Settings",
  SEC_SHOW = "Display", SEC_DEBUFF = "What should be shown?", SEC_ALERT = "Warnings",
  SEC_LIST = "Custom movement debuffs (exact in-game name)",
  O_locked = "Lock frames",
  O_showSelf = "Show myself",
  O_showParty = "Show party members",
  O_hideEmpty = "Hide empty icons completely (instead of dimming)",
  O_tooltip = "Tooltip on mouseover",
  O_poison = "Poison (Purify)",
  O_disease = "Disease (Purify)",
  O_magic = "Magic (Cleanse only)",
  O_useCleanse = "Use Cleanse once learned",
  O_move = "Movement impairing effects (Blessing of Freedom)",
  O_warn = "Big warning in the middle of the screen",
  O_sound = "Warning sound on new debuff",
  SCALE = "Size:", ADD = "Add", CLEAR = "Clear list", EMPTYLIST = "(no custom entries)",
  TEST_ON = "Test mode on", TEST_OFF = "Test mode off", RESET = "Reset positions",
  OPENMENU = "Open Paladin Debuffer menu",
  TEST_MSG_ON = "Test mode on – sample debuffs are shown. Ends automatically in combat.",
  TEST_MSG_OFF = "Test mode off.",
  TIP_NAME_RES = "Click: target – dead players: Redemption",
  DEAD = "DEAD",
  SEC_RAID = "Raid", RAIDMODE = "Display mode:", O_raidTanks = "Separate tank group (main tanks and tank role)",
  RM_auto = "Automatic", RM_party = "Party only (5)", RM_10 = "Raid 10", RM_25 = "Raid 25", RM_40 = "Raid 40",
  RAIDTEST = "Raid test", RAIDTEST_ON = "Fake raid with %d players – drag each group by its handle. Ends automatically in combat.",
  SEC_RES = "Resurrection",
  O_autoRes = "Clicking a dead player casts Redemption (no targeting)",
  O_resButton = "Button \"Resurrect next dead player\" (out of combat)",
  RES_BTN = "Resurrect: %s", RES_DRAG = "Resurrect – drag here", RES_NONE = "Nobody dead",
  RES_TIP = "Click casts Redemption on the next dead group member.\nKey binding: Esc > Options > Key Bindings > Läutern-Helfer.",
  LANG = "Language:", LANG_auto = "Automatic (game language)", LANG_de = "Deutsch", LANG_en = "English",
  LANG_RELOAD = "Language will change after /reload.",
  FAR = "  (out of range)", CD = "  (cooldown)",
  DISCORD_BTN = "Discord: help, bugs & ideas",
  DISCORD_MSG = "Help, bugs & ideas on Discord: ",
  DISCORD_NOTICE = "Help, bugs & ideas on our Discord: %s  (/lh discord)",
  DISCORD_POPUP = "Discord server |cff4fb3ffForever-Addons|r\nHelp, bugs & ideas\n\nCopy the link with Ctrl+C and open it in your browser:",
  WN_TITLE = "What's new in Paladin Debuffer?", WN_CLOSE = "Close", WN_NEVER = "Don't show again",
  WN_HINT = "Open it again anytime with /lh new",
  WN_TEXT = "|cffffd100Raids of 10, 25 and 40 players|r\n"
    .. "Compact raid view with just names and dispel icons, no health bars. Every group can be moved on its own, plus a separate tank group. Try it with /lh test 25.\n\n"
    .. "|cffffd100Click to resurrect|r\n"
    .. "Clicking a dead player casts Redemption without targeting. Out of combat, a \"Resurrect next dead player\" button appears (own key binding under Key Bindings).\n\n"
    .. "|cffffd100Choose your language|r\n"
    .. "English or Deutsch in the menu (/lh) or with /lh lang de, independent of your game client.\n\n"
    .. "|cffffd100This window|r\n"
    .. "Shows up after every update with the latest changes.",
}

-- NEU 1.2.0: Sprache waehlbar (Auto / Deutsch / English), wird beim Login angewendet
local CLIENT_DE = IS_DE
local FORCED = false -- Sprache weicht vom Spiel-Client ab
local T = {}
local function ApplyLanguage(lang)
  if lang == "de" then IS_DE = true elseif lang == "en" then IS_DE = false else IS_DE = CLIENT_DE end
  FORCED = (IS_DE ~= CLIENT_DE)
  for key in pairs(T) do T[key] = nil end
  for key, v in pairs(IS_DE and T_DE or T_EN) do T[key] = v end
end
ApplyLanguage("auto")

------------------------------------------------------------
-- Einstellungen
------------------------------------------------------------
local DEFAULTS = {
  scale = 1.0, locked = false,
  showSelf = true, showParty = true, hideEmpty = false, tooltip = true,
  poison = true, disease = true, magic = true, useCleanse = true, move = true,
  warn = true, sound = true,
  raidMode = "auto", raidTanks = true, autoRes = true, resButton = true, lang = "auto",
}

local ICON = 36          -- Groesse der Symbole
local PAD = 4
local NAME_W = 100
local ROW_W = PAD + NAME_W + PAD + ICON + PAD + ICON + PAD
local ROW_H = ICON + 2 * PAD
local HEADER_H = 14
local UNITS = { "player", "party1", "party2", "party3", "party4" }

local QUESTION_ICON = 134400
local TEX = {
  purify  = "Interface\\Icons\\Spell_Holy_Purify",
  cleanse = "Interface\\Icons\\Spell_Holy_Renew",
  freedom = "Interface\\Icons\\Spell_Holy_SealOfValor",
  Poison  = "Interface\\Icons\\Spell_Nature_NullifyPoison",
  Disease = "Interface\\Icons\\Spell_Nature_NullifyDisease",
  Magic   = "Interface\\Icons\\Spell_Holy_DispelMagic",
  Move    = "Interface\\Icons\\Spell_Frost_FrostNova",
}

-- Rahmenfarbe je Debuff-Art
local TYPE_COLOR = {
  Poison  = { 0.1, 0.75, 0.1 },
  Disease = { 0.65, 0.45, 0.1 },
  Magic   = { 0.2, 0.6, 1 },
  Move    = { 1, 0.8, 0 },
  ["?"]   = { 0.8, 0.8, 0.8 },
}

------------------------------------------------------------
-- Kleine Helfer (wie im Paladin-Helfer: sicher fuer alte und neue
-- Schnittstellen und fuer Forevers "geheime" Werte)
------------------------------------------------------------
local unpack = unpack or table.unpack
local function pack(...) return { n = select("#", ...), ... } end
local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local r = pack(pcall(f, ...))
  if r[1] then return unpack(r, 2, r.n) end
  return nil
end

local CS = C_Spell or {}
local CUA = C_UnitAuras

local isSecret = (type(issecretvalue) == "function") and issecretvalue or function() return false end
local function plain(v)
  if v == nil then return nil end
  local ok, s = pcall(isSecret, v)
  if ok and s then return nil end
  return v
end

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff4fb3ffLäutern-Helfer:|r " .. msg)
end

------------------------------------------------------------
-- Discord-Server (Hilfe, Bugs & Ideen)
------------------------------------------------------------
StaticPopupDialogs["LAEUTERNHELFER_DISCORD"] = {
  text = T.DISCORD_POPUP,
  button1 = CLOSE or "OK",
  hasEditBox = true,
  editBoxWidth = 260,
  OnShow = function(self)
    local eb = self.editBox or self.EditBox
    if eb then
      eb:SetText(DISCORD)
      eb:HighlightText()
      eb:SetFocus()
    end
  end,
  EditBoxOnTextChanged = function(self, userInput)
    if userInput then
      self:SetText(DISCORD)
      self:HighlightText()
    end
  end,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  preferredIndex = 3,
}

local function ShowDiscord()
  Print(T.DISCORD_MSG .. "|cff7289da" .. DISCORD .. "|r")
  StaticPopup_Show("LAEUTERNHELFER_DISCORD")
end

-- Einmaliger Hinweis im Chat nach jedem Update
local function DiscordNotice()
  if not LaeuternHelferDB or LaeuternHelferDB.discordNotice == VERSION then return end
  LaeuternHelferDB.discordNotice = VERSION
  Print(T.DISCORD_NOTICE:format("|cff7289da" .. DISCORD .. "|r"))
end

------------------------------------------------------------
-- NEU 1.2.1: "Was ist neu"-Fenster nach einem Update.
-- Erscheint beim Einloggen, bis "Nicht mehr anzeigen" geklickt wird.
-- Beim naechsten Update erscheint es wieder. /lh neu oeffnet es jederzeit.
------------------------------------------------------------
local whatsNew
local function ShowWhatsNew()
  if not whatsNew then
    local f = CreateFrame("Frame", "LaeuternHelferWhatsNew", UIParent)
    f:SetSize(460, 380)
    f:SetPoint("CENTER", 0, 60)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    if UISpecialFrames then table.insert(UISpecialFrames, "LaeuternHelferWhatsNew") end

    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.03, 0.03, 0.05, 0.94)
    for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                         { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
      local t = f:CreateTexture(nil, "BORDER")
      t:SetPoint(e[1]); t:SetPoint(e[2])
      if e[3] then t:SetHeight(1) else t:SetWidth(1) end
      t:SetColorTexture(0.3, 0.6, 1, 0.8)
    end

    local title = CreateFrame("Frame", nil, f)
    title:SetPoint("TOPLEFT")
    title:SetPoint("TOPRIGHT")
    title:SetHeight(28)
    local ttex = title:CreateTexture(nil, "BACKGROUND")
    ttex:SetAllPoints()
    ttex:SetColorTexture(0.1, 0.3, 0.6, 0.95)
    local tfs = title:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    tfs:SetPoint("LEFT", 12, 0)
    tfs:SetText(T.WN_TITLE .. "  |cffaaaaaav" .. VERSION .. "|r")
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() f:StartMoving() end)
    title:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

    local x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    x:SetPoint("TOPRIGHT", 2, 2)

    local body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", 18, -42)
    body:SetPoint("TOPRIGHT", -18, -42)
    body:SetJustifyH("LEFT")
    body:SetJustifyV("TOP")
    body:SetSpacing(2)
    body:SetText(T.WN_TEXT)

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("BOTTOM", 0, 48)
    hint:SetText(T.WN_HINT)

    local close = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    close:SetSize(150, 24)
    close:SetPoint("BOTTOMLEFT", 20, 16)
    close:SetText(T.WN_CLOSE)
    close:SetScript("OnClick", function() f:Hide() end)

    local never = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    never:SetSize(190, 24)
    never:SetPoint("BOTTOMRIGHT", -20, 16)
    never:SetText(T.WN_NEVER)
    never:SetScript("OnClick", function()
      LaeuternHelferDB.whatsNewSeen = VERSION
      f:Hide()
    end)

    -- Hoehe an den Text anpassen
    local h = (body:GetStringHeight() or 260) + 42 + 80
    f:SetHeight(math.max(260, math.min(560, h)))
    whatsNew = f
  end
  whatsNew:Show()
end

local function WhatsNewOnLogin()
  local db = LaeuternHelferDB
  if not db or db.whatsNewSeen == VERSION then return end
  if InCombatLockdown() then return end
  local ok, err = pcall(ShowWhatsNew)
  if not ok then Print("|cffff5555" .. tostring(err) .. "|r") end
end

-- Zauber im Zauberbuch? (gleiche Logik wie im Paladin-Helfer)
local function SpellData(name)
  if not name then return false, nil end
  local known, icon = false, nil
  local info = try(CS.GetSpellInfo, name)
  if type(info) == "table" then
    known = true
    icon = info.iconID or info.originalIconID
  end
  if not known then
    local n, _, ic = try(GetSpellInfo, name)
    if n then known = true; icon = icon or ic end
  end
  if known and not icon then
    icon = try(CS.GetSpellTexture, name) or try(GetSpellTexture, name)
  end
  return known, icon
end

local function SpellNameByID(id)
  local n = plain(try(CS.GetSpellName, id))
  if type(n) ~= "string" then n = plain((try(GetSpellInfo, id))) end
  if type(n) == "string" and n ~= "" then return n end
  return nil
end

local function Knows(id, name)
  if IsPlayerSpell then
    local ok, k = pcall(IsPlayerSpell, id)
    if ok and plain(k) then return true end
  end
  return (SpellData(name))
end

-- Zaubernamen ueber die ID holen: passt automatisch zur Spielsprache
local ID = { purify = 1152, cleanse = 4987, freedom = 1044, redemption = 7328 }
local SPELL = {}
local function ResolveSpells()
  SPELL.purify  = SpellNameByID(ID.purify)  or (CLIENT_DE and "Läutern" or "Purify")
  SPELL.cleanse = SpellNameByID(ID.cleanse) or (CLIENT_DE and "Reinigung des Glaubens" or "Cleanse")
  SPELL.freedom = SpellNameByID(ID.freedom) or (CLIENT_DE and "Segen der Freiheit" or "Blessing of Freedom")
  SPELL.redemption = SpellNameByID(ID.redemption) or (CLIENT_DE and "Erlösung" or "Redemption")
end

local function SpellOnCD(name)
  -- FIX 1.1: "isActive" ist auch waehrend der globalen Abklingzeit wahr.
  -- Dadurch wurde die Warnung nach jedem Tastendruck unterdrueckt. Jetzt zaehlt
  -- nur eine echte, lesbare Abklingzeit ueber 1,5 Sekunden.
  local start, dur, active
  local i = try(CS.GetSpellCooldown, name)
  if type(i) == "table" then
    start, dur = i.startTime, i.duration
  else
    start, dur = try(GetSpellCooldown, name)
  end
  local ps, pd = plain(start), plain(dur)
  if ps and pd then
    ps, pd = tonumber(ps) or 0, tonumber(pd) or 0
    -- Globale Abklingzeit (bis 1,5 s) zaehlt als "bereit"
    active = ps > 0 and pd > 1.5 and (ps + pd - GetTime()) > 0
  end
  return active and true or false, start, dur
end

local function SpellUsable(name)
  local u
  if CS.IsSpellUsable then
    local ok, v = pcall(CS.IsSpellUsable, name)
    if ok then u = v end
  end
  if u == nil then u = try(IsUsableSpell, name) end
  u = plain(u)
  if u == nil then return true end
  return u and true or false
end

-- true = in Reichweite, false = zu weit weg, nil = keine Pruefung moeglich
local function SpellInRange(name, unit)
  local r = try(CS.IsSpellInRange, name, unit)
  if r == nil then r = try(IsSpellInRange, name, unit) end
  r = plain(r)
  if r == nil then return nil end
  return r == true or r == 1
end

------------------------------------------------------------
-- Bewegungseinschraenkende Debuffs
-- Die Namen werden ueber die Zauber-ID aus dem Spiel geholt (also in der
-- richtigen Sprache). Unbekannte IDs werden einfach uebersprungen.
------------------------------------------------------------
local MOVE_IDS = {
  122,    -- Frostnova
  116,    -- Frostblitz
  120,    -- Kaeltekegel
  6136,   -- Unterkuehlt (Frostruestung)
  12484,  -- Unterkuehlt (Blizzard)
  8056,   -- Frostschock
  13810,  -- Frostfalle-Aura
  12494,  -- Frostbiss
  8398,   -- Frostblitzsalve
  339,    -- Wucherwurzeln
  1715,   -- Kniesehne
  23694,  -- Verbesserte Kniesehne
  12323,  -- Durchdringendes Heulen
  2974,   -- Zurechtstutzen
  19229,  -- Verbessertes Zurechtstutzen
  19306,  -- Gegenangriff
  19185,  -- Fesseln (Entrapment)
  5116,   -- Erschuetternder Schuss
  3409,   -- Verkrueppelndes Gift
  7992,   -- Verlangsamendes Gift
  11443,  -- Verkrueppeln
  15407,  -- Gedankenschinden
  3600,   -- Erdbindung
  1604,   -- Benommen
  18223,  -- Fluch der Erschoepfung
  6533,   -- Netz
  13099,  -- Netzwerfer
  11820,  -- Elektrifiziertes Netz
  745,    -- Gespinst
  4962,   -- Umhuellendes Gespinst
  31589,  -- Verlangsamen
  45524,  -- Eisige Ketten
}

-- Ersatznamen, falls das Spiel einen Namen nicht liefert
local MOVE_FALLBACK = {
  "Frost Nova", "Frostnova", "Frostbolt", "Frostblitz", "Cone of Cold", "Kältekegel",
  "Chilled", "Unterkühlt", "Frost Shock", "Frostschock", "Entangling Roots", "Wucherwurzeln",
  "Hamstring", "Kniesehne", "Piercing Howl", "Durchdringendes Heulen", "Wing Clip", "Zurechtstutzen",
  "Concussive Shot", "Erschütternder Schuss", "Crippling Poison", "Verkrüppelndes Gift",
  "Mind Flay", "Gedankenschinden", "Earthbind", "Dazed", "Benommen",
  "Curse of Exhaustion", "Fluch der Erschöpfung", "Net", "Netz", "Web",
}

local MOVE, MOVE_ID, MOVE_LIST = {}, {}, {}

local function AddMove(n)
  if type(n) ~= "string" or n == "" then return end
  local k = n:lower()
  if not MOVE[k] then
    MOVE[k] = true
    MOVE_LIST[#MOVE_LIST + 1] = n
  end
end

local function BuildMoveList()
  MOVE, MOVE_ID, MOVE_LIST = {}, {}, {}
  for _, id in ipairs(MOVE_IDS) do
    MOVE_ID[id] = true
    AddMove(SpellNameByID(id))
  end
  for _, n in ipairs(MOVE_FALLBACK) do AddMove(n) end
  for _, n in ipairs(LaeuternHelferDB.custom or {}) do AddMove(n) end
end

------------------------------------------------------------
-- Was kannst du gerade? (wird jede Sekunde und bei neuen Zaubern neu geprueft)
------------------------------------------------------------
local cache = {}
local function RefreshCache()
  local db = LaeuternHelferDB
  local hasCleanse = Knows(ID.cleanse, SPELL.cleanse)
  local hasPurify = Knows(ID.purify, SPELL.purify)
  if hasCleanse and (db.useCleanse or not hasPurify) then
    cache.disp, cache.magic = SPELL.cleanse, true
  elseif hasPurify then
    cache.disp, cache.magic = SPELL.purify, false
  else
    cache.disp, cache.magic = nil, false
  end
  cache.freedom = Knows(ID.freedom, SPELL.freedom)
  cache.res = Knows(ID.redemption, SPELL.redemption)
end

------------------------------------------------------------
-- Debuffs lesen
------------------------------------------------------------
local function GetAura(unit, i, filter)
  if CUA and CUA.GetAuraDataByIndex then
    local ok, a = pcall(CUA.GetAuraDataByIndex, unit, i, filter)
    if ok then
      if type(a) == "table" then return a end
      return nil
    end
  end
  if UnitAura then
    local name, icon, count, dtype, dur, exp, _, _, _, spellId = try(UnitAura, unit, i, filter)
    if type(name) ~= "nil" then
      return { name = name, icon = icon, applications = count, dispelName = dtype,
               duration = dur, expirationTime = exp, spellId = spellId }
    end
  end
  return nil
end

local function DispAllowed(t)
  local db = LaeuternHelferDB
  if t == "Poison" then return db.poison end
  if t == "Disease" then return db.disease end
  if t == "Magic" then return db.magic and cache.magic end
  return false
end

------------------------------------------------------------
-- FIX 1.1: Erkennung ueber den Tooltip-Text des Debuffs.
-- Viele Fesseln/Verlangsamungen von Gegnern haben eigene Namen, die in
-- keiner Liste stehen. Der Tooltip sagt es aber immer, z. B.
-- "Bewegungsunfaehig" oder "Bewegungsgeschwindigkeit um 50% verringert".
-- Oben rechts steht ausserdem die Art (Gift, Krankheit, Magie).
------------------------------------------------------------
local MOVE_WORDS = {
  "bewegung", "bewegen", "gewurzelt", "gefesselt", "festgefroren", "immobil",
  "movement", "rooted", "snared", "cannot move", "can't move", "unable to move",
}
local TYPE_WORDS = {
  Gift = "Poison", Krankheit = "Disease", Magie = "Magic", Fluch = "Curse",
  Poison = "Poison", Disease = "Disease", Magic = "Magic", Curse = "Curse",
}

-- FIX 1.1.3: WoW Forever liefert die Debuff-Art teils uebersetzt
-- ("Gift" statt "Poison"). Vorher wurde "Gift" als unbekannt verworfen
-- und Giftspucke & Co. nie angezeigt.
local function NormType(t)
  if type(t) ~= "string" or t == "" then return nil end
  if TYPE_WORDS[t] then return TYPE_WORDS[t] end
  local low = t:lower()
  for w, v in pairs(TYPE_WORDS) do
    if low == w:lower() then return v end
  end
  return nil
end

local function TypeFromLine(line)
  local s = line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$")
  return NormType(s)
end

local scanTip
local function TooltipLines(unit, index, filter)
  local out = {}
  if C_TooltipInfo and C_TooltipInfo.GetUnitDebuff then
    local ok, data = pcall(C_TooltipInfo.GetUnitDebuff, unit, index, filter)
    if ok and type(data) == "table" and type(data.lines) == "table" then
      for _, l in ipairs(data.lines) do
        local a, b = plain(l.leftText), plain(l.rightText)
        if type(a) == "string" then out[#out + 1] = a end
        if type(b) == "string" then out[#out + 1] = b end
      end
      if #out > 0 then return out end
    end
  end
  pcall(function()
    if not scanTip then
      scanTip = CreateFrame("GameTooltip", "LaeuternHelferScanTip", nil, "GameTooltipTemplate")
    end
    scanTip:SetOwner(WorldFrame, "ANCHOR_NONE")
    scanTip:ClearLines()
    scanTip:SetUnitDebuff(unit, index, filter)
    local n = plain(scanTip:NumLines()) or 0
    for i = 1, n do
      for _, side in ipairs({ "Left", "Right" }) do
        local fs = _G["LaeuternHelferScanTipText" .. side .. i]
        local t = fs and plain(fs:GetText())
        if type(t) == "string" then out[#out + 1] = t end
      end
    end
    scanTip:Hide()
  end)
  return out
end

-- FIX 1.1.3: Nur sichere Ergebnisse dauerhaft merken. Fand der Tooltip
-- beim ersten Lesen (noch) keine Art, wird nach 2 s neu gefragt.
local classCache = {}
local NEG_RETRY = 2

-- Liefert: Art ("Poison"/"Disease"/"Magic"/nil), bewegungseinschraenkend?, Name
local function Classify(unit, i, a, filter)
  local t = NormType(plain(a.dispelName))
  local n = plain(a.name)
  if type(n) ~= "string" then n = nil end
  local id = plain(a.spellId)
  if type(id) ~= "number" then id = nil end

  local move = (n and MOVE[n:lower()]) or (id and MOVE_ID[id]) or false
  if t and move then return t, true, n end

  local key = id or n
  local c = key and classCache[key]
  if c and c.retry and GetTime() >= c.retry then c = nil end
  if not c then
    local lines = TooltipLines(unit, i, filter)
    c = { move = false }
    for _, line in ipairs(lines) do
      if not c.t then c.t = TypeFromLine(line) end
      if not c.move then
        local low = line:lower()
        for _, w in ipairs(MOVE_WORDS) do
          if low:find(w, 1, true) then c.move = true break end
        end
      end
    end
    if key and #lines > 0 then
      if not (c.t or c.move) then c.retry = GetTime() + NEG_RETRY end
      classCache[key] = c
    end
  end
  return t or c.t, move or c.move, n
end

-- Kontrollverlust-Anzeige des Spiels (nur fuer dich selbst)
local function LossOfControlMove()
  local L = C_LossOfControl
  if not L or not L.GetActiveLossOfControlData then return nil end
  local n = plain(try(L.GetActiveLossOfControlDataCount))
  if type(n) ~= "number" then n = plain(try(L.GetNumEvents)) end
  if type(n) ~= "number" then return nil end
  for i = 1, n do
    local d = try(L.GetActiveLossOfControlData, i)
    if type(d) == "table" then
      local lt = plain(d.locType)
      if lt == "ROOT" or lt == "SNARE" then
        return { kind = "Move", icon = d.iconTexture, name = plain(d.displayText) }
      end
    end
  end
  return nil
end

-- Ergebnis: { disp = {...}, dispCount = n, move = {...} }
local function ScanUnit(unit)
  local st = {}
  if not plain(UnitExists(unit)) then return st end
  if plain(try(UnitIsDeadOrGhost, unit)) then return st end
  if plain(try(UnitIsConnected, unit)) == false then return st end

  local db = LaeuternHelferDB
  local wantDisp = cache.disp and (db.poison or db.disease or (db.magic and cache.magic))
  -- FIX 1.1: Bewegungs-Debuffs werden immer erkannt (auch wenn Segen der
  -- Freiheit gerade nicht als gelernt erkannt wird) – die Anzeige entscheidet
  -- spaeter, ob geklickt werden kann.
  local wantMove = db.move
  if not wantDisp and not wantMove then return st end

  local readableName, anyAura = false, false

  for i = 1, 40 do
    local a = GetAura(unit, i, "HARMFUL")
    if not a then break end
    anyAura = true

    local t, mv, n = Classify(unit, i, a, "HARMFUL")
    if n then readableName = true end

    if wantDisp and t and DispAllowed(t) then
      st.dispCount = (st.dispCount or 0) + 1
      if not st.disp then st.disp = { aura = a, kind = t, index = i, filter = "HARMFUL" } end
    end

    if wantMove and mv and not st.move then
      st.move = { aura = a, kind = "Move", index = i, filter = "HARMFUL", name = n }
    end
  end

  -- FIX 1.1: Immer zusaetzlich fragen, welche Debuffs du laut Spiel bannen
  -- kannst (Filter "RAID") – nicht nur, wenn die Art geheim ist.
  -- FIX 1.1.3: auch fragen, wenn die normale Liste nichts geliefert hat,
  -- und deutsche Debuff-Arten nicht mehr verwerfen.
  if wantDisp and not st.disp then
    for i = 1, 40 do
      local a = GetAura(unit, i, "HARMFUL|RAID")
      if not a then break end
      local t = NormType(plain(a.dispelName))
      if not t then t = Classify(unit, i, a, "HARMFUL|RAID") end
      if not t or DispAllowed(t) then
        st.dispCount = (st.dispCount or 0) + 1
        if not st.disp then
          st.disp = { aura = a, kind = t or "?", index = i, filter = "HARMFUL|RAID" }
        end
      end
    end
  end

  -- Namen geheim: direkt nach jedem bekannten Bewegungs-Debuff fragen
  if wantMove and not st.move and anyAura and not readableName and CUA and CUA.GetAuraDataBySpellName then
    for _, n in ipairs(MOVE_LIST) do
      local ok, a = pcall(CUA.GetAuraDataBySpellName, unit, n, "HARMFUL")
      if ok and type(a) == "table" then
        st.move = { aura = a, kind = "Move", name = n }
        break
      end
    end
  end

  -- FIX 1.1: Fuer dich selbst zusaetzlich die Kontrollverlust-Anzeige des
  -- Spiels fragen: meldet "gefesselt"/"verlangsamt" sofort, egal wie der
  -- Debuff heisst.
  if wantMove and not st.move and unit == "player" then
    st.move = LossOfControlMove()
  end

  return st
end

------------------------------------------------------------
-- Testmodus: Beispiel-Debuffs zum Ausprobieren und Verschieben
------------------------------------------------------------
local testMode = false
local TEST = {
  { disp = { kind = "Disease", icon = TEX.Disease }, dispCount = 2, move = { kind = "Move", icon = TEX.Move, name = IS_DE and "Frostnova" or "Frost Nova" } },
  { disp = { kind = "Poison", icon = TEX.Poison }, dispCount = 1 },
  { move = { kind = "Move", icon = TEX.Move, name = IS_DE and "Kniesehne" or "Hamstring" } },
  { disp = { kind = "Magic", icon = TEX.Magic }, dispCount = 1 },
  {},
}

------------------------------------------------------------
-- Fenster bauen
------------------------------------------------------------
local bar, handle, warnFrame, resBtn
local NameClick
local Sync -- weiter unten festgelegt
local rows = {}
local state, dirty = {}, {}
local EMPTY = {}

local function SavePos(frame, key)
  local p, _, rp, x, y = frame:GetPoint()
  LaeuternHelferDB[key] = { p, rp, x, y }
end

local function RestorePos(frame, key, point, x, y)
  frame:ClearAllPoints()
  local t = LaeuternHelferDB[key]
  if t then
    frame:SetPoint(t[1], UIParent, t[2], t[3], t[4])
  else
    frame:SetPoint(point, UIParent, point, x, y)
  end
end

local function UnitLabel(unit, i)
  local n = plain(try(UnitName, unit))
  if type(n) == "string" and n ~= "" then return n end
  return unit == "player" and T.ME or T.PARTY:format(i - 1)
end

local ShowTip -- weiter unten

local function MakeIcon(parent, name, fallbackTex)
  local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
  b:SetSize(ICON, ICON)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.fallback = fallbackTex

  b.glow = b:CreateTexture(nil, "BACKGROUND")
  b.glow:SetPoint("TOPLEFT", -4, 4)
  b.glow:SetPoint("BOTTOMRIGHT", 4, -4)
  b.glow:SetColorTexture(0, 0, 0, 0)

  b.border = b:CreateTexture(nil, "BORDER")
  b.border:SetPoint("TOPLEFT", -2, 2)
  b.border:SetPoint("BOTTOMRIGHT", 2, -2)
  b.border:SetColorTexture(0, 0, 0, 0.6)

  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.icon:SetTexture(fallbackTex)

  b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
  b.cd:SetAllPoints()

  b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 2)
  b.count:SetText("")

  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:HookScript("OnEnter", function(self) ShowTip(self) end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end

local function Build()
  -- Anker fuer alle Zeilen (selbst unsichtbar)
  bar = CreateFrame("Frame", "LaeuternHelferBar", UIParent)
  bar:SetSize(ROW_W, HEADER_H + #UNITS * (ROW_H + 2))
  bar:SetMovable(true)
  bar:SetClampedToScreen(true)
  RestorePos(bar, "barPos", "LEFT", 260, 40)

  -- Griff zum Verschieben (blau, wie im Paladin-Helfer)
  handle = CreateFrame("Frame", nil, bar)
  handle:SetPoint("BOTTOMLEFT", bar, "TOPLEFT", 0, 2)
  handle:SetPoint("BOTTOMRIGHT", bar, "TOPRIGHT", 0, 2)
  handle:SetHeight(18)
  local htex = handle:CreateTexture(nil, "BACKGROUND")
  htex:SetAllPoints()
  htex:SetColorTexture(0.1, 0.3, 0.6, 0.85)
  local htxt = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  htxt:SetPoint("CENTER")
  htxt:SetText(T.DRAG)
  handle:EnableMouse(true)
  handle:RegisterForDrag("LeftButton")
  handle:SetScript("OnDragStart", function()
    if not InCombatLockdown() then bar:StartMoving() end
  end)
  handle:SetScript("OnDragStop", function()
    bar:StopMovingOrSizing()
    SavePos(bar, "barPos")
  end)
  handle:SetScript("OnMouseUp", function(_, btn)
    if btn == "RightButton" and LaeuternHelferOpenOptions then LaeuternHelferOpenOptions() end
  end)

  -- Spaltenueberschriften
  local hdrBg = bar:CreateTexture(nil, "BACKGROUND")
  hdrBg:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
  hdrBg:SetSize(ROW_W, HEADER_H)
  hdrBg:SetColorTexture(0, 0, 0, 0.5)
  local x1 = PAD + NAME_W + PAD + ICON / 2
  local x2 = x1 + ICON + PAD
  local h1 = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  h1:SetPoint("CENTER", bar, "TOPLEFT", x1, -HEADER_H / 2)
  h1:SetText(T.COL_DISP)
  local h2 = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  h2:SetPoint("CENTER", bar, "TOPLEFT", x2, -HEADER_H / 2)
  h2:SetText(T.COL_MOVE)

  -- Eine Zeile je Person: Name (Klick = Ziel), Laeutern-Symbol, Freiheit-Symbol
  for i, unit in ipairs(UNITS) do
    local r = CreateFrame("Button", "LaeuternHelferRow" .. i, bar, "SecureUnitButtonTemplate")
    r:SetSize(ROW_W, ROW_H)
    r:SetAttribute("unit", unit)
    r:SetAttribute("type1", "target")
    r:RegisterForClicks("AnyUp", "AnyDown")
    r.unit, r.index = unit, i

    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints()
    r.bg:SetColorTexture(0, 0, 0, 0.35)

    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", PAD + 2, -PAD - 3)
    r.name:SetWidth(NAME_W - 2)
    r.name:SetJustifyH("LEFT")
    r.name:SetText(UnitLabel(unit, i))

    r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
    r.sub:SetWidth(NAME_W - 2)
    r.sub:SetJustifyH("LEFT")
    r.sub:SetText("")

    r.disp = MakeIcon(r, "LaeuternHelferRow" .. i .. "Disp", TEX.purify)
    r.disp:SetPoint("LEFT", r, "LEFT", PAD + NAME_W + PAD, 0)
    r.disp.unit, r.disp.kind = unit, "disp"

    r.move = MakeIcon(r, "LaeuternHelferRow" .. i .. "Move", TEX.freedom)
    r.move:SetPoint("LEFT", r.disp, "RIGHT", PAD, 0)
    r.move.unit, r.move.kind = unit, "move"

    r:HookScript("OnEnter", function(self)
      if not LaeuternHelferDB.tooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      if FORCED or not pcall(GameTooltip.SetUnit, GameTooltip, self.unit) then GameTooltip:SetText(UnitLabel(self.unit, self.index)) end
      GameTooltip:AddLine((LaeuternHelferDB.autoRes and cache.res) and T.TIP_NAME_RES or T.TIP_NAME, 0.6, 0.8, 1)
      GameTooltip:Show()
    end)
    r:HookScript("OnLeave", function() GameTooltip:Hide() end)

    rows[i] = r
  end

  -- Grosse Warnung in der Bildschirmmitte
  warnFrame = CreateFrame("Frame", "LaeuternHelferWarn", UIParent)
  warnFrame:SetSize(320, 70)
  warnFrame:SetMovable(true)
  warnFrame:SetClampedToScreen(true)
  RestorePos(warnFrame, "warnPos", "CENTER", 0, 180)

  warnFrame.bg = warnFrame:CreateTexture(nil, "BACKGROUND")
  warnFrame.bg:SetAllPoints()
  warnFrame.bg:SetColorTexture(0.1, 0.3, 0.6, 0.35)

  warnFrame.hint = warnFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  warnFrame.hint:SetPoint("BOTTOM", warnFrame, "TOP", 0, 4)
  warnFrame.hint:SetText(T.DRAGWARN)

  warnFrame.text = warnFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  warnFrame.text:SetPoint("CENTER")
  pcall(warnFrame.text.SetFont, warnFrame.text, STANDARD_TEXT_FONT, 24, "THICKOUTLINE")
  warnFrame.text:SetTextColor(0.3, 1, 0.3)
  warnFrame.text:SetText("")

  warnFrame:RegisterForDrag("LeftButton")
  warnFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
  warnFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePos(self, "warnPos")
  end)

  -- Fehleranzeige direkt unter der Liste
  bar.err = bar:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
  bar.err:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -4)
  bar.err:SetWidth(400)
  bar.err:SetJustifyH("LEFT")
  bar.err:SetText("")

  -- NEU 1.2.0: Knopf "Naechsten Toten wiederbeleben" (eigenes, verschiebbares Fenster)
  resBtn = CreateFrame("Button", "LaeuternHelferResButton", UIParent, "SecureActionButtonTemplate")
  resBtn:SetSize(200, 26)
  resBtn:SetMovable(true)
  resBtn:SetClampedToScreen(true)
  resBtn:RegisterForClicks("AnyUp", "AnyDown")
  RestorePos(resBtn, "resPos", "CENTER", 0, 120)
  local rb = resBtn:CreateTexture(nil, "BACKGROUND")
  rb:SetAllPoints()
  rb:SetColorTexture(0.05, 0.08, 0.14, 0.9)
  for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                       { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
    local t = resBtn:CreateTexture(nil, "BORDER")
    t:SetPoint(e[1]); t:SetPoint(e[2])
    if e[3] then t:SetHeight(1) else t:SetWidth(1) end
    t:SetColorTexture(1, 0.82, 0.3, 0.7)
  end
  resBtn.icon = resBtn:CreateTexture(nil, "ARTWORK")
  resBtn.icon:SetSize(22, 22)
  resBtn.icon:SetPoint("LEFT", 2, 0)
  resBtn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  resBtn.icon:SetTexture("Interface\\Icons\\Spell_Holy_Resurrection")
  resBtn.text = resBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  resBtn.text:SetPoint("LEFT", resBtn.icon, "RIGHT", 6, 0)
  resBtn.text:SetPoint("RIGHT", -6, 0)
  resBtn.text:SetJustifyH("LEFT")
  pcall(resBtn.text.SetFont, resBtn.text, STANDARD_TEXT_FONT, 12, "")
  resBtn.hint = resBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  resBtn.hint:SetPoint("BOTTOM", resBtn, "TOP", 0, 3)
  resBtn.hint:SetText(T.RES_DRAG)
  resBtn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  resBtn:RegisterForDrag("LeftButton")
  resBtn:SetScript("OnDragStart", function(self)
    if not LaeuternHelferDB.locked and not InCombatLockdown() then self:StartMoving() end
  end)
  resBtn:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePos(self, "resPos")
  end)
  resBtn:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T.SEC_RES)
    GameTooltip:AddLine(T.RES_TIP, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  resBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
  resBtn:Hide()
end

local function ShowError(where, err)
  local msg = "Läutern-Helfer Fehler (" .. where .. "): " .. tostring(err)
  if bar and bar.err then bar.err:SetText(msg) end
  Print("|cffff5555" .. msg .. "|r")
end

------------------------------------------------------------
-- Tooltip
------------------------------------------------------------
-- Anzeigenamen der Zauber, wenn die Sprache vom Spiel-Client abweicht
local SPELL_SHOW = { de = { purify = "Läutern", cleanse = "Reinigung des Glaubens", freedom = "Segen der Freiheit", redemption = "Erlösung" },
                     en = { purify = "Purify", cleanse = "Cleanse", freedom = "Blessing of Freedom", redemption = "Redemption" } }
local function Show(name)
  if not FORCED or not name then return name end
  local tbl = SPELL_SHOW[IS_DE and "de" or "en"]
  for key, loc in pairs(SPELL) do
    if loc == name and tbl[key] then return tbl[key] end
  end
  return name
end

ShowTip = function(b)
  if not LaeuternHelferDB.tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  local d = b.data
  local shown = false
  if d and d.index then
    shown = pcall(GameTooltip.SetUnitDebuff, GameTooltip, b.unit, d.index, d.filter)
  end
  if not shown and d and d.aura and GameTooltip.SetUnitDebuffByAuraInstanceID then
    local id = d.aura.auraInstanceID
    if id then shown = pcall(GameTooltip.SetUnitDebuffByAuraInstanceID, GameTooltip, b.unit, id) end
  end
  if not shown then
    local title
    if b.kind == "disp" then title = cache.disp or SPELL.purify else title = SPELL.freedom end
    GameTooltip:SetText(Show(title) or "?")
    if (b.kind == "disp" and not cache.disp) or (b.kind == "move" and not cache.freedom) then
      GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3)
    end
  end
  if b.kind == "disp" then
    if cache.disp then GameTooltip:AddLine(T.TIP_L:format(Show(cache.disp)), 0.6, 0.8, 1) end
    if cache.freedom then GameTooltip:AddLine(T.TIP_R:format(Show(SPELL.freedom)), 0.6, 0.8, 1) end
  elseif cache.freedom then
    GameTooltip:AddLine(T.TIP_L:format(Show(SPELL.freedom)), 0.6, 0.8, 1)
  end
  GameTooltip:Show()
end

------------------------------------------------------------
-- Klick-Zauber, Sichtbarkeit, Sperren, Groesse
------------------------------------------------------------
-- NEU 1.2.0: Klick auf einen Namen. Mit "Klick auf Tote wirkt Erlösung":
-- Tote werden wiederbelebt, Lebende als Ziel gewaehlt – ohne vorher anzuwaehlen.
NameClick = function(u)
  if LaeuternHelferDB.autoRes and cache.res then
    return "macro", "/cast [@" .. u .. ",dead] " .. SPELL.redemption .. "\n/target [@" .. u .. ",nodead]"
  end
  return "target", nil
end

local function UpdateAttributes()
  if InCombatLockdown() then LH.pending = true return end
  RefreshCache()
  for _, r in ipairs(rows) do
    local u = r.unit
    -- NEU 1.2.0: Klick auf den Namen – Ziel waehlen, bei Toten Erlösung
    local ty, mt = NameClick(u)
    r:SetAttribute("type1", ty)
    r:SetAttribute("macrotext1", mt)
    if cache.disp then
      r.disp:SetAttribute("type1", "macro")
      r.disp:SetAttribute("macrotext1", "/cast [@" .. u .. "] " .. cache.disp)
    else
      r.disp:SetAttribute("type1", nil)
      r.disp:SetAttribute("macrotext1", nil)
    end
    -- Rechtsklick auf das Laeutern-Symbol: Segen der Freiheit
    r.disp:SetAttribute("type2", "macro")
    r.disp:SetAttribute("macrotext2", "/cast [@" .. u .. "] " .. SPELL.freedom)
    r.move:SetAttribute("type", "macro")
    r.move:SetAttribute("macrotext", "/cast [@" .. u .. "] " .. SPELL.freedom)
  end
end

-- NEU 1.2.0: naechsten toten Mitspieler suchen und den Knopf darauf richten.
-- Laeuft nur ausserhalb des Kampfes (Erlösung geht im Kampf ohnehin nicht).
local resUnit
local function UpdateResButton()
  if not resBtn or InCombatLockdown() then return end
  local db = LaeuternHelferDB
  local name = SPELL.redemption
  local best, far
  if db.resButton and cache.res then
    local units = {}
    if IsInRaid and IsInRaid() then
      for i = 1, 40 do units[#units + 1] = "raid" .. i end
    else
      for i = 1, 4 do units[#units + 1] = "party" .. i end
    end
    for _, u in ipairs(units) do
      if plain(UnitExists(u)) and not plain(try(UnitIsUnit, u, "player"))
        and plain(try(UnitIsDead, u)) and not plain(try(UnitIsGhost, u))
        and plain(try(UnitIsConnected, u)) ~= false then
        if SpellInRange(name, u) ~= false then best = u break end
        far = far or u
      end
    end
    best = best or far
  end
  if best ~= resUnit then
    resUnit = best
    resBtn:SetAttribute("type", best and "spell" or nil)
    resBtn:SetAttribute("spell", best and name or nil)
    resBtn:SetAttribute("unit", best)
  end
  if best then
    local n = plain(try(UnitName, best))
    resBtn.text:SetText(T.RES_BTN:format(type(n) == "string" and n or best))
    resBtn:SetAlpha(SpellInRange(name, best) == false and 0.5 or 1)
    resBtn:Show()
  elseif db.resButton and not db.locked then
    resBtn.text:SetText(T.RES_NONE)  -- zum Verschieben sichtbar, solange entsperrt
    resBtn:SetAlpha(0.5)
    resBtn:Show()
  else
    resBtn:Hide()
  end
end

-- Zeilen ein-/ausblenden. Gruppenmitglieder erscheinen und verschwinden
-- automatisch (auch im Kampf), sobald sie der Gruppe beitreten/sie verlassen.
local function ApplyVisibility()
  if InCombatLockdown() then LH.pending = true return end
  local db = LaeuternHelferDB
  local n = 0
  for i, r in ipairs(rows) do
    local enabled = (i == 1 and db.showSelf) or (i > 1 and db.showParty)
    r:ClearAllPoints()
    if enabled then
      n = n + 1
      r:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -(HEADER_H + (n - 1) * (ROW_H + 2)))
      if testMode then
        UnregisterUnitWatch(r)
        r:Show()
      else
        RegisterUnitWatch(r)
      end
    else
      UnregisterUnitWatch(r)
      r:Hide()
    end
  end
end

local function ApplyLock()
  local locked = LaeuternHelferDB.locked
  if locked then handle:Hide() else handle:Show() end
  warnFrame:EnableMouse(not locked)
  warnFrame.hint:SetShown(not locked)
  warnFrame.bg:SetShown(not locked)
  if resBtn then resBtn.hint:SetShown(not locked); pcall(UpdateResButton) end
  if ns.Raid and ns.Raid.ready then pcall(ns.Raid.ApplyLock) end
end

local function ApplyScale()
  if InCombatLockdown() then LH.pending = true return end
  bar:SetScale(LaeuternHelferDB.scale)
  warnFrame:SetScale(LaeuternHelferDB.scale)
  if resBtn then resBtn:SetScale(LaeuternHelferDB.scale) end
  if ns.Raid and ns.Raid.ready then pcall(ns.Raid.ApplyScale) end
end

local function MarkAllDirty()
  for _, u in ipairs(UNITS) do dirty[u] = true end
end

local function SetTestMode(on)
  testMode = on and true or false
  local ok, err = pcall(ApplyVisibility)
  if not ok then ShowError("Testmodus", err) end
  Print(testMode and T.TEST_MSG_ON or T.TEST_MSG_OFF)
end

------------------------------------------------------------
-- Laufende Aktualisierung
------------------------------------------------------------
local function ClearCD(b)
  if not b.cdOn then return end
  if b.cd.Clear then b.cd:Clear() else b.cd:SetCooldown(0, 0) end
  b.cdOn = nil
end

local function SetVis(b, a)
  b.icon:SetAlpha(a)
  b.border:SetAlpha(a)
  b.cd:SetAlpha(a)
  b.count:SetAlpha(a)
end

-- Zeichnet ein Symbol.
-- Rueckgabe: nil = nichts zu tun, "go" = jetzt klicken,
-- "far" = zu weit weg, "cd" = Zauber hat noch Abklingzeit
-- FIX 1.1: Die Warnung kommt jetzt immer sofort, auch bei Abklingzeit oder
-- zu grosser Entfernung (dann mit Hinweis), statt unterdrueckt zu werden.
local function DrawIcon(b, d, spell, known, enabled, unit, count)
  b.data = d
  local db = LaeuternHelferDB

  if not enabled then
    b.icon:SetTexture(b.fallback)
    b.icon:SetDesaturated(true)
    b.icon:SetVertexColor(1, 1, 1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    b.count:SetText("")
    ClearCD(b)
    SetVis(b, db.hideEmpty and 0 or 0.2)
    return nil
  end

  local onCD, cs, cdur = false, nil, nil
  if known then onCD, cs, cdur = SpellOnCD(spell) end

  if not d then
    local _, ic = SpellData(spell)
    if not (ic and pcall(b.icon.SetTexture, b.icon, ic)) then b.icon:SetTexture(b.fallback) end
    b.icon:SetDesaturated(true)
    b.icon:SetVertexColor(1, 1, 1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    b.count:SetText("")
    if onCD and pcall(b.cd.SetCooldown, b.cd, cs, cdur) then b.cdOn = true else ClearCD(b) end
    SetVis(b, db.hideEmpty and 0 or 0.35)
    return nil
  end

  -- Es gibt etwas zu tun
  local tex = d.icon or (d.aura and d.aura.icon)
  if type(tex) == "nil" or not pcall(b.icon.SetTexture, b.icon, tex) then
    b.icon:SetTexture(TEX[d.kind] or b.fallback)
  end
  SetVis(b, 1)

  local c = TYPE_COLOR[d.kind] or TYPE_COLOR["?"]
  b.border:SetColorTexture(c[1], c[2], c[3], 1)
  b.count:SetText((count and count > 1) and ("x" .. count) or "")

  -- Uhr: Abklingzeit des Zaubers, sonst Restzeit des Debuffs
  if onCD and pcall(b.cd.SetCooldown, b.cd, cs, cdur) then
    b.cdOn = true
  elseif d.aura then
    local ok = pcall(function()
      local du, ex = d.aura.duration, d.aura.expirationTime
      if du and du > 0 and ex then
        b.cd:SetCooldown(ex - du, du)
        b.cdOn = true
      else
        ClearCD(b)
      end
    end)
    if not ok then ClearCD(b) end
  else
    ClearCD(b)
  end

  -- Zauber (noch) nicht gelernt: Debuff zeigen, aber nicht klickbar markieren
  if not known then
    b.icon:SetDesaturated(true)
    b.icon:SetVertexColor(1, 1, 1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    return nil
  end

  b.icon:SetDesaturated(false)
  local range = true
  if unit ~= "player" then range = SpellInRange(spell, unit) end
  if SpellUsable(spell) then b.icon:SetVertexColor(1, 1, 1) else b.icon:SetVertexColor(0.45, 0.45, 1) end

  if range == false then
    b.glow:SetColorTexture(1, 0.15, 0.15, 0.8)          -- rot: zu weit weg
    return "far"
  end
  local p = 0.775 + 0.225 * math.sin(GetTime() * 7)
  if onCD then
    b.glow:SetColorTexture(1, 0.8, 0, 0.6 * p)          -- gelb: gleich wieder bereit
    return "cd"
  end
  b.glow:SetColorTexture(0.1, 1, 0.1, 0.9 * p)          -- gruen blinkend: jetzt klicken
  return "go"
end

-- Schnittstelle fuer das Schlachtzugs-Modul
ns.LH = { MakeIcon = MakeIcon, DrawIcon = DrawIcon, ScanUnit = ScanUnit, cache = cache, SPELL = SPELL, TEX = TEX }

local function Suffix(k)
  if k == "far" then return T.FAR elseif k == "cd" then return T.CD end
  return ""
end

local function DrawRow(r, warns)
  if not r:IsShown() then return end
  local u, i = r.unit, r.index
  local db = LaeuternHelferDB
  local st = (testMode and TEST[i]) or state[u] or EMPTY

  -- Name in Klassenfarbe
  local exists = plain(UnitExists(u))
  if exists then
    local n = (UnitName(u))
    if not pcall(r.name.SetText, r.name, n) then r.name:SetText(UnitLabel(u, i)) end
    local _, cls = UnitClass(u)
    cls = plain(cls)
    local c = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if c then r.name:SetTextColor(c.r, c.g, c.b) else r.name:SetTextColor(1, 0.82, 0) end
  else
    r.name:SetText(UnitLabel(u, i))
    r.name:SetTextColor(0.6, 0.6, 0.6)
  end

  local dispOn = (cache.disp ~= nil) and (db.poison or db.disease or (db.magic and cache.magic))
  local moveOn = db.move and true or false
  local s1 = DrawIcon(r.disp, st.disp, cache.disp, cache.disp ~= nil, dispOn, u, st.dispCount)
  local s2 = DrawIcon(r.move, st.move, SPELL.freedom, (cache.freedom or testMode) and true or false, moveOn, u)

  -- kurzer Text unter dem Namen
  local parts = {}
  if st.disp and dispOn then parts[#parts + 1] = T[st.disp.kind] or T.UNKNOWN end
  if st.move and moveOn then parts[#parts + 1] = st.move.name or T.Move end
  r.sub:SetText(table.concat(parts, " · "))

  if (st.disp and dispOn) or (st.move and moveOn) then
    r.bg:SetColorTexture(0.05, 0.25, 0.05, 0.55)
  else
    r.bg:SetColorTexture(0, 0, 0, 0.35)
  end

  local label = UnitLabel(u, i)
  if s1 then warns[#warns + 1] = { key = u .. ":disp", text = T.W_DISP:format(label) .. Suffix(s1) } end
  if s2 then warns[#warns + 1] = { key = u .. ":move", text = T.W_MOVE:format(label) .. Suffix(s2) } end
end

local lastKeys = {}

-- Zeichnet alles neu und zeigt/aktualisiert die Warnung
local function Redraw()
  local warns = {}
  local firstErr
  for _, r in ipairs(rows) do
    local ok, err = pcall(DrawRow, r, warns)
    if not ok and not firstErr then firstErr = err end
  end
  if ns.Raid and ns.Raid.ready then
    local ok, err = pcall(ns.Raid.Draw, warns)
    if not ok and not firstErr then firstErr = err end
  end

  local db = LaeuternHelferDB
  if db.warn and #warns > 0 then
    local shown = {}
    for k = 1, math.min(3, #warns) do shown[k] = warns[k].text end
    if #warns > 3 then shown[4] = "+" .. (#warns - 3) end
    warnFrame.text:SetText(table.concat(shown, "\n"))
    warnFrame.text:SetAlpha(0.7 + 0.3 * math.sin(GetTime() * 6))
  else
    warnFrame.text:SetText("")
  end

  -- Warnton, sobald irgendein neuer Debuff dazukommt
  local keys, isNew = {}, false
  for _, w in ipairs(warns) do
    keys[w.key] = true
    if not lastKeys[w.key] then isNew = true end
  end
  if isNew and db.sound and PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then
    pcall(PlaySound, SOUNDKIT.RAID_WARNING)
  end
  lastKeys = keys

  if firstErr then error(firstErr, 0) end
end

local fullAcc, cacheAcc, raidAcc = 0, 0, 0

local function Tick(dt)
  cacheAcc = cacheAcc + dt
  if cacheAcc >= 1 then
    cacheAcc = 0
    RefreshCache()
  end
  -- Sicherheitsnetz: alle 0,5 s alle neu lesen, sonst nur bei Aenderungen
  fullAcc = fullAcc + dt
  local full = fullAcc >= 0.5
  if full then fullAcc = 0 end

  for _, u in ipairs(UNITS) do
    if full or dirty[u] then
      dirty[u] = nil
      state[u] = ScanUnit(u)
    end
  end
  if full then pcall(UpdateResButton) end
  if ns.Raid and ns.Raid.ready then
    raidAcc = raidAcc + dt
    local rfull = raidAcc >= 1
    if rfull then raidAcc = 0 end
    pcall(ns.Raid.Scan, rfull)
  end
  Redraw()
end

-- FIX 1.1: Bei einer Debuff-Aenderung sofort lesen und anzeigen,
-- nicht erst beim naechsten Durchlauf.
local function ScanNow(unit)
  dirty[unit] = nil
  state[unit] = ScanUnit(unit)
  Redraw()
end

------------------------------------------------------------
-- Menue
------------------------------------------------------------
local opt
local function RefreshOptions() end -- wird beim Bau ersetzt

local function AddCustom(name)
  name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if name == "" then return end
  local list = LaeuternHelferDB.custom
  for _, n in ipairs(list) do
    if n:lower() == name:lower() then return end
  end
  list[#list + 1] = name
  BuildMoveList()
  MarkAllDirty()
  Print((IS_DE and "Hinzugefügt: " or "Added: ") .. name)
end

local function RemoveCustom(name)
  local list = LaeuternHelferDB.custom
  for k = #list, 1, -1 do
    if list[k]:lower() == (name or ""):lower() then table.remove(list, k) end
  end
  BuildMoveList()
  MarkAllDirty()
end

local function BuildOptions()
  opt = CreateFrame("Frame", "LaeuternHelferOptions", UIParent)
  opt:SetSize(800, 600)
  opt:SetPoint("CENTER")
  opt:SetFrameStrata("DIALOG")
  opt:SetMovable(true)
  opt:EnableMouse(true)
  opt:SetClampedToScreen(true)
  opt:Hide()
  if UISpecialFrames then table.insert(UISpecialFrames, "LaeuternHelferOptions") end

  local bg = opt:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.03, 0.03, 0.05, 0.92)

  local title = CreateFrame("Frame", nil, opt)
  title:SetPoint("TOPLEFT")
  title:SetPoint("TOPRIGHT")
  title:SetHeight(26)
  local ttex = title:CreateTexture(nil, "BACKGROUND")
  ttex:SetAllPoints()
  ttex:SetColorTexture(0.1, 0.3, 0.6, 0.95)
  local tfs = title:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  tfs:SetPoint("LEFT", 10, 0)
  tfs:SetText(T.OPT_TITLE .. "  |cffaaaaaav" .. VERSION .. "|r")
  title:EnableMouse(true)
  title:RegisterForDrag("LeftButton")
  title:SetScript("OnDragStart", function() opt:StartMoving() end)
  title:SetScript("OnDragStop", function() opt:StopMovingOrSizing() end)

  local close = CreateFrame("Button", nil, opt, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)

  local checks, binds = {}, {}
  local y, cx = -36, 0

  local function Header(text)
    local fs = opt:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", cx + 14, y)
    fs:SetText(text)
    y = y - 20
  end

  local function Check(key, onChange)
    local cb = CreateFrame("CheckButton", nil, opt, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    cb:SetPoint("TOPLEFT", cx + 18, y)
    local fs = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    fs:SetWidth(340)
    fs:SetJustifyH("LEFT")
    fs:SetText(T["O_" .. key])
    cb:SetScript("OnClick", function(self)
      LaeuternHelferDB[key] = self:GetChecked() and true or false
      if onChange then
        if InCombatLockdown() then Print(T.AFTERCOMBAT) end
        local ok, err = pcall(onChange)
        if not ok then ShowError("Menü", err) end
      end
      RefreshCache()
      MarkAllDirty()
    end)
    cb.key = key
    checks[#checks + 1] = cb
    y = y - 24
  end

  Header(T.SEC_SHOW)
  Check("locked", ApplyLock)
  Check("showSelf", ApplyVisibility)
  Check("showParty", ApplyVisibility)
  Check("hideEmpty")
  Check("tooltip")

  -- Groesse
  y = y - 4
  local sl = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  sl:SetPoint("TOPLEFT", 22, y - 5)
  sl:SetText(T.SCALE)
  local sv = opt:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  sv:SetPoint("LEFT", sl, "RIGHT", 8, 0)
  local function ScaleBtn(txt, delta, xoff)
    local b = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
    b:SetSize(28, 22)
    b:SetPoint("TOPLEFT", xoff, y)
    b:SetText(txt)
    b:SetScript("OnClick", function()
      local v = math.floor((LaeuternHelferDB.scale + delta) * 10 + 0.5) / 10
      v = math.max(0.5, math.min(2, v))
      LaeuternHelferDB.scale = v
      if InCombatLockdown() then Print(T.AFTERCOMBAT) end
      ApplyScale()
      sv:SetText(("%.1f"):format(v))
    end)
  end
  ScaleBtn("-", -0.1, 130)
  ScaleBtn("+", 0.1, 162)
  y = y - 30

  Header(T.SEC_DEBUFF)
  Check("poison")
  Check("disease")
  Check("magic")
  Check("useCleanse", UpdateAttributes)
  Check("move")

  Header(T.SEC_ALERT)
  Check("warn")
  Check("sound")

  -- Rechte Spalte: eigene Liste, Schlachtzug, Wiederbeleben, Sprache
  cx, y = 400, -36
  Header(T.SEC_LIST)
  local eb = CreateFrame("EditBox", nil, opt, "InputBoxTemplate")
  eb:SetSize(220, 20)
  eb:SetPoint("TOPLEFT", cx + 26, y)
  eb:SetAutoFocus(false)
  eb:SetMaxLetters(60)
  local listFs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  local function RefreshList()
    local list = LaeuternHelferDB.custom
    listFs:SetText(#list > 0 and table.concat(list, ", ") or T.EMPTYLIST)
  end
  local add = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  add:SetSize(100, 22)
  add:SetPoint("LEFT", eb, "RIGHT", 8, 0)
  add:SetText(T.ADD)
  local function DoAdd()
    AddCustom(eb:GetText())
    eb:SetText("")
    eb:ClearFocus()
    RefreshList()
  end
  add:SetScript("OnClick", DoAdd)
  eb:SetScript("OnEnterPressed", DoAdd)
  eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  y = y - 28
  listFs:SetPoint("TOPLEFT", cx + 22, y)
  listFs:SetWidth(356)
  listFs:SetJustifyH("LEFT")
  y = y - 30
  local clr = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  clr:SetSize(120, 22)
  clr:SetPoint("TOPLEFT", cx + 20, y)
  clr:SetText(T.CLEAR)
  clr:SetScript("OnClick", function()
    LaeuternHelferDB.custom = {}
    BuildMoveList()
    MarkAllDirty()
    RefreshList()
  end)

  -- NEU 1.2.0: Schlachtzug
  local function Cycle(label, list, key, lx, onChange)
    local fs = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("TOPLEFT", cx + 22, y - 5)
    fs:SetText(label)
    local b = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
    b:SetSize(200, 22)
    b:SetPoint("TOPLEFT", cx + lx, y)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local function Label() b:SetText(T[list.prefix .. (LaeuternHelferDB[key] or list[1])] or "?") end
    b:SetScript("OnClick", function(_, mouse)
      local idx = 1
      for n, v in ipairs(list) do if v == LaeuternHelferDB[key] then idx = n end end
      idx = idx + ((mouse == "RightButton") and -1 or 1)
      if idx > #list then idx = 1 elseif idx < 1 then idx = #list end
      LaeuternHelferDB[key] = list[idx]
      Label()
      if onChange then onChange() end
    end)
    binds[#binds + 1] = Label
    y = y - 28
  end
  y = y - 34
  Header(T.SEC_RAID)
  Cycle(T.RAIDMODE, { "auto", "party", "10", "25", "40", prefix = "RM_" }, "raidMode", 170, function()
    if InCombatLockdown() then Print(T.AFTERCOMBAT) end
    Sync()
  end)
  Check("raidTanks", function() Sync() end)
  local rts = {}
  for n, size in ipairs({ 10, 25, 40 }) do
    local rt = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
    rt:SetSize(110, 22)
    rt:SetPoint("TOPLEFT", cx + 20 + (n - 1) * 116, y - 2)
    rt:SetText(T.RAIDTEST .. " " .. size)
    rt:SetScript("OnClick", function() SlashCmdList.LAEUTERNHELFER("test " .. size); RefreshOptions() end)
    rts[n] = rt
  end
  y = y - 34

  -- NEU 1.2.0: Wiederbeleben
  Header(T.SEC_RES)
  Check("autoRes", function() Sync() end)
  Check("resButton", function() resUnit = false; UpdateResButton() end)

  -- NEU 1.2.0: Sprache
  y = y - 8
  Cycle(T.LANG, { "auto", "de", "en", prefix = "LANG_" }, "lang", 130, function() Print(T.LANG_RELOAD) end)

  -- Untere Knoepfe
  local test = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  test:SetSize(170, 24)
  test:SetPoint("BOTTOMLEFT", 20, 16)
  test:SetScript("OnClick", function(self)
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    if ns.Raid.ready and ns.Raid.GetTest() then
      ns.Raid.SetTest(nil)
      if testMode then SetTestMode(false) else Print(T.TEST_MSG_OFF) end
    else
      SetTestMode(not testMode)
    end
    self:SetText((testMode or (ns.Raid.ready and ns.Raid.GetTest())) and T.TEST_OFF or T.TEST_ON)
  end)
  local reset = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  reset:SetSize(170, 24)
  reset:SetPoint("BOTTOMRIGHT", -20, 16)
  reset:SetText(T.RESET)
  reset:SetScript("OnClick", function()
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    LaeuternHelferDB.barPos, LaeuternHelferDB.warnPos, LaeuternHelferDB.resPos = nil, nil, nil
    RestorePos(bar, "barPos", "LEFT", 260, 40)
    RestorePos(warnFrame, "warnPos", "CENTER", 0, 180)
    RestorePos(resBtn, "resPos", "CENTER", 0, 120)
    if ns.Raid.ready then ns.Raid.ResetPositions() end
  end)
  -- Discord-Knopf ueber den unteren Knoepfen
  local dc = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  dc:SetSize(360, 24)
  dc:SetPoint("BOTTOM", 0, 48)
  dc:SetText(T.DISCORD_BTN)
  dc:SetScript("OnClick", function() ShowDiscord() end)

  RefreshOptions = function()
    for _, cb in ipairs(checks) do cb:SetChecked(LaeuternHelferDB[cb.key] and true or false) end
    sv:SetText(("%.1f"):format(LaeuternHelferDB.scale))
    test:SetText((testMode or (ns.Raid.ready and ns.Raid.GetTest())) and T.TEST_OFF or T.TEST_ON)
    for _, f in ipairs(binds) do f() end
    RefreshList()
  end
  opt:SetScript("OnShow", function() RefreshOptions() end)
end

local function OpenOptions()
  if not bar then Print(IS_DE and "Nur für Paladine aktiv." or "Only active for Paladins.") return end
  if not opt then
    local ok, err = pcall(BuildOptions)
    if not ok then ShowError("Menü", err) return end
  end
  if opt:IsShown() then opt:Hide() else opt:Show() end
end
LaeuternHelferOpenOptions = OpenOptions

-- Eintrag unter Optionen -> AddOns
local function RegisterBlizzOptions()
  local p = CreateFrame("Frame")
  p.name = IS_DE and "Läutern-Helfer" or "Paladin Debuffer"
  local t = p:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  t:SetPoint("TOPLEFT", 16, -16)
  t:SetText(p.name .. " " .. VERSION .. " – Goromier")
  local b = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  b:SetSize(240, 26)
  b:SetPoint("TOPLEFT", 16, -50)
  b:SetText(T.OPENMENU)
  b:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then pcall(HideUIPanel, InterfaceOptionsFrame) end
    if not (opt and opt:IsShown()) then OpenOptions() end
  end)
  -- Discord: Link anzeigen und Hinweis
  local d = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  d:SetSize(240, 26)
  d:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -10)
  d:SetText(T.DISCORD_BTN)
  d:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then pcall(HideUIPanel, InterfaceOptionsFrame) end
    ShowDiscord()
  end)
  local dt = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  dt:SetPoint("LEFT", d, "RIGHT", 10, 0)
  dt:SetText("|cff7289da" .. DISCORD .. "|r")
  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    local cat = Settings.RegisterCanvasLayoutCategory(p, p.name)
    Settings.RegisterAddOnCategory(cat)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(p)
  end
end

------------------------------------------------------------
-- Befehle
------------------------------------------------------------
local function Help()
  Print("Version " .. VERSION .. " von Goromier")
  Print("/lh  – Menü öffnen")
  Print("/lh test  – Beispiel-Debuffs anzeigen (zum Verschieben und Ausprobieren)")
  Print("/lh test 10  /  25  /  40  – Fake-Schlachtzug anzeigen, Gruppen einzeln verschieben")
  Print("/lh lang de  /  en  /  auto  – Sprache wählen (danach /reload)")
  Print("/lh sperren  /  /lh entsperren  – Fenster festmachen oder verschiebbar machen")
  Print("/lh groesse 1.3  – alles größer oder kleiner (0.5 bis 2)")
  Print("/lh liste add Name  /  /lh liste weg Name  /  /lh liste  – eigene Bewegungs-Debuffs")
  Print("/lh debuffs  – zeigt, was auf dir erkannt wird (Fehlersuche)")
  Print("/lh reset  – Fenster zurück an die Standardposition")
  Print("/lh discord  – Link zu unserem Discord-Server (Hilfe, Bugs & Ideen)")
  Print("/lh neu  – Fenster \"Was ist neu\" anzeigen")
  Print("Linksklick auf ein Symbol: Läutern bzw. Segen der Freiheit. Rechtsklick auf das Läutern-Symbol: Segen der Freiheit. Klick auf den Namen: als Ziel wählen, bei Toten Erlösung. Knopf „Wiederbeleben“ oder eigene Taste belebt den nächsten Toten.")
end

SLASH_LAEUTERNHELFER1 = "/lh"
SLASH_LAEUTERNHELFER2 = "/laeutern"
SlashCmdList.LAEUTERNHELFER = function(msg)
  local raw = msg or ""
  local cmd, arg = raw:match("^(%S*)%s*(.-)$")
  cmd = (cmd or ""):lower()
  -- Discord-Link funktioniert fuer alle Klassen
  if cmd == "discord" then ShowDiscord() return end
  if cmd == "neu" or cmd == "new" or cmd == "news" or cmd == "whatsnew" then
    local ok, err = pcall(ShowWhatsNew)
    if not ok then Print("|cffff5555" .. tostring(err) .. "|r") end
    return
  end
  if not bar then Print(IS_DE and "Nur für Paladine aktiv." or "Only active for Paladins.") return end

  if cmd == "lang" or cmd == "sprache" or cmd == "language" then
    local v = (arg or ""):lower()
    if v == "de" or v == "deutsch" then v = "de" elseif v == "en" or v == "english" or v == "englisch" then v = "en" else v = "auto" end
    LaeuternHelferDB.lang = v
    Print(T.LANG_RELOAD)
    return
  end
  if cmd == "" or cmd == "menu" or cmd == "menue" or cmd == "optionen" then
    OpenOptions()
  elseif cmd == "hilfe" or cmd == "help" then
    Help()
  elseif cmd == "test" then
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    local n = tonumber((arg or ""):match("(%d+)"))
    if n == 10 or n == 25 or n == 40 then
      -- NEU 1.2.0: Fake-Schlachtzug zum Ausprobieren und Verschieben der Gruppen
      if testMode then SetTestMode(false) end
      local cur = ns.Raid.GetTest()
      ns.Raid.SetTest(cur ~= n and n or nil)
      Print(ns.Raid.GetTest() and T.RAIDTEST_ON:format(n) or T.TEST_MSG_OFF)
    else
      if ns.Raid.ready and ns.Raid.GetTest() then ns.Raid.SetTest(nil) end
      SetTestMode(not testMode)
    end
  elseif cmd == "sperren" or cmd == "lock" then
    LaeuternHelferDB.locked = true
    ApplyLock()
    Print(IS_DE and "Gesperrt." or "Locked.")
  elseif cmd == "entsperren" or cmd == "unlock" then
    LaeuternHelferDB.locked = false
    ApplyLock()
    Print(IS_DE and "Entsperrt – du kannst die Fenster jetzt verschieben." or "Unlocked.")
  elseif cmd == "groesse" or cmd == "scale" then
    local v = tonumber(arg)
    if v and v >= 0.5 and v <= 2 then
      LaeuternHelferDB.scale = v
      ApplyScale()
      Print((IS_DE and "Größe: " or "Size: ") .. v)
    else
      Print(IS_DE and "Benutze z. B. /lh groesse 1.3" or "Use e.g. /lh scale 1.3")
    end
  elseif cmd == "liste" or cmd == "list" then
    local sub, name = arg:match("^(%S*)%s*(.-)$")
    sub = (sub or ""):lower()
    if sub == "add" or sub == "neu" then
      AddCustom(name)
    elseif sub == "weg" or sub == "del" or sub == "remove" then
      RemoveCustom(name)
      Print((IS_DE and "Entfernt: " or "Removed: ") .. name)
    else
      local list = LaeuternHelferDB.custom
      Print(#list > 0 and table.concat(list, ", ") or T.EMPTYLIST)
    end
    if opt and opt:IsShown() then RefreshOptions() end
  elseif cmd == "debuffs" or cmd == "debug" then
    -- Zeigt, was das Addon auf dir erkennt (hilft bei der Fehlersuche)
    RefreshCache()
    local any = false
    for i = 1, 40 do
      local a = GetAura("player", i, "HARMFUL")
      if not a then break end
      any = true
      local t, mv, n = Classify("player", i, a, "HARMFUL")
      Print(("%d: %s | Art=%s | ID=%s | Bewegung=%s"):format(i, tostring(n or "geheim"), tostring(t or "-"),
        tostring(plain(a.spellId) or "geheim"), tostring(mv and true or false)))
    end
    if not any then Print(IS_DE and "Keine Debuffs auf dir." or "No debuffs on you.") end
    local lc = LossOfControlMove()
    Print("Kontrollverlust (Wurzel/Verlangsamung): " .. tostring(lc and (lc.name or "ja") or "nein"))
    Print("Bannzauber: " .. tostring(cache.disp) .. " | Segen der Freiheit gelernt: " .. tostring(cache.freedom))
  elseif cmd == "reset" then
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    LaeuternHelferDB.barPos, LaeuternHelferDB.warnPos, LaeuternHelferDB.resPos = nil, nil, nil
    RestorePos(bar, "barPos", "LEFT", 260, 40)
    RestorePos(warnFrame, "warnPos", "CENTER", 0, 180)
    RestorePos(resBtn, "resPos", "CENTER", 0, 120)
    if ns.Raid.ready then ns.Raid.ResetPositions() end
    Print(IS_DE and "Positionen zurückgesetzt." or "Positions reset.")
  else
    Help()
  end
end

------------------------------------------------------------
-- Start
------------------------------------------------------------
LH:RegisterEvent("PLAYER_LOGIN")
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "UNIT_AURA",
  "GROUP_ROSTER_UPDATE", "PARTY_MEMBERS_CHANGED", "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB",
  "PLAYER_LEVEL_UP", "UNIT_CONNECTION", "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE" }) do
  pcall(LH.RegisterEvent, LH, ev)
end

local WATCHED = {}
for _, u in ipairs(UNITS) do WATCHED[u] = true end

Sync = function()
  if InCombatLockdown() then LH.pending = true return end
  RefreshCache()
  UpdateAttributes()
  ApplyVisibility()
  MarkAllDirty()
  if ns.Raid and ns.Raid.ready then
    local ok, err = pcall(ns.Raid.Sync)
    if not ok then ShowError("Schlachtzug", err) end
  end
end

LH:SetScript("OnEvent", function(self, event, ...)
  if event == "UNIT_AURA" or event == "UNIT_CONNECTION" then
    local unit = ...
    if bar and ns.Raid and ns.Raid.ready and type(unit) == "string" and (unit:find("^raid") or unit == "player") then
      ns.Raid.MarkAura(unit) -- im Schlachtzug: beim naechsten Durchlauf (alle 0,1 s) lesen
    end
    if WATCHED[unit] then
      dirty[unit] = true
      if bar and LaeuternHelferDB then
        local ok, err = pcall(ScanNow, unit)
        if not ok then ShowError("Anzeige", err) end
      end
    end
    return
  end
  if event == "LOSS_OF_CONTROL_ADDED" or event == "LOSS_OF_CONTROL_UPDATE" then
    if bar and LaeuternHelferDB then pcall(ScanNow, "player") end
    return
  end

  if event == "PLAYER_LOGIN" then
    -- Neu installiert (noch keine Einstellungen)? Dann kein "Was ist neu"-Fenster.
    local freshInstall = (LaeuternHelferDB == nil)
    LaeuternHelferDB = LaeuternHelferDB or {}
    if freshInstall then LaeuternHelferDB.whatsNewSeen = VERSION end
    for k, v in pairs(DEFAULTS) do
      if LaeuternHelferDB[k] == nil then LaeuternHelferDB[k] = v end
    end
    if type(LaeuternHelferDB.custom) ~= "table" then LaeuternHelferDB.custom = {} end

    local _, class = UnitClass("player")
    if class ~= "PALADIN" then return end

    -- Sprache anwenden (Auto / Deutsch / English)
    ApplyLanguage(LaeuternHelferDB.lang)
    StaticPopupDialogs["LAEUTERNHELFER_DISCORD"].text = T.DISCORD_POPUP

    ResolveSpells()
    BuildMoveList()
    RefreshCache()

    local ok, err = pcall(Build)
    if not ok then ShowError("Aufbau", err) end
    if not bar or not warnFrame then return end

    -- NEU 1.2.0: Schlachtzugs-Modul starten
    local okR, errR = pcall(ns.Raid.Init, {
      plain = plain, try = try, T = T, bar = bar, ShowError = ShowError,
      IS_DE = function() return IS_DE end, Forced = function() return FORCED end,
      TipName = function() return (LaeuternHelferDB.autoRes and cache.res) and T.TIP_NAME_RES or T.TIP_NAME end,
      NameClick = function(u) return NameClick(u) end, Suffix = Suffix,
      MakeIcon = MakeIcon, DrawIcon = DrawIcon, ScanUnit = ScanUnit, cache = cache, SPELL = SPELL, TEX = TEX,
      SetPending = function() LH.pending = true end,
    })
    if not okR then ShowError("Schlachtzug", errR) end

    for name, f in pairs({ Sperren = ApplyLock, Groesse = ApplyScale, Automatik = Sync, Optionen = RegisterBlizzOptions }) do
      local ok2, err2 = pcall(f)
      if not ok2 then ShowError(name, err2) end
    end

    local elapsed, lastErr = 0, nil
    self:SetScript("OnUpdate", function(_, dt)
      elapsed = elapsed + dt
      if elapsed >= 0.1 then
        local step = elapsed
        elapsed = 0
        local ok3, err3 = pcall(Tick, step)
        if not ok3 then
          if err3 ~= lastErr then ShowError("Anzeige", err3) end
          lastErr = err3
        elseif lastErr then
          lastErr = nil
          bar.err:SetText("")
        end
      end
    end)
    Print(T.LOADED)
    -- Einmaliger Discord-Hinweis nach einem Update
    if C_Timer and C_Timer.After then C_Timer.After(6, DiscordNotice) else DiscordNotice() end
    -- NEU 1.2.1: "Was ist neu" nach einem Update
    if C_Timer and C_Timer.After then C_Timer.After(3, WhatsNewOnLogin) else WhatsNewOnLogin() end
    return
  end

  if not bar then return end

  if event == "PLAYER_REGEN_DISABLED" then
    -- Kampf beginnt: Testmodus beenden, solange es noch erlaubt ist
    if testMode then
      testMode = false
      pcall(ApplyVisibility)
    end
    if ns.Raid.ready and ns.Raid.GetTest() then pcall(ns.Raid.SetTest, nil) end
    if resBtn then resBtn:Hide() end -- Erlösung geht im Kampf nicht
  elseif event == "PLAYER_REGEN_ENABLED" then
    if self.pending then
      self.pending = nil
      pcall(ApplyScale)
      local ok, err = pcall(Sync)
      if not ok then ShowError("Automatik", err) end
    end
  elseif event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" or event == "PLAYER_LEVEL_UP" then
    local ok, err = pcall(Sync)
    if not ok then ShowError("Automatik", err) end
  elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
    -- Gruppe/Schlachtzug hat sich geaendert: passende Ansicht waehlen (im Kampf erst danach)
    MarkAllDirty()
    local ok, err = pcall(Sync)
    if not ok then ShowError("Automatik", err) end
  else
    -- Welt betreten
    MarkAllDirty()
    if event == "PLAYER_ENTERING_WORLD" then pcall(Sync) end
  end
end)
