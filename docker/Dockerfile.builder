# Stesso ambiente di build ovunque. Il builder e' stabile, la distro che produce e' testing.
FROM debian:trixie
ENV DEBIAN_FRONTEND=noninteractive LC_ALL=C
RUN apt-get update && apt-get install -y --no-install-recommends \
      live-build debootstrap debian-archive-keyring xorriso isolinux syslinux-common \
      squashfs-tools zstd grub-common grub-pc-bin grub-efi-amd64-bin mtools dosfstools \
      ca-certificates curl wget git rsync procps file \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /build
