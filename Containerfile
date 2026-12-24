cat << 'EOF' > ~/github/my-almalinux-bootc/Containerfile
FROM quay.io/almalinuxorg/atomic-desktop-gnome:latest

# Step 1: Installa EPEL 10 e abilita CRB
RUN PROTO="https://" && \
    dnf install -y "${PROTO}dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm" && \
    /usr/bin/crb enable

# Step 2: Installa RPM Fusion Free e Nonfree per EL 10
RUN PROTO="https://" && \
    dnf install -y \
      "${PROTO}mirrors.rpmfusion.org/free/el/rpmfusion-free-release-10.noarch.rpm" \
      "${PROTO}mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-10.noarch.rpm"

# Step 3: Installa distrobox, gparted, gnome-tweaks, tool per estensioni e codec proprietari EL 10
RUN dnf install -y --allowerasing \
      distrobox \
      gparted \
      gnome-tweaks \
      jq \
      unzip \
      ffmpeg \
      gstreamer1-plugins-bad-freeworld \
      gstreamer1-plugins-ugly \
      gstreamer1-libav \
      lame && \
    dnf clean all && \
    rm -rf /var/cache/dnf/*

# Step 4: Scarica e installa le 3 estensioni GNOME a livello di sistema per GNOME 49.5
RUN set -euo pipefail && \
    PROTO="https://" && \
    EGO_BASE="${PROTO}extensions.gnome.org" && \
    GNOME_VER=$(gnome-shell --version | awk '{print $3}') && \
    EXTENSIONS=(
      "dash-to-dock@https://gmail.com"
      "gtk4-ding@https://gitlab.com"
      "accent-icons@https://gitlab.com"
    ) && \
    for uuid in "${EXTENSIONS[@]}"; do \
      INFO=$(curl -fsSL "${EGO_BASE}/extension-info/?uuid=${uuid}&shell_version=${GNOME_VER}") && \
      DL_URL=$(echo "$INFO" | jq -r '.download_url // empty') && \
      if [ -z "$DL_URL" ]; then \
        MAJOR_VER=$(echo "$GNOME_VER" | cut -d. -f1) && \
        INFO=$(curl -fsSL "${EGO_BASE}/extension-info/?uuid=${uuid}&shell_version=${MAJOR_VER}") && \
        DL_URL=$(echo "$INFO" | jq -r '.download_url // empty'); \
      fi && \
      test -n "$DL_URL" && \
      curl -fsSL "${EGO_BASE}${DL_URL}" -o "/tmp/${uuid}.zip" && \
      DEST="/usr/share/gnome-shell/extensions/${uuid}" && \
      mkdir -p "$DEST" && \
      unzip -q "/tmp/${uuid}.zip" -d "$DEST" && \
      rm -f "/tmp/${uuid}.zip" && \
      if [ -d "$DEST/schemas" ]; then \
        glib-compile-schemas "$DEST/schemas"; \
      fi; \
    done && \
    chmod -R a+rX /usr/share/gnome-shell/extensions

# Step 5: Copia configurazioni, chiave Cosign e servizio Flatpak, disabilita auto-update bootc
COPY rootfs/ /
RUN chmod +x /usr/libexec/install-flatpaks.sh && \
    systemctl enable install-flatpaks.service && \
    systemctl disable bootc-fetch-apply-updates.timer && \
    bootc container lint
EOF

