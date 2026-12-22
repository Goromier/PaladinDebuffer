#!/usr/bin/env python3
"""Erzeugt BannDaten.lua: Zauber-IDs aller Gift-, Krankheits- und Magie-Debuffs.

Quelle sind die Spieltabellen von WoW Forever (als CSV, z. B. von wago.tools):
  https://wago.tools/db2/<Tabelle>/csv?build=<Version>
  Tabellen: SpellCategories, SpellEffect

Aufruf:  python3 tools/build-banndaten.py <Ordner mit CSV> <Version> <Ziel.lua> [weitere Ziele]

Bei Magie kommen nur Zauber hinein, die eindeutig Debuffs sind. Unklare
bleiben draussen, sonst gaebe es Fehlalarme bei Buffs (z. B. Grosse Segen).
"""
import collections
import csv
import os
import sys

ARTEN = {1: "Magic", 3: "Disease", 4: "Poison"}      # SpellCategories.DispelType
AURA = {6, 27, 35, 65, 119, 128, 129, 143, 174, 202}  # Effekte, die eine Aura auflegen
AURA_FREUND, AURA_FEIND = {35, 65, 128}, {129}
ZIEL_FEIND = {6, 15, 16, 24, 28, 54, 77, 104, 108, *range(110, 118), 122, 128}
ZIEL_FREUND = {1, 5, 20, 21, 27, 30, 31, 33, 35, 37, 45, 56, 57, 61, 64, 94}
# Schaden/Zeit, Verwirrung, Bezauberung, Furcht, Betaeubung, Wurzeln, Stille, Verlangsamung ...
SCHAEDLICH = {3, 5, 6, 7, 12, 26, 27, 33, 53, 60, 64, 89, 95, 162}


def ist_debuff(effekte):
    feind = freund = schaedlich = False
    for e in effekte:
        art = int(e["Effect"])
        if art not in AURA:
            continue
        ziele = {int(e["ImplicitTarget_0"]), int(e["ImplicitTarget_1"])}
        feind |= art in AURA_FEIND or bool(ziele & ZIEL_FEIND)
        freund |= art in AURA_FREUND or bool(ziele & ZIEL_FREUND)
        schaedlich |= int(e["EffectAura"]) in SCHAEDLICH
    return (feind and not freund) or schaedlich


def hat_aura(effekte):
    """Gifte und Krankheiten sind immer schlecht. Nur reine Ausloeser auf einen
    selbst (Aura 42, z. B. Dragonbreath Chili) zaehlen nicht."""
    return any(int(e["Effect"]) in AURA and not (e["EffectAura"] == "42" and e["ImplicitTarget_0"] == "1")
               for e in effekte)


def main():
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    ordner, version, ziele = sys.argv[1], sys.argv[2], sys.argv[3:]

    def zeilen(name):
        with open(os.path.join(ordner, name + ".csv"), encoding="utf-8", newline="") as f:
            yield from csv.DictReader(f)

    effekte = collections.defaultdict(list)
    for z in zeilen("SpellEffect"):
        if z["DifficultyID"] == "0":
            effekte[int(z["SpellID"])].append(z)
    listen = {a: set() for a in ARTEN.values()}
    for z in zeilen("SpellCategories"):
        art = ARTEN.get(int(z["DispelType"]))
        sid = int(z["SpellID"])
        if not art or z["DifficultyID"] != "0":
            continue
        if ist_debuff(effekte[sid]) or (art != "Magic" and hat_aura(effekte[sid])):
            listen[art].add(sid)

    out = ["-- Zauber-IDs der bannbaren Debuffs fuer den Warnton (siehe Bannton.lua).",
           "-- Erzeugt mit tools/build-banndaten.py aus den Spieltabellen %s." % version,
           "-- Nicht von Hand aendern.",
           "local ADDON, ns = ...", "", "ns.BannIDs = {"]
    for art in ("Poison", "Disease", "Magic"):
        ids = sorted(listen[art])
        out.append("  %s = { -- %d" % (art, len(ids)))
        for i in range(0, len(ids), 16):
            out.append("    " + ", ".join(map(str, ids[i:i + 16])) + ",")
        out.append("  },")
        print(art, len(ids))
    out.append("}")
    for z in ziele:
        with open(z, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
