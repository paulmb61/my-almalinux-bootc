#!/usr/bin/env bash
set -euo pipefail

PROTO="https://"
FLATHUB_REPO="${PROTO}dl.flathub.org/repo/flathub.flatpakrepo"

flatpak remote-add --if-not-exists --system flathub "$FLATHUB_REPO"

FLATPAKS=(
  com.ranfdev.DistroShelf
  com.github.tchx84.Flatseal
  org.gnome.seahorse.Application
  org.gnome.Showtime
  org.videolan.VLC
  org.avidemux.Avidemux
  org.gimp.GIMP
  ca.desrt.dconf-editor
  io.gitlab.adhami3310.Impression
  com.mattjakeman.ExtensionManager
  org.libreoffice.LibreOffice
  io.github.ilya_zlobintsev.LACT
)

for app in "${FLATPAKS[@]}"; do
  if ! flatpak info --system "$app" >/dev/null 2>&1; then
    flatpak install -y --noninteractive --system flathub "$app" || true
  fi
done
