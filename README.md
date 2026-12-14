# Całestia custom shell integrations

One package with the custom Całestia shell integrations we run, without any
plugin code. It is a source patch for
[caelestia-kde/caelestia](https://github.com/caelestia-kde/caelestia) at
**v2.8.0** (`f2c96d6`), plus the small root helper required by the concurrent
hotspot feature.

The patch adds the following, all reachable from Nexus:

![Nexus cursor page](docs/screenshots/nexus-cursor.png)

![Per-monitor taskbar visibility](docs/screenshots/nexus-taskbar-per-monitor.png)

![Window animation set and live preview](docs/screenshots/window-animation-page.png)

![Window animation preview](docs/screenshots/window-animation-preview.png)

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

### Russian localization

The `.ts` and rebuilt `.qm` catalogue contain the new strings. The `qm` was
generated with `lrelease6` from the shell's 2.8.0 catalogue.

## Install

The package is a source patch, because several parts (the cursor bridge, the
hotspot device selection) change C++ and need the shell to be rebuilt.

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
the shell version you are running instead of forcing it.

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

## Testing

On a clean `f2c96d6` checkout with the patch applied, the fast suite passes:

```text
Summary: 124 passed, 0 failed, 13 skipped of 124 run test file(s)
```

New coverage: `tests/test_cursor_settings.sh`, `tests/test_yandex_music.sh`.
Updated coverage: `tests/test_hotspot_toggle.sh`, `tests/test_notif_click_activate.sh`.

## Notes for upstream review

- No plugins are bundled. Everything here is shell code; the installed plugin
  set was deliberately left out.
- The patch is one combined diff because the repository is meant as a single
  package. The features touch independent areas and can be split into separate
  PRs against `dev` if any of them are wanted.
- The hotspot's shell side intentionally delegates to an external root helper.
  The helper and sudoers rule are included for completeness; a distro-neutral
  upstream implementation would need a different packaging story.
- Personal configuration (`shell.json`, keybinds, wallpapers) is not included.

## Repository layout

| Path | Purpose |
|---|---|
| `caelestia-2.8.0-custom.patch` | All shell changes, including new files, tests and Russian catalogue |
| `install.sh` | Applies the patch to a shell checkout and optionally builds/restarts |
| `helpers/dsh-hotspot` | Root helper for the concurrent hotspot |
| `helpers/90-caelestia-hotspot.sudoers.example` | Sudoers rule example |
| `docs/screenshots/` | Screenshots used in this README |
