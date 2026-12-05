# Surge XT QWERTY Setup (CachyOS / Arch Linux)

A small setup for playing a **100% free, open-source, offline** musical instrument on CachyOS using the laptop's built-in QWERTY keyboard (no MIDI hardware).

## What this uses

- **Instrument:** [Surge XT](https://surge-synthesizer.github.io/) (`surge-xt-standalone`)
- **Audio stack:** PipeWire + `pipewire-jack` (low-latency JACK routing via `pw-jack`)
- **Why Surge XT:** built-in synth engine with 2000+ patches/effects, GPL-3.0, available in official Arch repos, and has a built-in QWERTY virtual keyboard.

## System target

- CachyOS / Arch Linux
- PipeWire audio (`pipewire`, `pipewire-pulse`, `wireplumber`)
- `pacman` package manager

## Install

### Option A: script

```bash
./install.sh
```

### Option B: manual

1. Pre-flight checks:

```bash
systemctl --user status pipewire pipewire-pulse wireplumber --no-pager
pacman -Qi pipewire-jack 2>/dev/null || echo "pipewire-jack not installed"
pacman -Si surge-xt-standalone
```

2. Install packages:

```bash
sudo pacman -S --needed surge-xt-standalone pipewire-jack
```

> **Note:** `pipewire-jack` conflicts with `jack2`. On a PipeWire system this is usually the right swap because `pipewire-jack` provides the same JACK ABI (`libjack.so=0`, etc.). If you need to undo it later: `sudo pacman -S jack2`.

3. Verify:

```bash
which "Surge XT"
pacman -Ql surge-xt-standalone | grep '/usr/bin/'
```

## Launch (low latency)

```bash
PIPEWIRE_LATENCY="128/48000" pw-jack "Surge XT" &
```

- `128/48000` ≈ 2.67 ms buffer at 48 kHz.
- If you hear crackles/xruns, increase the buffer:

```bash
PIPEWIRE_LATENCY="256/48000" pw-jack "Surge XT" &
```

## Play with QWERTY keyboard

1. In Surge XT, open **Audio / MIDI Settings** (top-left) and confirm the audio backend is **JACK** (or ALSA/PipeWire). Use **Test** to confirm sound.
2. Open the virtual keyboard: press `Alt+K` (or **Menu → Workflow → Virtual Keyboard**).
3. Click once on the on-screen piano strip to give it keyboard focus.
4. Play notes using your laptop QWERTY keys.

## Fallback options

| Option | Packages | Notes |
|---|---|---|
| Yoshimi | `yoshimi-standalone pipewire-jack` | Lightest synth; virtual keyboard opens on launch |
| VMPK + FluidSynth | `vmpk fluidsynth soundfont-fluid` | Simple GM piano UI; uses separate soundfont |
| Bespoke Synth | `bespokesynth` | Modular/live-looping workflow |
| LMMS | `lmms` | Full DAW/beat production |

## Quick reference

```bash
# Launch
PIPEWIRE_LATENCY="128/48000" pw-jack "Surge XT" &

# Check binary
which "Surge XT"

# Undo jack replacement (if ever needed)
sudo pacman -S jack2
```
