#!/usr/bin/env bash
set -euo pipefail

PROTO="https://"
FLATHUB_REPO="${PROTO}dl.flathub.org/repo/flathub.flatpakrepo"

flatpak remote-add --if-not-exists --system flathub "$FLATHUB_REPO"

FLATPAKS=(
  com.ranfdev.DistroShelf
  com.github.tchx84.Flatseal
)

for app in "${FLATPAKS[@]}"; do
  flatpak install -y --noninteractive --system flathub "$app" || true
done

touch /var/lib/flatpaks-installed.stamp
