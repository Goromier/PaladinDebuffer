-- Laeutern-Helfer – Kampf-Warnung "LÄUTERN: Name" (neu in 1.2.9)
-- Im Kampf verschweigt WoW Forever dem Addon fast alle Debuffs. Auch die
-- Abfrage nach Namen (seit 1.2.6) liefert nur Debuffs, die das Spiel nie
-- geheim haelt. Darum kam bei unbekannten Debuffs keine Warnung, obwohl das
-- Laeutern-Symbol (Aura-Container) sie zeigte.
-- Loesung wie im Heil-Helfer 1.4.13: Fuer dich und party1-4 liegt je ein
-- Aura-Container an der Warnung. Text und Symbol der Warnzeile haengen am
-- Aura-Knopf, den das Spiel NUR zeigt, wenn ein bannbarer Debuff da ist.
-- Das Addon liest dabei nichts zurueck. Im Schlachtzug sind party1-4 deine
-- eigene Gruppe.
-- Eigene Datei, weil Lua hoechstens 200 lokale Namen je Datei erlaubt und
-- LaeuternHelfer.lua fast voll ist.

local ADDON, ns = ...
local W = {}
ns.Warn = W

local WARN_UNITS = { "player", "party1", "party2", "party3", "party4" }
local WARN_ROW_H = 29
local WARN_ICON = 24
local boxes, holder = {}, nil
local names = {}            -- zuletzt lesbare Namen (im Kampf evtl. geheim)
local lastSoundAt = -10
local diag = { built = 0, shows = 0 }

-- Das Spiel zeigt eine Kampf-Warnzeile: Warnton (hoechstens alle 3 Sekunden)
local function OnWarnShow(c)
  local now = GetTime()
  diag.shows = diag.shows + 1
  diag.last, diag.lastUnit = now, c.lhUnit
  local db = LaeuternHelferDB
  if not c.lhShown or not (db and db.sound) then return end
  if now - lastSoundAt < 3 then return end
  lastSoundAt = now
  ns.LH.PlayWarnSound({ disp = true }, db.soundByType)
end

local function BuildBox(k, unit, types, sig)
  local LH = ns.LH
  local ok, c = pcall(CreateFrame, "AuraContainer", nil, holder, "CustomAuraContainerTemplate")
  if not ok or not c or type(c.AddAuraGroup) ~= "function" then
    diag.err = "CreateFrame: " .. tostring(c)
    return nil
  end
  local colorMap
  if CreateColor then
    colorMap = {}
    for t, rgb in pairs(LH.AURA_COLORS) do colorMap[t] = CreateColor(rgb[1], rgb[2], rgb[3]) end
  end
  local y = -(k - 1) * WARN_ROW_H
  c.lhUnit, c.lhSig, c.lhShown, c.lhLabel = unit, sig, false, ""
  local okB, err = pcall(function()
    c:Hide()
    c:ClearAllPoints()
    c:SetPoint("TOP", holder, "TOP", 0, y)
    c:SetSize(WARN_ICON, WARN_ICON)
    if c.SetMouseClickEnabled then c:SetMouseClickEnabled(false) end
    if c.SetMouseMotionEnabled then c:SetMouseMotionEnabled(false) end
    c:SetUnit(unit)
    c:AddAuraGroup("warn", LH.AURA_FILTER, {
      maxFrameCount = 1,
      candidateFilters = { includeDispelTypes = types },
      layout = { elementWidth = WARN_ICON, elementHeight = WARN_ICON, elementSpacing = 0, lineSpacing = 0,
                 groupSpacing = 0, elementSpacingX = 0, elementSpacingY = 0, gapX = 0 },
      initializeFrame = function(f)
        pcall(function()
          f:SetSize(WARN_ICON, WARN_ICON)
          if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
          if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
          if f.lhText then return end
          -- Text gehoert zum Aura-Knopf (nur sichtbar, wenn das Spiel ihn
          -- zeigt), steht aber mittig in der Warnung
          local fs = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
          pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, 24, "THICKOUTLINE")
          fs:SetTextColor(0.3, 1, 0.3)
          fs:ClearAllPoints()
          fs:SetPoint("TOP", holder, "TOP", (WARN_ICON + 6) / 2, y)
          pcall(fs.SetText, fs, c.lhLabel or "")
          f.lhText = fs
          c.lhText = fs
          -- Debuff-Symbol links neben dem Text, Rahmen in der Farbe der Art
          local bd = f:CreateTexture(nil, "BACKGROUND")
          bd:SetSize(WARN_ICON, WARN_ICON)
          bd:SetPoint("RIGHT", fs, "LEFT", -6, 0)
          bd:SetColorTexture(1, 1, 1, 1)
          local opt = { customDispelColorMap = colorMap }
          if Enum and Enum.CustomAuraButtonDispelTypeTextureStyle then
            opt.style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
          end
          if f.AddDispelTypeTexture then pcall(f.AddDispelTypeTexture, f, bd, opt)
          elseif f.SetAuraBorder then pcall(f.SetAuraBorder, f, bd, opt) end
          local ic = f:CreateTexture(nil, "ARTWORK")
          ic:SetPoint("TOPLEFT", bd, "TOPLEFT", 2, -2)
          ic:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -2, 2)
          ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
          if f.SetIcon then pcall(f.SetIcon, f, ic) end
          -- Warnton (wenn das Spiel uns das Auftauchen meldet)
          f:HookScript("OnShow", function() OnWarnShow(c) end)
        end)
      end,
    })
    c:SetEnabled(true)
  end)
  if not okB then
    pcall(c.Hide, c)
    diag.err = tostring(err)
    return nil
  end
  diag.built = diag.built + 1
  diag.err = nil
  return c
end

-- Container bauen: nur ausserhalb des Kampfes erlaubt
local function BuildAll()
  local LH = ns.LH
  local types, sig = LH.AuraTypes()
  if not LH.cache.disp then sig = "" end
  -- nach einem Fehler nicht bei jedem Zeichnen neue Rahmen anlegen
  if diag.err and GetTime() < (diag.retryAt or 0) then return end
  for k, unit in ipairs(WARN_UNITS) do
    local c = boxes[k]
    if not c or c.lhSig ~= sig then
      LH.RetireAuraBox(c)
      boxes[k] = nil
      if sig ~= "" then
        boxes[k] = BuildBox(k, unit, types, sig)
        if not boxes[k] then diag.retryAt = GetTime() + 10 return end
      end
    end
  end
end

-- Bei jedem Zeichnen aufgerufen. warnFrame: Warnrahmen; warns: Warnungen, die
-- das Addon selbst kennt – fuer diese Personen bleibt es bei der normalen
-- Warnzeile (nichts doppelt).
function W.Draw(warnFrame, warns)
  local LH, db = ns.LH, LaeuternHelferDB
  local plain, try, T = LH.plain, LH.try, LH.T
  if not holder then
    holder = CreateFrame("Frame", nil, warnFrame)
    holder:SetSize(1, 1)
    holder:SetPoint("TOP", warnFrame.text, "BOTTOM", 0, -3)
  end
  local combat = InCombatLockdown() and true or false
  if not combat then BuildAll() end

  -- Grosse Warnung aus, Warnton an: Zeilen unsichtbar, der Ton kommt trotzdem
  holder:SetAlpha(db.warn and 1 or 0)
  local enabled = combat and (db.warn or db.sound) and LH.cache.disp ~= nil
  local alpha = 0.7 + 0.3 * math.sin(GetTime() * 6)

  for k, unit in ipairs(WARN_UNITS) do
    local c = boxes[k]
    local ex = UnitExists(unit)
    local exists = plain(ex)
    if exists == nil and type(ex) ~= "nil" then exists = true end -- geheim: lieber zeigen
    local n = plain(try(UnitName, unit))
    if type(n) == "string" and n ~= "" then names[unit] = n
    elseif not exists then names[unit] = nil end
    if c then
      local label = T.W_DISP:format(names[unit] or (unit == "player" and T.ME or T.PARTY:format(k - 1)))
      if c.lhLabel ~= label then
        c.lhLabel = label
        if c.lhText then pcall(c.lhText.SetText, c.lhText, label) end
      end
      if c.lhText then pcall(c.lhText.SetAlpha, c.lhText, alpha) end

      local want = (enabled and exists) and true or false
      -- wie die normale Warnung: nur fuer angezeigte Personen
      if unit == "player" then want = want and db.showSelf and true or false
      else want = want and db.showParty and true or false end
      if want then
        for _, w in ipairs(warns) do
          if w.kind == "disp" and w.unit and (w.unit == unit or plain(try(UnitIsUnit, w.unit, unit))) then
            want = false
            break
          end
        end
      end
      if c.lhShown ~= want then
        c.lhShown = want
        if want then
          pcall(c.Show, c)
          if c.UpdateAllAuras then pcall(c.UpdateAllAuras, c) end
        else
          pcall(c.Hide, c)
        end
      end
    end
  end
end

-- Hat eine Kampf-Warnzeile gerade erst den Bann-Ton gespielt?
function W.JustPlayed()
  return GetTime() - lastSoundAt < 1.5
end

-- Fuer /lh container
function W.Status()
  local out = {}
  for k, unit in ipairs(WARN_UNITS) do
    local c = boxes[k]
    out[#out + 1] = unit .. "=" .. (c and (c.lhShown and "an" or "bereit") or "fehlt")
  end
  return ("Kampf-Warnzeilen: %s | vom Spiel gezeigt: %d%s%s"):format(table.concat(out, ", "), diag.shows,
    diag.last and (" (zuletzt vor %.0f s, %s)"):format(GetTime() - diag.last, tostring(diag.lastUnit)) or "",
    diag.err and (" |cffff5555Fehler: " .. diag.err .. "|r") or "")
end
