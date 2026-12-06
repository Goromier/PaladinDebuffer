# Paladin Debuffer (Läutern-Helfer) – Changelog

## 1.2.1
- **Neu: Fenster „Was ist neu“.** Erscheint nach einem Update beim Einloggen und zeigt die Neuerungen. „Schließen“ blendet es bis zum nächsten Login aus, „Nicht mehr anzeigen“ bis zum nächsten Update. Jederzeit wieder öffnen mit `/lh neu` (englisch `/lh new`).

## 1.2.0
- **Neu: Schlachtzug für 10, 25 und 40 Spieler.** Kompakte Raid-Ansicht nur mit Name und den beiden Symbolen (Läutern / Segen der Freiheit) – ohne Lebensbalken, gedacht für Schadens-Paladine. Jede Gruppe einzeln verschiebbar, eigene Tank-Gruppe, schaltet automatisch zwischen Gruppe und Raid um. Test mit `/lh test 10`, `25` oder `40`.
- **Neu: Klick auf Tote wirkt Erlösung.** Klick auf den Namen wählt Lebende als Ziel und belebt Tote wieder – ohne sie vorher anzuwählen (Gruppe und Raid). Abschaltbar unter „Wiederbeleben“.
- **Neu: Knopf „Nächsten Toten wiederbeleben“.** Erscheint außerhalb des Kampfes, sobald jemand tot ist, und zielt automatisch auf den Nächsten. Verschiebbar, eigene Taste unter Tastaturbelegung > Läutern-Helfer.
- **Neu: Sprache wählbar** (Automatisch / Deutsch / English) im Menü oder mit `/lh lang en`.
- Menü in zwei Spalten, englischer Name im Addon jetzt einheitlich „Paladin Debuffer“.

## 1.1.3
- **Behoben:** Gift, Krankheit und Magie wurden nicht erkannt, wenn WoW Forever die Debuff-Art auf Deutsch meldet (z. B. *Giftspucke*). Die Art wird jetzt auf Deutsch und Englisch erkannt.
- **Behoben:** Die Ersatz-Abfrage „Was kann ich bannen?“ übersieht deutsche Debuff-Arten nicht mehr und greift auch, wenn die normale Liste nichts liefert.
- Debuffs, deren Art beim ersten Lesen noch nicht erkannt wurde, werden nach 2 Sekunden erneut geprüft (vorher blieben sie bis zum Neuladen unerkannt).

## 1.1.2
- **Neu: Discord-Server.** `/lh discord` zeigt den Link zu unserem Discord (Hilfe, Bugs & Ideen) zum Kopieren an – funktioniert auch auf anderen Klassen.
- Discord-Knopf im Menü (`/lh`) und auf der Seite unter Esc → Optionen → AddOns.
- Nach einem Update erscheint einmalig ein kurzer Hinweis auf den Discord im Chat.
- Twitch-Link aus den Addon-Infos entfernt.

## 1.1.1
- Aktuelle Version auf CurseForge.

## 1.1
- Warnung erscheint sofort, auch bei Abklingzeit oder zu großer Entfernung (dann mit Hinweis).
- Bessere Erkennung: über den Tooltip-Text des Debuffs, den Bann-Filter des Spiels und die Kontrollverlust-Anzeige.
- Warnton bei neuem Debuff.
- Neuer Befehl `/lh debuffs` zur Fehlersuche.

## 1.0
- Erste Version.
