<img src="docs/icon.png" width="128" alt="BackupVerify-Symbol">

# BackupVerify

**Check your backups for Time Machine.** Merk es, bevor das Backup fehlt.

BackupVerify ist eine kleine Mac-App, die auf **Time Machine** aufpasst. Sie zeigt, wie alt das letzte Backup ist, und prüft stichprobenartig, ob sich Dateien daraus lesen lassen. Von deinen Dateien verlässt nichts den Mac. Ein Lernprojekt.

*English: BackupVerify is a small Mac app that checks your Time Machine backups. The interface is available in English and German.*

**Erklärvideo (Deutsch)**

https://github.com/user-attachments/assets/8e4531aa-8d1e-4abd-933e-5c134ddcc73a

**Explainer video (English)**

https://github.com/user-attachments/assets/8d1bb6dd-c850-455c-9d56-f59215cf5f8c

Beide auch auf der [Video-Seite](https://jolo2000.github.io/backup-verify/).

![Ergebnis eines Tests, mit Beispieldaten](docs/ergebnis.png)

## Download

**[BackupVerify-0.1.dmg herunterladen](https://github.com/jolo2000/backup-verify/releases/latest/download/BackupVerify-0.1.dmg)** (macOS 14 oder neuer, Apple Silicon und Intel)

1. DMG öffnen und BackupVerify in den Ordner **Programme** ziehen.
2. App starten. macOS blockiert sie zunächst, weil sie **nicht von Apple notarisiert** ist.
3. Systemeinstellungen → Datenschutz & Sicherheit, dort bei BackupVerify auf **Dennoch öffnen** klicken. (Bei macOS 14: Rechtsklick auf die App → Öffnen.)
4. Festplattenvollzugriff erteilen (siehe unten) und die App neu starten.

Nach einem Update muss der Festplattenvollzugriff eventuell neu erteilt werden.

## Funktionen

- **Status:** Backup-Ziel und Alter des letzten Backups
- **Warnung:** Warndreieck und Mitteilung, wenn das letzte Backup älter als die eingestellte Grenze ist (Standard: 3 Tage)
- **macOS 27:** Hinweis bei Zielen mit dem alten AFP-Protokoll (z. B. Time Capsule)
- **Wiederherstellung testen:** Du wählst einen Ordner. Die App sucht den neuesten Backup-Stand, liest bis zu 20 Dateien und vergleicht sie per SHA-256 mit den Originalen
- Fortschrittsanzeige und Abbrechen
- **Deutsch und Englisch**, nach Systemsprache oder frei wählbar
- **Einstellungen:** Sprache, Warngrenze, Start beim Anmelden, Startbildschirm, Fenster beim Start
- **Hilfe** in der App und ein Startbildschirm
- **Nach Updates suchen:** auf Knopfdruck oder, wenn eingeschaltet, täglich. Nur dafür fragt die App bei github.com an
- **Über-Fenster** mit Version und Lizenz

<img src="docs/settings.png" width="360" alt="Einstellungen"> <img src="docs/about.png" width="360" alt="Über-Fenster">

## Bauen und starten

Voraussetzungen: macOS 14 oder neuer und Xcode.

```bash
./scripts/make-app.sh
```

```bash
open build/BackupVerify.app
```

Beim ersten Start braucht die App **Festplattenvollzugriff**: Systemeinstellungen → Datenschutz & Sicherheit → Festplattenvollzugriff. Danach neu starten.

Ist die Menüleiste voll (Notch), blendet macOS das Symbol aus. Ein Doppelklick auf die App öffnet dann ihr Fenster.

Die App ist nicht notarisiert. Ohne Apple-Entwicklerzertifikat wird sie nur lokal signiert, dann muss man den Zugriff nach einem Neubau eventuell erneut erteilen.

Das DMG zum Weitergeben baut `./scripts/make-dmg.sh`.

## Grenzen

- Der Test ist eine **Stichprobe**, keine Garantie für das ganze Backup.
- Dateien über 50 MB, versteckte Dateien und seit dem Backup geänderte Dateien werden nicht verglichen. Durchsucht werden höchstens 5000 Dateien.
- Nur Ordner auf dem internen Laufwerk.
- Originale, die nur in iCloud liegen, werden für den Vergleich heruntergeladen.
- Über das Netzwerk kann der Test mehrere Minuten dauern.
- Das Format der Time-Machine-Einstellungen ist nicht von Apple dokumentiert.

## Zum Lernen

1. `Sources/BackupCore/BackupStatus.swift`: Einstellungen lesen, Alter bewerten
2. `Sources/BackupCore/RestoreCheck.swift`: Dateien auswählen und vergleichen
3. `Sources/BackupCore/LatestBackup.swift`: `tmutil` aufrufen, Ordner im Backup finden
4. `Tests/`: zeigt, was die Logik zusichert (`swift test`)
5. `Sources/BackupVerify/`: die Oberfläche mit SwiftUI

Video und Bilder entstehen mit `./scripts/make-video.sh` (braucht ffmpeg und Python mit Pillow; die englische Stimme zusätzlich [Kokoro](https://github.com/thewh1teagle/kokoro-onnx), siehe `scripts/video.py`).

## Ideen für später

- Test regelmäßig von allein ausführen
- Updates selbst installieren

## Lizenz

[MIT](LICENSE). Bilder und Video zeigen Beispieldaten.
