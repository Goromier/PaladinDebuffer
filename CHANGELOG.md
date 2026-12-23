# Paladin Debuffer (Läutern-Helfer) – Changelog

## 1.2.11
- **Neu: Lautstärke-Regler für den Warnton** (Wunsch von Michael). Im Menü (`/lh`) unter „Warnton“ von 10 bis 100 % in 10er-Schritten. Beim Loslassen hörst du den Ton zur Probe. Der Regler gilt für alle Warntöne des Addons.
- Bei 100 % bleibt alles wie bisher. Darunter kommt beim Läutern ein eigener Ton: Das Spiel spielt diesen Ton im Kampf selbst ab und kann den Originalton dabei nicht leiser machen. Die anderen Warntöne behalten ihren Klang und werden nur leiser.
- Änderst du den Regler im Kampf, gilt der neue Wert für das Läutern erst nach dem Kampf.

## 1.2.10
- **Behoben: Kein Warnton beim Läutern im Kampf** (gemeldet von Michael). Die Warnzeile war da, der Ton blieb stumm. Ursache: Der Ton hing an einem Skript auf der Anzeige des Spiels, und solche Skripte lehnt WoW Forever ab. Jetzt nutzt das Addon den Weg, den das Spiel dafür vorsieht: Es meldet schon vor dem Kampf an, bei welchen Debuffs der Ton kommen soll, und das Spiel spielt ihn dann selbst, höchstens alle 3 Sekunden je Debuff und Person.
- Angemeldet werden die Gifte, Krankheiten und Magie-Debuffs aus den Spieldaten und alle, die das Addon selbst schon gesehen hat. Fehlt einer in den Spieldaten, erscheint nur die Warnzeile ohne Ton.
- Der Ton gilt für dich und deine Gruppe, im Schlachtzug für deine eigene Gruppe. Kommt jemand erst mitten im Kampf dazu, gibt es für diese Person bis zum Kampfende keinen Ton.
- **Behoben: Alle Segen-Symbole leuchteten mitten im Kampf auf, obwohl die Segen aktiv waren** (gemeldet von Michael). Das Addon hielt „keine Buffs lesbar“ für „kein Segen da“, wenn das Spiel die Buffs schon kurz vor dem Kampf verschwieg oder jemand zu weit weg war. Jetzt zählt „fehlt“ nur, wenn die Buffs gerade wirklich lesbar sind. Sonst bleibt der letzte sichere Stand stehen.
- Erneuerst du einen Segen im Kampf, merkt sich das Addon das und meldet ihn nicht mehr als abgelaufen.
- `/lh container` zeigt jetzt, wie viele Töne angemeldet sind.

## 1.2.9
- **Neu: Bann-Warnung im Kampf für alle Debuffs** (wie im Paladin Healer seit 1.4.13). Bisher kamen die große Warnung „LÄUTERN: Name“ und der Warnton im Kampf nur bei Debuffs, die das Addon schon außerhalb des Kampfes gesehen hatte. WoW Forever verschweigt dem Addon im Kampf fast alle anderen.
- Jetzt zeigt das Spiel die Warnzeile selbst: Text und Debuff-Symbol (Rahmen in der Farbe der Art) erscheinen, sobald ein bannbarer Debuff auf dir oder deiner Gruppe liegt, im Schlachtzug auf deiner eigenen Gruppe. Kennt das Addon den Debuff selbst, bleibt die normale Warnzeile, nichts doppelt.
- Warnton auch für diese Zeilen, höchstens alle 3 Sekunden.
- Es gelten die Schalter für Warnung, Warnton, Gift/Krankheit/Magie sowie „Mich selbst anzeigen“ und „Gruppenmitglieder anzeigen“.
- Neu: `/lh container` zeigt, ob die Kampf-Warnzeilen bereit sind und wie oft das Spiel eine gezeigt hat.
- Grenze: Zusätze wie „(zu weit)“ oder „(Abklingzeit)“ und rote Boss-Debuffs gibt es bei diesen Zeilen nicht, weil das Addon den Debuff dabei nicht kennt. Für andere Schlachtzuggruppen kommt die Warnung im Kampf weiterhin nur bei bekannten Debuffs; das Läutern-Symbol zeigt sie aber an.

## 1.2.8
- **Neu: Tooltip zeigt, was gebannt wird** (Vorschlag von Michael). Fährt man mit der Maus über das Läutern-Symbol (Läutern bzw. Reinigung des Glaubens), steht im Tooltip jetzt:
  - der Zauber, der gewirkt wird,
  - „Zu bannen:“ mit der Art in Farbe – Gift (grün), Krankheit (braun) oder Magie (blau),
  - der Name des Debuffs,
  - das Ziel (in Klassenfarbe),
  - „+1 weiterer bannbarer Debuff“, wenn mehr als einer drauf ist.
- Im Kampf, wenn WoW Forever dem Addon den Debuff verschweigt und nur der Aura-Container ihn zeigt, fragt der Tooltip das Spiel direkt nach dem ersten bannbaren Debuff und zeigt dessen Spiel-Tooltip (Name, Beschreibung, Art oben rechts).
- Ein offener Tooltip aktualisiert sich, wenn sich der Debuff ändert.
- Gilt für Gruppenanzeige und Raid-Kacheln. Abschaltbar wie bisher über die Tooltip-Option im Menü.

## 1.2.7
- **Neu: Kopfleiste ohne Gruppe ausblenden** (Wunsch aus einer CurseForge-Rezension). Bist du in keiner Gruppe, verschwinden der blaue Verschiebe-Balken und die Spaltenköpfe (Läutern / Freiheit / Segen). Deine eigene Zeile bleibt sichtbar. Sobald du einer Gruppe beitrittst, ist die Leiste wieder da, auch mitten im Kampf.
- Standardmäßig an, abschaltbar im Menü unter „Anzeige“ („Kopfleiste ausblenden, wenn ich in keiner Gruppe bin“).
- Ohne Gruppe verschieben: `/lh test` zeigt die Leiste vorübergehend wieder an.

## 1.2.6
- **Behoben: Bannbare Debuffs im Kampf.** WoW Forever lässt Addons im Kampf keine Debuffs mehr lesen („Auras cannot be accessed when secret“), auch nicht über die Kennnummern. Der Fix aus 1.2.5 konnte darum im Kampf nicht greifen. Jetzt zeigt das Spiel die bannbaren Debuffs selbst an: Auf jedem Läutern-Symbol (Gruppe und Raid) liegt ein Aura-Container des Spiels mit Debuff-Symbol, Restzeit und farbigem Rahmen je Art (Gift grün, Krankheit braun, Magie blau). Ein Klick bannt wie gewohnt.
- Zusätzlich merkt sich das Addon jeden bannbaren Debuff, den es außerhalb des Kampfes gesehen hat, und fragt im Kampf gezielt nach seinem Namen. Bei diesen Debuffs kommen auch Warnung und Warnton im Kampf.
- Bewegungs-Debuffs (Segen der Freiheit): Die Abfrage nach Namen läuft jetzt auch im Kampf.

## 1.2.5
- **Behoben: Krankheiten (und andere bannbare Debuffs) bei Gruppenmitgliedern im Kampf wurden nicht angezeigt.** Liefert das Spiel im Kampf über die normale Abfrage nichts, fragt das Addon jetzt zusätzlich die Liste der bannbaren Debuffs über ihre Kennnummern ab. Diese Liste hält WoW Forever nicht geheim.

## 1.2.4
- **Neu fest eingebaut** (gemeldet von Spielern): Blutblütengift (Zauber-ID 14110, Gift) und Wucherwurzeln der Blutblütenfalle (Zauber-ID 11922, Magie, bewegungsunfähig) aus Un'Goro. Beide werden über ihre ID auch dann richtig eingeordnet, wenn das Spiel die Art nicht meldet.

## 1.2.3
- **Behoben: Segen und Aura im Kampf.** WoW Forever liefert Buffs im (Boss-)Kampf oft nicht oder nur teilweise. Statt „fehlt“ bleibt jetzt der letzte bekannte Stand stehen (Segen bis zur gemerkten Restzeit), nach dem Kampf wird neu gelesen.
- **Symbol-Gedächtnis:** Einmal erkannte Debuffs werden zusätzlich an ihrem Symbol wiedererkannt, wenn das Spiel im Kampf Name und ID geheim hält.
- **Behoben:** Die englischen Spaltenköpfe (Purify / Freedom / Blessing) überlappen nicht mehr.
- `/lh debuffs` zeigt jetzt auch Symbol und Kampfstatus.

## 1.2.2
- **Neu: Segen-Anzeige** (wie im Paladin Healer, nur Gruppe). Neue Spalte „Segen“: leuchtet, wenn der passende Segen fehlt oder in unter einer Minute ausläuft. Linksklick wirkt ihn, Umschalt+Linksklick den großen Segen, Rechtsklick wählt einen anderen. Gemerkt wird pro Spieler der zuletzt von dir gewirkte Segen, sonst einer nach Klasse.
- **Neu: Aura-Anzeige neben deinem Namen.** Zeigt deine aktive Paladin-Aura und leuchtet, wenn keine aktiv ist (z. B. nach dem Wiederbeleben). Linksklick wirkt die gewählte Aura, Rechtsklick wählt eine andere. Ist die Aura schon an, passiert beim Klick nichts, damit sie nicht versehentlich ausgeht.
- Beides abschaltbar im Menü unter „Segen & Aura“.
- **Bessere Erkennung von Fesseln und Verlangsamungen:** neue Erkennungswörter auf Deutsch und Englisch (z. B. „eingefroren“, „festgehalten“, „frozen in place“, „ensnared“). „Verlangsamt“/„slowed“ zählt nur, wenn es nicht um Angriffs- oder Zaubertempo geht – Donnerknall & Co. bekommen kein Freiheit-Symbol mehr.
- **Erkannte Debuffs bleiben erkannt:** Das Addon merkt sich jeden Debuff über seine Kennnummer. Hält WoW Forever Name oder Art danach geheim (z. B. im Kampf), bleibt die Anzeige trotzdem bestehen.
- **Eigene Liste mit Zauber-IDs:** `/lh liste add 12345` funktioniert jetzt auch mit IDs – unabhängig von der Spielsprache. Die Liste zeigt den Namen aus dem Spiel dazu.
- **Boss-Debuffs zuerst:** In der großen Warnung stehen Debuffs von Bossen ganz oben und in Rot.
- **Proc-Leuchtrahmen:** Symbole, die du jetzt bannen kannst, leuchten wie Zauber-Procs auf der Aktionsleiste (abschaltbar).
- **Warnton je Art:** eigener Ton für Bannen, Freiheit (abschaltbar).
- **Zuverlässigere Reichweite:** Verrät das Spiel die Zauber-Reichweite nicht, wird die Gruppen-Reichweite gefragt.
- **Liste teilen:** `/lh liste export` zeigt die eigene Liste als eine Zeile zum Kopieren, `/lh liste import` fügt so eine Zeile ein – auch als Knöpfe im Menü.
- **Debuff-Änderungen direkt auswerten:** Neue Debuffs werden schon beim Auftauchen eingeordnet und gemerkt (Idee aus WeakAuras).
- **Neu fest eingebaut:** „Fest Frieren“ (gemeldet im Discord-Kanal #debuff-liste).
- Fenster „Was ist neu“ mit Hinweis auf geheime Debuff-Werte, `/lh liste add Name` und den Discord-Kanal #debuff-liste.
- `/lh debuffs` zeigt jetzt eine ausführliche Diagnose: Kampfstatus, welche Schnittstelle des Spiels wie viele Debuffs liefert und welche Werte geheim sind.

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
