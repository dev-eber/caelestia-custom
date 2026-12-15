# Całestia custom shell integrations

One package with the custom Całestia shell integrations we run, without loading
any plugin code. It is a source patch for
[caelestia-kde/caelestia](https://github.com/caelestia-kde/caelestia) at
**v2.8.0** (`f2c96d6`), plus the small helpers the hotspot and lock-screen
fingerprint integration need.

Upstream pull requests (split per feature):

- [Cursor theme per light/dark mode](https://github.com/caelestia-kde/caelestia/pull/1578)
- [Window animation presets](https://github.com/caelestia-kde/caelestia/pull/1579)
- [Per-monitor taskbar visibility](https://github.com/caelestia-kde/caelestia/pull/1580)
- [Built-in right-hand OSD controls](https://github.com/caelestia-kde/caelestia/pull/1581)
- [Lock-screen fingerprint bridge](https://github.com/caelestia-kde/caelestia/pull/1582)
- [Activate notifications on click](https://github.com/caelestia-kde/caelestia/pull/1583)
- [Concurrent Wi-Fi hotspot](https://github.com/caelestia-kde/caelestia/pull/1584)
- [Yandex Music](https://github.com/caelestia-kde/caelestia/pull/1585)
- [Pitch-black dock hover](https://github.com/caelestia-kde/caelestia/pull/1586)
- [Ignore transient volume feedback streams](https://github.com/caelestia-kde/caelestia/pull/1587)

## Screenshots

![Nexus cursor page](docs/screenshots/nexus-cursor-en.png)

![Per-monitor taskbar visibility](docs/screenshots/nexus-taskbar-per-monitor-en.png)

![Window animation set and live preview](docs/screenshots/window-animation-page-en.png)

![Window animation preview](docs/screenshots/window-animation-preview-en.png)

![Lock screen fingerprint view](docs/screenshots/lockscreen-fingerprint-en.png)

![Lock screen password view](docs/screenshots/lockscreen-password-en.png)

![Right-hand OSD controls](docs/screenshots/osd-controls-en.png)

![OSD output menu](docs/screenshots/osd-output-menu-en.png)

## Features

### Cursor theme follows the shell's light and dark mode

Nexus → **Appearance → Cursor** picks one cursor theme for light mode, a second
theme for dark mode, and a shared size. Each menu entry carries a preview of the
theme's pointer. A new `Caelestia.Services.CursorThemeBridge` lists the installed
Xcursor themes, renders those previews, and writes the chosen theme to KDE's
`kcminputrc`, notifies KWin through `org.kde.KGlobalSettings`, and sets the GTK
cursor through `org.gnome.desktop.interface`. The theme is re-applied when the
shell changes colour scheme. Defaults are the Material Bibata themes that
Całestia already installs.

The menu entries gained an optional preview image, so the selected value in the
selector shows the same pointer as the dropdown.

### Window animation sets

Nexus → **Desktop & Tiling → Window Tiling** gains an **Animation Set** selector
with six presets: Smooth, Quick, Glide, Dissolve, Magic Lamp and No Animation.
Picking one applies the matching KWin effects (`scale`, `glide`, `fade`,
`magiclamp`, `squash`) immediately, verifies that KWin loaded them, and raises a
notification when it did not. The selector reads back the real KWin state, so a
change made in System Settings is reflected instead of being overwritten.

Below it, a preview plays the same opening, minimizing, restoring and closing
sequence with the chosen curves and timings. The preview stops when it leaves
the screen or the shell's animations are disabled.

### Per-monitor taskbar visibility

Nexus → **Panels → Taskbar → Position per monitor** has a switch on every screen.
It writes a per-screen `excludedScreens` override through
`GlobalConfig.forScreen(...).bar`, leaving the global bar list and the other
monitors alone.

### Right-hand OSD controls built into the shell

The volume and output-device controls, microphone and source controls, brightness
slider, light/dark switch and night-mode button are built-in shell components
(`shell/modules/osd/OutputSelector.qml`, `MicControls.qml`,
`BrightnessControls.qml`, wired in `Content.qml`). The OSD no longer loads QML
from the `caelestia-osd-controls` plugin folder; it works without that plugin.

A menu opened from the OSD keeps the panel alive: `Content.qml` exposes
`popupOpen`, the OSD wrapper reads it as `contentPopupOpen`, the pointer-tracking
guards in `modules/drawers/Interactions.qml` keep the panel open, and
`modules/drawers/ContentWindow.qml` captures the full input region while the
menu extends beyond the panel. `FilledSlider.qml` gained the background and
bottom-radius properties the capsule layout uses.

The plugin's separate bar-widget/popout variant is not part of this package.

### Lock screen fingerprint bridge

The Plasma lock-screen package under
`src/kde/shells/caelestia.desktop/contents/lockscreen` now has:

- a large fingerprint sensor button that morphs into the segmented password
  field on a click or a key press, and morphs back when a read fails;
- a success check that plays before the unlock animation;
- a keyboard-layout badge in the password row (click it to switch layouts);
- a fingerprint availability probe instead of relying on the lock screen's
  single PAM attempt.

The lock-screen process cannot see fprintd's verification result, so the package
includes two user services. They are installed by `./install.sh --fprint`:

- `fprint-state-bridge` publishes fprintd `VerifyStatus` changes for the pill's
  fail/success morphs to `${XDG_CACHE_HOME:-$HOME/.cache}/caelestia/fprint-state`.
- `fprint-unlock-listener` keeps fingerprint verification running while the
  session is locked, unlocks every locked session of the user on a match, and
  publishes sensor availability to
  `${XDG_CACHE_HOME:-$HOME/.cache}/caelestia/fprint-available`.

The helpers live in [`helpers/fprint/`](helpers/fprint) and need `fprintd` with
an enrolled print. Without them the lock screen falls back to password
authentication. The fetch card was removed from the lock-screen layout as part
of this customization.

### Notifications activate on click by default

`notifications.actionOnClick` now defaults to `true`, and the notification cards,
the grouped list and the swipe delegate show the pointing cursor whenever an
action would fire. The existing guard for links, swipes and expansion still
applies.

### Concurrent Wi-Fi hotspot

The shell hotspot is backed by a root helper that keeps the Wi-Fi station
connection and runs the access point on a second virtual interface (`ap0`) on
the station's channel. `NmQt` now prefers an associated wireless device over an
unavailable AP interface, so scans no longer fail while the hotspot is up.

The helper is included in [`helpers/dsh-hotspot`](helpers/dsh-hotspot) and is
installed as `/usr/local/sbin/dsh-hotspot`. The shell calls it through
`sudo -n`, so a sudoers rule is required; see
[`helpers/90-caelestia-hotspot.sudoers.example`](helpers/90-caelestia-hotspot.sudoers.example).
The packaged copy has the original default hotspot password removed.

### Yandex Music

Yandex Music's MPRIS identity is shown as "Yandex Music" and included in the
per-app volume list. An installed `yandexmusic.desktop` entry is offered in the
default-player menu before the player has ever run.

### Pitch-black dock hover

Dock hover previews use a pure black surface when
`appearance.pitchBlack` is enabled, matching the rest of the dark shell.

### Transient volume feedback is hidden from the app list

Plasma's volume-change feedback is a transient `libcanberra` stream. `Audio.qml`
leaves `libcanberra` out of `Audio.appStreams`, so changing the volume no longer
makes a temporary playback source flash in the Audio popout. The local Plasma
setting `AudioFeedback=false` in `plasmaparc` is what silences the feedback sound
itself and is not part of the patch.

### Russian localization

The `.ts` and rebuilt `.qm` catalogue contain the new strings, including the OSD
control tooltips and night-mode notification. The `qm` was generated with
`lrelease6` from the shell's 2.8.0 catalogue.

## Install

The package is a source patch, because several parts (the cursor bridge, the
hotspot device selection, the lock-screen package) change C++ or files outside
the Quickshell shell tree and need a rebuild.

```bash
git clone https://github.com/caelestia-kde/caelestia
cd caelestia
git checkout f2c96d6
git apply --check /path/to/caelestia-2.8.0-custom.patch
git apply /path/to/caelestia-2.8.0-custom.patch
bash scripts/08-build-shell.sh
systemctl --user restart caelestia-shell.service
```

The helper script wraps the same steps:

```bash
./install.sh --source ~/caelestia --build --restart
```

It refuses to apply the patch when `git apply --check` fails; rebuild it against
the shell version you are running instead of forcing it. The build deploys the
lock-screen package into `~/.local/share/plasma/shells/caelestia.desktop`.

### Hotspot helper

Install the helper and its sudoers rule (replace `USER` with the desktop
account):

```bash
sudo install -m 0755 helpers/dsh-hotspot /usr/local/sbin/dsh-hotspot
sed "s/^USER /$USER /" helpers/90-caelestia-hotspot.sudoers.example \
  | sudo tee /etc/sudoers.d/90-caelestia-hotspot >/dev/null
sudo chmod 0440 /etc/sudoers.d/90-caelestia-hotspot
sudo visudo -cf /etc/sudoers.d/90-caelestia-hotspot
```

The helper needs `hostapd`, `dnsmasq`, `iw`, `iptables`, `nmcli` and a wireless
driver that exposes an AP+STA interface combination. It is a reference
implementation of the feature; the root-helper auto-install in it currently
uses `pacman` and is Arch-specific.

### Lock-screen fingerprint services

```bash
./install.sh --source ~/caelestia --fprint
```

installs the two scripts under `~/.local/bin` and their user units under
`~/.config/systemd/user`, then enables both services. The scripts can also be
installed by hand from [`helpers/fprint/`](helpers/fprint).

## Testing

On a clean `f2c96d6` checkout with the patch applied, the fast suite passes:

```text
Summary: 127 passed, 0 failed, 13 skipped of 127 run test file(s)
```

New coverage: `tests/test_cursor_settings.sh`, `tests/test_yandex_music.sh`,
`tests/test_osd_controls.sh`, `tests/test_lockscreen_fprint.sh`,
`tests/test_audio_stream_filter.sh`.
Updated coverage: `tests/test_hotspot_toggle.sh`,
`tests/test_notif_click_activate.sh`, `tests/test_lock_password_reveal.sh`.

## Notes for upstream review

- No plugins are bundled and no plugin folder is loaded for the OSD controls.
  The shell-side changes replace the plugin's core hooks.
- The package stays a single combined diff, but upstream it is split into
  separate per-feature/per-bug PRs (see the list at the top).
- The hotspot's shell side and the lock-screen fingerprint bridge intentionally
  delegate to external helpers. They are included for completeness; upstream
  would need a distro-neutral packaging story.
- Sensor hardware enablement (patched libfprint, udev/PAM rules) and the SDDM
  login screen are not part of this package.
- Personal configuration (`shell.json`, keybinds, wallpapers) is not included.

## Repository layout

| Path | Purpose |
|---|---|
| `caelestia-2.8.0-custom.patch` | All shell and lock-screen changes, including new files, tests and Russian catalogue |
| `install.sh` | Applies the patch and optionally installs helpers, builds and restarts |
| `helpers/dsh-hotspot` | Root helper for the concurrent hotspot |
| `helpers/90-caelestia-hotspot.sudoers.example` | Sudoers rule example |
| `helpers/fprint/` | Lock-screen fingerprint state bridge and unlock listener units |
| `docs/screenshots/` | English screenshots used in this README |
