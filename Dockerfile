FROM uroni/urbackup-server:latest
LABEL org.opencontainers.image.source="https://github.com/kid63/docker-urbackup-server"
ENV LIBGUESTFS_BACKEND=direct

# supermin needs a readable kernel and its matching modules inside the container.
RUN test "$(dpkg --print-architecture)" = arm64 \
 && apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      guestmount libguestfs-tools linux-image-arm64 qemu-system-arm \
      supermin fuse e2fsprogs qemu-utils \
 && chmod 0644 /boot/vmlinuz-* \
 && guestmount --version \
 && command -v guestunmount \
 && rm -rf /var/lib/apt/lists/*
