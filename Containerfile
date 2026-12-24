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

# Step 3: Installa distrobox, tool per estensioni e codec proprietari EL 10
RUN dnf install -y --allowerasing \
      distrobox \
      jq \
      unzip \
      ffmpeg \
      gstreamer1-plugins-bad-freeworld \
      gstreamer1-plugins-ugly \
      gstreamer1-libav \
      lame && \
    dnf clean all && \
    rm -rf /var/cache/dnf/*

# Step 4: Scarica la build esatta per GNOME 49 di ciascuna delle 3 estensioni
RUN set -euo pipefail && \
    PROTO="https://" && \
    EGO_BASE="${PROTO}extensions.gnome.org" && \
    MAJOR_VER=$(gnome-shell --version | awk '{print $3}' | cut -d. -f1) && \
    D1="gmail.com" && \
    D2="gitlab.com" && \
    D3="taiwbi.com" && \
    EXTENSIONS="dash-to-dock@micxgx.${D1} gtk4-ding@smedius.${D2} accent-directories@${D3}" && \
    for uuid in $EXTENSIONS; do \
      INFO=$(curl -fsSL "${EGO_BASE}/extension-info/?uuid=${uuid}") && \
      VERSION_TAG=$(echo "$INFO" | jq -r --arg v "$MAJOR_VER" '.shell_version_map[$v].pk // ([.shell_version_map[].pk] | max)') && \
      DL_URL="/download-extension/${uuid}.shell-extension.zip?version_tag=${VERSION_TAG}" && \
      curl -fsSL "${EGO_BASE}${DL_URL}" -o "/tmp/${uuid}.zip" && \
      DEST="/usr/share/gnome-shell/extensions/${uuid}" && \
      mkdir -p "$DEST" && \
      unzip -q "/tmp/${uuid}.zip" -d "$DEST" && \
      rm -f "/tmp/${uuid}.zip" && \
      if [ -d "$DEST/schemas" ]; then \
        glib-compile-schemas "$DEST/schemas"; \
      fi; \
    done && \
    chmod 755 /usr/share/gnome-shell/extensions/*ding*/app/adw-ding.js && \
    chmod -R a+rX /usr/share/gnome-shell/extensions

# Step 5: Copia configurazioni, chiave Cosign e servizio Flatpak, disabilita auto-update bootc
COPY rootfs/ /
RUN chmod +x /usr/libexec/install-flatpaks.sh && \
    systemctl enable install-flatpaks.service && \
    systemctl disable bootc-fetch-apply-updates.timer && \
    bootc container lint
