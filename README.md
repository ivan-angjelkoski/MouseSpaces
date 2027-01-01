<p align="center">
  <img src="assets/Icon.png" width="128" height="128" alt="MouseSpaces icon">
</p>

<h1 align="center">MouseSpaces</h1>
<p align="center">Switch macOS desktops with the Back and Forward buttons on your mouse.</p>

MouseSpaces is a small menu bar app written in [Blood](https://github.com/anomalyco/blood). One press moves one Space. The app consumes the side-button click so your browser stays on the same page.

| Mouse button | Shortcut sent | Default action |
| --- | --- | --- |
| Back (usually rear) | ⌃ ← | Move one Space left |
| Forward (usually front) | ⌃ → | Move one Space right |

Use **Reverse Direction** to swap the two. Left click, right click, middle click and scrolling keep their usual behavior.

## Download and install

**[Download MouseSpaces 0.1.0 for Apple silicon](https://github.com/ivan-angjelkoski/MouseSpaces/releases/download/v0.1.0/MouseSpaces-0.1.0-arm64.dmg)** · [All releases and checksums](https://github.com/ivan-angjelkoski/MouseSpaces/releases)

Requires macOS 15 or later. The DMG includes the complete app. You only need Blood and Xcode tools if you build from source.

1. Open the DMG and drag **MouseSpaces** onto **Applications**. Eject the disk image.
2. Open MouseSpaces from Applications. This build is ad hoc signed and has not been notarized by Apple. If macOS cannot verify the developer, review [Apple’s guidance](https://support.apple.com/en-us/102445). Only if you trust the download, go to **System Settings → Privacy & Security → Open Anyway** after the first launch attempt.
3. [Allow Accessibility](#allow-accessibility) and click the mouse icon in the menu bar. Enable **Launch at Login** if you want the app to start automatically.

To check the download for corruption, save the DMG and its matching `.sha256` file in the same directory. From that directory, run `shasum -a 256 -c MouseSpaces-0.1.0-arm64.dmg.sha256` and look for `OK`.

## Compatibility

- Apple silicon Mac running macOS 15 or later.
- Any Bluetooth, USB or wireless receiver mouse that reports standard buttons 4 and 5. The mapping applies across apps and to mice connected while MouseSpaces is running.
- At least two Spaces. Open Mission Control and click **+** to add a desktop if needed.
- Control-Left and Control-Right must already switch desktops. Test them on your keyboard first. You can enable or restore them in **System Settings → Keyboard → Keyboard Shortcuts → Mission Control**.

The two directions were tested with an R1mouse2 Bluetooth mouse. Some mice and vendor utilities send keyboard shortcuts or consumer-control commands instead of mouse clicks. If yours does, configure its side buttons as standard mouse buttons first.

## Build and run from source

### 1. Install the tools

Install the Xcode Command Line Tools if needed and wait for the installer to finish.

```sh
xcode-select --install
```

Use [Blood 0.0.25](https://github.com/anomalyco/blood/releases/tag/v0.0.25), the version used to build and test this app. If you already have it on your PATH, skip the installation below.

The following commands download the Apple silicon release, verify its SHA-256 checksum and install it in a new versioned directory. Keep the compiler and its bundled `std-store` together.

```sh
(
  set -eu
  dest="$HOME/.local/blood-0.0.25"
  archive="blood-0.0.25-macos-arm64.tar.gz"
  base="https://github.com/anomalyco/blood/releases/download/v0.0.25"
  cd "$(mktemp -d)"
  curl -fsSLO "$base/$archive"
  curl -fsSLO "$base/SHA256SUMS.txt"
  grep -F "  $archive" SHA256SUMS.txt | shasum -a 256 -c -
  mkdir -p "$HOME/.local"
  mkdir "$dest"
  tar -xzf "$archive" -C "$dest"
)
export PATH="$HOME/.local/blood-0.0.25:$PATH"
blood --version
```

Add the `export PATH` line to `~/.zshrc` to use Blood in future terminal sessions.

### 2. Build the app

```sh
git clone https://github.com/ivan-angjelkoski/MouseSpaces.git
cd MouseSpaces
./build.sh
open MouseSpaces.app
```

The script compiles the executable, bundles the icon and license, signs the app and verifies its signature. The result is `MouseSpaces.app` in the project directory. No Xcode project, third-party runtime or mouse driver is required.

For everyday use, quit MouseSpaces, move the app to **Applications** and open it there before setting up Launch at Login. Keep one active copy.

## Allow Accessibility

1. Open **System Settings → Privacy & Security → Accessibility** and enable **MouseSpaces**. If it is missing, use **+** to select the app you built.
2. Click the outline mouse in the menu bar. Opening the menu rechecks permission. **Enabled** should have a checkmark. Quit and reopen the app if needed.
3. Try both buttons from the middle of three desktops. Each press should move one desktop without navigating browser history.

MouseSpaces runs in the menu bar with no Dock icon or main window.

## Menu controls

| Item | Behavior |
| --- | --- |
| **Enabled** | Turn remapping on or pause it to restore normal Back and Forward clicks. |
| **Reverse Direction** | Swap left and right for every connected mouse. |
| **Launch at Login** | Register or unregister this copy with macOS. If prompted, approve it in Login Items. |
| **Quit MouseSpaces** | Stop remapping immediately. The login preference stays unchanged. |

Remapping starts enabled once permission is granted. Reverse Direction and Launch at Login start off. The app remembers the first two menu settings in user defaults and reads login status from macOS.

## Signing and updates

Local builds use ad hoc signing by default. For a consistent signing identity across rebuilds, list your available certificates and choose an Apple Development identity.

```sh
security find-identity -v -p codesigning
```

Copy the chosen identity name or fingerprint into the ignored `.signing-identity` file, or set `MOUSESPACES_SIGN_IDENTITY` in your shell. The environment variable takes priority. Never put a private key in the project.

Quit the running app before rebuilding. Run `git pull --ff-only` and `./build.sh`, then replace the installed copy if you moved it to Applications. Reopen it from the same location. If macOS no longer recognizes the permission after a rebuild, remove the old Accessibility entry and add the new app.

## Troubleshooting

- **No movement** — Try the physical shortcuts first. At the leftmost or rightmost Space, one direction has nowhere to go. Check **Enabled** and quit other utilities that intercept the same buttons.
- **Allow Accessibility…** — Select it to open the privacy settings, grant access, then reopen the menu.
- **Retry Enabling…** — Select it to retry installing the mouse filter. If it persists, quit and reopen the app.
- **Works intermittently** — During Secure Keyboard Entry, MouseSpaces passes new presses through without sending shortcuts.
- **Login launch fails** — Check **System Settings → General → Login Items & Extensions**. If you moved the app, turn Launch at Login off and back on from its new location.

To uninstall, disable Launch at Login, quit MouseSpaces, remove its Accessibility entry and move the app to the Trash. To clear saved preferences as well, run `defaults delete local.ivan.MouseSpaces` after quitting.

## Package a DMG

Run `./package-dmg.sh` on Apple silicon with the tools above. It runs the tests and checks, creates a separate ad hoc build, packages the app and an Applications shortcut, mounts the image read-only and verifies a copied app. The DMG and SHA-256 file appear in `dist/`. Archive any existing files for the same version first. The script leaves the local app untouched and does not submit anything to Apple.

## Development

Run these commands from the repository root.

```sh
blood test --engine native
blood check
blood lint
./build.sh
```

The native tests cover button selection, reversed mappings, Control and arrow event construction, and registration in the default run-loop mode. They do not switch desktops. For a manual check, test both directions, reverse them, pause to restore browser navigation, then reconnect the mouse and try again.

| File | Purpose |
| --- | --- |
| [src/main.blood](src/main.blood) | AppKit menu, preferences, permission checks and login registration |
| [src/input.blood](src/input.blood) | Core Graphics event filter, shortcut generation and native tests |
| [src/mac.blood](src/mac.blood) | Blood bindings to macOS APIs |
| [build.sh](build.sh) | App bundle assembly and code signing |

The event filter subscribes only to auxiliary mouse down, up and drag events. It checks whether either Control key is held so it can leave that key pressed. It does not subscribe to keyboard events, log clicks or send data over the network.

## License

[MIT](LICENSE). The Spaces shortcut sequence and some macOS bindings were adapted from [OpenNaga](https://github.com/ivan-angjelkoski/OpenNaga).
