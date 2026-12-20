# Kesit

[Türkçe](README.md)

Combine PDF files, split out pages, put them in a new order, rotate or delete them. Your files never leave your device.

<img src="docs/images/kesit-en-dark.png" alt="A 10-page appendix added after a 500-page report, with three appendix pages selected, dark theme" width="72%"> <img src="docs/images/kesit-en-narrow.png" alt="The same view in a narrow window" width="24%">

**Free · No ads · No account · No data collection**

## Download

Get the latest version from the [Releases](https://github.com/nosub-apps/kesit/releases/latest) page.

| Your device | File to download |
|---|---|
| Windows | `kesit-VERSION-windows-x64-setup.exe` |
| macOS | `kesit-VERSION-macos.dmg` |
| Linux | `kesit-VERSION-linux-x86_64.AppImage` |
| Android | `kesit-VERSION-android-arm64-v8a.apk` |

On Android, that file works on almost every phone made in recent years. If the installer says the app isn't compatible with your phone, get the larger `kesit-VERSION-android.apk` instead; it runs on any phone.

Prefer not to install anything? There's also a `windows-x64.zip` for Windows and a `linux-x64.tar.gz` for Linux: extract it and run `kesit` inside.

## Installation

### Windows

1. Download the `setup.exe` file and double-click it.
2. If you see "Windows protected your PC", click **More info**, then **Run anyway**.
3. Kesit installs for your account only, so no administrator password is needed. Click through with **Next** and finish with **Finish**. You'll find Kesit in the Start menu.

To remove it, open **Settings → Apps → Installed apps**, find Kesit and click **Uninstall**.

### macOS

1. Download the `dmg` file and double-click it. A window opens showing Kesit next to your Applications folder.
2. Drag Kesit onto the Applications folder.
3. If macOS says the app can't be opened, go to **System Settings → Privacy & Security** and click **Open Anyway** next to Kesit at the bottom.

### Linux

1. Download the `AppImage` file.
2. Right-click it in your file manager, open **Properties → Permissions** and tick **Allow executing file as program**.
3. Double-click it. There's nothing to install; you can keep the file in any folder you like.

### Android

1. Download the `apk` file on your phone and tap it.
2. If you're asked to allow installs from unknown sources, allow it for the app you opened the file with (your browser, for example).
3. Tap **Install**.
4. If Play Protect says the app was blocked, open the details and tap **Install anyway**. It shows this for every app from a developer who isn't registered with Google.

### Why do I see a warning?

Windows and macOS warn about apps that aren't signed with a paid developer certificate. Kesit is a free project and doesn't buy one, so the warning doesn't mean the file is harmful. Android asks for permission for every app installed outside the Play Store.

To check that your download hasn't been altered, compare it with `SHA256SUMS.txt` on the Releases page:

- Windows: open PowerShell in the download folder and run `Get-FileHash file-name`.
- macOS and Linux: open Terminal and run `shasum -a 256 file-name`.

The long code it prints should match the one in the list.

## How to use it

1. Click **Add PDF** and pick one or more files. Each page shows which file and page it came from. The files you've added are listed by name under the hint text. Click a file's name to fold its pages into one card, and click again to spread them out. If you just want to join a few files, fold each one, drag the cards into order and save. A page from another file that you placed inside a file stays inside its card and moves with it.
2. Click pages to select them. Shift-click selects everything in between. **Select → Select by page number** lets you type something like "1-10, 15".
3. Drag the selected pages and drop them where you want (on a touchscreen, press and hold first). You can also **Rotate**, **Move** (to the beginning, to the end, or before a given page) or **Delete** the selected pages.
4. Double-click or use the magnifier icon to read a page up close. On a computer, the mouse wheel zooms in where the pointer is. While zoomed, drag the page or use the arrow keys to look around; Page Up and Page Down switch pages, and a double-click fits the page back on screen.
5. With nothing selected, **Combine all into one PDF**. With pages selected, **Save … pages as a new PDF**.

Saving always creates a new file. Your original files are left untouched.

### Updating

With **Check for new versions** on, a bar appears at the top when a new version is out.

- Android, and Windows installed with the setup program: tap **Update** and the new version downloads and installs. The first time, Android asks you to let Kesit install apps.
- macOS, Linux, and Windows run from the zip: tap **Download** to open the download page, then replace the old file with the new one.

## Privacy

- Data collected: none.
- Your PDFs: never sent anywhere; everything happens on your device.
- Where your settings live: only on your device.
- Internet: only if **Check for new versions** is on. Kesit asks you on first launch and it's off unless you say yes; change it under Settings → Updates.
  - When Kesit starts, it asks `api.github.com` which version is the latest. GitHub sees your IP address, the time, and a user agent that just says `Kesit`. No account, device or file details are sent.
  - If you tap **Update**, the new package and `SHA256SUMS.txt` are downloaded from GitHub. The package isn't installed unless it matches that list.
  - That's why the Android version asks for internet and "install apps" permissions. With checking turned off, neither is used.

## Troubleshooting

| Problem | What to do |
|---|---|
| "Password-protected" error | Kesit doesn't open encrypted PDFs. Remove the password in the app that created the file, then add it again. |
| "Couldn't be opened" error | The file may be damaged. Check whether another PDF viewer can open it. |
| The AppImage won't start on Linux | Some distributions need an extra package for AppImages. Download the `tar.gz` file instead and extract it. |
| "Larger than 300 MB" error | Files this big can run phones out of memory, so Kesit turns them down. |

Not listed? [Open an issue](https://github.com/nosub-apps/kesit/issues/new/choose).

## Built with

| Technology | Why we chose it |
|---|---|
| Flutter 3.50 | One codebase builds the Windows, macOS, Linux and Android packages |
| shared_preferences | Keeps your language and theme choice on your device only |
| pdfrx (PDFium) | Opens, combines and rotates PDFs on the device |
| file_picker | Uses the system's open and save dialogs |
| Inno Setup, appimagetool | Build the Windows installer and the Linux AppImage |

## Building from source

You need [Flutter 3.50.3](https://docs.flutter.dev/get-started/install). Android builds also need JDK 17 and the Android SDK; Linux builds need `libgtk-3-dev` and `ninja-build`.

```bash
flutter pub get
./scripts/check_translations.sh
flutter test
flutter run
```

To build a package, run `flutter build linux` (or `windows`, `macos`, `apk`), then `packaging/package.sh linux 1.2.3`. The installers land in `dist/`. Windows needs [Inno Setup 6](https://jrsoftware.org/isinfo.php); Linux needs `desktop-file-utils`.

Release steps for maintainers are in [docs/SURUM.md](docs/SURUM.md).

## Contributing

[Contributing guide](https://github.com/nosub-apps/.github/blob/main/CONTRIBUTING.en.md)

## License

[GPLv3](LICENSE)
