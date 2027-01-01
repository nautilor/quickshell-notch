# quickshell-notch

A [Boring Notch](https://github.com/TheBoredTeam/boring.notch)-style island for Hyprland and niri, written in [Quickshell](https://quickshell.org). It sits at the top of the screen, shows live activity while idle, and expands into a small control centre. Styled after Material 3 Expressive: shape-morphing buttons, spring animations, tonal colours generated from one accent hue, JetBrainsMono Nerd Font text and its Material Design Icons glyphs.

![Home tab](docs/screenshots/home.png)

## Contents
- [Install and run](#install-and-run)
- [Tour](#tour)
  - [Dock](#dock)
  - [Bar](#bar)
  - [Custom placement](#custom-placement)
- [Everything it does](#everything-it-does)
- [Settings](#settings)
- [Google Calendar setup](#google-calendar-setup)
- [Lock screen](#lock-screen)
- [Login screen (greetd)](#login-screen-greetd)
- [GTK and Qt theme](#gtk-and-qt-theme)
- [Keybinds and IPC](#keybinds-and-ipc)
- [Project layout](#project-layout)

The reasoning behind the look and behaviour is in [DESIGN.md](DESIGN.md).

## Install and run
Requirements: Quickshell 0.3+, Hyprland or niri (niri also needs the [qml-niri](https://github.com/imiric/qml-niri) plugin, see [niri](#niri)), `wf-recorder` + `ffmpeg` (screen recording), PipeWire, UPower, power-profiles-daemon, NetworkManager, BlueZ, `brightnessctl`, `awww` + ImageMagick (wallpaper picker and wallpaper colours), `clipse` + `wl-clipboard`, `systemd` (for caffeine and power actions), `hyprlock`, Python 3, and the JetBrainsMono Nerd Font.

Run: `./run.sh` (or `quickshell $(pwd)`).
Only one notification daemon can run: stop other shells/daemons (mako, dunst, your old quickshell config) first.

### Install in `~/.config/quickshell`
This makes the shell your default Quickshell config, so a plain `quickshell` starts it.

**With Home Manager and the flake.** The flake exports `homeManagerModules.shell`, which symlinks the shell to `~/.config/quickshell`.
1. Add the repo as an input of your flake and pass `inputs` to Home Manager, for example with `extraSpecialArgs = { inherit inputs; };`:
   ```nix
   inputs.quickshell-notch.url = "github:nautilor/quickshell-notch";
   ```
2. Import the module and enable it:
   ```nix
   { inputs, ... }: {
     imports = [ inputs.quickshell-notch.homeManagerModules.shell ];

     programs.quickshellNotch = {
       enable = true;
       # path = "/home/you/src/quickshell-notch"; # link to your own checkout instead
     };
   }
   ```
3. Move any existing `~/.config/quickshell` out of the way, then rebuild (`home-manager switch --flake .#you`, or `nixos-rebuild switch` when Home Manager is a NixOS module).

Without `path`, the link points to a read-only copy in the Nix store: update it with `nix flake update quickshell-notch` and rebuild. With `path` (an absolute path, as a string), it points to your checkout and edits apply without a rebuild.

The module only creates the link. Install Quickshell and the other requirements yourself.

**Without Nix.** From the repo folder, with no existing `~/.config/quickshell`:
```sh
mkdir -p ~/.config && ln -sT "$(pwd)" ~/.config/quickshell
```

### niri
The compositor is detected at startup (`NIRI_SOCKET` / `HYPRLAND_INSTANCE_SIGNATURE`; with both set, `XDG_CURRENT_DESKTOP` decides), so the same config runs on both.

niri needs [qml-niri](https://github.com/imiric/qml-niri), which provides `import Niri`. It is not needed on Hyprland.
- **NixOS / flake:** add `qml-niri.url = "github:imiric/qml-niri/main"` to your inputs and install `qml-niri.packages.<system>.quickshell` (Quickshell with the plugin included) instead of the plain `quickshell` package.
- **From source:** `git clone https://github.com/imiric/qml-niri && cd qml-niri && just build && sudo just install`.

Start the shell from `config.kdl` with `spawn-at-startup "quickshell"` (or the path to `run.sh`).

What differs on niri:
- Workspaces are per monitor: each bar shows the workspaces of its own screen, numbered by position.
- Screen recording offers whole screens only (niri does not report where tiled windows are).
- Dock window previews show titles without thumbnails.
- Clicking outside the open notch closes it, but that click does not reach the window underneath, and clicks on other monitors do not close it.

#### Blurred overview backdrop
On niri, every wallpaper change also sets a blurred, dimmed copy on a second `awww` daemon (namespace `overview`, needs ImageMagick). To show it behind the overview, add to the niri config:

```kdl
spawn-at-startup "awww-daemon" "--namespace" "overview"

layer-rule {
    match namespace="^awww-daemonoverview$"
    place-within-backdrop true
}
```

## Tour

### Idle notch
The closed notch is a small pill that shows live information: the active workspace (the chip bounces when you switch), album art and an equaliser while music plays, an optional clock, and indicators for caffeine, muted microphone, do-not-disturb, unread notifications and battery.

![Idle notch](docs/screenshots/idle.png)

### Home
Media player with seek bar, workspace switcher, quick toggles (Wi-Fi, Bluetooth, Caffeine, Mic, Silent), power profile switch, system tray icons, and your next calendar event.

![Home tab](docs/screenshots/home.png)

Edit mode: move, resize, configure or remove widgets, add new ones.

![Home edit mode](docs/screenshots/home-edit.png)

### Apps
Application launcher: type to search, arrows to move, Enter to launch. Apps you launch often rise to the top.

![Apps tab](docs/screenshots/apps.png)

### Clipboard
Clipboard history from clipse, with search, pinning and deletion.

![Clipboard tab](docs/screenshots/clipboard.png)

### Calendar
Google Calendar week view in the style of Google Calendar: overlapping events share the width of the day. Create, edit and delete events.

![Calendar tab](docs/screenshots/calendar.png)

### Notifications
Incoming notifications slide out of the notch with their action buttons, then stay in the Alerts tab until dismissed.

![Notification peek](docs/screenshots/notification.png)
![Alerts tab](docs/screenshots/notifications.png)

### Power
![Power tab](docs/screenshots/power.png)

### Record
Screen recorder (wf-recorder). Record one or more screens (several screens are merged into one video, laid out like your monitors, which needs `ffmpeg`) or a visible window. Optional audio from the microphone, the system output, or both mixed. Files go to `~/Videos/Recordings` (`recordDir` in settings.json). On NVIDIA GPUs it encodes with NVENC (set `recordEncoder` to `"cpu"` in settings.json to force the CPU encoder). A red dot shows in the idle notch while recording. IPC: `record` (start/stop with the tab's selection), `recordScreens` (all screens).

### Settings
![Settings tab](docs/screenshots/settings.png)

### Dock
A macOS-style dock on any screen edge. Pinned and running apps, folders, optional widgets and the trash. Autohide slides it off screen until you hover the edge; otherwise it reserves space.

![Dock on the right edge](docs/screenshots/dock-right.png)

On a top or bottom dock you can also pin widgets (now playing, clock, battery, next event, workspaces).

![Dock with folders and widgets](docs/screenshots/dock-bottom.png)

- Running apps get a dot; hover one to preview its windows, click to focus or launch.
- Drag pinned items to reorder them. Right click for the menu: new window, change icon, keep in or remove from the dock, quit.
- The **+** button adds an app, a folder or a widget. Click a folder to browse its contents in a popup; right click opens it in your file manager. Folders use the matching XDG icon.
- The trash opens the Trash and empties it (second click confirms).

![Dock settings](docs/screenshots/settings-dock.png)

### Bar
Turn on **Full bar** and the idle notch stretches along the whole screen edge. It still opens as a notch. Pick what goes in the left, centre and right zones: workspaces, media, clock, tray, battery, volume, status icons, notifications, toggles, tab shortcuts, a visualiser and command buttons.

![Full bar](docs/screenshots/bar.png)
![Bar settings](docs/screenshots/settings-bar.png)

### Custom placement
The notch can sit on any edge (top, bottom, left, right) and at the start, centre or end of it. Each tab and the notification popup can open somewhere else, so for example the launcher can open on the left while Home stays at the bottom.

![Home opened from the bottom edge](docs/screenshots/placement-bottom.png)
![Launcher opened from the left edge](docs/screenshots/placement-left.png)
![Placement settings](docs/screenshots/settings-placement.png)

### On-screen messages
Caffeine, microphone, volume and brightness changes show in the notch. The caffeine and microphone texts are yours to customise.

![Caffeine message](docs/screenshots/hud-caffeine.png)
![Microphone message](docs/screenshots/hud-mic.png)
![Volume slider](docs/screenshots/hud-volume.png)

## Everything it does

**Notch behaviour**
- Opens when you hover it, when you click it, or through IPC and keybinds. Closes when the pointer leaves, unless pinned. The pin button in the header keeps it open; Escape or a click outside closes a pinned notch.
- "Home on hover or click": hovering or clicking the notch always opens the Home tab (default on). Keybinds and IPC open the tab you asked for.
- Autohide: the idle notch slides off the top edge; hover the top edge to bring it back. Notifications and on-screen messages still appear.
- Optional clock, date and battery percentage on the closed notch (each its own setting). The battery icon is green while charging, accent-coloured when full, red when low.
- Multi-monitor: show on one screen (the first, or the one named by `screenName`) or on all screens. With several notches, hover opens only the one you hovered, and keybinds open the one on the focused monitor.
- Rounded screen corners on every screen (click-through overlay, adjustable radius).
- Springy open/close animation, with concave "ears" at the top corners like a hardware notch.

**Dock**
- Settings → Dock: show or hide, edge (top, bottom, left, right), autohide, show on all screens, icon size (28 to 72 px). Stored as `dockEnabled`, `dockEdge`, `dockAutohide`, `dockAllScreens`, `dockIconSize`.
- Pinned apps are desktop entry ids in `dockPinned`; folders are `dir:<path>`; widgets are `widget:<id>` (`media`, `clock`, `battery`, `event`, `workspaces`) and only show on a top or bottom dock.
- Hover a running app to see live thumbnails of its windows; click a thumbnail to focus it.
- Custom icons per app or folder: right click → Change icon (`dockIcons` in `settings.json`).

**Placement**
- Settings → Placement: notch edge and alignment, plus a separate edge and alignment for each tab and the notification popup when opened by a shortcut (`notchEdge`, `notchAlign`, `placements` in `settings.json`). The two ends of an edge are the screen corners (for example Top + Right corner): there the notch is attached to both sides.

**Home tab (customisable)**
- The Home dashboard is a grid of widgets. Press the pencil in the header to edit: drag a widget to move it, drag its corner handle to resize it, use the gear to configure it or the cross to remove it. Dropping onto an occupied spot: hold still for a moment and the widget underneath swaps places with yours (when it fits) or the others shuffle aside to the nearest free space; the preview turns green when it works and stays red when it can't. **Add** opens the widget catalogue and **Reset** restores the default layout. The layout is saved in `settings.json`.
- Widgets: media player, workspaces, system tray, quick toggle (Wi-Fi, Bluetooth, caffeine, mic, do not disturb; pick which and its label), power profile, next event, clock (time, seconds, date, date format), battery, volume or brightness slider, note, command button, command output, and your own QML file.
- Custom widgets: a **command button** runs a shell command (choose icon and label); **command output** shows a command's output, refreshed every N seconds, with an optional click command; **QML file** loads any file from `~/.config/quickshell-notch/widgets/` (see `docs/examples/Hello.qml`).
- Home tab contents (previous fixed layout, now the default):
- Media player (any MPRIS player, for example Spotify or a browser): album art with rounded corners that squares up when paused, title, artist, seek bar, previous, play/pause, next.
- Hyprland workspaces: shows the existing ones, highlights the active one as a wide pill, click to switch.
- Quick toggles that morph shape when switched on: Wi-Fi, Bluetooth, Caffeine, Mic, Silent (do not disturb).
- Power profile for power-profiles-daemon as one segmented control: Saver, Balanced, Performance (Performance only if the hardware offers it).
- Home layout (Settings → Home layout, `homeStyle` in `settings.json`): **Grid** is the editable dashboard above. **Control Center** is a fixed phone-style layout: brightness and volume sliders, pill toggle tiles (Wi-Fi, Bluetooth, caffeine, mic, silent, power profile), the tray, the player and the next event. **Strip** is one wide dock-bar row: player, week and clock, Wi-Fi and Bluetooth toggles, tray, power profile, next event, volume slider with mic, silent and caffeine buttons. **Compact** is three slim rows (toggles and tray, power profile and mini player, next event). **Glance** has a big clock, mini player and next event on the left, tiles, tray and power profile on the right. The fixed layouts have no edit mode, and all of them keep Wi-Fi, Bluetooth, power profile, tray and the next event.
- Optional date next to the clock in the header (Settings → Date on Home tab).
- System tray (StatusNotifier): left click activates, middle click triggers the secondary action, right click opens the app's menu inside the notch, including submenus.
- Next event card from Google Calendar; click it to open the Calendar tab.

**Apps tab**
- Searches desktop entries by name, then generic name, comment and keywords, with fuzzy matching.
- Ranks by how often you launch each app. Closes after launching.

**Clipboard tab**
- Reads clipse's history file (`~/.config/clipse/clipboard_history.json`), so anything clipse records appears here, text and images.
- Search, click or Enter to copy back with `wl-copy`, pin entries (pinned ones stay on top), delete one entry (button or Delete key), clear everything unpinned.
- Starts `clipse -listen` if no clipse process is running.

**Calendar tab**
- Week view with day headers, an all-day row, an hourly grid, a "now" line, and today highlighted. Previous / next week, Today and refresh buttons. Refreshes every 10 minutes.
- Overlapping events are laid out in side-by-side lanes. Events use their Google calendar colour.
- Click an event for details (time, location, calendar).
- Manage events: the **Create** button in the bottom right corner, or click an empty slot to create an event at that hour. Edit and delete from the event card. The editor has title, calendar, all-day, start and end, location, and validates dates and times.
- Sign in and out of Google, with a clear message if setup is missing.

**Notifications**
- Acts as the notification daemon. New notifications slide out of the notch with icon or image, app name, summary, body and action buttons. Critical ones stay longer. The peek stays while the pointer is on it.
- Two quick dismissals on the peek: the eye-off button hides it but keeps it in the Alerts tab; the bin button dismisses it completely.
- Alerts tab: history list with actions, per-item dismiss, Clear all, Silent toggle. A badge on the tab and a counter on the closed notch show unread ones.
- Silent mode keeps notifications but stops them from appearing.

**On-screen messages**
- Caffeine (inhibits idle and sleep through `systemd-inhibit`) and microphone mute show a message with a custom text you set.
- The microphone message also appears when the mute is changed elsewhere, for example by a hardware key.
- Volume and brightness show a slider with the percentage. They react to changes made by anything: PipeWire for volume, a udev monitor for brightness, so existing `wpctl` and `brightnessctl` keybinds just work.

**Power tab**
- Lock (the built-in lock screen, or hyprlock if you turn that off), log out, reboot, power off. Everything except Lock needs a second press or tap within three seconds.
- Keyboard: Left/Right (or Tab) to move, Enter or Space to activate, 1 to 4 to jump straight to an action.

## Settings
Open the Settings tab. Everything is saved to `~/.config/quickshell-notch/settings.json`. App launch counts (used to rank search results) are kept apart in `~/.local/state/quickshell-notch/state.json`, so launching apps does not touch the settings file.

| Setting | What it does |
| --- | --- |
| Accent colour | Seed hue for the whole palette |
| Colour scheme | Pick a ready-made palette instead of the accent; see [Colour schemes](#colour-schemes) |
| Presets | Save the current settings under a name (Settings → Presets), then apply, overwrite, rename or delete them. Stored in `~/.config/quickshell-notch/presets.json`; `dnd` and app launch counts are not included |
| Open on hover | Hover opens the notch; otherwise click or IPC |
| Home on hover or click | Hover or click always opens Home (default on) |
| Rounded screen corners | Round every screen corner |
| Show on all screens | One notch per screen |
| Clock on closed notch | Time in the middle of the idle notch |
| Date on closed notch | Date in the middle of the idle notch |
| Battery on closed notch | Battery percentage on the idle notch |
| Date on Home tab | Date next to the clock in the header |
| Autohide | Slide the idle notch off screen |
| Full bar | Idle notch spans the whole screen edge as a bar; reserves screen space unless Autohide is on |
| Bar items (Settings → Bar) | Choose and arrange what the full bar shows in its left, center and right zones: workspaces, media, clock, tray, battery, volume, status icons, notifications, toggles, tab shortcuts (launcher, clipboard, ...) and command buttons |
| Do not disturb | Keep notifications, do not show them |
| Notification time | How long a notification stays out |
| 24-hour clock | Clock and calendar time format |
| Week starts on Monday | Calendar week layout |
| Custom messages | Texts for caffeine on/off and mic live/muted |
| Built-in lock screen | Lock button uses the built-in lock screen instead of hyprlock |
| Google Calendar | Sign in / sign out |

Only in `settings.json`: `lockWallpaper` and `lockAvatar` (image paths for the lock screen; `lockWallpaper` is overwritten whenever you pick a wallpaper in Settings), `lockPam` (PAM service, default `hyprlock`), `lockPamDir` (folder with your own PAM service file), `screenName` (which screen to use when not showing on all) and `cornerRadius` (screen corner size, default 20).

## Transparency and blur
Settings → Hyprland (a page that only shows while Hyprland is the running compositor; its look control is off by default) sets window rounding, inner and outer gaps, borders (on/off and width) and dim-inactive with its strength, live, without reloading your config. Rounding follows Square corners (0 when on). It uses `hyprctl eval "hl.config{...}"` on the Lua config and `hyprctl keyword` on a classic one. Turn it off to leave your own `general.border_size` and `decoration.*` settings in charge.

Settings → Appearance → Transparency lowers the opacity of the notch, full bar and dock (stored as `surfaceOpacity`, 0.2 to 1). The shell cannot blur what is behind it, Hyprland does that. With the Lua config (Hyprland 0.55+), add to `hyprland.lua`:

```lua
hl.layer_rule({
	name         = "notch-blur",
	match        = { namespace = "^(notch|dock|notch-reserve)$" },
	blur         = true,
	ignore_alpha = 0.05,
})
```

With the old `hyprland.conf` syntax the same rules are:

```
layerrule = blur on, match:namespace ^(notch|dock|notch-reserve)$
layerrule = ignore_alpha 0.05, match:namespace ^(notch|dock|notch-reserve)$
```

`ignore_alpha` stops fully transparent pixels from being blurred, so the empty part of the window stays invisible. The lock screen and rounded screen corners stay opaque.

## Colour schemes
Settings → Colour scheme replaces the accent-derived palette with a fixed one. Bundled: Catppuccin (Mocha, Macchiato, Frappé), Dracula, Gruvbox Dark, Nord, Tokyo Night, Rosé Pine, One Dark, Solarized Dark, Everforest, Kanagawa. Choose **Accent** to go back to the hue-based palette; the Accent colour row only shows while Accent is selected.

Add your own: drop a `.json` file into `~/.config/quickshell-notch/colorschemes/`. It shows up in Settings the next time the Settings tab opens, no restart needed. A file with the same name as a bundled one replaces it. The file name (without `.json`) is the scheme id.

```json
{
	"name": "My scheme",
	"background": "#101014",
	"foreground": "#e6e6ea",
	"primary": "#8ab4f8",
	"secondary": "#81c995",
	"tertiary": "#f28b82",
	"error": "#f2b8b5"
}
```

`background`, `foreground` and `primary` are required; `name`, `secondary`, `tertiary`, `error` and `accents` (a list of extra hex colours) are optional. With a scheme selected, Settings → Scheme accent lets you pick the accent from its `primary`, `secondary`, `tertiary` and `accents` colours; the pick replaces `primary` and everything derived from it. The optional `ansi` object pins the scheme's `red`, `orange`, `yellow`, `green`, `cyan`, `blue` and `purple` colours (hex strings, any subset), which feed the matugen colour slots of the same names (e.g. the nvim palette). Slots you leave out are guessed from the scheme's colours, so a scheme without orange or purple doesn't get a clashing invented hue:

```json
"ansi": {"red": "#ff5555", "orange": "#ffb86c", "yellow": "#f1fa8c", "green": "#50fa7b", "cyan": "#8be9fd", "blue": "#6272a4", "purple": "#bd93f9"}
```

Surfaces, containers and outlines are mixed from background and foreground. To override any single role, add its `Theme` name as a key (`notch`, `surfaceContainer`, `primaryContainer`, `outline`, ...). The scheme is stored as `colorscheme` in `settings.json`; the login screen reads the same key from its `greeter.json`.

## Google Calendar setup
Uses `scripts/gcal.py` (Python standard library only, OAuth with PKCE on a local loopback port).
1. In Google Cloud Console, enable the Google Calendar API and create an OAuth client of type **Desktop app**.
2. Save the downloaded JSON as `~/.config/quickshell-notch/gcal/client.json` or `~/.config/quickshell/gcal/client.json`.
3. Open the Calendar tab and press **Sign in with Google**. The token is stored in `~/.local/share/quickshell-island/gcal-token.json` (mode 600).

Editing needs the calendar.events scope. If the tab asks you to sign in again, an older read-only token was found.

## Lock screen
The notch includes an Expressive Material lock screen (`modules/lock/`) that replaces hyprlock. It uses the Wayland session-lock protocol, so the compositor shows nothing else until you authenticate, and it checks the password through PAM. It shows a blurred wallpaper, a big clock, your avatar and name, a password field with animated dots (wrong passwords shake the card), and Sleep, Restart and Power off buttons. Typing works straight away; Enter or the arrow unlocks, Escape or Ctrl+Backspace clears the field. It follows your accent colour and appears on every screen.

![Lock screen](docs/screenshots/lock.png)

### Moving from hyprlock
1. **Quickshell must be running before you lock**, because the lock lives inside it. If it is not running, `qs ipc call notch lock` fails and nothing locks.
2. **Safety net.** If Quickshell crashes while locked, Hyprland stays locked and shows its "lockscreen died" screen. Add this to your Hyprland config so that starting Quickshell again (from a TTY: `quickshell -p <this folder>`) can take over the lock and let you in:
   - `hyprland.conf`: `misc { allow_session_lock_restore = true }`
   - Lua config: `misc = { allow_session_lock_restore = true }`

   Without it, the recovery is the command Hyprland prints on that screen: from a TTY, `hyprctl --instance 0 eval 'hl.clear_crashed_lockscreen()'`.
3. **Check the PAM service.** Passwords are checked with the PAM service named in `lockPam` (default `hyprlock`, which exists while hyprlock is installed or enabled, for example `programs.hyprlock.enable = true` on NixOS). If you remove hyprlock, set `lockPam` to another service in `/etc/pam.d` (`login`, `system-auth`, `swaylock`), or put your own file in a folder and point `lockPamDir` at it, with `lockPam` set to the file name. A service that does not exist makes unlocking fail with "Authentication service ... is not usable", so test it first.
4. **Set the images** (optional) in `~/.config/quickshell-notch/settings.json`: `"lockWallpaper": "/home/you/.config/hypr/assets/wallpaper.png"` and `"lockAvatar": "/home/you/.config/hypr/assets/profile.jpg"`. Without them you get a plain background and the first letter of your name.
5. **Point the triggers at it.**
   - A keybind that ran `hyprlock`: `bind = SUPER, L, exec, qs ipc call notch lock`. In a Lua config: `bind(SHIFT .. " + M", run("qs ipc call notch lock"))`.
   - hypridle: change `lock_cmd = pidof hyprlock || hyprlock` to `lock_cmd = qs ipc call notch lock`. Keep `before_sleep_cmd = loginctl lock-session` and `on-timeout = loginctl lock-session`; they call `lock_cmd`. Locking twice is harmless.
   - The Power tab's Lock button uses the built-in screen by default. Turn off Settings → Built-in lock screen to go back to hyprlock.
6. **Try it** with `qs ipc call notch lock` while you can still reach a TTY, and check that your password unlocks it before you rely on it.

Limits: password only (no fingerprint or other PAM prompts), no keyboard layout or caps-lock indicator, no notifications on the lock screen.

## Login screen (greetd)
`greeter.qml` is the same Expressive Material look as a login screen for [greetd](https://sr.ht/~kennylevinsen/greetd/): blurred wallpaper, clock, the user's avatar and name, a password field, a session drop-down next to Power off listing every session with a `.desktop` file in `wayland-sessions` (Hyprland, niri, ...), a user picker when there is more than one user, and Sleep, Restart and Power off. It remembers the last user and session. Wrong passwords shake the card and show greetd's message; extra PAM questions (a one-time code) appear as a new prompt.

![Login screen](docs/screenshots/greeter.png)

How it runs: greetd starts a small Wayland compositor as the `greeter` user, the compositor starts `quickshell -p greeter.qml`, and when you log in the greeter hands over to your session and the compositor exits. The compositor must support layer-shell: Hyprland (used below), sway or niri work; `cage` does not. Everything the greeter reads must be readable by the `greeter` user, so the repo cannot stay in your home folder.

Settings live in `/etc/quickshell-notch/greeter.json` (or the file named by `$QS_GREETER_CONFIG`); all keys are optional:

| Key | Meaning |
| --- | --- |
| `wallpaper` | Background image, readable by `greeter` |
| `hue` | Accent hue, 0 to 1 (same as Accent colour in Settings) |
| `surfaceOpacity` | Opacity of notch, bar and dock surfaces, 0.2 to 1 (see [Transparency and blur](#transparency-and-blur)) |
| `colorscheme` | Colour scheme id, e.g. `dracula` (overrides `hue`) |
| `schemeAccent` | Hex accent picked from the scheme's colours; empty = its `primary` |
| `user` | User selected when nothing is remembered |
| `session` | Session name selected when nothing is remembered |
| `sessions` | `[{ "name": "Hyprland", "command": "start-hyprland" }]`, to skip scanning `wayland-sessions` |
| `sessionDirs` | Extra `share` directories to scan for `wayland-sessions` |
| `avatars` | `{ "alice": "/etc/quickshell-notch/alice.png" }`; otherwise `/var/lib/AccountsService/icons/<user>`, then the first letter of the name |
| `squareCorners` | `true` disables every border radius |
| `shellDarkness` | 0 to 0.9, how far scheme surfaces are darkened |
| `reduceMotion` | No bounce or fades |
| `tuiUi`, `textIcons`, `monoFont`, `monoFontFamily` | The terminal look: boxed `login` prompt, status line with `[sleep] [restart] [poweroff]`, mono text. The font family must be installed system-wide |
| `shellLightness` | 0 to 0.9, how far surfaces are lightened toward white |
| `layout` | Lock screen elements, the same object as `lockLayout` in `settings.json` (clock, auth, weather, media, events: `on`, `x`, `y`, `scale`, `style`). Empty = default layout. Weather needs network, media and events show nothing useful before login |
| `weatherLocation`, `weatherFahrenheit` | For the weather element |
| `use24h` | 24-hour clock |
| `env` | Environment for the session, default `["XDG_SESSION_TYPE=wayland"]` |

### Set it up (any distribution)
Needs `greetd`, Hyprland, Quickshell 0.3+ and the JetBrainsMono Nerd Font installed system-wide (the greeter user cannot see fonts in your home folder).
1. **Keep a way back.** Know how to reach a TTY (Ctrl+Alt+F3) and how to switch back to your old display manager (`sudo systemctl enable --now sddm`). Do not restart greetd from inside your session while testing: it ends the session.
2. **Copy the repo and settings** where the greeter can read them:
   ```
   sudo mkdir -p /etc/quickshell-notch
   sudo cp -r . /etc/quickshell-notch/
   sudo cp greeter/greeter.json /etc/quickshell-notch/greeter.json
   sudo cp ~/Pictures/wallpaper.png /etc/quickshell-notch/wallpaper.png
   sudo install -d -o greeter -g greeter /var/cache/quickshell-notch
   ```
   Edit `/etc/quickshell-notch/greeter.json` (wallpaper path, hue, user).
3. **Point greetd at it.** Use `/etc/quickshell-notch/greeter/hyprland.lua` if your Hyprland uses a Lua config (0.55+), or `hyprland.conf` otherwise (that format is removed in 0.57). In `/etc/greetd/config.toml`:
   ```
   [terminal]
   vt = 1

   [default_session]
   command = "start-hyprland -- --config /etc/quickshell-notch/greeter/hyprland.lua"
   user = "greeter"
   ```
   If your Hyprland has no `start-hyprland`, use `Hyprland --config <file>`. The `greeter` user must exist (`sudo useradd -M -G video greeter` if the package did not create it).
4. **Switch display manager and reboot.**
   ```
   sudo systemctl disable sddm      # or gdm, lightdm...
   sudo systemctl enable greetd
   sudo reboot
   ```
5. **If the screen stays black**, press Ctrl+Alt+F3, log in, and read `journalctl -u greetd -b`. Re-enable your old display manager with `sudo systemctl disable greetd && sudo systemctl enable sddm`.

To update later, copy the repo again (`sudo cp -r . /etc/quickshell-notch/`).

### Set it up (NixOS, with the flake)
The repo is a flake that exports the greeter as a NixOS module, so you reference it from your own flake and nothing is copied by hand. The module copies the repo, the wallpaper and the avatar into the Nix store (readable by the `greeter` user), installs greetd with a Hyprland greeter session, writes `greeter.json`, creates the cache folder and installs the font.
1. **Make the files visible to Nix.** Flakes only see files tracked by git, so in this repo run `git add flake.nix assets greeter greeter.qml services components` (and commit). `assets/wallpaper.png` and `assets/profile.png` are the default background and avatar.
2. **Add the repo as an input** in your `flake.nix` and import the module:
   ```nix
   {
     inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
     # a local checkout; a git URL such as github:you/quickshell-notch works too
     inputs.quickshell-notch.url = "git+file:///home/alice/Sources/PERSONAL/quickshell-notch";
     inputs.quickshell-notch.inputs.nixpkgs.follows = "nixpkgs";   # optional

     outputs = { nixpkgs, quickshell-notch, ... }: {
       nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
         system = "x86_64-linux";
         modules = [
           ./configuration.nix
           quickshell-notch.nixosModules.greeter
           ({ ... }: {
             services.quickshellNotchGreeter = {
               enable = true;
               user = "alice";                                              # first selected user
               avatars.alice = quickshell-notch + "/assets/profile.png";    # picture shown for alice
               # wallpaper defaults to assets/wallpaper.png of the repo; override with any path:
               # wallpaper = ./wallpaper.png;
               # hue = 0.53;
               # colorscheme = "tokyo-night"; schemeAccent = "#bb9af7"; squareCorners = true;
             };
             services.displayManager.sddm.enable = false;   # or gdm / lightdm: only one display manager
           })
         ];
       };
     };
   }
   ```
   There is no `$HOME` in Nix: paths are real paths (`./file`, `inputs.x + "/file"`), never strings like `"$HOME/..."`.
3. **Update the input and build for the next boot** (switching does not restart a running display manager, and a login screen is safest to try from the boot menu):
   ```
   nix flake update quickshell-notch
   sudo nixos-rebuild boot --flake .#myhost
   sudo reboot
   ```
4. If something is wrong, pick the previous generation in the boot menu. That brings back your old login screen.

**Same look as your lock screen.** Copy the shell's `settings.json` into your NixOS config and point the module at it: its look settings (hue, colour scheme, accent, darkness, lightness, square corners, mono font, text icons, `tuiUi`, reduce motion, 24 h, weather) and its `lockLayout` are used for the login screen, so the greeter matches what you set up in Settings → Lock screen:
```nix
services.quickshellNotchGreeter = {
  enable = true;
  settingsFile = ./quickshell-notch/settings.json;   # a copy of ~/.config/quickshell-notch/settings.json
  fonts = [ pkgs.nerd-fonts.terminess-ttf ];         # the font named by monoFontFamily; the greeter cannot see your home
  # any of these override the file; they are null by default:
  # tuiUi = true; textIcons = true; monoFont = true; monoFontFamily = "Terminess Nerd Font Mono";
  # layout = { clock = { on = true; x = 6; y = 7; style = "stacked"; }; auth = { x = 18; y = 6.5; style = "minimal"; }; };
  # extraConfig = { weatherLocation = "Milan"; };    # any other greeter.json key
};
```
The wallpaper and avatar paths in the file point into your home folder, which the greeter cannot read, so set `wallpaper` and `avatars` with real Nix paths as above.

Module options: `settingsFile`, `fonts`, `tuiUi`, `textIcons`, `monoFont`, `monoFontFamily`, `reduceMotion`, `shellLightness`, `use24h`, `layout`, `extraConfig`, `enable`, `src` (the repo, default is the flake itself), `wallpaper` (default `assets/wallpaper.png`), `avatars` (`{ user = path; }`), `hue`, `colorscheme`, `schemeAccent`, `squareCorners`, `shellDarkness`, `user`, `session`, `sessions` (default empty: every session enabled in NixOS, e.g. with `programs.niri.enable = true`).

Without the flake: `imports = [ /path/to/quickshell-notch/greeter/nixos.nix ];` works the same, with `src` pointing at the repo.

**Login goes back to the login screen?** Your session started and exited at once. The greeter writes everything the session prints to `~/.cache/quickshell-notch-session.log`; read that file from a TTY, and `journalctl -b -u greetd` for greetd's side. Messages like `Failed to create /var/empty/.cache for shader cache` come from the greeter itself (its user has no home folder) and are harmless.

Limits: password only (no fingerprint prompts as a first step), no on-screen keyboard, and the user picker lists accounts with a UID of 1000 to 59999 and a real shell.

## GTK and Qt theme
Apps can match the shell: a GTK 3, GTK 4 / libadwaita and Kvantum (Qt 5 and 6) theme in the same palette as `config/Theme.qml`. Dark surfaces tinted with the accent, the accent on selections, switches and sliders, pill-shaped buttons and entries, large radii on cards and popovers.

There is one ready-made set per accent colour, the same swatches as Accent colour in the shell settings: `cyan` (default), `blue`, `purple`, `pink`, `coral`, `amber`, `green`. They are plain files in `theme/<accent>/`:

| File | Used for |
| --- | --- |
| `gtk-3.0.css`, `gtk-4.0.css` | Colours and shapes added on top of [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) for GTK 3 and GTK 4 |
| `libadwaita.css` | The same for libadwaita apps (`~/.config/gtk-4.0/gtk.css`), which ignore theme folders |
| `QuickshellNotch.kvconfig`, `QuickshellNotch.svg` | The Kvantum theme (KvFlat recoloured) |

The theme name is `QuickshellNotch` for every accent.

### Install with Home Manager and the flake
The flake exports a Home Manager module, `homeManagerModules.theme`. You choose the accent; it builds the theme and selects it for GTK 3, GTK 4, libadwaita and Qt.
1. Add the repo as an input of your flake (as for the login screen) and pass `inputs` to Home Manager, for example with `extraSpecialArgs = { inherit inputs; };`.
2. Import the module and pick an accent:
   ```nix
   { inputs, ... }: {
     imports = [ inputs.quickshell-notch.homeManagerModules.theme ];

     programs.quickshellNotchTheme = {
       enable = true;
       accent = "cyan";     # cyan, blue, purple, pink, coral, amber or green
       # gtk.enable = true; # GTK 3, GTK 4 and libadwaita
       # qt.enable = true;  # Qt through Kvantum
     };
   }
   ```
3. Rebuild (`home-manager switch --flake .#you`, or `nixos-rebuild switch` when Home Manager is a NixOS module) and restart the apps. Changing `accent` and rebuilding switches the colour.

What the module sets, so you can remove your own versions first (otherwise Home Manager reports a conflict):
- `gtk.theme` (`QuickshellNotch`), the dark preference in the GTK 3 and 4 `settings.ini`, and `org/gnome/desktop/interface` in dconf (`gtk-theme`, `color-scheme`).
- `~/.config/gtk-4.0/gtk.css`: the colours for libadwaita apps. Delete any `gtk-4.0` files you manage yourself (`gtk.css`, `libadwaita*.css`, `colors.css`, a matugen setup).
- `qt.enable`, `qt.platformTheme.name = "kvantum"`, `qt.style.name = "kvantum"`, `~/.config/Kvantum/QuickshellNotch` and `~/.config/Kvantum/kvantum.kvconfig`. Remove other Kvantum themes or `kvantum.kvconfig` definitions you manage.

The built package is `programs.quickshellNotchTheme.package`. Without Home Manager, `inputs.quickshell-notch.lib.mkTheme pkgs { accent = "cyan"; }` returns it, with `share/themes/QuickshellNotch` and `share/Kvantum/QuickshellNotch` for you to place yourself.

### Install without Nix
Take the files of one accent folder and put them together by hand:
1. Install adw-gtk3, then copy its `adw-gtk3-dark` theme folder to `~/.local/share/themes/QuickshellNotch`. In its `index.theme` replace `adw-gtk3-dark` and `adw-gtk3` with `QuickshellNotch`.
2. Append `theme/<accent>/gtk-3.0.css` to `gtk-3.0/gtk.css` and `gtk-3.0/gtk-dark.css`, and `theme/<accent>/gtk-4.0.css` to `gtk-4.0/gtk.css` and `gtk-4.0/gtk-dark.css`.
3. Copy `theme/<accent>/libadwaita.css` to `~/.config/gtk-4.0/gtk.css`.
4. Copy `QuickshellNotch.kvconfig` and `QuickshellNotch.svg` to `~/.config/Kvantum/QuickshellNotch/`, and put `theme=QuickshellNotch` under `[General]` in `~/.config/Kvantum/kvantum.kvconfig`.
5. Select `QuickshellNotch` in your GTK settings and `kvantum` as the Qt style.

Limits: dark only, GTK 3 and 4 rely on adw-gtk3, Qt widgets keep KvFlat's shapes with the new colours, and apps that draw their own colours (Electron, Firefox) are not themed.

## Keybinds and IPC
niri (`config.kdl`):
```kdl
binds {
    Mod+Space { spawn "qs" "ipc" "call" "notch" "launcher"; }
    Mod+V     { spawn "qs" "ipc" "call" "notch" "clipboard"; }
    Mod+Escape { spawn "qs" "ipc" "call" "notch" "power"; }
    XF86AudioMicMute allow-when-locked=true { spawn "qs" "ipc" "call" "notch" "mic"; }
}
```

Hyprland:
```
bind = SUPER, Space,  exec, qs ipc call notch launcher
bind = SUPER, V,      exec, qs ipc call notch clipboard
bind = SUPER, C,      exec, qs ipc call notch calendar
bind = SUPER, N,      exec, qs ipc call notch notifications
bind = SUPER, Escape, exec, qs ipc call notch power
bind = , XF86AudioMicMute, exec, qs ipc call notch mic
```
All calls go to the `notch` target:

| Call | Effect |
| --- | --- |
| `toggle`, `close` | Open (Home) or close |
| `open <tab>` | `home`, `apps`, `clipboard`, `calendar`, `notifications`, `power`, `settings` |
| `launcher`, `clipboard`, `calendar`, `notifications`, `power` | Toggle that tab |
| `lock` | Lock the session with the built-in lock screen |
| `homeEdit` | Open Home and toggle edit mode |
| `caffeine`, `mic`, `dnd` | Toggle caffeine, microphone mute, do not disturb |
| `volumeUp`, `volumeDown`, `volumeMute` | Change volume (5% steps) and show the slider |
| `brightnessUp`, `brightnessDown` | Change brightness (5% steps) and show the slider |

Opened this way the notch stays until you press Escape, click outside, or toggle it again.

## Project layout
- `shell.qml`: entry point, creates the notches, screen corners and IPC handler.
- `colorschemes/`: bundled colour scheme JSON files (user ones live in `~/.config/quickshell-notch/colorschemes/`).
- `config/`: `Settings` (persisted settings), `Theme` (colours, shapes, motion), `Glyphs` (icon name to Nerd Font code point).
- `flake.nix`: exports the login screen as a NixOS module (`nixosModules.greeter`), the shell and the GTK/Qt theme as Home Manager modules (`homeManagerModules.shell`, `homeManagerModules.theme`) and `lib.mkTheme`.
- `shell/home-manager.nix`: the Home Manager module that links the shell to `~/.config/quickshell`.
- `theme/`: one folder per accent colour with the GTK and Kvantum files, plus `default.nix` (assembles a theme) and `home-manager.nix`.
- `greeter.qml`, `services/GreeterCtl.qml`, `greeter/`: the greetd login screen, its state and its example configs (Hyprland Lua and classic, greetd, NixOS module).
- `components/AuthScreen.qml`: the card, clock and password field shared by the lock screen and the login screen.
- `modules/lock/`: the lock screen (`LockScreen` session lock, `LockSurface` per-screen UI); `services/LockCtl` holds its state and the PAM conversation.
- `services/Compositor.qml`, `services/compositor/`: compositor detection and the Hyprland and niri backends.
- `services/`: singletons for the notch state, notifications, media, audio, brightness, battery, caffeine, mic, clipboard (clipse), apps, Google Calendar, power actions and on-screen messages.
- `components/`: reusable widgets (buttons, switches, text fields, icons, rounded images, media card, workspace row, quick toggles, tray, event editor...).
- `modules/notch/`: the notch window, its shape, idle/peek/message content and the tabs.
- `modules/corner/`: rounded screen corners.
- `scripts/gcal.py`: Google Calendar client.
- `scripts/matugen-scheme.py`: runs matugen for a colour scheme (accent seeds the tonal colours, the scheme keeps surfaces and text).
- `docs/screenshots/`: images used above.

## Scheme wallpapers
`wallpapers/<scheme id>.jpg` (or `.jpeg`/`.png`/`.webp`; also looked up in `~/.config/quickshell-notch/wallpapers/`, which wins) is applied when you pick that colour scheme (Settings → Wallpaper → "Wallpaper follows colour scheme"). Choosing a wallpaper yourself makes it custom: schemes leave it alone until you toggle the option again. Add your own by dropping a `<id>.jpg` into `wallpapers/`.

## More colorschemes
You can find more coloschemes in the [quickshell-colorschemes](https://github.com/nautilor/quickshell-notch-colorschemes) repo. Drop the `.json` files into `~/.config/quickshell-notch/colorschemes/` and they appear in Settings → Colour scheme.
