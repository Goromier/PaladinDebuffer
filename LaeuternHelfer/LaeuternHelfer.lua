-- Laeutern-Helfer fuer WoW Forever – von Goromier
-- Zeigt fuer dich und deine Gruppe, wann Gift oder Krankheit (mit
-- Reinigung des Glaubens auch Magie) zu laeutern ist und wann eine
-- Bewegungseinschraenkung mit Segen der Freiheit entfernt werden kann.
-- Ein Klick auf das Symbol wirkt den passenden Zauber auf diese Person.
-- Befehl im Spiel: /lh

local ADDON, ns = ...
local LH = CreateFrame("Frame", "LaeuternHelferCore")

local VERSION = "1.2.11"
ns.TonPfad = "Interface\\AddOns\\LaeuternHelfer\\Sounds\\"  -- fuer Bannton.lua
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
  SEC_BLESS = "Segen & Aura", COL_BLESS = "Segen",
  O_blessEnabled = "Segen-Anzeige (leuchtet bei fehlendem oder auslaufendem Segen)",
  O_auraEnabled = "Aura-Anzeige neben deinem Namen (leuchtet, wenn keine Aura aktiv ist)",
  BLESS_MISSING = "Fehlt", BLESS_LEFT = "Noch %s", BLESS_OTHER = "  (von einem anderen Paladin)", BLESS_UNKNOWN = "Im Kampf nicht lesbar",
  BLESS_L = "Linksklick: %s", BLESS_SL = "Umschalt + Linksklick: %s", BLESS_R = "Rechtsklick: anderen Segen wählen",
  BLESS_SET = "Segen für %s: %s", BLESS_AUTO = "Gemerkt wird der Segen, den du zuletzt auf diese Person gewirkt hast.",
  AURA_TITLE = "Aura", AURA_NONE = "Keine Aura aktiv", AURA_ACTIVE = "Aktiv: %s", AURA_CHOICE = "Gewählt: %s",
  AURA_L = "Linksklick: %s wirken", AURA_R = "Rechtsklick: andere Aura wählen", AURA_SET = "Aura: %s",
  ME = "Ich", PARTY = "Gruppe %d",
  W_DISP = "LÄUTERN: %s", W_MOVE = "FREIHEIT: %s",
  Poison = "Gift", Disease = "Krankheit", Magic = "Magie", UNKNOWN = "bannbar", Move = "verlangsamt",
  TIP_L = "Linksklick: %s", TIP_R = "Rechtsklick: %s", TIP_NAME = "Klick: als Ziel wählen",
  NOT_LEARNED = "Noch nicht gelernt",
  TIP_WHAT = "Zu bannen:", TIP_TARGET = "Ziel: %s", TIP_MORE = "+%d weitere bannbare Debuffs",
  TIP_ONE_MORE = "+1 weiterer bannbarer Debuff", TIP_NONE = "Gerade nichts zu bannen",
  AFTERCOMBAT = "Wird nach dem Kampf übernommen.",
  LOADED = "geladen. Tippe /lh für das Menü.",
  OPT_TITLE = "Läutern-Helfer – Einstellungen",
  SEC_SHOW = "Anzeige", SEC_DEBUFF = "Was soll angezeigt werden?", SEC_ALERT = "Warnungen",
  SEC_LIST = "Eigene Bewegungs-Debuffs (Name genau wie im Spiel oder Zauber-ID)",
  O_locked = "Fenster sperren",
  O_showSelf = "Mich selbst anzeigen",
  O_showParty = "Gruppenmitglieder anzeigen",
  O_hideEmpty = "Leere Symbole ganz ausblenden (statt abdunkeln)",
  O_tooltip = "Tooltip beim Drüberfahren",
  O_hideHeaderSolo = "Kopfleiste ausblenden, wenn ich in keiner Gruppe bin",
  O_poison = "Gift (Läutern)",
  O_disease = "Krankheit (Läutern)",
  O_magic = "Magie (nur mit Reinigung des Glaubens)",
  O_useCleanse = "Reinigung des Glaubens benutzen, sobald gelernt",
  O_move = "Bewegungseinschränkungen (Segen der Freiheit)",
  O_warn = "Große Warnung in der Bildschirmmitte",
  O_sound = "Warnton bei neuem Debuff",
  O_procGlow = "Leuchtrahmen wie bei Zauber-Procs, wenn du jetzt bannen kannst",
  O_soundByType = "Eigener Warnton je Art (Bannen, Freiheit)",
  EXPORT_POPUP = "Deine Liste zum Kopieren (Strg+C), z. B. für Discord #debuff-liste:",
  IMPORT_POPUP = "Liste einfügen (Strg+V) und Enter drücken:",
  IMPORTED = "%d Einträge übernommen.", BTN_EXPORT = "Exportieren", BTN_IMPORT = "Importieren",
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
  VOLUME = "Lautstärke Warnton:",
  VOLUME_TIP = "Loslassen spielt den Ton zur Probe. Bei 100 % kommt der Originalton des Spiels. Darunter bekommt das Läutern einen eigenen Ton, weil das Spiel den Originalton dort nicht leiser abspielen kann. Im Kampf geändert, gilt der neue Wert für das Läutern erst nach dem Kampf.",
  WN_TEXT = "|cffffd100Neu in 1.2.11: Lautstärke-Regler für den Warnton|r\n"
    .. "Im Menü (/lh) unter „Warnton“ stellst du die Lautstärke von 10 bis 100 % ein. Unter 100 % kommt beim Läutern ein eigener Ton, weil das Spiel den Originalton dort nicht leiser abspielen kann.\n\n"
    .. "|cffffd100Behoben in 1.2.10: Warnton und Segen-Anzeige im Kampf|r\n"
    .. "Der Warnton beim Läutern blieb im Kampf stumm. Jetzt spielt das Spiel den Ton selbst: Das Addon meldet dafür schon vor dem Kampf alle bekannten Gifte, Krankheiten und Magie-Debuffs an.\n"
    .. "Die Segen-Symbole leuchten nicht mehr alle auf, wenn das Spiel dem Addon die Buffs gerade verschweigt. Dann bleibt der letzte sichere Stand stehen.\n\n"
    .. "|cffffd100Neu in 1.2.9: Bann-Warnung im Kampf für alle Debuffs|r\n"
    .. "Bisher kamen die große Warnung und der Warnton im Kampf nur bei Debuffs, die das Addon schon außerhalb des Kampfes gesehen hatte. Jetzt blendet das Spiel die Warnzeile „LÄUTERN: Name“ selbst ein (mit Debuff-Symbol), auch bei unbekannten Debuffs – für dich und deine Gruppe, im Schlachtzug für deine eigene Gruppe.\n\n"
    .. "|cffffd100Neu in 1.2.8: Tooltip zeigt, was gebannt wird|r\n"
    .. "Fährst du mit der Maus über das Läutern-Symbol, steht im Tooltip jetzt der Name des Debuffs, seine Art in Farbe (Gift grün, Krankheit braun, Magie blau), das Ziel und ob es noch mehr zu bannen gibt.\n\n"
    .. "|cffffd100Neu in 1.2.7: Kopfleiste ohne Gruppe ausgeblendet|r\n"
    .. "Bist du in keiner Gruppe, verschwinden der blaue Verschiebe-Balken und die Spaltenköpfe. Deine eigene Zeile bleibt. Zum Verschieben ohne Gruppe /lh test benutzen. Abschaltbar im Menü unter „Anzeige“.\n\n"
    .. "|cffffd100Neu in 1.2.6: Bannbare Debuffs im Kampf|r\n"
    .. "WoW Forever lässt Addons im Kampf keine Debuffs mehr lesen. Jetzt zeigt das Spiel sie selbst auf dem Läutern-Symbol an: Debuff-Symbol mit Restzeit und farbigem Rahmen (Gift grün, Krankheit braun, Magie blau). Ein Klick bannt wie gewohnt. Debuffs, die das Addon außerhalb des Kampfes gesehen hat, erkennt es im Kampf zusätzlich am Namen – dann kommen auch Warnung und Warnton.\n\n"
    .. "|cffffd100Neu in 1.2.4|r\n"
    .. "Fest eingebaut (gemeldet von Spielern): Blutblütengift (Gift) und Wucherwurzeln der Blutblütenfalle (Magie, bewegungsunfähig) aus Un'Goro.\n\n"
    .. "|cffffd100Behoben in 1.2.3|r\n"
    .. "Segen- und Aura-Anzeige meldeten im Kampf fälschlich „fehlt“, weil das Spiel Buffs im Kampf oft geheim hält. Jetzt bleibt der letzte bekannte Stand stehen (auch im Bosskampf), und nach dem Kampf wird neu geprüft. Debuffs werden zusätzlich an ihrem Symbol wiedererkannt, wenn das Spiel im Kampf Name und ID geheim hält.\n\n"
    .. "|cffffd100Neu: Segen- und Aura-Anzeige|r\n"
    .. "Rechts zeigt ein Symbol den passenden Segen für jede Person. Es leuchtet, wenn er fehlt oder bald ausläuft. Linksklick wirkt ihn, Umschalt+Linksklick den großen Segen, Rechtsklick wählt einen anderen. Neben deinem Namen zeigt ein kleines Symbol deine Aura und leuchtet, wenn keine aktiv ist (Rechtsklick wählt die Aura).\n\n"
    .. "|cffffd100Bessere Erkennung von Fesseln|r\n"
    .. "Mehr Fesseln und Verlangsamungen mit eigenen Namen werden erkannt, z. B. Fest Frieren. Angriffs- und Zauberverlangsamungen (Donnerknall) bekommen kein Freiheit-Symbol mehr. Einmal erkannte Debuffs bleiben erkannt, auch wenn das Spiel sie danach geheim hält.\n\n"
    .. "|cffffd100Mehr Übersicht|r\n"
    .. "Boss-Debuffs stehen in der Warnung ganz oben und rot. Bannbare Symbole leuchten wie Zauber-Procs, jede Art hat ihren eigenen Warnton, und die Reichweite wird zuverlässiger erkannt. Deine Liste teilst du mit /lh liste export und /lh liste import.\n\n"
    .. "|cffffd100Debuff wird nicht erkannt?|r\n"
    .. "WoW Forever hält Name, ID und Art mancher Debuffs geheim. Trag ihn mit /lh liste add Name (oder Zauber-ID) selbst ein und melde ihn auf unserem Discord in #debuff-liste (/lh discord). Jeder gemeldete Debuff kommt fest ins Addon.\n\n"
    .. "|cffffd100Hinweis|r\n"
    .. "Flüche können Paladine nicht entfernen, deshalb werden sie nie angezeigt.",
}
local T_EN = {
  DRAG = "Paladin Debuffer – drag here  (/lh)", DRAGWARN = "Warning – drag here",
  COL_DISP = "Purify", COL_MOVE = "Freedom",
  SEC_BLESS = "Blessings & Aura", COL_BLESS = "Blessing",
  O_blessEnabled = "Blessing tracker (lights up when a blessing is missing or expiring)",
  O_auraEnabled = "Aura icon next to your name (lights up when no aura is active)",
  BLESS_MISSING = "Missing", BLESS_LEFT = "%s left", BLESS_OTHER = "  (from another Paladin)", BLESS_UNKNOWN = "Not readable in combat",
  BLESS_L = "Left-click: %s", BLESS_SL = "Shift + left-click: %s", BLESS_R = "Right-click: choose another blessing",
  BLESS_SET = "Blessing for %s: %s", BLESS_AUTO = "It remembers the blessing you last cast on this player.",
  AURA_TITLE = "Aura", AURA_NONE = "No aura active", AURA_ACTIVE = "Active: %s", AURA_CHOICE = "Chosen: %s",
  AURA_L = "Left-click: cast %s", AURA_R = "Right-click: choose another aura", AURA_SET = "Aura: %s",
  ME = "Me", PARTY = "Party %d",
  W_DISP = "PURIFY: %s", W_MOVE = "FREEDOM: %s",
  Poison = "Poison", Disease = "Disease", Magic = "Magic", UNKNOWN = "dispellable", Move = "slowed",
  TIP_L = "Left-click: %s", TIP_R = "Right-click: %s", TIP_NAME = "Click: target",
  NOT_LEARNED = "Not learned yet",
  TIP_WHAT = "Dispels:", TIP_TARGET = "Target: %s", TIP_MORE = "+%d more dispellable debuffs",
  TIP_ONE_MORE = "+1 more dispellable debuff", TIP_NONE = "Nothing to dispel right now",
  AFTERCOMBAT = "Will be applied after combat.",
  LOADED = "loaded. Type /lh for the menu.",
  OPT_TITLE = "Paladin Debuffer – Settings",
  SEC_SHOW = "Display", SEC_DEBUFF = "What should be shown?", SEC_ALERT = "Warnings",
  SEC_LIST = "Custom movement debuffs (exact in-game name or spell ID)",
  O_locked = "Lock frames",
  O_showSelf = "Show myself",
  O_showParty = "Show party members",
  O_hideEmpty = "Hide empty icons completely (instead of dimming)",
  O_tooltip = "Tooltip on mouseover",
  O_hideHeaderSolo = "Hide the header bar when I'm not in a group",
  O_poison = "Poison (Purify)",
  O_disease = "Disease (Purify)",
  O_magic = "Magic (Cleanse only)",
  O_useCleanse = "Use Cleanse once learned",
  O_move = "Movement impairing effects (Blessing of Freedom)",
  O_warn = "Big warning in the middle of the screen",
  O_sound = "Warning sound on new debuff",
  O_procGlow = "Proc-style glow when you can dispel right now",
  O_soundByType = "Different warning sound per type (dispel, Freedom)",
  EXPORT_POPUP = "Your list to copy (Ctrl+C), e.g. for Discord #debuff-liste:",
  IMPORT_POPUP = "Paste a list (Ctrl+V) and press Enter:",
  IMPORTED = "%d entries imported.", BTN_EXPORT = "Export", BTN_IMPORT = "Import",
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
  VOLUME = "Warning volume:",
  VOLUME_TIP = "Release to hear a preview. At 100 % you get the original game sound. Below that, dispel warnings use the addon's own sound, because the game cannot play the original one more quietly there. If changed in combat, dispel warnings use the new value after combat.",
  WN_TEXT = "|cffffd100New in 1.2.11: volume slider for the warning sound|r\n"
    .. "Set the volume from 10 to 100 % in the menu (/lh), below the warning sound option. Below 100 %, dispel warnings use the addon's own sound, because the game cannot play the original one more quietly there.\n\n"
    .. "|cffffd100Fixed in 1.2.10: warning sound and blessing icons in combat|r\n"
    .. "The dispel warning sound stayed silent in combat. Now the game plays it: before combat, the addon registers all known poisons, diseases and magic debuffs.\n"
    .. "The blessing icons no longer all light up while the game hides buffs from the addon. The last reliable state is kept instead.\n\n"
    .. "|cffffd100New in 1.2.9: dispel warning in combat for all debuffs|r\n"
    .. "Until now, the big warning and sound only worked in combat for debuffs the addon had already seen outside of combat. Now the game itself shows the \"PURIFY: name\" line (with the debuff icon), even for unknown debuffs – for you and your party, and for your own group in raids.\n\n"
    .. "|cffffd100New in 1.2.8: tooltip shows what gets dispelled|r\n"
    .. "Hover over the Purify icon: the tooltip now shows the debuff name, its type in color (poison green, disease brown, magic blue), the target and whether there is more to dispel.\n\n"
    .. "|cffffd100New in 1.2.7: header bar hidden when solo|r\n"
    .. "When you're not in a group, the blue drag bar and the column headers are hidden. Your own row stays. To move the window while solo, use /lh test. You can turn this off in the menu under \"Display\".\n\n"
    .. "|cffffd100New in 1.2.6: dispellable debuffs in combat|r\n"
    .. "WoW Forever no longer lets addons read debuffs in combat. Now the game itself shows them on the Purify icon: debuff icon with remaining time and a colored border (poison green, disease brown, magic blue). Clicking dispels as usual. Debuffs the addon has seen out of combat are also recognized by name in combat, so warnings and sounds work for them too.\n\n"
    .. "|cffffd100New in 1.2.4|r\n"
    .. "Built in (reported by players): Bloodpetal Poison (poison) and the Bloodpetal Trapper's Entangling Roots (magic, rooted) from Un'Goro.\n\n"
    .. "|cffffd100Fixed in 1.2.3|r\n"
    .. "The blessing and aura tracker wrongly showed \"missing\" in combat because the game often hides buffs during combat. It now keeps the last known state (also in boss fights) and checks again after combat. Debuffs are also recognized by their icon when the game hides name and ID in combat. Column headers fit again in English.\n\n"
    .. "|cffffd100New: Blessing and aura tracker|r\n"
    .. "An icon on the right shows the right blessing for each player. It lights up when the blessing is missing or about to expire. Left-click casts it, Shift+left-click the Greater Blessing, right-click picks another one. A small icon next to your name shows your aura and lights up when none is active (right-click picks the aura).\n\n"
    .. "|cffffd100Better detection of roots and slows|r\n"
    .. "More roots and slows with unique names are detected now, e.g. Fest Frieren. Attack and casting speed slows (Thunder Clap) no longer show a Freedom icon. Once detected, a debuff stays detected even if the game hides it afterwards.\n\n"
    .. "|cffffd100Better overview|r\n"
    .. "Boss debuffs are listed first and in red. Dispellable icons glow like spell procs, each type has its own warning sound, and range is detected more reliably. Share your list with /lh list export and /lh list import.\n\n"
    .. "|cffffd100A debuff isn't detected?|r\n"
    .. "WoW Forever keeps the name, ID and type of some debuffs secret. Add it yourself with /lh list add Name (or spell ID) and report it on our Discord in #debuff-liste (/lh discord). Every reported debuff gets built into the addon.\n\n"
    .. "|cffffd100Note|r\n"
    .. "Paladins can't remove Curses, so they are never shown.",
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
  showSelf = true, showParty = true, hideEmpty = false, tooltip = true, hideHeaderSolo = true,
  poison = true, disease = true, magic = true, useCleanse = true, move = true,
  warn = true, sound = true, volume = 100, soundByType = true, procGlow = true, blessEnabled = true, auraEnabled = true,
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
    f:SetHeight(math.max(260, math.min(680, h)))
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
  if r ~= nil then return r == true or r == 1 end
  -- NEU: Verraet das Spiel die Zauber-Reichweite nicht, die Gruppen-Reichweite
  -- fragen (ca. 40 m, wie es Raid-Rahmen tun). Idee aus WeakAuras.
  if unit ~= "player" and UnitInRange then
    local ok, inR, checked = pcall(UnitInRange, unit)
    if ok then
      inR, checked = plain(inR), plain(checked)
      if checked and inR ~= nil then return inR and true or false end
    end
  end
  return nil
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
  -- Gemeldet von Spielern (Discord #debuff-liste)
  11922,  -- Wucherwurzeln (Blutbluetenfalle, Un'Goro)
}

-- NEU: Art fest eingebauter Debuffs (falls das Spiel sie nicht oder geheim meldet)
local KNOWN_TYPE_IDS = {
  [14110] = "Poison", -- Blutbluetengift (Blutbluetenfalle / -schinder, Un'Goro)
  [11922] = "Magic",  -- Wucherwurzeln (Blutbluetenfalle)
}
local KNOWN_TYPE_FALLBACK = {
  ["blutblütengift"] = "Poison", ["bloodpetal poison"] = "Poison",
}
local KNOWN_TYPE_NAMES
local function KnownType(id, n)
  if id and KNOWN_TYPE_IDS[id] then return KNOWN_TYPE_IDS[id] end
  if not n then return nil end
  if not KNOWN_TYPE_NAMES then
    KNOWN_TYPE_NAMES = {}
    for k, v in pairs(KNOWN_TYPE_FALLBACK) do KNOWN_TYPE_NAMES[k] = v end
    for kid, v in pairs(KNOWN_TYPE_IDS) do
      local nm = SpellNameByID(kid)
      -- Wucherwurzeln heisst wie der Druiden-Zauber (auch Magie) – passt
      if nm then KNOWN_TYPE_NAMES[nm:lower()] = v end
    end
  end
  return KNOWN_TYPE_NAMES[n:lower()]
end

-- Ersatznamen, falls das Spiel einen Namen nicht liefert
local MOVE_FALLBACK = {
  "Frost Nova", "Frostnova", "Frostbolt", "Frostblitz", "Cone of Cold", "Kältekegel",
  "Chilled", "Unterkühlt", "Frost Shock", "Frostschock", "Entangling Roots", "Wucherwurzeln",
  "Hamstring", "Kniesehne", "Piercing Howl", "Durchdringendes Heulen", "Wing Clip", "Zurechtstutzen",
  "Concussive Shot", "Erschütternder Schuss", "Crippling Poison", "Verkrüppelndes Gift",
  "Mind Flay", "Gedankenschinden", "Earthbind", "Dazed", "Benommen",
  "Curse of Exhaustion", "Fluch der Erschöpfung", "Net", "Netz", "Web",
  -- Gemeldet von Spielern (Discord #debuff-liste)
  "Fest Frieren",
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
  -- NEU: Eintraege der eigenen Liste duerfen auch Zauber-IDs sein (z. B. 12345)
  for _, n in ipairs(LaeuternHelferDB.custom or {}) do
    local id = tonumber(n:match("^%s*(%d+)%s*$") or "")
    if id then
      MOVE_ID[id] = true
      AddMove(SpellNameByID(id))
    else
      AddMove(n)
    end
  end
end

-- Anzeige eines Listeneintrags: bei IDs mit Namen aus dem Spiel
local function CustomLabel(n)
  local id = tonumber((n or ""):match("^%s*(%d+)%s*$") or "")
  if id then
    local nm = SpellNameByID(id)
    return nm and (n .. " (" .. nm .. ")") or n
  end
  return n
end

local function CustomListText(list)
  local out = {}
  for k, n in ipairs(list) do out[k] = CustomLabel(n) end
  return table.concat(out, ", ")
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
  -- NEU: mehr eindeutige Woerter fuer Fesseln mit eigenen Namen
  "eingefroren", "festgehalten", "festfrieren", "fest frieren",
  "frozen in place", "frozen solid", "ensnared", "entangled",
}
-- NEU: "verlangsamt"/"slowed" zaehlen nur, wenn die Zeile nicht von Angriffs-
-- oder Zaubertempo spricht (das entfernt Segen der Freiheit nicht, z. B. Donnerknall)
local MOVE_WEAK = { "verlangsamt", "slowed", "speed reduced" }
local MOVE_EXCLUDE = { "angriff", "zauber", "attack", "casting", "cast speed" }
local function MoveLine(low)
  for _, w in ipairs(MOVE_WORDS) do
    if low:find(w, 1, true) then return true end
  end
  for _, x in ipairs(MOVE_EXCLUDE) do
    if low:find(x, 1, true) then return false end
  end
  for _, w in ipairs(MOVE_WEAK) do
    if low:find(w, 1, true) then return true end
  end
  return false
end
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
-- NEU: Symbol-Gedaechtnis. Was ausserhalb des Kampfes erkannt wurde, wird
-- mit seinem Symbol gemerkt (dauerhaft). Haelt das Spiel im Kampf Name und
-- Zauber-ID geheim, das Symbol aber nicht, wird der Debuff daran erkannt.
local function IconMem()
  local db = LaeuternHelferDB
  if type(db) ~= "table" then return nil end
  if type(db.iconMem) ~= "table" then db.iconMem = {} end
  return db.iconMem
end

------------------------------------------------------------
-- NEU 0.5.2: Im Kampf sperrt WoW Forever Debuff-Abfragen ueber Index und
-- Kennnummer. Erlaubt bleibt die Frage nach einem bestimmten Zauber (Name
-- oder Zauber-ID). Darum merkt sich das Addon jeden bannbaren Debuff, den es
-- ausserhalb des Kampfes lesbar gesehen hat (Name, ID, Art), und fragt im
-- Kampf gezielt danach – dazu fest eingebaute und eigene Eintraege.
------------------------------------------------------------
local SEEN_MAX = 200
local DISP_TYPES = { Poison = true, Disease = true, Magic = true }
local function NoteSeenDisp(n, id, t)
  if not DISP_TYPES[t] then return end
  local db = LaeuternHelferDB
  if type(db) ~= "table" then return end
  db.seenDisp = db.seenDisp or {}
  db.seenDispId = db.seenDispId or {}
  db.seenDispN = db.seenDispN or 0
  if type(n) == "string" and n ~= "" and db.seenDisp[n] ~= t and db.seenDispN < SEEN_MAX then
    if not db.seenDisp[n] then db.seenDispN = db.seenDispN + 1 end
    db.seenDisp[n] = t
  end
  if type(id) == "number" and id > 0 and db.seenDispId[id] ~= t then db.seenDispId[id] = t end
end

local function UpFirst(s)
  return (s:gsub("^%l", string.upper))
end

-- Liste der Debuffs, nach denen im Kampf gezielt gefragt wird
local function DispCandidates()
  local names, ids = {}, {}
  for kid, t in pairs(KNOWN_TYPE_IDS) do
    ids[kid] = t
    local nm = SpellNameByID(kid)
    if nm then names[nm] = t end
  end
  for k, t in pairs(KNOWN_TYPE_FALLBACK) do names[UpFirst(k)] = t end
  local db = LaeuternHelferDB
  if type(db) == "table" then
    if type(db.customType) == "table" then
      for key, t in pairs(db.customType) do
        local id = tonumber(key)
        if id then
          ids[id] = t
          local nm = SpellNameByID(id)
          if nm then names[nm] = t end
        else
          local label = db.customTypeLabel and db.customTypeLabel[key]
          names[label or UpFirst(key)] = t
          if label and label ~= key then names[key] = t end
        end
      end
    end
    if type(db.seenDisp) == "table" then for n, t in pairs(db.seenDisp) do names[n] = t end end
    if type(db.seenDispId) == "table" then for id, t in pairs(db.seenDispId) do ids[id] = t end end
  end
  return names, ids
end

local function FindDispByName(unit, allowed)
  if not CUA then return nil end
  local names, ids = DispCandidates()
  local found, count = nil, 0
  local seen = {}
  if CUA.GetUnitAuraBySpellID then
    for id, t in pairs(ids) do
      if allowed(t) then
        local ok, a = pcall(CUA.GetUnitAuraBySpellID, unit, id)
        if ok and type(a) == "table" and plain(a.isHarmful) ~= false then
          count = count + 1
          seen[SpellNameByID(id) or id] = true
          if not found then found = { aura = a, kind = t, name = SpellNameByID(id), filter = "HARMFUL" } end
        end
      end
    end
  end
  if CUA.GetAuraDataBySpellName then
    for n, t in pairs(names) do
      if not seen[n] and allowed(t) then
        local ok, a = pcall(CUA.GetAuraDataBySpellName, unit, n, "HARMFUL")
        if ok and type(a) == "table" then
          count = count + 1
          if not found then found = { aura = a, kind = t, name = n, filter = "HARMFUL" } end
        end
      end
    end
  end
  return found, count
end

local function ClassifyRawInner(unit, i, a, filter)
  local t = NormType(plain(a.dispelName))
  local n = plain(a.name)
  if type(n) ~= "string" then n = nil end
  local id = plain(a.spellId)
  if type(id) ~= "number" then id = nil end

  if not t then t = KnownType(id, n) end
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
        if MoveLine(line:lower()) then c.move = true end
      end
    end
    if key and #lines > 0 then
      if not (c.t or c.move) then c.retry = GetTime() + NEG_RETRY end
      classCache[key] = c
    end
  end
  NoteSeenDisp(n, id, t or c.t)
  return t or c.t, move or c.move, n
end

local function ClassifyRaw(unit, i, a, filter)
  local t, mv, n = ClassifyRawInner(unit, i, a, filter)
  local icon = plain(a.icon)
  if type(icon) ~= "number" and type(icon) ~= "string" then return t, mv, n end
  local mem = IconMem()
  if not mem then return t, mv, n end
  local nameKnown = type(plain(a.name)) == "string" or type(plain(a.spellId)) == "number"
  if nameKnown then
    if t or mv then
      local e = mem[icon]
      if not e or e.t ~= t or e.mv ~= (mv and true or false) then
        mem[icon] = { t = t, mv = mv and true or false }
      end
    end
  elseif not (t or mv) then
    local e = mem[icon]
    if e then return e.t, e.mv, n end
  end
  return t, mv, n
end

-- NEU: Gedaechtnis pro Aura-Kennnummer (auraInstanceID). Was einmal lesbar
-- erkannt wurde, bleibt erkannt, auch wenn WoW Forever die Werte danach
-- (z. B. im Kampf) geheim haelt. Idee aus WeakAuras.
local instMem = {}
local function Classify(unit, i, a, filter)
  local t, mv, n = ClassifyRaw(unit, i, a, filter)
  local inst = plain(a.auraInstanceID)
  if type(inst) ~= "number" then return t, mv, n end
  local now = GetTime()
  local m = instMem[unit]
  if not m then m = {}; instMem[unit] = m end
  if i == 1 and (m.prune or 0) < now then
    -- alte Eintraege (Aura laenger nicht gesehen) entfernen
    m.prune = now + 5
    for k, v in pairs(m) do
      if type(v) == "table" and v.last < now - 5 then m[k] = nil end
    end
  end
  local e = m[inst]
  if e then
    t, mv, n = t or e.t, mv or e.mv, n or e.n
  end
  if t or mv or n then
    m[inst] = { t = t, mv = mv and true or false, n = n, last = now }
  elseif e then
    e.last = now
  end
  return t, mv, n
end

-- NEU: Bei UNIT_AURA meldet das Spiel, welche Auren dazukamen oder weg sind.
-- Neue Debuffs werden sofort eingeordnet und gemerkt (wie WeakAuras es macht),
-- entfernte aus dem Gedaechtnis geloescht.
local function NoteAuraUpdate(unit, info)
  if type(info) ~= "table" or type(unit) ~= "string" then return end
  if info.addedAuras then
    for _, a in ipairs(info.addedAuras) do
      if type(a) == "table" and plain(a.isHarmful) ~= false then
        pcall(Classify, unit, 0, a, "HARMFUL")
      end
    end
  end
  local m = instMem[unit]
  if m and info.removedAuraInstanceIDs then
    for _, id in ipairs(info.removedAuraInstanceIDs) do
      local pid = plain(id)
      if pid then m[pid] = nil end
    end
  end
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
    if t and n then NoteSeenDisp(n, plain(a.spellId), t) end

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
      if t then NoteSeenDisp(plain(a.name), plain(a.spellId), t) end
      if not t or DispAllowed(t) then
        st.dispCount = (st.dispCount or 0) + 1
        if not st.disp then
          st.disp = { aura = a, kind = t or "?", index = i, filter = "HARMFUL|RAID" }
        end
      end
    end
  end

  -- FIX 1.2.5: Gruppe im Kampf. Liefert die Index-Abfrage
  -- nichts, das Spiel nach den Kennnummern bannbarer Debuffs fragen (diese
  -- Liste ist nicht geheim). RAID = was DU bannen kannst;
  -- RAID_PLAYER_DISPELLABLE als Ersatz, dann aber ohne Fluch.
  if wantDisp and not st.disp and CUA and CUA.GetUnitAuraInstanceIDs then
    for _, f in ipairs({ "HARMFUL|RAID", "HARMFUL|RAID_PLAYER_DISPELLABLE" }) do
      local ok, ids = pcall(CUA.GetUnitAuraInstanceIDs, unit, f)
      if ok and type(ids) == "table" then
        for _, iid in ipairs(ids) do
          local pid = plain(iid)
          local a
          if pid and CUA.GetAuraDataByAuraInstanceID then
            local okA, ad = pcall(CUA.GetAuraDataByAuraInstanceID, unit, pid)
            if okA and type(ad) == "table" then a = ad end
          end
          a = a or { auraInstanceID = pid }
          local t = NormType(plain(a.dispelName))
          if not t then t = (Classify(unit, 0, a, f)) end
          if t ~= "Curse" and (not t or DispAllowed(t)) then
            st.dispCount = (st.dispCount or 0) + 1
            if not st.disp then st.disp = { aura = a, kind = t or "?", filter = f } end
          end
        end
        if st.disp then break end
      end
    end
  end

  -- NEU 0.5.2: im Kampf (oder bei geheimen Namen) gezielt nach bekannten
  -- und gemerkten bannbaren Debuffs fragen – das erlaubt das Spiel noch.
  if wantDisp and not st.disp and (InCombatLockdown() or (anyAura and not readableName)) then
    local d, cnt = FindDispByName(unit, DispAllowed)
    if d then st.disp, st.dispCount = d, cnt end
  end

  -- Namen geheim: direkt nach jedem bekannten Bewegungs-Debuff fragen
  if wantMove and not st.move and ((anyAura and not readableName) or (not anyAura and InCombatLockdown())) and CUA and CUA.GetAuraDataBySpellName then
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
  { bless = { key = "might", left = 1500 }, disp = { kind = "Disease", icon = TEX.Disease }, dispCount = 2, move = { kind = "Move", icon = TEX.Move, name = IS_DE and "Frostnova" or "Frost Nova" } },
  { bless = { key = "might", missing = true }, disp = { kind = "Poison", icon = TEX.Poison }, dispCount = 1 },
  { bless = { key = "wisdom", left = 40 }, move = { kind = "Move", icon = TEX.Move, name = IS_DE and "Kniesehne" or "Hamstring" } },
  { bless = { key = "kings", left = 2400, other = true }, disp = { kind = "Magic", icon = TEX.Magic }, dispCount = 1 },
  { bless = { key = "wisdom", left = 3000 } },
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

------------------------------------------------------------
-- NEU 0.5.2: Aura-Container des Spiels (Weg fuer den Kampf).
-- Seit den 12.1-Regeln darf ein Addon im Kampf Debuffs nicht mehr LESEN,
-- aber vom Spiel ANZEIGEN lassen: Das Addon legt einen Aura-Container an,
-- gibt ihm einen Filter ("HARMFUL|RAID" = was du bannen kannst) und eigene
-- Texturen; das Spiel fuellt sie selbst. Regeln dabei:
--   * Container nur ausserhalb des Kampfes bauen und einschalten.
--   * Reihenfolge: anlegen -> platzieren -> SetUnit -> AddAuraGroup ->
--     SetEnabled zuletzt.
--   * Nichts aus den Knoepfen zuruecklesen (im Kampf geheim).
--   * Maus aus, damit der Klick beim Laeutern-Symbol darunter ankommt.
------------------------------------------------------------
local AURA_FILTER = "HARMFUL|RAID"
local AURA_COLORS = { Poison = { 0.1, 0.8, 0.1 }, Disease = { 0.75, 0.55, 0.15 }, Magic = { 0.2, 0.5, 1 } }
local auraBoxes = {}

local function AuraTypes()
  local db = LaeuternHelferDB
  local types, keys = {}, {}
  if db.poison then types.Poison = true; keys[#keys + 1] = "P" end
  if db.disease then types.Disease = true; keys[#keys + 1] = "D" end
  if db.magic and cache.magic then types.Magic = true; keys[#keys + 1] = "M" end
  return types, table.concat(keys)
end

local function RetireAuraBox(c)
  if not c then return end
  pcall(c.Hide, c)
  if c.SetEnabled then pcall(c.SetEnabled, c, false) end
end

local function BuildAuraBox(b, unit, size, types, sig)
  local parent = b:GetParent()
  local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
  if not ok or not c or type(c.AddAuraGroup) ~= "function" then
    b.auraBoxErr = "CreateFrame: " .. tostring(c)
    return nil
  end
  local colorMap
  if CreateColor then
    colorMap = {}
    for t, rgb in pairs(AURA_COLORS) do colorMap[t] = CreateColor(rgb[1], rgb[2], rgb[3]) end
  end
  local okB, err = pcall(function()
    c:Hide()
    c:ClearAllPoints()
    c:SetPoint("CENTER", b, "CENTER", 0, 0)
    c:SetSize(size, size)
    c:SetFrameLevel(b:GetFrameLevel() + 6)
    if c.SetMouseClickEnabled then c:SetMouseClickEnabled(false) end
    if c.SetMouseMotionEnabled then c:SetMouseMotionEnabled(false) end
    c:SetUnit(unit)
    c:AddAuraGroup("disp", AURA_FILTER, {
      maxFrameCount = 1,
      candidateFilters = { includeDispelTypes = types },
      layout = { elementWidth = size, elementHeight = size, elementSpacing = 0, lineSpacing = 0,
                 groupSpacing = 0, elementSpacingX = 0, elementSpacingY = 0, gapX = 0 },
      initializeFrame = function(f)
        pcall(function()
          f:SetSize(size, size)
          if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
          if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
          if not f.lhBorder then
            -- farbiger Rahmen je Art (Gift gruen, Krankheit braun, Magie blau)
            local bd = f:CreateTexture(nil, "BACKGROUND")
            bd:SetAllPoints(f)
            bd:SetColorTexture(1, 1, 1, 1)
            f.lhBorder = bd
            local opt = { customDispelColorMap = colorMap }
            if Enum and Enum.CustomAuraButtonDispelTypeTextureStyle then
              opt.style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
            end
            if f.AddDispelTypeTexture then pcall(f.AddDispelTypeTexture, f, bd, opt)
            elseif f.SetAuraBorder then pcall(f.SetAuraBorder, f, bd, opt) end
          end
          if not f.lhIcon then
            local ic = f:CreateTexture(nil, "ARTWORK")
            ic:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -2)
            ic:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 2)
            ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            f.lhIcon = ic
            f:SetIcon(ic)
          end
          if f.SetDurationCooldown and not f.lhCD then
            local cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
            cd:SetAllPoints(f.lhIcon)
            cd:SetReverse(true)
            cd:SetDrawEdge(false)
            if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
            f.lhCD = cd
            f:SetDurationCooldown(cd)
          end
        end)
      end,
    })
    c:SetEnabled(true)
  end)
  if not okB then
    pcall(c.Hide, c)
    b.auraBoxErr = tostring(err)
    return nil
  end
  c.lhSize, c.lhSig, c.lhUnit, c.lhShown = size, sig, unit, false
  b.auraBoxErr = nil
  return c
end

-- Merkt ein Laeutern-Symbol fuer den Container vor; gebaut wird beim
-- naechsten Zeichnen ausserhalb des Kampfes (dann stimmt auch die Groesse).
local function AttachAuraBox(b, unit)
  if b.wantAuraBox then return end
  b.wantAuraBox = true
  auraBoxes[#auraBoxes + 1] = b
end

local function UpdateAuraBox(b, unit, enabled)
  if not b.wantAuraBox then return end
  unit = unit or b.unit or "player"
  local c = b.auraBox
  if not InCombatLockdown() then
    local w = b:GetWidth() or 0
    local size = math.floor(w + 0.5)
    local types, sig = AuraTypes()
    if size >= 8 and (not c or c.lhSize ~= size or c.lhSig ~= sig) then
      RetireAuraBox(c)
      c = nil
      b.auraBox = nil
      if sig ~= "" then
        c = BuildAuraBox(b, unit, size, types, sig)
        b.auraBox = c
      end
    end
  end
  if not c then return end
  if c.lhUnit ~= unit then
    if pcall(c.SetUnit, c, unit) then c.lhUnit = unit else pcall(c.Hide, c); c.lhShown = false; return end
  end
  local want = (enabled and b:IsVisible()) and true or false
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


------------------------------------------------------------
-- NEU 1.2.2: Segen-Anzeige (wie im Paladin Healer, nur Gruppe) und
-- Aura-Anzeige neben deinem Namen.
------------------------------------------------------------
local function SpellTex(id)
  local t = plain(try(CS.GetSpellTexture, id))
  if t == nil then t = plain(try(GetSpellTexture, id)) end
  return t
end

local BLESS_KEYS = { "might", "wisdom", "kings", "salv", "light", "sanct" }
local BLESS = {
  might  = { id = 19740, gid = 25782, de = "Segen der Macht", en = "Blessing of Might", gde = "Großer Segen der Macht", gen = "Greater Blessing of Might", tex = "Interface\\Icons\\Spell_Holy_FistOfJustice" },
  wisdom = { id = 19742, gid = 25894, de = "Segen der Weisheit", en = "Blessing of Wisdom", gde = "Großer Segen der Weisheit", gen = "Greater Blessing of Wisdom", tex = "Interface\\Icons\\Spell_Holy_SealOfWisdom" },
  kings  = { id = 20217, gid = 25898, de = "Segen der Könige", en = "Blessing of Kings", gde = "Großer Segen der Könige", gen = "Greater Blessing of Kings", tex = "Interface\\Icons\\Spell_Magic_MageArmor" },
  salv   = { id = 1038, gid = 25895, de = "Segen der Rettung", en = "Blessing of Salvation", gde = "Großer Segen der Rettung", gen = "Greater Blessing of Salvation", tex = "Interface\\Icons\\Spell_Holy_SealOfSalvation" },
  light  = { id = 19977, gid = 25890, de = "Segen des Lichts", en = "Blessing of Light", gde = "Großer Segen des Lichts", gen = "Greater Blessing of Light", tex = "Interface\\Icons\\Spell_Holy_PrayerOfHealing02" },
  sanct  = { id = 20911, gid = 25899, de = "Segen des Refugiums", en = "Blessing of Sanctuary", gde = "Großer Segen des Refugiums", gen = "Greater Blessing of Sanctuary", tex = "Interface\\Icons\\Spell_Nature_LightningShield" },
}
local BLESS_CLASS = {
  WARRIOR = { "might", "kings" }, ROGUE = { "might", "kings" }, HUNTER = { "might", "wisdom", "kings" },
  MAGE = { "wisdom", "kings" }, PRIEST = { "wisdom", "kings" }, WARLOCK = { "wisdom", "kings" },
  PALADIN = { "kings", "wisdom", "might" }, DRUID = { "kings", "wisdom", "might" }, SHAMAN = { "kings", "wisdom", "might" },
}
local BLESS_WARN = 60
local blessState = {}

-- Name zum Zaubern (aus dem Spiel) und zum Anzeigen (bei erzwungener Sprache)
local function CastName(e, greater)
  local id = greater and e.gid or e.id
  return SpellNameByID(id) or (CLIENT_DE and (greater and e.gde or e.de) or (greater and e.gen or e.en))
end
local function ShowName(e, greater)
  if FORCED then return IS_DE and (greater and e.gde or e.de) or (greater and e.gen or e.en) end
  return CastName(e, greater)
end

local function BlessKnown(k, greater)
  local e = BLESS[k]
  return e and Knows(greater and e.gid or e.id, CastName(e, greater)) or false
end

local blessByName
local function BlessNames()
  if blessByName then return blessByName end
  blessByName = {}
  for k, e in pairs(BLESS) do
    for _, g in ipairs({ false, true }) do
      blessByName[CastName(e, g)] = k
      blessByName[g and e.gde or e.de] = k
      blessByName[g and e.gen or e.en] = k
    end
  end
  return blessByName
end

local function ScanBless(u)
  local names = BlessNames()
  local found, secret = {}, false
  for i = 1, 40 do
    local a = GetAura(u, i, "HELPFUL")
    if not a then break end
    local n = plain(a.name)
    if type(n) ~= "string" then
      secret = true
    else
      local k = names[n]
      if k then
        local ex = plain(a.expirationTime)
        local src = plain(a.sourceUnit)
        local mine = (src == "player") or (src == nil and plain(a.isFromPlayerOrPlayerPet) == true)
        local cur = found[k]
        if not cur or (mine and not cur.mine) then
          found[k] = { ex = (type(ex) == "number" and ex > 0) and ex or nil, mine = mine and true or false }
        end
      end
    end
  end
  if secret and not next(found) then return nil end
  -- FIX 1.4.7: Im Kampf liefert WoW Forever die Buffs oft gar nicht. Dann
  -- nicht "fehlt" melden, sondern den letzten lesbaren Stand behalten.
  -- FIX: "kein Segen gefunden" gilt nur, wenn das Spiel Auren gerade wirklich
  -- lesen laesst (nicht nur "ich bin nicht im Kampf", siehe Bannton.lua).
  if not next(found) and not ns.BannTon.Readable(u) then return nil end
  return found
end

local function UnitKey(u)
  local n = plain(try(UnitName, u))
  return (type(n) == "string" and n ~= "") and n or nil
end

local function WantedBless(u, found)
  local db = LaeuternHelferDB
  local who = UnitKey(u)
  if found and who then
    for k, f in pairs(found) do
      if f.mine and db.blessFor[who] ~= k then db.blessFor[who] = k end
    end
  end
  local k = who and db.blessFor[who]
  if k and BlessKnown(k) then return k end
  local _, cls = UnitClass(u)
  for _, c in ipairs(BLESS_CLASS[plain(cls) or ""] or { "kings", "wisdom", "might" }) do
    if BlessKnown(c) then return c end
  end
  for _, c in ipairs(BLESS_KEYS) do
    if BlessKnown(c) then return c end
  end
  return nil
end

local function FormatLeft(sec)
  if sec >= 60 then return ("%d min"):format(math.floor(sec / 60 + 0.5)) end
  return ("%d s"):format(math.max(0, math.floor(sec)))
end

local function ShowBlessTip(b)
  if not LaeuternHelferDB.tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  local e = b.want and BLESS[b.want]
  if not e then
    GameTooltip:SetText(T.COL_BLESS)
    GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3)
    GameTooltip:Show()
    return
  end
  GameTooltip:SetText(ShowName(e))
  local st = b.state
  if b.unknown then
    GameTooltip:AddLine(T.BLESS_UNKNOWN, 0.7, 0.7, 0.7)
  elseif not st then
    GameTooltip:AddLine(T.BLESS_MISSING, 1, 0.8, 0.2)
  elseif st.left then
    GameTooltip:AddLine(T.BLESS_LEFT:format(FormatLeft(st.left)) .. (st.mine and "" or T.BLESS_OTHER), 0.6, 1, 0.6)
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(T.BLESS_L:format(ShowName(e)), 0.6, 0.8, 1)
  if BlessKnown(b.want, true) then GameTooltip:AddLine(T.BLESS_SL:format(ShowName(e, true)), 0.6, 0.8, 1) end
  GameTooltip:AddLine(T.BLESS_R, 0.6, 0.8, 1)
  GameTooltip:AddLine(T.BLESS_AUTO, 0.7, 0.7, 0.7, true)
  GameTooltip:Show()
end

local function BindBless(b, u, key)
  if InCombatLockdown() then LH.pending = true return end
  b.boundKey = key
  local e = key and BLESS[key]
  if e then
    b:SetAttribute("type1", "macro")
    b:SetAttribute("macrotext1", "/cast [@" .. u .. "] " .. CastName(e))
    if BlessKnown(key, true) then
      b:SetAttribute("shift-type1", "macro")
      b:SetAttribute("shift-macrotext1", "/cast [@" .. u .. "] " .. CastName(e, true))
    else
      b:SetAttribute("shift-type1", nil)
    end
  else
    b:SetAttribute("type1", nil)
    b:SetAttribute("shift-type1", nil)
  end
end

local function MakeSmallIcon(parent, name, size)
  local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
  b:SetSize(size, size)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.glow = b:CreateTexture(nil, "BACKGROUND")
  b.glow:SetPoint("TOPLEFT", -3, 3)
  b.glow:SetPoint("BOTTOMRIGHT", 3, -3)
  b.glow:SetColorTexture(0, 0, 0, 0)
  b.border = b:CreateTexture(nil, "BORDER")
  b.border:SetPoint("TOPLEFT", -1, 1)
  b.border:SetPoint("BOTTOMRIGHT", 1, -1)
  b.border:SetColorTexture(0, 0, 0, 0.6)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.timer = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  b.timer:SetPoint("BOTTOM", b, "BOTTOM", 0, 1)
  pcall(b.timer.SetFont, b.timer, STANDARD_TEXT_FONT, 10, "OUTLINE")
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  return b
end

local function MakeBlessIcon(r, name)
  local b = MakeSmallIcon(r, name, ICON)
  b.icon:SetTexture(BLESS.kings.tex)
  b:HookScript("OnEnter", function(self) ShowBlessTip(self) end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  b:HookScript("OnClick", function(self, button, down)
    if button ~= "RightButton" or down then return end
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    local who = UnitKey(self.unit)
    if not who then return end
    local start = 1
    for k, v in ipairs(BLESS_KEYS) do if v == self.want then start = k end end
    for step = 1, #BLESS_KEYS do
      local k = BLESS_KEYS[(start + step - 1) % #BLESS_KEYS + 1]
      if BlessKnown(k) then
        LaeuternHelferDB.blessFor[who] = k
        self.want = k
        BindBless(self, self.unit, k)
        Print(T.BLESS_SET:format(who, ShowName(BLESS[k])))
        break
      end
    end
    ShowBlessTip(self)
  end)
  return b
end

-- Zeichnet das Segen-Symbol; Rueckgabe true = soll leuchten
local function DrawBless(r, fake)
  local b, u, db = r.bless, r.unit, LaeuternHelferDB
  if not db.blessEnabled then return false end
  local now = GetTime()
  local found, want
  if fake then
    local fb = fake.bless or {}
    want = fb.key or "kings"
    found = fb.missing and {} or { [want] = { ex = fb.left and (now + fb.left) or nil, mine = not fb.other } }
    b.unknown = false
  else
    if blessState[u] == nil then blessState[u] = ScanBless(u) or false end
    found = blessState[u] or nil
    b.unknown = (blessState[u] == false)
    want = WantedBless(u, found)
    -- FIX: Haelt das Spiel den Namen geheim, kennt das Addon den gemerkten
    -- Segen nicht und nahm einen nach Klasse, der dann als fehlend leuchtete.
    if b.boundKey and not UnitKey(u) then want = b.boundKey end
    -- Fremder Segen laut Merkzettel abgelaufen, aber gerade nicht lesbar: er
    -- kann erneuert worden sein, also nicht als fehlend melden.
    local f = found and found[want]
    if f and not f.mine and f.ex and f.ex <= now and not ns.BannTon.Readable(u) then b.unknown = true end
  end
  b.want = want
  if not fake and want ~= b.boundKey and not InCombatLockdown() then BindBless(b, u, want) end
  local dead = not fake and (plain(try(UnitIsDeadOrGhost, u)) or plain(try(UnitIsConnected, u)) == false)
  if not want or dead then
    b.icon:SetDesaturated(true)
    b:SetAlpha(want and 0.25 or 0.15)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.timer:SetText("")
    return false
  end
  local e = BLESS[want]
  local tex = SpellTex(e.id) or e.tex
  if not pcall(b.icon.SetTexture, b.icon, tex) then b.icon:SetTexture(e.tex) end
  local st = found and found[want]
  if st then st.left = st.ex and (st.ex - now) or nil end
  b.state = st
  if b.unknown then
    b.icon:SetDesaturated(true)
    b:SetAlpha(0.35)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    b.timer:SetText("")
    return false
  elseif st and (not st.left or st.left > BLESS_WARN) then
    b.icon:SetDesaturated(false)
    b:SetAlpha(0.55)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0.35, 0.65, 1, 0.6)
    b.timer:SetText(st.left and st.left >= 60 and tostring(math.floor(st.left / 60)) or "")
    return false
  end
  local p = 0.55 + 0.45 * math.sin(now * 5)
  b.icon:SetDesaturated(false)
  b:SetAlpha(1)
  b.glow:SetColorTexture(1, 0.82, 0.25, 0.85 * p)
  b.border:SetColorTexture(1, 0.82, 0.25, 1)
  b.timer:SetText(st and st.left and FormatLeft(st.left) or "")
  return true
end

-- Paladin-Auren. Reihenfolge = Reihenfolge beim Durchschalten (Rechtsklick)
local AURA_KEYS = { "retribution", "sanctity", "devotion", "concentration", "crusader", "shadow", "frost", "fire" }
local AURAS = {
  devotion      = { id = 465,   de = "Aura der Hingabe", en = "Devotion Aura", tex = "Interface\\Icons\\Spell_Holy_DevotionAura" },
  retribution   = { id = 7294,  de = "Vergeltungsaura", en = "Retribution Aura", tex = "Interface\\Icons\\Spell_Holy_AuraOfLight" },
  concentration = { id = 19746, de = "Konzentrationsaura", en = "Concentration Aura", tex = "Interface\\Icons\\Spell_Holy_MindSooth" },
  sanctity      = { id = 20218, de = "Aura der Heiligkeit", en = "Sanctity Aura", tex = "Interface\\Icons\\Spell_Holy_MindVision" },
  crusader      = { id = 32223, de = "Aura des Kreuzfahrers", en = "Crusader Aura", tex = "Interface\\Icons\\Spell_Holy_CrusaderAura" },
  shadow        = { id = 19876, de = "Schattenwiderstandsaura", en = "Shadow Resistance Aura", tex = "Interface\\Icons\\Spell_Shadow_SealOfKings" },
  frost         = { id = 19888, de = "Frostwiderstandsaura", en = "Frost Resistance Aura", tex = "Interface\\Icons\\Spell_Frost_WizardMark" },
  fire          = { id = 19891, de = "Feuerwiderstandsaura", en = "Fire Resistance Aura", tex = "Interface\\Icons\\Spell_Fire_SealOfFire" },
}
local auraState = nil -- nil = noch nicht gelesen, false = geheim, sonst { active = key|nil }
local lastAuraActive

local function AuraKnown(k)
  local e = AURAS[k]
  return e and Knows(e.id, CastName(e)) or false
end

local function ScanAura()
  local byName = {}
  for k, e in pairs(AURAS) do
    byName[CastName(e)] = k; byName[e.de] = k; byName[e.en] = k
  end
  local secret = false
  for i = 1, 40 do
    local a = GetAura("player", i, "HELPFUL")
    if not a then break end
    local n = plain(a.name)
    if type(n) ~= "string" then
      secret = true
    elseif byName[n] then
      local src = plain(a.sourceUnit)
      if src == nil or src == "player" then return { active = byName[n] } end
    end
  end
  if secret then return nil end
  -- FIX 1.4.7: im Kampf keine Aura gefunden = vermutlich nur nicht lesbar
  if not ns.BannTon.Readable("player") then return nil end
  return { active = nil }
end

-- Gewaehlte Aura: zuletzt selbst gewirkte bzw. per Rechtsklick gewaehlte,
-- sonst die erste passende (Vergeltung zuerst)
local function WantedAura()
  local db = LaeuternHelferDB
  if db.auraChoice and AuraKnown(db.auraChoice) then return db.auraChoice end
  for _, k in ipairs(AURA_KEYS) do
    if AuraKnown(k) then return k end
  end
  return nil
end

local function BindAura(b)
  if InCombatLockdown() then LH.pending = true return end
  local want = WantedAura()
  local active = auraState and auraState.active
  -- Ist die Aura schon an, nichts zaubern (sonst koennte sie ausgehen)
  local key = (want and want ~= active) and want or nil
  b.boundAura = key or false
  if key then
    b:SetAttribute("type1", "macro")
    b:SetAttribute("macrotext1", "/cast " .. CastName(AURAS[key]))
  else
    b:SetAttribute("type1", nil)
  end
end

local function ShowAuraTip(b)
  if not LaeuternHelferDB.tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  GameTooltip:SetText(T.AURA_TITLE)
  local active = auraState and auraState.active
  if auraState == false then
    GameTooltip:AddLine(T.BLESS_UNKNOWN, 0.7, 0.7, 0.7)
  elseif active then
    GameTooltip:AddLine(T.AURA_ACTIVE:format(ShowName(AURAS[active])), 0.6, 1, 0.6)
  else
    GameTooltip:AddLine(T.AURA_NONE, 1, 0.8, 0.2)
  end
  local want = WantedAura()
  if want then
    GameTooltip:AddLine(T.AURA_CHOICE:format(ShowName(AURAS[want])), 1, 1, 1)
    GameTooltip:AddLine(" ")
    if want ~= active then GameTooltip:AddLine(T.AURA_L:format(ShowName(AURAS[want])), 0.6, 0.8, 1) end
    GameTooltip:AddLine(T.AURA_R, 0.6, 0.8, 1)
  else
    GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3)
  end
  GameTooltip:Show()
end

local function MakeAuraIcon(r)
  local b = MakeSmallIcon(r, "LaeuternHelferAuraButton", 22)
  b.icon:SetTexture(AURAS.retribution.tex)
  b:HookScript("OnEnter", function(self) ShowAuraTip(self) end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  b:HookScript("OnClick", function(self, button, down)
    if button ~= "RightButton" or down then return end
    if InCombatLockdown() then Print(T.AFTERCOMBAT) return end
    local cur = WantedAura()
    local start = 1
    for k, v in ipairs(AURA_KEYS) do if v == cur then start = k end end
    for step = 1, #AURA_KEYS do
      local k = AURA_KEYS[(start + step - 1) % #AURA_KEYS + 1]
      if AuraKnown(k) then
        LaeuternHelferDB.auraChoice = k
        Print(T.AURA_SET:format(ShowName(AURAS[k])))
        break
      end
    end
    BindAura(self)
    ShowAuraTip(self)
  end)
  return b
end

-- Zeichnet das Aura-Symbol; Rueckgabe true = soll leuchten
local function DrawAura(b)
  if not LaeuternHelferDB.auraEnabled then return false end
  if testMode then
    b.icon:SetTexture(SpellTex(AURAS.retribution.id) or AURAS.retribution.tex)
    b.icon:SetDesaturated(false)
    b:SetAlpha(1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0.35, 0.65, 1, 0.8)
    return false
  end
  local active = auraState and auraState.active
  local choice = WantedAura()
  local want = active or choice
  if not InCombatLockdown() and b.boundAura ~= ((choice and choice ~= active) and choice or false) then BindAura(b) end
  if not want then
    b:SetAlpha(0.2)
    b.icon:SetDesaturated(true)
    b.glow:SetColorTexture(0, 0, 0, 0)
    return false
  end
  local e = AURAS[want]
  if not pcall(b.icon.SetTexture, b.icon, SpellTex(e.id) or e.tex) then b.icon:SetTexture(e.tex) end
  if auraState == false or auraState == nil then
    b.icon:SetDesaturated(true)
    b:SetAlpha(0.4)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0, 0, 0, 0.6)
    return false
  elseif active then
    b.icon:SetDesaturated(false)
    b:SetAlpha(1)
    b.glow:SetColorTexture(0, 0, 0, 0)
    b.border:SetColorTexture(0.35, 0.65, 1, 0.8)
    return false
  end
  local p = 0.55 + 0.45 * math.sin(GetTime() * 5)
  b.icon:SetDesaturated(true)
  b:SetAlpha(1)
  b.glow:SetColorTexture(1, 0.82, 0.25, 0.85 * p)
  b.border:SetColorTexture(1, 0.82, 0.25, 1)
  return true
end

-- Eigenen Segen im Kampf gewirkt: Das Spiel zeigt dem Addon den neuen Buff
-- nicht. Darum merken, dass er drauf ist (ohne Restzeit), sonst leuchtete er
-- nach Ablauf des alten. Grosse Segen gelten fuer die ganze Klasse.
function ns.NoteOwnBless(target, spellID)
  local n = type(spellID) == "number" and SpellNameByID(spellID)
  local k = n and BlessNames()[n]
  if not k then return end
  local greater = n == CastName(BLESS[k], true)
  local cls
  for _, u in ipairs(UNITS) do
    if UnitKey(u) == target then cls = plain(select(2, UnitClass(u))) end
  end
  for _, u in ipairs(UNITS) do
    if plain(UnitExists(u)) and (UnitKey(u) == target or (greater and cls and plain(select(2, UnitClass(u))) == cls)) then
      local st = {}
      for key, e in pairs(blessState[u] or {}) do if not e.mine then st[key] = e end end
      st[k] = { mine = true }
      blessState[u] = st
    end
  end
end

-- FIX 1.4.7: Im (Boss-)Kampf liefert WoW Forever oft nur einen Teil der Buffs.
-- Dann gilt: Was vorher da war, bleibt bis zum gemerkten Ablauf stehen.
local function MergeBless(old, new, u)
  if type(new) ~= "table" or type(old) ~= "table" or ns.BannTon.Readable(u) then return new end
  if plain(try(UnitIsDeadOrGhost, u)) then return new end
  local now = GetTime()
  for k, e in pairs(old) do
    if new[k] == nil and (e.ex == nil or e.ex > now) then new[k] = e end
  end
  return new
end

local function ScanBlessAndAura(u)
  local db = LaeuternHelferDB
  if db.blessEnabled then
    local ok, res = pcall(ScanBless, u)
    if ok then
      if res then blessState[u] = MergeBless(blessState[u], res, u) elseif blessState[u] == nil then blessState[u] = false end
    end
  end
  if u == "player" and db.auraEnabled then
    local ok, res = pcall(ScanAura)
    if ok and res and not res.active and not ns.BannTon.Readable("player") and auraState and auraState.active
       and not plain(try(UnitIsDeadOrGhost, "player")) then
      res = nil -- im Kampf keine Aura gefunden: letzten Stand behalten
    end
    if ok then
      if res then
        auraState = res
        -- Neue Aura gewirkt: als Wahl merken
        if res.active and res.active ~= lastAuraActive then db.auraChoice = res.active end
        lastAuraActive = res.active
      elseif auraState == nil then
        auraState = false
      end
    end
  end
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
  bar.h1 = h1
  local h2 = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  h2:SetPoint("CENTER", bar, "TOPLEFT", x2, -HEADER_H / 2)
  h2:SetText(T.COL_MOVE)
  bar.h2 = h2
  bar.hdrBg = hdrBg
  bar.h3 = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  bar.h3:SetPoint("CENTER", bar, "TOPLEFT", x2 + ICON + PAD, -HEADER_H / 2)
  bar.h3:SetText(T.COL_BLESS)
  -- FIX 1.2.3: Spaltenkoepfe passen in ihre Spalte (englisch waren sie zu breit)
  for _, h in ipairs({ h1, h2, bar.h3 }) do
    pcall(h.SetFont, h, STANDARD_TEXT_FONT, 9, "")
    h:SetWidth(ICON + PAD - 1)
    h:SetWordWrap(false)
  end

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
    AttachAuraBox(r.disp, unit)  -- NEU: zeigt bannbare Debuffs auch im Kampf

    r.move = MakeIcon(r, "LaeuternHelferRow" .. i .. "Move", TEX.freedom)
    r.move:SetPoint("LEFT", r.disp, "RIGHT", PAD, 0)
    r.move.unit, r.move.kind = unit, "move"

    -- NEU 1.2.2: Segen-Symbol rechts, Aura-Symbol neben deinem Namen
    r.bless = MakeBlessIcon(r, "LaeuternHelferRow" .. i .. "Bless")
    r.bless:SetPoint("LEFT", r.move, "RIGHT", PAD, 0)
    r.bless.unit = unit
    if unit == "player" then
      r.aura = MakeAuraIcon(r)
      r.aura:SetPoint("TOPRIGHT", r, "TOPLEFT", PAD + NAME_W, -PAD - 1)
    end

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

-- NEU 1.2.8: Tooltip des Laeutern-Symbols zeigt, WAS gebannt wird:
-- Name des Debuffs, Art (Gift/Krankheit/Magie in Farbe), Ziel und ob es
-- noch mehr zu bannen gibt.
local function DebuffName(unit, d)
  if type(d) ~= "table" then return nil end
  local n = plain(d.name)
  if type(n) ~= "string" and type(d.aura) == "table" then n = plain(d.aura.name) end
  if type(n) ~= "string" and type(d.aura) == "table" then
    local id = plain(d.aura.spellId)
    if type(id) == "number" then n = SpellNameByID(id) end
  end
  if type(n) ~= "string" and type(d.aura) == "table" then
    local inst = plain(d.aura.auraInstanceID)
    local m = inst and instMem[unit]
    if m and type(m[inst]) == "table" then n = m[inst].n end
  end
  if type(n) ~= "string" or n == "" then return nil end
  return n
end

-- Zeile mit Text, der im Kampf geheim sein kann: erst lesbar, sonst den
-- geheimen Wert direkt ans Spiel geben (darf es anzeigen), sonst Ersatz.
local function TipLine(text, raw, fallback, r, g, b)
  if text then GameTooltip:AddLine(text, r, g, b); return true end
  if raw ~= nil and pcall(GameTooltip.AddLine, GameTooltip, raw, r, g, b) then return true end
  if fallback then GameTooltip:AddLine(fallback, r, g, b) end
  return false
end

-- Spiel-eigenen Tooltip des Debuffs zeigen (klappt auch, wenn das Addon die
-- Werte nicht lesen darf; das Spiel schreibt die Art oben rechts dazu).
local function GameDebuffTip(unit, d)
  local ok = false
  if d and d.index then
    ok = pcall(GameTooltip.SetUnitDebuff, GameTooltip, unit, d.index, d.filter)
  end
  if not ok and d and type(d.aura) == "table" and GameTooltip.SetUnitDebuffByAuraInstanceID then
    local id = d.aura.auraInstanceID
    if id then ok = pcall(GameTooltip.SetUnitDebuffByAuraInstanceID, GameTooltip, unit, id) end
  end
  if not ok and not d then
    -- Im Kampf: Der Aura-Container zeigt den Debuff, das Addon kennt ihn
    -- nicht. Das Spiel nach dem ersten Debuff fragen, den du bannen kannst.
    ok = pcall(GameTooltip.SetUnitDebuff, GameTooltip, unit, 1, AURA_FILTER)
  end
  if ok then
    local okN, n = pcall(GameTooltip.NumLines, GameTooltip)
    n = okN and plain(n) or nil
    if type(n) == "number" and n < 1 then ok = false end
  end
  return ok
end

local function TipTarget(unit)
  local raw = try(UnitName, unit)
  local nm = plain(raw)
  if type(nm) ~= "string" then nm = nil end
  local r, g, bl = 1, 1, 1
  local _, cls = try(UnitClass, unit)
  cls = plain(cls)
  local cc = type(cls) == "string" and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
  if cc then r, g, bl = cc.r, cc.g, cc.b end
  if nm then
    GameTooltip:AddLine(T.TIP_TARGET:format(nm), r, g, bl)
  elseif raw ~= nil then
    -- Name geheim: ohne Formatierung anhaengen lassen
    if not pcall(GameTooltip.AddDoubleLine, GameTooltip, T.TIP_TARGET:format(""), raw, 0.8, 0.8, 0.8, r, g, bl) then
      return
    end
  end
end

local function ShowDispTip(b)
  local unit = b.unit or "player"
  local d = b.data
  local title = Show(cache.disp or SPELL.purify) or "?"
  local name = DebuffName(unit, d)
  local known = d and d.kind and d.kind ~= "?" and T[d.kind]

  if d and (name or known) then
    -- Eigene, kompakte Anzeige: Zauber, Art, Debuff, Ziel
    local c = TYPE_COLOR[d.kind] or TYPE_COLOR["?"]
    GameTooltip:SetText(title)
    if not cache.disp then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
    GameTooltip:AddDoubleLine(T.TIP_WHAT, known or T.UNKNOWN, 1, 0.82, 0, c[1], c[2], c[3])
    TipLine(name, type(d.aura) == "table" and d.aura.name or nil, "?", c[1], c[2], c[3])
  elseif GameDebuffTip(unit, d) then
    -- Spiel-Tooltip des Debuffs steht schon da; Zauber darunter nennen
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(title, 1, 0.82, 0)
    if not cache.disp then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
  else
    GameTooltip:SetText(title)
    if not cache.disp then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
    if not d then GameTooltip:AddLine(T.TIP_NONE, 0.6, 0.6, 0.6) end
  end

  TipTarget(unit)
  local cnt = b.dataCount
  if d and type(cnt) == "number" and cnt > 1 then
    if cnt == 2 then GameTooltip:AddLine(T.TIP_ONE_MORE, 0.8, 0.8, 0.8)
    else GameTooltip:AddLine(T.TIP_MORE:format(cnt - 1), 0.8, 0.8, 0.8) end
  end
  GameTooltip:AddLine(" ")
  if cache.disp then GameTooltip:AddLine(T.TIP_L:format(Show(cache.disp)), 0.6, 0.8, 1) end
  if cache.freedom then GameTooltip:AddLine(T.TIP_R:format(Show(SPELL.freedom)), 0.6, 0.8, 1) end
end

ShowTip = function(b)
  if not LaeuternHelferDB.tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  if b.kind == "disp" then
    if not pcall(ShowDispTip, b) then
      -- Sicherheitsnetz: nie ohne Tooltip dastehen
      GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
      GameTooltip:SetText(Show(cache.disp or SPELL.purify) or "?")
    end
    GameTooltip:Show()
    return
  end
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
    GameTooltip:SetText(Show(SPELL.freedom) or "?")
    if not cache.freedom then GameTooltip:AddLine(T.NOT_LEARNED, 1, 0.3, 0.3) end
  end
  if cache.freedom then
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
    BindBless(r.bless, u, WantedBless(u, blessState[u] or nil))
    if r.aura then BindAura(r.aura) end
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
-- NEU 1.2.7: Ohne Gruppe Kopfleiste (Verschiebe-Balken + Spaltenkoepfe) ausblenden.
-- Nur unsichere Texturen/Frames, darum auch im Kampf erlaubt.
local function IsGrouped()
  if IsInGroup then
    local ok, v = pcall(IsInGroup)
    if ok and plain(v) then return true end
  end
  local n = plain(try(GetNumGroupMembers)) or 0
  if type(n) == "number" and n > 0 then return true end
  n = plain(try(GetNumPartyMembers)) or 0
  if type(n) == "number" and n > 0 then return true end
  return UnitExists("party1") and true or false
end

local function ApplyHeader()
  if not bar then return end
  local db = LaeuternHelferDB
  local solo = db.hideHeaderSolo and not testMode and not IsGrouped()
  bar.hdrBg:SetShown(not solo)
  bar.h1:SetShown(not solo)
  bar.h2:SetShown(not solo)
  bar.h3:SetShown(db.blessEnabled and not solo)
  handle:SetShown(not db.locked and not solo)
end

local function ApplyVisibility()
  if InCombatLockdown() then LH.pending = true return end
  local db = LaeuternHelferDB
  local n = 0
  -- NEU 1.2.2: Breite je nach Segen-Spalte, Aura-Symbol neben dem Namen
  local w = db.blessEnabled and (ROW_W + ICON + PAD) or ROW_W
  bar:SetWidth(w)
  bar.hdrBg:SetWidth(w)
  ApplyHeader()
  for _, r in ipairs(rows) do
    r:SetWidth(w)
    r.bless:SetShown(db.blessEnabled)
    local nameW = NAME_W - 2
    if r.aura then
      r.aura:SetShown(db.auraEnabled)
      if db.auraEnabled then nameW = NAME_W - 28 end
    end
    r.name:SetWidth(nameW)
    r.sub:SetWidth(nameW)
  end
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
  ApplyHeader()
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
  pcall(ApplyHeader)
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
local function DrawIconRaw(b, d, spell, known, enabled, unit, count)
  b.data = d
  b.dataCount = count
  -- NEU 1.2.8: offenen Tooltip mitziehen, wenn sich der Debuff aendert
  if GameTooltip:IsOwned(b) and (b.tipAt or 0) < GetTime() then
    b.tipAt = GetTime() + 0.5
    pcall(ShowTip, b)
  end
  local db = LaeuternHelferDB
  pcall(UpdateAuraBox, b, unit, enabled)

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
    -- NEU: Im Kampf kann das Addon Debuffs nicht mehr lesen. Dann zeigt der
    -- Aura-Container darunter sie an – das Symbol wird dafuer durchsichtig.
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

-- NEU: Leuchtrahmen wie bei Zauber-Procs auf der Aktionsleiste, solange das
-- Symbol jetzt klickbar ist. Nutzt Blizzards eigenen Effekt, falls vorhanden.
local function ProcGlow(b, on)
  on = (on and LaeuternHelferDB and LaeuternHelferDB.procGlow) and true or false
  if b.procOn == on then return end
  b.procOn = on
  local M = ActionButtonSpellAlertManager
  if on then
    if M and M.ShowAlert then pcall(M.ShowAlert, M, b)
    elseif ActionButton_ShowOverlayGlow then pcall(ActionButton_ShowOverlayGlow, b) end
  else
    if M and M.HideAlert then pcall(M.HideAlert, M, b)
    elseif ActionButton_HideOverlayGlow then pcall(ActionButton_HideOverlayGlow, b) end
  end
end

local function DrawIcon(b, d, spell, known, enabled, unit, count)
  local res = DrawIconRaw(b, d, spell, known, enabled, unit, count)
  ProcGlow(b, res == "go" and b:IsVisible())
  return res
end

-- NEU: Debuff von einem Boss? (fuer die Reihenfolge der Warnungen)
local function IsBoss(d)
  return (d and type(d.aura) == "table" and plain(d.aura.isBossAura) == true) and true or false
end

-- Schnittstelle fuer das Schlachtzugs-Modul
ns.LH = { MakeIcon = MakeIcon, DrawIcon = DrawIcon, AttachAuraBox = AttachAuraBox, ScanUnit = ScanUnit, cache = cache, SPELL = SPELL, TEX = TEX,
  IsBoss = IsBoss, ProcGlow = ProcGlow, NoteAuraUpdate = NoteAuraUpdate,
  -- NEU 1.2.9: fuer die Kampf-Warnung (Warnung.lua)
  DispCandidates = DispCandidates, AuraTypes = AuraTypes, RetireAuraBox = RetireAuraBox, AURA_FILTER = AURA_FILTER, AURA_COLORS = AURA_COLORS,
  plain = plain, try = try, T = T }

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
  -- NEU 1.2.2: Segen und Aura
  local okB, glowB = pcall(DrawBless, r, testMode and st or nil)
  ProcGlow(r.bless, okB and glowB and r.bless:IsVisible() and not InCombatLockdown())
  if r.aura then
    local okA, glowA = pcall(DrawAura, r.aura)
    ProcGlow(r.aura, okA and glowA and r.aura:IsVisible())
  end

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
  if s1 then warns[#warns + 1] = { key = u .. ":disp", kind = "disp", unit = u, d = st.disp, boss = IsBoss(st.disp), text = T.W_DISP:format(label) .. Suffix(s1) } end
  if s2 then warns[#warns + 1] = { key = u .. ":move", kind = "move", boss = IsBoss(st.move), text = T.W_MOVE:format(label) .. Suffix(s2) } end
end

local lastKeys = {}

-- Zeichnet alles neu und zeigt/aktualisiert die Warnung

-- NEU: Warnton je Art (Idee aus WeakAuras). kind: "heal", "disp" oder "move"
local SOUND_BY_KIND = { heal = "RAID_WARNING", disp = "RAID_WARNING", move = "ALARM_CLOCK_WARNING_3" }
local function PlayWarnSound(kinds, byType)
  if not (PlaySound and SOUNDKIT) then return end
  local id = SOUNDKIT.RAID_WARNING
  if byType then
    for _, k in ipairs({ "heal", "disp", "move" }) do
      if kinds[k] then id = SOUNDKIT[SOUND_BY_KIND[k]] or id break end
    end
  end
  if id then ns.BannTon.Play(id, LaeuternHelferDB.volume, kinds.disp and not kinds.heal) end
end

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

  -- NEU: Boss-Debuffs zuerst und rot (Idee aus WeakAuras)
  for k, w in ipairs(warns) do
    w.idx = k
    if w.boss then w.text = "|cffff5050" .. w.text .. "|r" end
  end
  table.sort(warns, function(x, y)
    if (x.boss and true or false) ~= (y.boss and true or false) then return x.boss and true or false end
    return x.idx < y.idx
  end)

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
  -- NEU 1.2.9: Im Kampf zeigt das Spiel die Warnzeile bei Debuffs, die das
  -- Addon nicht lesen kann (Warnung.lua)
  local okW, errW = pcall(ns.Warn.Draw, warnFrame, warns)
  if not okW and not firstErr then firstErr = errW end

  -- Warnton, sobald irgendein neuer Debuff dazukommt
  local keys, isNew, kinds = {}, false, {}
  for _, w in ipairs(warns) do
    keys[w.key] = true
    -- Bann-Toene spielt das Spiel selbst, wenn sie angemeldet sind (Bannton.lua)
    if not lastKeys[w.key] and not (w.kind == "disp" and ns.BannTon.Covers(w.unit, w.d)) then isNew = true; kinds[w.kind or "disp"] = true end
  end
  if isNew and db.sound then PlayWarnSound(kinds, db.soundByType) end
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
      ScanBlessAndAura(u)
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

local function AddCustom(name, quiet)
  name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if name == "" then return end
  local list = LaeuternHelferDB.custom
  for _, n in ipairs(list) do
    if n:lower() == name:lower() then return end
  end
  list[#list + 1] = name
  BuildMoveList()
  MarkAllDirty()
  if not quiet then Print((IS_DE and "Hinzugefügt: " or "Added: ") .. CustomLabel(name)) end
  return true
end

local function RemoveCustom(name)
  local list = LaeuternHelferDB.custom
  for k = #list, 1, -1 do
    if list[k]:lower() == (name or ""):lower() then table.remove(list, k) end
  end
  BuildMoveList()
  MarkAllDirty()
end

------------------------------------------------------------
-- NEU: Liste teilen. Export zeigt die ganze Liste als eine Zeile zum
-- Kopieren (z. B. fuer Discord #debuff-liste), Import fuegt so eine Zeile ein.
------------------------------------------------------------
local function ListExportText()
  return "LIST:" .. table.concat(LaeuternHelferDB.custom or {}, ";")
end

local function ListImport(text)
  text = (text or ""):gsub("^%s*LIST:", "")
  local n = 0
  for entry in text:gmatch("[^;]+") do
    if AddCustom(entry, true) then n = n + 1 end
  end
  Print(T.IMPORTED:format(n))
  if opt and opt:IsShown() then RefreshOptions() end
end

StaticPopupDialogs["LAEUTERNHELFER_LISTEXPORT"] = {
  text = "", button1 = CLOSE or "OK", hasEditBox = true, editBoxWidth = 340, maxLetters = 0,
  OnShow = function(self)
    local eb = self.editBox or self.EditBox
    if eb then eb:SetText(ListExportText()); eb:HighlightText(); eb:SetFocus() end
  end,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}
StaticPopupDialogs["LAEUTERNHELFER_LISTIMPORT"] = {
  text = "", button1 = OKAY or "OK", button2 = CANCEL or "Cancel", hasEditBox = true, editBoxWidth = 340, maxLetters = 0,
  OnShow = function(self)
    local eb = self.editBox or self.EditBox
    if eb then eb:SetText(""); eb:SetFocus() end
  end,
  OnAccept = function(self)
    local eb = self.editBox or self.EditBox
    if eb then ListImport(eb:GetText()) end
  end,
  EditBoxOnEnterPressed = function(self)
    local parent = self:GetParent()
    ListImport(self:GetText())
    parent:Hide()
  end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function ShowListExport()
  StaticPopupDialogs["LAEUTERNHELFER_LISTEXPORT"].text = T.EXPORT_POPUP
  StaticPopup_Show("LAEUTERNHELFER_LISTEXPORT")
end

local function ShowListImport()
  StaticPopupDialogs["LAEUTERNHELFER_LISTIMPORT"].text = T.IMPORT_POPUP
  StaticPopup_Show("LAEUTERNHELFER_LISTIMPORT")
end

local function BuildOptions()
  opt = CreateFrame("Frame", "LaeuternHelferOptions", UIParent)
  opt:SetSize(800, 680)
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
  Check("hideHeaderSolo", function() ApplyHeader() end)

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
  ns.BannTon.Slider(opt, cx + 22, y, 150, T.VOLUME, T.VOLUME_TIP,
    function() return LaeuternHelferDB.volume end, function(v) LaeuternHelferDB.volume = v end,
    function() PlayWarnSound({ disp = true }, LaeuternHelferDB.soundByType) end)
  y = y - 28
  Check("soundByType")
  Check("procGlow", function()
    for _, r in ipairs(rows) do
      ProcGlow(r.disp, false); ProcGlow(r.move, false); ProcGlow(r.bless, false)
      if r.aura then ProcGlow(r.aura, false) end
    end
  end)

  -- NEU 1.2.2: Segen & Aura
  y = y - 4
  Header(T.SEC_BLESS)
  Check("blessEnabled", function() ApplyVisibility(); UpdateAttributes() end)
  Check("auraEnabled", function() ApplyVisibility(); UpdateAttributes() end)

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
    listFs:SetText(#list > 0 and CustomListText(list) or T.EMPTYLIST)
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
  -- NEU: Liste teilen
  local exb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  exb:SetSize(110, 22)
  exb:SetPoint("LEFT", clr, "RIGHT", 6, 0)
  exb:SetText(T.BTN_EXPORT)
  exb:SetScript("OnClick", function() ShowListExport() end)
  local imb = CreateFrame("Button", nil, opt, "UIPanelButtonTemplate")
  imb:SetSize(110, 22)
  imb:SetPoint("LEFT", exb, "RIGHT", 6, 0)
  imb:SetText(T.BTN_IMPORT)
  imb:SetScript("OnClick", function() ShowListImport() end)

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
-- NEU 1.2.2: ausfuehrliche Diagnose fuer /lh debuffs
-- Zeigt, welche Schnittstelle des Spiels wie viele Debuffs liefert und
-- welche Werte geheim sind. Aufruf: /lh debuffs  (oder /lh debuffs party1)
------------------------------------------------------------
local function DebugAuras(unit)
  local function S(v)
    if v == nil then return "nil" end
    local okS, sec = pcall(isSecret, v)
    if okS and sec then return "GEHEIM" end
    return tostring(v)
  end
  Print(("--- Diagnose %s | Kampf=%s | Version %s ---"):format(unit, tostring(InCombatLockdown() and true or false), VERSION))
  local function CountIndex(filter)
    if not (CUA and CUA.GetAuraDataByIndex) then return "fehlt" end
    local n, first, errTxt = 0, nil, nil
    for i = 1, 40 do
      local okA, a = pcall(CUA.GetAuraDataByIndex, unit, i, filter)
      if not okA then errTxt = tostring(a) break end
      if a == nil then break end
      n = n + 1
      first = first or a
    end
    return n, first, errTxt
  end
  for _, f in ipairs({ "HARMFUL", "HARMFUL|RAID", "HARMFUL|RAID_PLAYER_DISPELLABLE" }) do
    local n, first, e = CountIndex(f)
    Print(("ByIndex %s: %s%s"):format(f, tostring(n), e and (" FEHLER " .. e) or ""))
    if type(first) == "table" then
      local okF = pcall(function()
        Print(("  1. Name=%s Art=%s ID=%s Instanz=%s Typ(Tabelle)=%s"):format(S(first.name), S(first.dispelName),
          S(first.spellId), S(first.auraInstanceID), S(type(first))))
        local id = plain(first.auraInstanceID)
        if id and CUA.IsAuraFilteredOutByInstanceID then
          local okI, out = pcall(CUA.IsAuraFilteredOutByInstanceID, unit, id, "HARMFUL|RAID")
          Print("  bannbar laut Spiel (RAID-Filter): " .. (okI and S(out == false) or ("FEHLER " .. tostring(out))))
        end
      end)
      if not okF then Print("  (Werte nicht lesbar)") end
    end
  end
  if UnitAura or UnitDebuff then
    local n = 0
    for i = 1, 40 do
      local nm = try(UnitAura or UnitDebuff, unit, i, "HARMFUL")
      if nm == nil then break end
      n = n + 1
    end
    Print("UnitAura HARMFUL: " .. n)
  else
    Print("UnitAura: fehlt")
  end
  if CUA and CUA.GetAuraSlots then
    local okS, r = pcall(function() return { CUA.GetAuraSlots(unit, "HARMFUL") } end)
    Print("GetAuraSlots HARMFUL: " .. (okS and tostring(math.max(0, #r - 1)) or ("FEHLER " .. tostring(r))))
  end
  if CUA and CUA.GetUnitAuras then
    local okU, r = pcall(CUA.GetUnitAuras, unit, "HARMFUL")
    Print("GetUnitAuras HARMFUL: " .. (okU and (type(r) == "table" and tostring(#r) or S(r)) or ("FEHLER " .. tostring(r))))
  end
  local okSc, st = pcall(ScanUnit, unit)
  if okSc and type(st) == "table" then
    Print(("Ergebnis Addon: bannen=%s (%s) | Freiheit=%s"):format(tostring(st.disp ~= nil), tostring(st.disp and st.disp.kind or "-"), tostring(st.move ~= nil)))
  else
    Print("Ergebnis Addon: FEHLER " .. tostring(st))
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
  Print("/lh liste add Name  /  /lh liste weg Name  /  /lh liste  – eigene Bewegungs-Debuffs (Name oder Zauber-ID)")
  Print("/lh liste export  /  /lh liste import  – Liste teilen (eine Zeile zum Kopieren)")
  Print("/lh debuffs  – zeigt, was auf dir erkannt wird (Fehlersuche)")
  Print("/lh container  – zeigt, ob die Warnzeilen für den Kampf bereit sind (Fehlersuche)")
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
    if sub == "export" then
      ShowListExport()
    elseif sub == "import" then
      if name ~= "" then ListImport(name) else ShowListImport() end
    elseif sub == "add" or sub == "neu" then
      AddCustom(name)
    elseif sub == "weg" or sub == "del" or sub == "remove" then
      RemoveCustom(name)
      Print((IS_DE and "Entfernt: " or "Removed: ") .. name)
    else
      local list = LaeuternHelferDB.custom
      Print(#list > 0 and CustomListText(list) or T.EMPTYLIST)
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
      local ic = plain(a.icon)
      Print(("%d: %s | Art=%s | ID=%s | Symbol=%s | Bewegung=%s"):format(i, tostring(n or "geheim"), tostring(t or "-"),
        tostring(plain(a.spellId) or "geheim"), tostring(ic or "geheim"), tostring(mv and true or false)))
    end
    if not any then Print(IS_DE and "Keine Debuffs auf dir." or "No debuffs on you.") end
    Print("Im Kampf: " .. tostring(InCombatLockdown() and true or false))
    local lc = LossOfControlMove()
    Print("Kontrollverlust (Wurzel/Verlangsamung): " .. tostring(lc and (lc.name or "ja") or "nein"))
    Print("Bannzauber: " .. tostring(cache.disp) .. " | Segen der Freiheit gelernt: " .. tostring(cache.freedom))
    -- NEU 1.2.2: genaue Diagnose, welche Schnittstelle im Kampf noch Debuffs liefert
    local ok, err = pcall(DebugAuras, (arg ~= "" and arg) or "player")
    if not ok then Print("|cffff5555Diagnose-Fehler: " .. tostring(err) .. "|r") end
  elseif cmd == "container" then
    -- NEU 1.2.9: Stand der Kampf-Warnzeilen
    Print("Version " .. VERSION .. " | Im Kampf: " .. tostring(InCombatLockdown() and true or false))
    Print(ns.Warn.Status())
    Print(ns.BannTon.Status())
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
  "PLAYER_LEVEL_UP", "UNIT_CONNECTION", "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE",
  "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED" }) do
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
    local unit, info = ...
    if event == "UNIT_AURA" then pcall(NoteAuraUpdate, unit, info) end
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
  if event == "UNIT_SPELLCAST_SENT" or event == "UNIT_SPELLCAST_SUCCEEDED" then
    local unit, a, _, id = ...
    if plain(unit) ~= "player" then return end
    if event == "UNIT_SPELLCAST_SENT" then
      self.castTarget, self.castID = plain(a), plain(id)
    elseif bar and self.castTarget and InCombatLockdown() then
      id = plain((select(3, ...)))
      if id and id == self.castID then pcall(ns.NoteOwnBless, self.castTarget, id) end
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
    if type(LaeuternHelferDB.blessFor) ~= "table" then LaeuternHelferDB.blessFor = {} end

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
      MakeIcon = MakeIcon, DrawIcon = DrawIcon, AttachAuraBox = AttachAuraBox, ScanUnit = ScanUnit, cache = cache, SPELL = SPELL, TEX = TEX,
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
      pcall(ApplyHeader)
      pcall(ApplyVisibility)
    end
    if ns.Raid.ready and ns.Raid.GetTest() then pcall(ns.Raid.SetTest, nil) end
    if resBtn then resBtn:Hide() end -- Erlösung geht im Kampf nicht
  elseif event == "PLAYER_REGEN_ENABLED" then
    -- FIX: nach dem Kampf Segen und Aura neu lesen
    for _, u in ipairs(UNITS) do dirty[u] = true end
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
    pcall(ApplyHeader) -- NEU 1.2.7: geht auch im Kampf
    MarkAllDirty()
    local ok, err = pcall(Sync)
    if not ok then ShowError("Automatik", err) end
  else
    -- Welt betreten
    MarkAllDirty()
    pcall(ApplyHeader)
    if event == "PLAYER_ENTERING_WORLD" then pcall(Sync) end
  end
end)
