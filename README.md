# Hypr TTY Dakhilsaver

> A terminal-art screensaver for Hyprland — fullscreen [TerminalTextEffects](https://github.com/ChrisBuilds/terminaltexteffects) animations over your own ASCII text, on every monitor.

[![Hyprland](https://img.shields.io/badge/Hyprland-compatible-58E1FF?logo=hyprland&logoColor=white)](https://hyprland.org/)
[![Wayland](https://img.shields.io/badge/Wayland-required-FFB71B)](https://wayland.freedesktop.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="Demo of the screensaver effect revealing the logo" width="720">
</p>

A small Hyprland screensaver that opens a fullscreen terminal on every monitor
and runs random TerminalTextEffects animations over editable ASCII text. It is
triggered on demand with a keyboard shortcut, and dismissed by any key press
inside the effect.

Window discovery, monitor placement, and fullscreen handling are driven by
`hyprctl`: the launcher enumerates your monitors, spawns one terminal per
display with a unique window class, and fullscreens each one. A
[GNOME Shell port](https://github.com/GeorgeDakhil/gnome-tty-dakhilsaver) of the
same effect is available for GNOME users.

## Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Install](#install)
- [Usage](#usage)
- [Automatic activation (idle)](#automatic-activation-idle)
- [Customize the text](#customize-the-text)
- [Terminal selection](#terminal-selection)
- [Configuration](#configuration)
- [Architecture](#architecture)
- [Logging](#logging)
- [Uninstall](#uninstall)
- [Notes](#notes)

## Features

- **Every monitor, fullscreen.** One screensaver window per display, placed and
  fullscreened independently through `hyprctl`.
- **Random effects.** A different TerminalTextEffects animation each cycle,
  rendered over text you control.
- **On-demand toggle.** Launch it instantly with a keyboard shortcut
  (`Super`+`F12` by default); any key press inside the effect dismisses it.
- **Bring your own terminal.** Auto-detects Ghostty, Kitty, Alacritty, or Foot,
  and you can force a specific one.
- **Editable logo.** A plain text file you can change to anything you like.
- **Pointer hidden** while the effect is active, restored on exit.
- **Single-instance.** Re-running the command while the effect is up is a no-op,
  so a held key won't stack windows.

## Screenshots

**Multi-monitor** — each display runs its own effect and color cycle:

![The screensaver running across three monitors](assets/multi-monitor.png)

**Single monitor** — the logo fully resolved:

![The screensaver on a single monitor](assets/single-monitor.png)

## Requirements

| Dependency | Why it is needed | Provided by |
|---|---|---|
| **Hyprland** on **Wayland** | Host compositor | Your desktop |
| `hyprctl` | Monitor discovery, window placement, fullscreen | Ships with Hyprland |
| `jq` | Parse `hyprctl -j` JSON output | `jq` |
| A terminal: **Ghostty**, **Kitty**, **Alacritty**, or **Foot** | Window that hosts the effect | See below |
| `terminaltexteffects` (`tte`) + `python3` | Renders the animations | `pipx` or the bundled venv |

### Install dependencies per distribution

Pick **one** terminal in the commands below (the examples use `kitty`; swap it
for `alacritty` or `foot` if you prefer). See [Ghostty](#ghostty) for that
terminal.

**Arch Linux**

```bash
sudo pacman -S jq python python-pipx kitty
pipx install terminaltexteffects
```

**Fedora**

```bash
sudo dnf install jq python3 pipx kitty
pipx install terminaltexteffects
```

**Debian / Ubuntu**

```bash
sudo apt install jq python3-venv pipx kitty
pipx install terminaltexteffects
```

**openSUSE**

```bash
sudo zypper install jq python3 python3-pipx kitty
pipx install terminaltexteffects
```

If you skip `pipx install terminaltexteffects`, `install.sh` will create a
local Python virtual environment and install it there automatically.

### Ghostty

Ghostty is not yet packaged on every distribution. It is in the official Arch
repositories (`sudo pacman -S ghostty`); on other distributions follow the
instructions at <https://ghostty.org/docs/install>. Any of Kitty, Alacritty,
or Foot work as drop-in alternatives.

## Install

```bash
git clone https://github.com/GeorgeDakhil/hypr-tty-dakhilsaver.git
cd hypr-tty-dakhilsaver
./install.sh
hyprctl reload
```

`install.sh` installs the `dakhilsaver` and `dakhilsaver-run` scripts into
`~/.local/bin`, copies the editable text file into
`~/.config/hypr-tty-dakhilsaver/screensaver.txt`, writes a Hyprland config
snippet, and sets up `terminaltexteffects` in a local venv if `tte` is not
already on your `PATH`.

The installer writes the keybinding and window rules to
`~/.config/hypr/hypr-tty-dakhilsaver.conf` and, when `~/.config/hypr/hyprland.conf`
exists, adds this line so the snippet is loaded:

```ini
source = ~/.config/hypr/hypr-tty-dakhilsaver.conf
```

If you use a non-standard Hyprland config layout, add that `source` line
yourself. Run `hyprctl reload` after install so the keybind takes effect.

## Usage

Run it manually at any time:

```bash
dakhilsaver
```

Or use the default keyboard shortcut installed by the snippet:

```text
SUPER + F12
```

Press any key inside a screensaver terminal to close the effect on all monitors.

## Automatic activation (idle)

This screensaver is triggered on demand, but you can start it automatically on
idle with [`hypridle`](https://github.com/hyprwm/hypridle). Add a listener to
`~/.config/hypr/hypridle.conf` that runs the command after a period of
inactivity:

```ini
listener {
    timeout = 600                                 # 10 minutes
    on-timeout = ~/.local/bin/dakhilsaver
}
```

Any key press dismisses the effect, and the single-instance guard keeps
`hypridle` from launching a second copy if it re-fires.

> If you also run a real lock (`hyprlock`), set its timeout **after** this one so
> the screensaver shows first and the lock takes over later.

## Customize the text

Edit:

```bash
~/.config/hypr-tty-dakhilsaver/screensaver.txt
```

Any plain text works; for the boxy logo look, paste ASCII art (for example from
[patorjk's Text to ASCII generator](https://patorjk.com/software/taag/)):

```text
DANK
LINUX
```

## Terminal selection

The launcher selects the first installed terminal in this order:

1. Ghostty
2. Kitty
3. Alacritty
4. Foot

Override it with `DAKHILSAVER_TERMINAL`:

```bash
DAKHILSAVER_TERMINAL=kitty dakhilsaver
DAKHILSAVER_TERMINAL=alacritty dakhilsaver
```

## Configuration

Behaviour is controlled with environment variables; all are optional.

| Variable | Default | Purpose |
|---|---|---|
| `DAKHILSAVER_TERMINAL` | auto-detected | Force a specific terminal (`ghostty`, `kitty`, `alacritty`, `foot`). |
| `DAKHILSAVER_TEXT_FILE` | `~/.config/hypr-tty-dakhilsaver/screensaver.txt` | Path to the ASCII text rendered by the effect. |
| `DAKHILSAVER_TTE` | auto-detected | Path to a specific `tte` binary. |
| `DAKHILSAVER_RUNNER` | alongside `dakhilsaver` | Path to the `dakhilsaver-run` loop script. |
| `DAKHILSAVER_LOG` | `~/.local/state/hypr-tty-dakhilsaver/dakhilsaver.log` | Launcher log file. |

`tte` is resolved in this order: `DAKHILSAVER_TTE`, then a `tte` on your `PATH`,
then the bundled venv at `~/.local/share/hypr-tty-dakhilsaver/venv/bin/tte`.

## Architecture

- `bin/dakhilsaver` is the launcher. It picks a terminal, enumerates monitors
  with `hyprctl monitors -j`, and spawns one terminal per display with a unique
  window class (`org.hypr_tty_dakhilsaver.<monitor>`), focusing and fullscreening
  each one. With no usable `hyprctl`/`jq` it falls back to a single window.
- `bin/dakhilsaver-run` is what each terminal runs. It loops `tte` with a random
  effect over the text file, hides the pointer, and exits — restoring the
  pointer and killing every instance — the moment a key is pressed in its
  terminal.
- `config/hyprland.conf` is the snippet template (keybind + window rules); the
  installer substitutes the real binary path into it.

The two scripts are split so the launcher owns Hyprland placement while the
runner owns the render loop and exit handling.

## Logging

The launcher logs monitor detection and window placement to
`~/.local/state/hypr-tty-dakhilsaver/dakhilsaver.log`. If a window never goes
fullscreen or a monitor is skipped, check there first:

```bash
tail -f ~/.local/state/hypr-tty-dakhilsaver/dakhilsaver.log
```

## Uninstall

```bash
./uninstall.sh
hyprctl reload
```

This removes the installed scripts, the Hyprland snippet, its `source` line, and
the bundled venv. Your editable logo file at
`~/.config/hypr-tty-dakhilsaver/screensaver.txt` is kept.

## Notes

This is a lightweight visual screensaver effect, not a lock screen. Use
`hyprlock` or your normal lock command when you need authentication.
