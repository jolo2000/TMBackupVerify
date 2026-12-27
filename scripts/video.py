"""Combines images and narration into the explainer video.

Usage: video.py WORK_DIR TARGET.mp4
The narrator is Kokoro "af_heart". TTS_PYTHON (Python with kokoro-onnx and
soundfile) and TTS_MODEL (folder with kokoro-v1.0.onnx and voices-v1.0.bin)
must be set.
"""
import os, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

work, target = Path(sys.argv[1]), sys.argv[2]
W, H, BACK = 1920, 1080, (22, 26, 38)

# (image, heading, caption, narration)
SCENES = [
    ("title", "", "", "Meet TM Backup Verify. It tells you before a backup goes missing."),
    ("ok", "Everything at a glance", "Destination and age of the last backup",
     "It shows where Time Machine backs up to, and how old your last backup is."),
    ("stale", "Warns about old backups", "Older than 3 days: warning triangle and notification",
     "Time Machine can stop without you noticing. If the last backup is more than three days old, you get a warning."),
    ("afp", "Ready for macOS 27?", "Old AFP destinations are flagged",
     "Still backing up over the old A F P protocol? You will know in time, because mac O S 27 drops it."),
    ("running", "Test a restore", "Just pick a folder",
     "But can you really get your files back? Pick a folder. The app finds the latest backup and reads a sample."),
    ("result", "The result", "Each file is compared with the original. A sample, not a guarantee.",
     "Every file is compared with the original. It is a sample, not a guarantee for the whole backup."),
    ("access", "Set up once", "Full Disk Access under Privacy & Security",
     "To read your backup, the app needs Full Disk Access once. Nothing about your files ever leaves your Mac."),
    ("end", "", "", "TM Backup Verify is a learning project, open source under the M I T license."),
]
def font(size, bold=False):
    f = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", size)
    f.set_variation_by_name("Bold" if bold else "Regular")
    return f

def text(draw, y, value, size, bold=False, color="white"):
    draw.text((W / 2, y), value, font=font(size, bold), fill=color, anchor="mm")

def frame(name, title, caption):
    img = Image.new("RGB", (W, H), BACK)
    draw = ImageDraw.Draw(img)
    if name in ("title", "end"):
        icon = Image.open("docs/icon.png").convert("RGBA").resize((380, 380))
        img.paste(icon, ((W - 380) // 2, 180), icon)
        text(draw, 650, "TMBackupVerify", 110, True)
        if name == "title":
            text(draw, 770, "Backup checks for Time Machine", 48, color=(190, 200, 215))
        else:
            text(draw, 790, "Open source under the MIT license", 48)
            text(draw, 870, "All data in this video is made up.", 40, color=(190, 200, 215))
    else:
        shot = Image.open(work / f"{name}.png").convert("RGBA")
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
    picture, part = frame(name, title, caption), work / f"{name}.mp4"
    audio, textfile, models = work / f"{name}.wav", work / f"{name}.txt", Path(os.environ["TTS_MODEL"])
    textfile.write_text(speech)
    run(os.environ["TTS_PYTHON"], "-I", "scripts/speak.py", models / "kokoro-v1.0.onnx",
        models / "voices-v1.0.bin", "af_heart", audio, textfile)
    # apad plus -t: a short pause after each sentence
    length = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                            "-of", "csv=p=0", str(audio)])) + 0.9
    run("ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", "30", "-i", picture, "-i", audio,
        "-af", "apad", "-t", f"{length:.2f}", "-c:v", "libx264", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-ar", "48000", "-ac", "2", part)
    parts.append(part)

(work / "list.txt").write_text("".join(f"file '{p}'\n" for p in parts))
run("ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", work / "list.txt",
    "-c", "copy", "-movflags", "+faststart", target)
