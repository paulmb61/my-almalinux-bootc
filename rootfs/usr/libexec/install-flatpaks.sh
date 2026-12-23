#!/usr/bin/env bash
set -euo pipefail

PROTO="https://"
FLATHUB_REPO="${PROTO}dl.flathub.org/repo/flathub.flatpakrepo"

flatpak remote-add --if-not-exists --system flathub "$FLATHUB_REPO"
flatpak install -y --noninteractive --system flathub io.github.kolunmi.Bazaar || true

touch /var/lib/flatpaks-installed.stamp

