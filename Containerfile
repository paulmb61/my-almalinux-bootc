FROM quay.io/almalinuxorg/atomic-desktop-gnome:latest

RUN PROTO="https://" && \
    EPEL_URL="${PROTO}dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm" && \
    RPMF_FREE="${PROTO}mirrors.rpmfusion.org/free/el/rpmfusion-free-release-10.noarch.rpm" && \
    RPMF_NONFREE="${PROTO}mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-10.noarch.rpm" && \
    dnf config-manager setopt crb.enabled=1 && \
    dnf install -y "$EPEL_URL" && \
    dnf install -y "$RPMF_FREE" "$RPMF_NONFREE" && \
    dnf remove -y gnome-software && \
    dnf install -y --allowerasing --skip-unavailable \
      distrobox \
      ffmpeg \
      gstreamer1-plugins-bad-freeworld \
      gstreamer1-plugins-ugly \
      gstreamer1-libav \
      lame \
      libva-utils && \
    dnf clean all && \
    rm -rf /var/cache/dnf/*

COPY rootfs/ /

RUN chmod +x /usr/libexec/install-flatpaks.sh && \
    systemctl enable install-flatpaks.service && \
    bootc container lint

