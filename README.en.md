# Kesit

[Türkçe](README.md)

Combine PDF files, split out pages, put them in a new order, rotate or delete them. Your files never leave your device.

<!-- Screenshot: to be added from the real app after the first release -->

**Free · No ads · No account · No data collection**

## Download

Get the latest version from the [Releases](https://github.com/nosub-apps/kesit/releases/latest) page.

| Your device | File to download |
|---|---|
| Windows | `kesit-VERSION-windows-x64.zip` |
| macOS | `kesit-VERSION-macos.zip` |
| Linux | `kesit-VERSION-linux-x64.tar.gz` |
| Android | `kesit-VERSION-android.apk` |

## Installation

### Windows

1. Download the zip file, right-click it and choose **Extract All**.
2. Double-click `kesit.exe` in the extracted folder.
3. If you see "Windows protected your PC", click **More info**, then **Run anyway**.

### macOS

1. Download the zip file and double-click it to get `Kesit.app`.
2. Drag `Kesit.app` into your **Applications** folder.
3. If macOS says the app can't be opened, go to **System Settings → Privacy & Security** and click **Open Anyway** next to Kesit at the bottom.

### Linux

1. Download the `tar.gz` file, right-click it in your file manager and choose **Extract Here**.
2. Double-click `kesit` in the extracted folder.

### Android

1. Download the `apk` file on your phone and tap it.
2. If you're asked to allow installs from unknown sources, allow it for the app you opened the file with (your browser, for example).
3. Tap **Install**.

### Why do I see a warning?

Windows and macOS warn about apps that aren't signed with a paid developer certificate. Kesit is a free project and doesn't buy one, so the warning doesn't mean the file is harmful. Android asks for permission for every app installed outside the Play Store.

To check that your download hasn't been altered, compare it with `SHA256SUMS.txt` on the Releases page:

- Windows: open PowerShell in the download folder and run `Get-FileHash file-name`.
- macOS and Linux: open Terminal and run `shasum -a 256 file-name`.

The long code it prints should match the one in the list.

## How to use it

1. Click **Add PDF** and pick one or more files. Each file gets its own heading; click a heading to show or hide a long file's pages.
2. Click pages to select them. Shift-click selects everything in between. **Select → Select by page number** lets you type something like "1-10, 15".
3. **Rotate**, **Move** (to the beginning, to the end, or before a given page) or **Delete** the selected pages. Use the arrows on a file's heading to move the whole file up or down.
4. Double-click, long-press or use the magnifier icon to read a page up close.
5. With nothing selected, **Combine all into one PDF**. With pages selected, **Save … pages as a new PDF**.

Saving always creates a new file. Your original files are left untouched.

## Privacy

- Data collected: none.
- Internet: not used. The Android version doesn't even ask for internet access.
- Where your settings live: only on your device.

## Troubleshooting

| Problem | What to do |
|---|---|
| "Password-protected" error | Kesit doesn't open encrypted PDFs. Remove the password in the app that created the file, then add it again. |
| "Couldn't be opened" error | The file may be damaged. Check whether another PDF viewer can open it. |
| "Larger than 300 MB" error | Files this big can run phones out of memory, so Kesit turns them down. |

Not listed? [Open an issue](https://github.com/nosub-apps/kesit/issues/new/choose).

## Built with

| Technology | Why we chose it |
|---|---|
| Flutter 3.50 | One codebase builds the Windows, macOS, Linux and Android packages |
| shared_preferences | Keeps your language and theme choice on your device only |
| pdfrx (PDFium) | Opens, combines and rotates PDFs on the device |
| file_picker | Uses the system's open and save dialogs |

## Building from source

You need [Flutter 3.50.3](https://docs.flutter.dev/get-started/install). Android builds also need JDK 17 and the Android SDK; Linux builds need `libgtk-3-dev` and `ninja-build`.

```bash
flutter pub get
./scripts/check_translations.sh
flutter test
flutter run
```

To build a package: `flutter build linux` (or `windows`, `macos`, `apk`).

### Publishing a release

Start a release from **Actions → Surum → Run workflow** and enter the version number. The result is a draft release. Signing the APK needs four secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. If the signing key is lost, no update can ever be published for the app, so keep a backup somewhere safe.

## Contributing

[Contributing guide](https://github.com/nosub-apps/.github/blob/main/CONTRIBUTING.en.md)

## License

[GPLv3](LICENSE)
