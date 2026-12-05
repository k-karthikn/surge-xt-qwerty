#!/usr/bin/env bash
set -euo pipefail

# Install Surge XT (standalone) + pipewire-jack on CachyOS/Arch Linux.
# Target: offline QWERTY-playable musical instrument with low-latency PipeWire routing.

PACKAGES=(surge-xt-standalone pipewire-jack)
LATENCY_DEFAULT="128/48000"

info() { printf '\n==> %s\n' "$*"; }
warn() { printf '\n[warn] %s\n' "$*" >&2; }

if ! command -v pacman >/dev/null 2>&1; then
  echo "This script is for Arch-based systems (pacman not found)." >&2
  exit 1
fi

info "Pre-flight: PipeWire user services"
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user status pipewire pipewire-pulse wireplumber --no-pager | sed -n '1,20p' || true
else
  warn "systemctl not found; skipping service status check."
fi

info "Pre-flight: pipewire-jack status"
if pacman -Qi pipewire-jack >/dev/null 2>&1; then
  echo "pipewire-jack is already installed."
else
  echo "pipewire-jack is not installed."
  if pacman -Qi jack2 >/dev/null 2>&1; then
    warn "jack2 is currently installed. Installing pipewire-jack will replace jack2."
    warn "pipewire-jack provides the JACK ABI (libjack.so=0), so dependents should remain satisfied."
    warn "To undo later: sudo pacman -S jack2"
  fi
fi

info "Pre-flight: Surge XT package availability"
pacman -Si surge-xt-standalone | sed -n '1,20p'

echo
read -r -p "Install ${PACKAGES[*]} now? [y/N] " reply
case "${reply}" in
  y|Y|yes|YES) ;;
  *)
    echo "Aborted. No changes made."
    exit 0
    ;;
esac

info "Installing packages"
sudo pacman -S --needed "${PACKAGES[@]}"

info "Verifying installation"
if command -v "Surge XT" >/dev/null 2>&1; then
  echo "Binary: $(command -v "Surge XT")"
else
  echo "Surge XT binary not found in PATH; showing package files:" >&2
  pacman -Ql surge-xt-standalone | grep '/usr/bin/' || true
  exit 1
fi

pacman -Ql surge-xt-standalone | grep '/usr/bin/' || true

cat <<EOF

Done.

Launch (low latency, ~2.7ms at 48kHz):
  PIPEWIRE_LATENCY="${LATENCY_DEFAULT}" pw-jack "Surge XT" &

If audio crackles, raise buffer:
  PIPEWIRE_LATENCY="256/48000" pw-jack "Surge XT" &

After launch:
  1. Audio/MIDI Settings -> confirm JACK/ALSA backend, click Test
  2. Press Alt+K (or Menu -> Workflow -> Virtual Keyboard)
  3. Click the piano strip to focus it, then play on your QWERTY keys
EOF
