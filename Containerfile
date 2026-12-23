FROM quay.io/almalinuxorg/atomic-desktop-gnome:latest

# Step 1: Installa EPEL 10 e abilita CRB con lo script ufficiale /usr/bin/crb
RUN PROTO="https://" && \
    dnf install -y "${PROTO}dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm" && \
    /usr/bin/crb enable

# Step 2: Installa RPM Fusion Free e Nonfree per EL 10
RUN PROTO="https://" && \
    dnf install -y \
      "${PROTO}mirrors.rpmfusion.org/free/el/rpmfusion-free-release-10.noarch.rpm" \
      "${PROTO}mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-10.noarch.rpm"

# Step 3A: Rimuove gnome-software senza rimuovere dipendenze condivise
RUN dnf remove -y --noautoremove gnome-software || true

# Step 3B: Installa distrobox e codec proprietari EL 10
RUN dnf install -y --allowerasing distrobox ffmpeg lame libva-utils
RUN dnf install -y --allowerasing gstreamer1-plugins-bad-freeworld gstreamer1-plugins-ugly gstreamer1-libav && \
    dnf clean all && \
    rm -rf /var/cache/dnf/*

# Step 4: Copia configurazioni, chiave Cosign e servizio Bazaar
COPY rootfs/ /
RUN chmod +x /usr/libexec/install-flatpaks.sh && \
    systemctl enable install-flatpaks.service && \
    bootc container lint

