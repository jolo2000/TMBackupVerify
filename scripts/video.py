"""Setzt Bilder und Sprecherstimme zum Erklärvideo zusammen.

Aufruf: video.py ARBEITSORDNER ZIEL.mp4 [de|en]
de spricht mit der macOS-Stimme Anna, en mit Kokoro "af_heart". Für en müssen
TTS_PYTHON (Python mit kokoro-onnx und soundfile) und TTS_MODEL (Ordner mit
kokoro-v1.0.onnx und voices-v1.0.bin) gesetzt sein.
"""
import os, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

work, target = Path(sys.argv[1]), sys.argv[2]
LANG = sys.argv[3] if len(sys.argv) > 3 else "de"
W, H, BACK = 1920, 1080, (22, 26, 38)

# (Bild, Überschrift, Untertitel, Sprechertext)
SCENES = [
    ("titel", "", "", "Das ist Backup Verify. Die App sagt dir Bescheid, bevor dir ein Backup fehlt."),
    ("ok", "Alles auf einen Blick", "Ziel und Alter des letzten Backups",
     "Die App zeigt, wohin Time Machine sichert, und wie alt das letzte Backup ist."),
    ("alt", "Warnung bei alten Backups", "Älter als 3 Tage: Warndreieck und Mitteilung",
     "Time Machine kann unbemerkt stehen bleiben. Ist das letzte Backup älter als drei Tage, warnt dich die App."),
    ("afp", "Fit für macOS 27?", "Alte AFP-Ziele werden markiert",
     "Nutzt dein Ziel noch das alte A F P Protokoll, erfährst du das rechtzeitig. Ab mac O S 27 geht das nicht mehr."),
    ("laeuft", "Wiederherstellung testen", "Du wählst nur einen Ordner",
     "Und lassen sich die Dateien auch wirklich zurückholen? Wähle einen Ordner. Die App sucht den neuesten Stand und liest eine Stichprobe."),
    ("ergebnis", "Das Ergebnis", "Jede Datei wird mit dem Original verglichen. Eine Stichprobe, keine Garantie.",
     "Jede Datei wird mit dem Original verglichen. Das ist eine Stichprobe, keine Garantie für das ganze Backup."),
    ("zugriff", "Einmal einrichten", "Festplattenvollzugriff unter Datenschutz & Sicherheit",
     "Zum Lesen braucht die App einmalig den Festplattenvollzugriff. Von deinen Dateien verlässt nichts den Mac."),
    ("ende", "", "", "Backup Verify ist ein Lernprojekt, quelloffen unter der M I T Lizenz."),
]

ENGLISH = [
    ("titel", "", "", "Meet Backup Verify. It tells you before a backup goes missing."),
    ("ok", "Everything at a glance", "Destination and age of the last backup",
     "It shows where Time Machine backs up to, and how old your last backup is."),
    ("alt", "Warns about old backups", "Older than 3 days: warning triangle and notification",
     "Time Machine can stop without you noticing. If the last backup is more than three days old, you get a warning."),
    ("afp", "Ready for macOS 27?", "Old AFP destinations are flagged",
     "Still backing up over the old A F P protocol? You will know in time, because mac O S 27 drops it."),
    ("laeuft", "Test a restore", "Just pick a folder",
     "But can you really get your files back? Pick a folder. The app finds the latest backup and reads a sample."),
    ("ergebnis", "The result", "Each file is compared with the original. A sample, not a guarantee.",
     "Every file is compared with the original. It is a sample, not a guarantee for the whole backup."),
    ("zugriff", "Set up once", "Full Disk Access under Privacy & Security",
     "To read your backup, the app needs Full Disk Access once. Nothing about your files ever leaves your Mac."),
    ("ende", "", "", "Backup Verify is a learning project, open source under the M I T license."),
]
if LANG == "en":
    SCENES = ENGLISH
TAGLINE, LICENSE_LINE, NOTE = (
    ("Backup checks for Time Machine", "Open source under the MIT license",
     "All data in this video is made up.") if LANG == "en" else
    ("Merk es, bevor das Backup fehlt", "Quelloffen unter der MIT-Lizenz",
     "Alle Angaben in diesem Video sind Beispieldaten."))

def font(size, bold=False):
    f = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", size)
    f.set_variation_by_name("Bold" if bold else "Regular")
    return f

def text(draw, y, value, size, bold=False, color="white"):
    draw.text((W / 2, y), value, font=font(size, bold), fill=color, anchor="mm")

def frame(name, title, caption):
    img = Image.new("RGB", (W, H), BACK)
    draw = ImageDraw.Draw(img)
    if name in ("titel", "ende"):
        icon = Image.open("docs/icon.png").convert("RGBA").resize((380, 380))
        img.paste(icon, ((W - 380) // 2, 180), icon)
        text(draw, 650, "BackupVerify", 110, True)
        if name == "titel":
            text(draw, 770, TAGLINE, 48, color=(190, 200, 215))
        else:
            text(draw, 790, LICENSE_LINE, 48)
            text(draw, 870, NOTE, 40, color=(190, 200, 215))
    else:
        shot = Image.open(work / LANG / f"{name}.png").convert("RGBA")
        scale = min(1100 / shot.width, 740 / shot.height)
        shot = shot.resize((int(shot.width * scale), int(shot.height * scale)), Image.LANCZOS)
        img.paste(shot, ((W - shot.width) // 2, 170 + (740 - shot.height) // 2), shot)
        text(draw, 90, title, 68, True)
        text(draw, 990, caption, 40, color=(190, 200, 215))
    path = work / f"frame-{name}.png"
    img.save(path)
    return path

def run(*args):
    subprocess.run([str(a) for a in args], check=True)

parts = []
for name, title, caption, speech in SCENES:
    picture, audio, part = frame(name, title, caption), work / f"{name}.aiff", work / f"{name}.mp4"
    if LANG == "en":
        audio, textfile, models = work / f"{name}.wav", work / f"{name}.txt", Path(os.environ["TTS_MODEL"])
        textfile.write_text(speech)
        run(os.environ["TTS_PYTHON"], "-I", "scripts/speak.py", models / "kokoro-v1.0.onnx",
            models / "voices-v1.0.bin", "af_heart", audio, textfile)
    else:
        run("say", "-v", "Anna", "-o", audio, speech)
    # apad plus -shortest: kurze Pause nach jedem Satz
    length = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                            "-of", "csv=p=0", str(audio)])) + 0.9
    run("ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", "30", "-i", picture, "-i", audio,
        "-af", "apad", "-t", f"{length:.2f}", "-c:v", "libx264", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-ar", "48000", "-ac", "2", part)
    parts.append(part)

(work / "list.txt").write_text("".join(f"file '{p}'\n" for p in parts))
run("ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", work / "list.txt",
    "-c", "copy", "-movflags", "+faststart", target)
