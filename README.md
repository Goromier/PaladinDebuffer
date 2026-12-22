# Paladin Debuffer (Läutern-Helfer) – Bannen per Klick für Paladine in WoW: Forever

[![Discord](https://img.shields.io/badge/Discord-Forever--Addons-5865F2?logo=discord&logoColor=white)](https://discord.gg/uEaAeNwx8R)
[![CurseForge](https://img.shields.io/badge/CurseForge-Paladin%20Debuffer-F16436?logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/paladin-debuffer)

> 💬 **Hilfe, Bugs & Ideen:** Komm auf unseren Discord-Server **[Forever-Addons](https://discord.gg/uEaAeNwx8R)**. Im Spiel zeigt `/lh discord` den Link an.

Zeigt dir sofort, wenn du oder deine Gruppe **Gift**, eine **Krankheit** (mit Reinigung des Glaubens auch **Magie**) oder eine **Bewegungseinschränkung** habt – und ein Klick auf das Symbol wirkt **Läutern / Reinigung des Glaubens** bzw. **Segen der Freiheit** direkt auf die richtige Person. Ohne Zielwechsel, ohne Makros. Im Spiel heißt das Addon **Läutern-Helfer** (englischer Client: *Purify Helper*).

---

## Funktionen

- **Für dich und bis zu 4 Gruppenmitglieder:** eine Zeile pro Person mit Läutern- und Freiheit-Symbol
- **Klick aufs Symbol** wirkt den passenden Zauber auf diese Person; Rechtsklick auf das Läutern-Symbol wirkt Segen der Freiheit, Klick auf den Namen wählt die Person als Ziel
- **Große Warnung in der Bildschirmmitte** mit Warnton, sobald etwas zu bannen ist – grünes Blinken am Symbol
- **Farbige Rahmen** je Debuff-Art (Gift, Krankheit, Magie, Bewegung)
- **Hinweise** bei zu großer Entfernung (rot), Abklingzeit (gelb) und zu wenig Mana (bläulich)
- **Bewegungs-Debuffs:** eingebaute Liste mit über 30 Effekten, Erkennung über den Tooltip-Text und – für dich selbst – über die Kontrollverlust-Anzeige des Spiels; eigene Einträge per `/lh liste add Name`
- **Ohne Gruppe aufgeräumt:** Bist du in keiner Gruppe, werden Verschiebe-Balken und Spaltenköpfe ausgeblendet (abschaltbar im Menü unter „Anzeige“)
- **Testmodus** mit Beispiel-Debuffs zum Platzieren und Ausprobieren
- **Deutsch und Englisch** – Zaubernamen passen sich automatisch der Spielsprache an

## Installation

**CurseForge-App (empfohlen):** nach „Paladin Debuffer“ suchen, Spielversion *WoW Forever* wählen, installieren.

**Von Hand:**
1. Den Ordner **`LaeuternHelfer`** aus diesem Repository (oder aus der Zip-Datei von CurseForge) nach
   `World of Warcraft\_forever_\Interface\AddOns\` kopieren.
   Wichtig: Der Ordner muss genau `LaeuternHelfer` heißen – also nicht den ganzen Repository-Ordner kopieren.
2. In der Charakterauswahl unter **AddOns** „Läutern-Helfer“ aktivieren.
3. Mit einem Paladin einloggen, `/lh test` eingeben, die Anzeige an die gewünschte Stelle ziehen und mit `/lh sperren` festmachen.

Für andere Klassen bleibt das Addon inaktiv. Einstellungen werden pro Charakter gespeichert.

> **Tipp:** Wer [Paladin Healer](https://github.com/Goromier/PaladinHealer) nutzt, braucht Paladin Debuffer nicht – das Läutern-Modul ist dort schon eingebaut. Beide gleichzeitig zeigen Warnungen doppelt.

## Befehle

| Befehl | Wirkung |
|---|---|
| `/lh` (oder `/laeutern`) | Menü öffnen/schließen |
| `/lh test` | Testmodus an/aus |
| `/lh sperren` / `/lh entsperren` | Fenster festmachen / verschiebbar machen (`lock` / `unlock`) |
| `/lh groesse 1.3` | Größe ändern (0.5 bis 2) (`scale`) |
| `/lh liste add Name` / `/lh liste weg Name` / `/lh liste` | Eigene Bewegungs-Debuffs verwalten |
| `/lh debuffs` | Zeigt, was auf dir erkannt wird (Fehlersuche) |
| `/lh container` | Zeigt, ob die Warnzeilen für den Kampf bereit sind (Fehlersuche) |
| `/lh reset` | Fensterpositionen zurücksetzen |
| `/lh discord` | Link zu unserem Discord-Server |
| `/lh hilfe` | Alle Befehle im Chat (`help`) |

## Fehler melden

Bitte im Forum **#bug-reports** auf unserem [Discord](https://discord.gg/uEaAeNwx8R) – mit der Fehlermeldung (rot unter der Anzeige) und der Ausgabe von `/lh debuffs`.

---

## English

Shows when you or your party have Poison, Disease (Magic with Cleanse) or a movement impairing effect. Click the icon to cast Purify/Cleanse or Blessing of Freedom on that player – no target switching, no macros. Type `/lh` in game. Copy the **`LaeuternHelfer`** folder into `Interface\AddOns`. Help, bugs & ideas: **[Discord](https://discord.gg/uEaAeNwx8R)** (`/lh discord`).

## Projekt

| Datei | Inhalt |
|---|---|
| `LaeuternHelfer/LaeuternHelfer.toc` | Addon-Beschreibung für WoW |
| `LaeuternHelfer/LaeuternHelfer.lua` | Das komplette Addon |
| `CHANGELOG.md` | Änderungen je Version |

Autor: Goromier · Lizenz: MIT (siehe `LICENSE`)

Weitere Addons von uns: [BeuteBuch](https://github.com/Goromier/BeuteBuch) · [Paladin Healer](https://github.com/Goromier/PaladinHealer) · [Paladin Seals](https://github.com/Goromier/PaladinSeals) (Siegel-Helfer)
