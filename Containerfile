FROM quay.io/almalinuxorg/atomic-desktop-gnome:latest

# Abilita CRB, EPEL 10 e RPM Fusion EL 10 costruendo gli URL da variabili
RUN PROTO="https://" && \
    EPEL_URL="${PROTO}dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm" && \
    RPMF_FREE="${PROTO}mirrors.rpmfusion.org/free/el/rpmfusion-free-release-10.noarch.rpm" && \
    RPMF_NONFREE="${PROTO}mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-10.noarch.rpm" && \
    dnf config-manager --set-enabled crb && \
    dnf install -y "$EPEL_URL" "$RPMF_FREE" "$RPMF_NONFREE" && \
    dnf remove -y gnome-software && \
    dnf swap -y ffmpeg-free ffmpeg --allowerasing && \
    dnf install -y \
      distrobox \
      gstreamer1-plugins-bad-freeworld \
      gstreamer1-plugins-ugly \
      gstreamer1-libav \
      lame \
      libva-utils && \
    dnf clean all && \
    rm -rf /var/cache/dnf/*

# Copia configurazioni di sistema, chiavi Cosign e servizio Flatpak
COPY rootfs/ /

# Abilita il servizio per l'installazione di Bazaar al primo avvio
RUN chmod +x /usr/libexec/install-flatpaks.sh && \
    systemctl enable install-flatpaks.service && \
    bootc container lint


