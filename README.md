<img src="docs/icon.png" width="128" alt="TMBackupVerify icon">

# TMBackupVerify

**Check your backups for Time Machine.** Know before your backup is missing.

TMBackupVerify is a small Mac app that keeps an eye on **Time Machine**. It shows how old your last backup is and tests with a sample whether files can be read back from it. Nothing about your files ever leaves your Mac. A learning project.

**Explainer video** (under a minute)

https://github.com/user-attachments/assets/99289246-45be-43a2-97b0-57faeccd86f9

Also on the [video page](https://jolo2000.github.io/TimemachineTMBackupVerify/).

![Test result, example data](docs/result.png)

## Download

**[Download TMBackupVerify-0.1.dmg](https://github.com/jolo2000/TimemachineTMBackupVerify/releases/latest/download/TMBackupVerify-0.1.dmg)** (macOS 14 or later, Apple Silicon and Intel)

1. Open the DMG and drag TMBackupVerify into **Applications**.
2. Start the app. macOS blocks it at first because it is **not notarized by Apple**.
3. Go to System Settings → Privacy & Security and click **Open Anyway** next to TMBackupVerify. (On macOS 14: right-click the app → Open.)
4. Grant Full Disk Access (see below) and restart the app.

After an update you may have to grant Full Disk Access again.

## Features

- **Status:** backup destination and age of the last backup
- **Warning:** warning triangle and notification when the last backup is older than the limit you set (default: 3 days)
- **macOS 27:** a note for destinations that use the old AFP protocol (e.g. Time Capsule)
- **Test a restore:** you pick a folder. The app finds the latest backup, reads up to 20 files and compares them with the originals by SHA-256
- Progress display and cancel
- **English and German:** English is the default, German or the system language can be chosen in the settings
- **Settings:** language, warning limit, start at login, splash screen, window at launch
- Built-in **help** and a splash screen
- **Check for updates:** on demand or, if enabled, daily. Only for this does the app contact github.com
- **About window** with version and license

<img src="docs/settings.png" width="360" alt="Settings"> <img src="docs/about.png" width="360" alt="About window">

## Building

Requirements: macOS 14 or later and Xcode.

```bash
./scripts/make-app.sh
```

```bash
open build/TMBackupVerify.app
```

On first launch the app needs **Full Disk Access**: System Settings → Privacy & Security → Full Disk Access. Restart it afterwards.

If the menu bar is full (notch), macOS hides the icon. Opening the app again shows its window.

The app is not notarized. Without an Apple developer certificate it is only signed locally, and you may have to grant access again after a rebuild.

`./scripts/make-dmg.sh` builds the DMG for distribution.

## Limitations

- The test is a **sample**, not a guarantee for the whole backup.
- Files over 50 MB, hidden files and files changed since the backup are not compared. At most 5000 files are searched.
- Only folders on the internal drive.
- Originals that exist only in iCloud are downloaded for the comparison.
- Over a network the test can take several minutes.
- Apple does not document the format of the Time Machine preferences.

## For learning

1. `Sources/BackupCore/BackupStatus.swift`: read the preferences, rate the age
2. `Sources/BackupCore/RestoreCheck.swift`: choose and compare files
3. `Sources/BackupCore/LatestBackup.swift`: call `tmutil`, find the folder in the backup
4. `Tests/`: shows what the logic guarantees (`swift test`)
5. `Sources/TMBackupVerify/`: the SwiftUI interface

`./scripts/make-video.sh` creates the images and the video (needs ffmpeg and Python with Pillow; the video also needs [Kokoro](https://github.com/thewh1teagle/kokoro-onnx), see `scripts/video.py`).

## Ideas for later

- Run the test regularly by itself
- Install updates by itself

## License

[MIT](LICENSE). Images and video show example data.

Time Machine is a trademark of Apple Inc. This project is not affiliated with Apple.
